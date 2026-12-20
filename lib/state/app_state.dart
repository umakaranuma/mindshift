import 'dart:async';
import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/brand.dart';
import '../core/currency.dart';
import '../core/languages.dart';
import '../core/plans.dart';
import '../core/theme.dart';
import '../data/db.dart';
import '../data/models.dart';
import '../data/sample_data.dart';
import '../data/templates.dart';
import '../services/native_bridge.dart';
import 'app_meta.dart';

const kBaselineLabels = ['< 1 hour', '1 – 2 hours', '2 – 4 hours', '4+ hours'];
const kBaselineMinutes = [45, 90, 180, 300];

class AppState extends ChangeNotifier with WidgetsBindingObserver {
  AppState(this.db, this.prefs, this.native, this.meta);

  final AppDb db;
  final SharedPreferences prefs;
  final NativeBridge native;
  final AppMetaStore meta;

  // ----------------------------------------------------------- live data
  Map<String, DayUsage> _dbUsage = {};
  Map<String, DayUsage>? _sample;
  List<Resolution> resolutions = [];
  List<Resolution> archivedResolutions = [];
  Map<int, Set<String>> checks = {};
  List<FocusSession> focus = [];

  bool hasUsageAccess = false;
  bool canOverlay = false;
  bool accessibilityOn = false;
  bool syncing = false;
  bool overlayRunning = false;
  bool _pendingOverlay = false;
  Timer? _ticker;
  StreamSubscription<dynamic>? _s1, _s2, _s3, _s4;

  bool get usageSupported => native.supported;

