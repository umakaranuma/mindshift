import 'dart:math';

String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime parseKey(String k) {
  final p = k.split('-');
  return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

DateTime midnight(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

String fmtDuration(num ms, {bool compact = false}) {
  final totalMin = (ms / 60000).round();
  if (totalMin <= 0) return ms > 0 ? '<1m' : '0m';
  final h = totalMin ~/ 60;
  final m = totalMin % 60;
  if (h == 0) return '${m}m';
  if (compact) return m == 0 ? '${h}h' : '${h}h ${m}m';
  return '${h}h ${m.toString().padLeft(2, '0')}m';
}

String fmtMinutes(num mins) => fmtDuration(mins * 60000);

class AppDay {
  const AppDay({
    required this.pkg,
    required this.ms,
    this.launches = 0,
    this.lateMs = 0,
    this.scrolls = 0,
  });
  final String pkg;
  final int ms;
  final int launches;
  final int lateMs;
  final int scrolls;
}

class DayUsage {
  const DayUsage({
    required this.date,
    required this.apps,
    this.unlocks = 0,
    this.hourly = const [],
  });
  final String date;
  final Map<String, AppDay> apps;
  final int unlocks;
  final List<int> hourly; // 24 × ms

  int get totalMs => apps.values.fold(0, (a, b) => a + b.ms);

  int msOf(Set<String> pkgs) => apps.values
      .where((a) => pkgs.contains(a.pkg))
      .fold(0, (s, a) => s + a.ms);

  int lateMsOf(Set<String> pkgs) => apps.values
      .where((a) => pkgs.contains(a.pkg))
      .fold(0, (s, a) => s + a.lateMs);

  int launchesOf(Set<String> pkgs) => apps.values
      .where((a) => pkgs.contains(a.pkg))
      .fold(0, (s, a) => s + a.launches);

  int get scrolls => apps.values.fold(0, (s, a) => s + a.scrolls);

  List<AppDay> ranked([Set<String>? only]) {
    final l = apps.values
        .where((a) => only == null || only.contains(a.pkg))
        .toList();
    l.sort((a, b) => b.ms.compareTo(a.ms));
    return l;
  }
}

enum BrainStage { calm, drifting, overload }

extension BrainStageX on BrainStage {
  String get label => switch (this) {
    BrainStage.calm => 'Calm & Focused',
    BrainStage.drifting => 'Drifting / Mixed',
    BrainStage.overload => 'Overload / Dull',
  };
  String get short => switch (this) {
    BrainStage.calm => 'Calm',
    BrainStage.drifting => 'Drifting',
    BrainStage.overload => 'Overload',
  };
  String get key => switch (this) {
    BrainStage.calm => 'calm_focused',
    BrainStage.drifting => 'drifting_mixed',
    BrainStage.overload => 'overload_dull',
  };
  String get nudge => switch (this) {
    BrainStage.calm => 'Maintain your streak',
    BrainStage.drifting => 'Start a focus block',
    BrainStage.overload => 'Take a 10-minute break',
  };
}

/// Focus vs Overload index (never a medical score) — BRD §3.
class BrainScore {
  const BrainScore({
    required this.scroll,
    required this.late,
    required this.frag,
    required this.offset,
    required this.hasData,
  });
  final double scroll; // 0..50
  final double late; // 0..20
  final double frag; // 0..15
  final double offset; // 0..-25
  final bool hasData;

  int get total => max(0, min(100, (scroll + late + frag + offset).round()));
  int get healthPct => 100 - total;
  BrainStage get stage => total < 35
      ? BrainStage.calm
      : total < 70
      ? BrainStage.drifting
      : BrainStage.overload;
}

class StreakInfo {
  const StreakInfo(this.current, this.best, this.shields);
  final int current;
  final int best;
  final int shields;
}

class Milestone {
  const Milestone(this.day, this.done, this.current, this.progress);
  final int day;
  final bool done;
  final bool current;
  final int progress; // completed days so far
}