  // ------------------------------------------------------------- startup
  Future<void> init() async {
    if (prefs.getString('install_date') == null) {
      await prefs.setString('install_date', dateKey(DateTime.now()));
    }
    WidgetsBinding.instance.addObserver(this);
    native.listenOverlayStopped(() {
      overlayRunning = false;
      prefs.setBool('overlay_on', false);
      notifyListeners();
    });

    _s1 = db.watchResolutions().listen((r) {
      resolutions = r;
      notifyListeners();
      pushOverlay();
    });
    _s4 = db.watchArchivedResolutions().listen((r) {
      archivedResolutions = r;
      notifyListeners();
    });
    _s2 = db.watchCheckIns().listen((rows) {
      final m = <int, Set<String>>{};
      for (final c in rows) {
        (m[c.resolutionId] ??= {}).add(c.date);
      }
      checks = m;
      notifyListeners();
      pushOverlay();
    });
    _s3 = db.watchFocus().listen((f) {
      focus = f;
      notifyListeners();
    });

    await _loadUsageFromDb();
    await refreshPermissions();
    native.setTrackedPackages(flagged);
    if (hasUsageAccess) await syncUsage();
    if (overlayOn && canOverlay && native.supported) {
      await _startOverlayInternal();
    }
    _ticker = Timer.periodic(const Duration(seconds: 45), (_) async {
      if (hasUsageAccess) await syncUsage(quiet: true);
      pushOverlay();
      notifyListeners(); // day rollover, "today" labels
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    _s1?.cancel();
    _s2?.cancel();
    _s3?.cancel();
    _s4?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      () async {
        await refreshPermissions();
        native.setTrackedPackages(flagged);
        if (_pendingOverlay && canOverlay) {
          _pendingOverlay = false;
          await setOverlay(true);
        }
        if (hasUsageAccess) await syncUsage(quiet: true);
      }();
    }
  }

  Future<void> refreshPermissions() async {
    final u = await native.hasUsageAccess();
    final o = await native.canDrawOverlays();
    final a = await native.isAccessibilityEnabled();
    final r = await native.overlayRunning();
    final changed =
        u != hasUsageAccess ||
        o != canOverlay ||
        a != accessibilityOn ||
        r != overlayRunning;
    hasUsageAccess = u;
    canOverlay = o;
    accessibilityOn = a;
    overlayRunning = r;
    if (u && sampleMode) {
      // real data wins as soon as it is available
      await prefs.setBool('sample_mode', false);
    }
    if (changed) notifyListeners();
  }

  // ------------------------------------------------------------ settings
  bool get onboarded => prefs.getBool('onboarded') ?? false;
  String get focusArea => prefs.getString('focus_area') ?? 'Study';
  String get mainDrain => prefs.getString('drain') ?? 'TikTok/Reels';
  int get baselineIdx => prefs.getInt('baseline_idx') ?? 1;
  int get baselineMin => kBaselineMinutes[baselineIdx];

  /// BCP-47 language code; '' follows the phone.
  String get languageCode => prefs.getString('lang_code') ?? '';
  Locale? get locale => languageByCode(languageCode).locale;
  Currency get currency => prefs.getString('currency') != null
      ? currencyByCode(prefs.getString('currency'))
      : guessCurrency();

  /// Price of 1 GB of mobile data, in [currency].
  double get dataPrice {
    final c = currency;
    final v = prefs.getDouble('data_price') ?? c.perGbDefault;
    return v.clamp(c.perGbMin, c.perGbMax);
  }

  int get scrollBudgetMin => prefs.getInt('scroll_budget') ?? 150;
  int get sleepCutoffMin => prefs.getInt('sleep_cutoff') ?? (22 * 60 + 30);
  bool get showMoney => prefs.getBool('show_money') ?? true;
  bool get compactMode => prefs.getBool('compact') ?? false;
  AppThemeMode get themeMode {
    final i = prefs.getInt('theme_mode') ?? 0;
    return AppThemeMode.values[i.clamp(0, AppThemeMode.values.length - 1)];
  }

  bool get sampleMode => prefs.getBool('sample_mode') ?? false;
  bool get proPreview => prefs.getBool('pro_preview') ?? false;
  bool get overlayOn => prefs.getBool('overlay_on') ?? false;
  String get installDate => prefs.getString('install_date')!;
  String get userName => prefs.getString('user_name') ?? '';

  Set<String> get flagged {
    final l = prefs.getStringList('flagged');
    return (l ?? kDefaultFlagged).toSet();
  }

  bool get isPro => proPreview;
  static const freeLimit = FreeLimits.resolutions;

  /// Pro gate for every [Feature]. Today this follows the local Pro preview
  /// switch; once RevenueCat is connected it will follow the real entitlement.
  bool can(Feature f) => isPro;

  /// Oldest day a Free user may look at (inclusive); null when unlimited.
  String? get historyFloor => isPro
      ? null
      : dateKey(
          addDays(midnight(DateTime.now()), -(FreeLimits.historyDays - 1)),
        );

  bool get canAddResolution => isPro || resolutions.length < freeLimit;

  Future<void> _set(Future<bool> f) async {
    await f;
    notifyListeners();
    pushOverlay();
  }

  Future<void> completeOnboarding({
    required String focusArea,
    required String drain,
    required int baselineIdx,
    double? dataPrice,
    List<ResolutionDraft> plan = const [],
  }) async {
    for (final d in plan) {
      await saveDraft(d);
    }
    await prefs.setString('focus_area', focusArea);
    await prefs.setString('drain', drain);
    await prefs.setInt('baseline_idx', baselineIdx);
    if (dataPrice != null) await prefs.setDouble('data_price', dataPrice);
    await prefs.setBool('onboarded', true);
    notifyListeners();
  }

  Future<void> setScrollBudget(int m) => _set(prefs.setInt('scroll_budget', m));
  Future<void> setSleepCutoff(int m) => _set(prefs.setInt('sleep_cutoff', m));
  Future<void> setDataPrice(double v) => _set(prefs.setDouble('data_price', v));
  Future<void> setShowMoney(bool v) => _set(prefs.setBool('show_money', v));

  /// Switching currency also resets the price to a typical one for it.
  Future<void> setCurrency(Currency c) async {
    await prefs.setString('currency', c.code);
    await prefs.setDouble('data_price', c.perGbDefault);
    notifyListeners();
    pushOverlay();
  }

  Future<void> setThemeMode(AppThemeMode m) =>
      _set(prefs.setInt('theme_mode', m.index));
  Future<void> setCompact(bool v) => _set(prefs.setBool('compact', v));
  Future<void> setLanguage(String code) =>
      _set(prefs.setString('lang_code', code));
  Future<void> setProPreview(bool v) => _set(prefs.setBool('pro_preview', v));
  Future<void> setUserName(String v) => _set(prefs.setString('user_name', v));
  Future<void> setBaselineIdx(int v) => _set(prefs.setInt('baseline_idx', v));

  Future<void> setSampleMode(bool v) async {
    await prefs.setBool('sample_mode', v);
    _sample = v ? buildSampleUsage() : null;
    notifyListeners();
    pushOverlay();
  }

  Future<void> setFlagged(Set<String> pkgs) async {
    await _set(prefs.setStringList('flagged', pkgs.toList()));
    native.setTrackedPackages(pkgs);
  }

  // --------------------------------------------------------------- usage
  Map<String, DayUsage> get usage {
    if (sampleMode) return _sample ??= buildSampleUsage();
    return _dbUsage;
  }

  bool get hasAnyUsage => usage.isNotEmpty;
  String get today => dateKey(DateTime.now());
  DayUsage? usageOn(String date) => usage[date];

  Future<void> _loadUsageFromDb() async {
    final from = dateKey(addDays(DateTime.now(), -400));
    final rows = await db.usageSince(from);
    final stats = await db.statsSince(from);
    final byDay = <String, Map<String, AppDay>>{};
    for (final r in rows) {
      (byDay[r.date] ??= {})[r.pkg] = AppDay(
        pkg: r.pkg,
        ms: r.fgMs,
        launches: r.launches,
        lateMs: r.lateMs,
        scrolls: r.scrolls,
      );
    }
    final out = <String, DayUsage>{};
    for (final s in stats) {
      out[s.date] = DayUsage(
        date: s.date,
        apps: byDay[s.date] ?? {},
        unlocks: s.unlocks,
        hourly: s.hourly.isEmpty
            ? const []
            : s.hourly.split(',').map((e) => int.tryParse(e) ?? 0).toList(),
      );
    }
    _dbUsage = out;
  }

  /// Pull fresh numbers from UsageStatsManager and persist them locally.
  Future<void> syncUsage({bool quiet = false}) async {
    if (!native.supported || syncing) return;
    hasUsageAccess = await native.hasUsageAccess();
    if (!hasUsageAccess) {
      if (!quiet) notifyListeners();
      return;
    }
    syncing = true;
    if (!quiet) notifyListeners();
    try {
      final firstSync = !(prefs.getBool('usage_synced') ?? false);
      final days = firstSync ? 45 : 3;
      final from = addDays(midnight(DateTime.now()), -(days - 1));
      final fresh = await native.queryRange(from, days, sleepCutoffMin);
      final todayKey = today;
      for (final d in fresh) {
        final existing = _dbUsage[d.date];
        // never replace a fuller past day with a partially-expired one
        if (d.date != todayKey &&
            existing != null &&
            existing.totalMs > d.totalMs) {
          continue;
        }
        final scrolls = await native.scrollCounts(d.date);
        final rows = [
          for (final a in d.apps.values)
            UsageDaysCompanion.insert(
              date: d.date,
              pkg: a.pkg,
              fgMs: a.ms,
              launches: Value(a.launches),
              lateMs: Value(a.lateMs),
              scrolls: Value(scrolls[a.pkg] ?? 0),
            ),
        ];
        await db.replaceDay(
          date: d.date,
          unlocks: d.unlocks,
          totalMs: d.totalMs,
          hourly: d.hourly.join(','),
          apps: rows,
        );
      }
      await prefs.setBool('usage_synced', true);
      await _loadUsageFromDb();
      // warm icon cache for what we are about to show
      final pkgs = <String>{};
      for (final d in usage.values.toList().reversed.take(40)) {
        pkgs.addAll(d.apps.keys);
      }
      pkgs.forEach(meta.request);
    } catch (e) {
      debugPrint('syncUsage failed: $e');
    } finally {
      syncing = false;
      notifyListeners();
      pushOverlay();
    }
  }

  // ---------------------------------------------------- derived: usage
  int totalMsOn(String date) => usage[date]?.totalMs ?? 0;
  int flaggedMsOn(String date) => usage[date]?.msOf(flagged) ?? 0;
  int flaggedMinOn(String date) => (flaggedMsOn(date) / 60000).round();
  int scrollsOn(String date) => usage[date]?.scrolls ?? 0;

  double dataMbOn(String date) {
    final u = usage[date];
    if (u == null) return 0;
    final f = flagged;
    var mb = 0.0;
    for (final a in u.apps.values) {
      if (f.contains(a.pkg)) mb += a.ms / 60000 * mbPerMinOf(a.pkg);
    }
    return mb;
  }

  double moneyOn(String date) => dataMbOn(date) / 1024 * dataPrice;

  // -------------------------------------------------- derived: habits
  bool isDue(Resolution r, String date) {
    final d = parseKey(date);
    final start = parseKey(r.startDate);
    if (d.isBefore(start)) return false;
    if (!d.isBefore(addDays(start, r.targetDays))) return false;
    return switch (r.cadence) {
      'weekdays' => d.weekday <= 5,
      'weekly' => d.weekday == start.weekday,
      _ => true,
    };
  }

  List<Resolution> dueOn(String date) =>
      resolutions.where((r) => isDue(r, date)).toList();

  bool isDone(int resId, String date) => checks[resId]?.contains(date) ?? false;

  int doneOn(String date) =>
      dueOn(date).where((r) => isDone(r.id, date)).length;

  /// null when nothing is due that day.
  double? completionOn(String date) {
    final due = dueOn(date);
    if (due.isEmpty) return null;
    return doneOn(date) / due.length;
  }

  int focusMinutesOn(String date) =>
      focus.where((f) => f.date == date).fold(0, (s, f) => s + f.minutes);

  int get focusMinutesToday => focusMinutesOn(today);

  Future<void> toggleCheckIn(Resolution r, [String? date]) async {
    await db.toggleCheckIn(r.id, date ?? today);
  }

  Future<int> addResolution({
    required String title,
    required String emoji,
    required String target,
    required int targetMinutes,
    required String cadence,
    required int targetDays,
    required List<String> distractors,
  }) {
    return db.addResolution(
      ResolutionsCompanion.insert(
        title: title,
        emoji: Value(emoji),
        target: Value(target),
        targetMinutes: Value(targetMinutes),
        cadence: Value(cadence),
        targetDays: Value(targetDays),
        distractors: Value(distractors.join(',')),
        startDate: today,
      ),
    );
  }

  Future<void> saveDraft(ResolutionDraft d) async {
    if (d.id == null) {
      await addResolution(
        title: d.title,
        emoji: d.emoji,
        target: d.target,
        targetMinutes: d.targetMinutes,
        cadence: d.cadence,
        targetDays: d.targetDays,
        distractors: d.distractors,
      );
    } else {
      await db.updateResolution(
        d.id!,
        ResolutionsCompanion(
          title: Value(d.title),
          emoji: Value(d.emoji),
          target: Value(d.target),
          targetMinutes: Value(d.targetMinutes),
          cadence: Value(d.cadence),
          targetDays: Value(d.targetDays),
          distractors: Value(d.distractors.join(',')),
        ),
      );
    }
  }

  Future<void> archiveResolution(Resolution r) => db.archiveResolution(r.id);

  /// Brings an archived resolution back. Returns false when the Free plan's
  /// active-resolution limit is already reached.
  Future<bool> restoreResolution(Resolution r) async {
    if (!canAddResolution) return false;
    await db.unarchiveResolution(r.id);
    return true;
  }

  Future<void> addFocusSession(int? resolutionId, int minutes) =>
      db.addFocus(resolutionId, today, minutes);

  // --------------------------------------------------------- brain score
  BrainScore brainFor(String date) {
    final u = usage[date];
    final f = flagged;
    final flaggedMin = (u?.msOf(f) ?? 0) / 60000;
    final scroll = min(50.0, flaggedMin / max(1, scrollBudgetMin) * 50);
    final lateMin = (u?.lateMsOf(f) ?? 0) / 60000;
    final late = min(20.0, lateMin / 30 * 20);
    final unlocks = u?.unlocks ?? 0;
    final launches = u?.launchesOf(f) ?? 0;
    final frag = min(15.0, unlocks / 80 * 10 + launches / 40 * 5);
    final due = dueOn(date).length;
    final habit = due == 0 ? 0.0 : doneOn(date) / due;
    final blocks = focusMinutesOn(date) ~/ 25;
    final offset = -min(25.0, habit * 15 + blocks * 5);
    return BrainScore(
      scroll: scroll,
      late: late,
      frag: frag,
      offset: offset,
      hasData: u != null,
    );
  }

  BrainScore get brainToday => brainFor(today);

  // ------------------------------------------------------------- streaks
  DateTime get _trackStart {
    var s = parseKey(installDate);
    for (final r in resolutions) {
      final d = parseKey(r.startDate);
      if (d.isBefore(s)) s = d;
    }
    if (usage.isNotEmpty && !sampleMode) {
      final first = usage.keys.reduce((a, b) => a.compareTo(b) < 0 ? a : b);
      final d = parseKey(first);
      if (d.isBefore(s)) s = d;
    }
    if (sampleMode) s = addDays(midnight(DateTime.now()), -120);
    return s;
  }

  /// 'ok' clean, 'slip', or 'pending' (today's habits not done yet).
  String _dayOutcome(DateTime day, bool isToday) {
    final k = dateKey(day);
    final overBudget =
        usage.containsKey(k) && flaggedMinOn(k) > scrollBudgetMin;
    if (overBudget) return 'slip';
    final due = dueOn(k);
    if (due.isNotEmpty && doneOn(k) == 0) {
      return isToday ? 'pending' : 'slip';
    }
    return 'ok';
  }

  StreakInfo streak() {
    final today0 = midnight(DateTime.now());
    var d = _trackStart;
    var run = 0, best = 0, shields = 0, sinceShield = 0;
    while (!d.isAfter(today0)) {
      final isToday = d == today0;
      final o = _dayOutcome(d, isToday);
      if (o == 'slip') {
        if (shields > 0) {
          shields--;
        } else {
          run = 0;
          sinceShield = 0;
        }
      } else if (o == 'ok') {
        run++;
        sinceShield++;
        if (sinceShield >= 6) {
          shields = min(
            isPro ? FreeLimits.proShields : FreeLimits.shields,
            shields + 1,
          );
          sinceShield = 0;
        }
      }
      best = max(best, run);
      d = addDays(d, 1);
    }
    return StreakInfo(run, best, shields);
  }

  /// 14 chars, oldest first: G clean · Y partial · R over limit · N no data.
  String last14Status() {
    final b = StringBuffer();
    final t = midnight(DateTime.now());
    for (var i = 13; i >= 0; i--) {
      final d = addDays(t, -i);
      final k = dateKey(d);
      if (d.isBefore(_trackStart)) {
        b.write('N');
        continue;
      }
      final hasUsage = usage.containsKey(k);
      final over = hasUsage ? flaggedMinOn(k) / max(1, scrollBudgetMin) : 0.0;
      final comp = completionOn(k);
      if (hasUsage && over > 1.0) {
        b.write('R');
      } else if ((comp != null && comp < 1 && i > 0) || over > .85) {
        b.write(comp != null && comp == 0 && i > 0 ? 'R' : 'Y');
      } else {
        b.write(comp == null && !hasUsage ? 'N' : 'G');
      }
    }
    return b.toString();
  }

  // --------------------------------------------------- derived: savings
  /// Average flagged minutes over the last 7 days that have data (null if none).
  double? avgFlaggedLast7() {
    final t = midnight(DateTime.now());
    final vals = <int>[];
    for (var i = 0; i < 7; i++) {
      final k = dateKey(addDays(t, -i));
      if (usage.containsKey(k)) vals.add(flaggedMinOn(k));
    }
    if (vals.isEmpty) return null;
    return vals.reduce((a, b) => a + b) / vals.length;
  }

  /// 0..1 reduction in daily social minutes vs the onboarding baseline.
  double screenTimeCut() {
    final avg = avgFlaggedLast7();
    if (avg == null) return 0;
    return (1 - avg / baselineMin).clamp(0.0, 1.0);
  }

  /// Estimated money saved, in [currency] (data not burned) vs baseline since tracking began.
  double moneySaved() {
    final start = _trackStart;
    final t = midnight(DateTime.now());
    var d = start;
    var mb = 0.0;
    while (!d.isAfter(t)) {
      final k = dateKey(d);
      if (usage.containsKey(k)) {
        final saved = baselineMin - flaggedMinOn(k);
        if (saved > 0) mb += saved * 5; // baseline assumed ≈ 5 MB / min
      }
      d = addDays(d, 1);
    }
    return mb / 1024 * dataPrice;
  }

  /// "42m on Instagram = 70% of your study goal" (BRD scroll-to-goal tradeoff).
  ({String text, int pct, bool over})? tradeoff() {
    final u = usage[today];
    if (u == null) return null;
    final ranked = u.ranked(flagged);
    if (ranked.isEmpty || resolutions.isEmpty) return null;
    final top = ranked.first;
    final mins = (top.ms / 60000).round();
    if (mins < 5) return null;
    final due = dueOn(today);
    final res = (due.isEmpty ? resolutions : due).first;
    final pct = (mins / max(1, res.targetMinutes) * 100).round();
    final name = meta.of(top.pkg)?.label ?? fallbackName(top.pkg);
    return (
      text:
          '${mins}m on $name = $pct% of your "${res.title}" goal (${res.targetMinutes}m)',
      pct: pct,
      over: pct >= 100,
    );
  }

  List<Milestone> milestones(Resolution r) {
    final marks = r.targetDays >= 90
        ? [7, 30, 60, 90]
        : (r.targetDays >= 30 ? [7, 14, 21, 30] : [3, 7, 10, r.targetDays]);
    final done = checks[r.id]?.length ?? 0;
    var currentFound = false;
    return [
      for (final m in marks)
        () {
          final isDone = done >= m;
          final isCurrent = !isDone && !currentFound;
          if (isCurrent) currentFound = true;
          return Milestone(m, isDone, isCurrent, done);
        }(),
    ];
  }

  int resolutionStreak(Resolution r) {
    var d = midnight(DateTime.now());
    var n = 0;
    final set = checks[r.id] ?? {};
    // today not done yet doesn't break the streak
    if (!set.contains(dateKey(d))) d = addDays(d, -1);
    while (set.contains(dateKey(d))) {
      n++;
      d = addDays(d, -1);
    }
    return n;
  }

  int dayOfYear() {
    final n = DateTime.now();
    return n.difference(DateTime(n.year, 1, 1)).inDays + 1;
  }

  // -------------------------------------------------------------- overlay
  Future<void> setOverlay(bool on) async {
    if (!on) {
      await prefs.setBool('overlay_on', false);
      await native.stopOverlay();
      overlayRunning = false;
      notifyListeners();
      return;
    }
    await refreshPermissions();
    if (!canOverlay) {
      _pendingOverlay = true;
      await native.requestOverlayPermission();
      return;
    }
    await Permission.notification
        .request(); // Android 13+: foreground-service notice
    await prefs.setBool('overlay_on', true);
    await _startOverlayInternal();
    notifyListeners();
  }

  Future<void> _startOverlayInternal() async {
    await native.startOverlay();
    overlayRunning = true;
    await pushOverlay();
  }

  Future<void> pushOverlay() async {
    if (!overlayRunning) return;
    final u = usage[today];
    final b = brainToday;
    final f = flagged;
    final flaggedMin = flaggedMinOn(today);
    final left = scrollBudgetMin - flaggedMin;
    final ranked = (u?.ranked(f).isNotEmpty ?? false)
        ? u!.ranked(f)
        : (u?.ranked() ?? <AppDay>[]);
    final due = dueOn(today);
    String resLine = '';
    if (due.isNotEmpty) {
      final r = due.first;
      resLine =
          '${r.emoji} ${r.title} · ${doneOn(today)}/${due.length} done · 🔥 ${resolutionStreak(r)}-day streak';
    }
    await native.updateOverlay({
      'brainHealthPct': b.healthPct,
      'brainState': b.stage.short,
      'scrollCount': scrollsOn(today),
      'totalScreenTime': fmtDuration(totalMsOn(today), compact: true),
      'limitLine': left >= 0 ? '${left}m till limit' : '${-left}m over limit',
      'shields': streak().shields,
      'resolutionLine': resLine,
      'apps': [
        for (final a in ranked.take(5))
          {
            'packageName': a.pkg,
            'label': meta.of(a.pkg)?.label ?? fallbackName(a.pkg),
            'minutes': (a.ms / 60000).round(),
            'scrolls': a.scrolls,
          },
      ],
    });
  }

  // --------------------------------------------------------------- misc
  Future<void> resetEverything() async {
    await db.wipeAll();
    await prefs.clear();
    await prefs.setString('install_date', dateKey(DateTime.now()));
    _dbUsage = {};
    _sample = null;
    notifyListeners();
  }
}
