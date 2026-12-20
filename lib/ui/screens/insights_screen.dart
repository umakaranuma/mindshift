import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/brand.dart';
import '../../core/plans.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../state/app_state.dart';
import '../sheets/day_sheet.dart';
import '../widgets/common.dart';
import 'plans_screen.dart';

enum Range { day, week, month, year }

class _Bucket {
  _Bucket(this.label, this.totalMin, this.flaggedMin, {this.date});
  final String label;
  final double totalMin;
  final double flaggedMin;
  final String? date;
}

class _Period {
  _Period(this.title, this.dates, this.buckets);
  final String title;
  final List<String> dates; // every day covered (yyyy-MM-dd)
  final List<_Bucket> buckets;
}

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key, required this.onOpenYou});
  final VoidCallback onOpenYou;
  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  Range _range = Range.week;
  int _offset = 0; // 0 = current period, -1 = previous ...
  bool _flaggedOnly = false;
  int _heatDays = 90;
  bool? _heatHabitsPref; // null = auto (habits if any exist, else scroll)

  // ------------------------------------------------------------ periods
  List<String> _datesFor(Range r, int off) {
    final t = midnight(DateTime.now());
    switch (r) {
      case Range.day:
        return [dateKey(addDays(t, off))];
      case Range.week:
        final end = addDays(t, off * 7);
        return [for (var i = 6; i >= 0; i--) dateKey(addDays(end, -i))];
      case Range.month:
        final first = DateTime(t.year, t.month + off, 1);
        final n = DateUtils.getDaysInMonth(first.year, first.month);
        return [for (var i = 0; i < n; i++) dateKey(addDays(first, i))];
      case Range.year:
        final y = t.year + off;
        final n = DateTime(y + 1, 1, 1).difference(DateTime(y, 1, 1)).inDays;
        return [for (var i = 0; i < n; i++) dateKey(DateTime(y, 1, 1 + i))];
    }
  }

  _Period _build(AppState s, Range r, int off) {
    final dates = _datesFor(r, off);
    final flaggedSet = s.flagged;
    double totalOf(String k) =>
        (_flaggedOnly
            ? (s.usageOn(k)?.msOf(flaggedSet) ?? 0)
            : s.totalMsOn(k)) /
        60000;
    double flagOf(String k) => s.flaggedMsOn(k) / 60000;

    final buckets = <_Bucket>[];
    String title;
    switch (r) {
      case Range.day:
        final d = parseKey(dates.first);
        final u = s.usageOn(dates.first);
        title = off == 0
            ? 'Today'
            : off == -1
            ? 'Yesterday'
            : DateFormat('EEE, d MMM').format(d);
        for (var h = 0; h < 24; h++) {
          final v = (u != null && u.hourly.length == 24)
              ? u.hourly[h] / 60000
              : 0.0;
          buckets.add(
            _Bucket(
              h % 6 == 0
                  ? '${h == 0 ? 12 : (h > 12 ? h - 12 : h)}${h < 12 ? 'a' : 'p'}'
                  : '',
              v,
              0,
            ),
          );
        }
      case Range.week:
        final a = parseKey(dates.first), b = parseKey(dates.last);
        title = off == 0
            ? 'Last 7 days'
            : '${DateFormat('d MMM').format(a)} – ${DateFormat('d MMM').format(b)}';
        for (final k in dates) {
          buckets.add(
            _Bucket(
              DateFormat('E').format(parseKey(k)).substring(0, 1),
              totalOf(k),
              min(flagOf(k), totalOf(k)),
              date: k,
            ),
          );
        }
      case Range.month:
        final first = parseKey(dates.first);
        title = DateFormat('MMMM yyyy').format(first);
        for (var i = 0; i < dates.length; i++) {
          final k = dates[i];
          buckets.add(
            _Bucket(
              (i + 1) % 5 == 0 || i == 0 ? '${i + 1}' : '',
              totalOf(k),
              min(flagOf(k), totalOf(k)),
              date: k,
            ),
          );
        }
      case Range.year:
        final y = parseKey(dates.first).year;
        title = '$y';
        for (var m = 1; m <= 12; m++) {
          final ks = dates.where(
            (k) => parseKey(k).month == m && s.usage.containsKey(k),
          );
          final n = ks.length;
          final tot = n == 0
              ? 0.0
              : ks.map(totalOf).reduce((a, b) => a + b) / n;
          final fl = n == 0 ? 0.0 : ks.map(flagOf).reduce((a, b) => a + b) / n;
          buckets.add(
            _Bucket(
              DateFormat('MMM').format(DateTime(y, m)).substring(0, 1),
              tot,
              min(fl, tot),
              date: '$y-${m.toString().padLeft(2, '0')}',
            ),
          );
        }
    }
    return _Period(title, dates, buckets);
  }

  double? _avgPerDay(AppState s, List<String> dates) {
    final withData = dates.where(s.usage.containsKey).toList();
    if (withData.isEmpty) return null;
    final tot = withData.fold<int>(
      0,
      (a, k) =>
          a +
          (_flaggedOnly
              ? (s.usageOn(k)?.msOf(s.flagged) ?? 0)
              : s.totalMsOn(k)),
    );
    return tot / 60000 / withData.length;
  }

  // -------------------------------------------------------------- build
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final period = _build(s, _range, _offset);
    final prevDates = _datesFor(_range, _offset - 1);
    final avg = _avgPerDay(s, period.dates);
    final prevAvg = _avgPerDay(s, prevDates);
    final withData = period.dates.where(s.usage.containsKey).toList();
    final unlocksAvg = withData.isEmpty
        ? 0
        : (withData.fold<int>(0, (a, k) => a + (s.usageOn(k)?.unlocks ?? 0)) /
                  withData.length)
              .round();
    final scrolls = withData.fold<int>(
      0,
      (a, k) => a + (s.usageOn(k)?.scrolls ?? 0),
    );
    final totalMin = withData.fold<double>(
      0,
      (a, k) =>
          a +
          (_flaggedOnly
                  ? (s.usageOn(k)?.msOf(s.flagged) ?? 0)
                  : s.totalMsOn(k)) /
              60000,
    );
    final delta = (avg != null && prevAvg != null && prevAvg > 0)
        ? (avg - prevAvg) / prevAvg
        : null;

    // ranked apps
    final sums = <String, int>{};
    for (final k in withData) {
      for (final a in s.usageOn(k)!.apps.values) {
        if (_flaggedOnly && !s.flagged.contains(a.pkg)) continue;
        sums[a.pkg] = (sums[a.pkg] ?? 0) + a.ms;
      }
    }
    final ranked = sums.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final canGoNext = _offset < 0;
    final heatHabits = _heatHabitsPref ?? s.resolutions.isNotEmpty;
    final noData = !s.hasAnyUsage;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
      children: [
        SafeArea(
          bottom: false,
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Insights',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -.8,
                  ),
                ),
              ),
              if (s.syncing)
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: C.mint,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SegToggle<Range>(
          value: _range,
          items: {
            Range.day: 'Day',
            Range.week: 'Week',
            Range.month: s.isPro ? 'Month' : 'Month 🔒',
            Range.year: s.isPro ? 'Year' : 'Year 🔒',
          },
          onChanged: (v) {
            if (!s.isPro && (v == Range.month || v == Range.year)) {
              openPlans(context);
              return;
            }
            setState(() {
              _range = v;
              _offset = 0;
            });
          },
        ),
        const SizedBox(height: 14),

        if (noData && s.usageSupported)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: InfoBanner(
              icon: Icons.lock_open_rounded,
              title: s.hasUsageAccess
                  ? 'Collecting your first data'
                  : 'Connect usage access',
              body: s.hasUsageAccess
                  ? 'Usage access is on. Pull to refresh on Today, or use your phone for a bit and come back.'
                  : 'Allow Usage Access to see real screen time per app, per day. Data never leaves your phone.',
              action: s.hasUsageAccess ? 'Sync now' : 'Grant usage access',
              onAction: s.hasUsageAccess
                  ? s.syncUsage
                  : s.native.openUsageSettings,
              secondary: s.hasUsageAccess ? null : 'Preview',
              onSecondary: () => s.setSampleMode(true),
            ),
          ),
        if (!s.usageSupported && !s.sampleMode)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: InfoBanner(
              icon: Icons.phone_android_rounded,
              title: 'Real usage needs an Android phone',
              body:
                  'Screen-time collection runs through Android\'s Usage Access. Preview the screens with sample data meanwhile.',
              action: 'Show sample data',
              onAction: () => s.setSampleMode(true),
            ),
          ),

        // ------------------------------------------------ period nav
        Row(
          children: [
            _NavBtn(
              icon: Icons.chevron_left_rounded,
              onTap: () {
                // Free plan: only the last 7 days are available.
                final floor = switch (_range) {
                  Range.day => -(FreeLimits.historyDays - 1),
                  Range.week => 0,
                  _ => -999,
                };
                if (!s.isPro && _offset - 1 < floor) {
                  openPlans(context);
                  return;
                }
                setState(() => _offset--);
              },
            ),
            Expanded(
              child: GestureDetector(
                onTap: _offset == 0 ? null : () => setState(() => _offset = 0),
                child: Column(
                  children: [
                    Text(
                      period.title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (_offset != 0)
                      Text(
                        'Tap for current',
                        style: TextStyle(fontSize: 11, color: C.sky),
                      ),
                  ],
                ),
              ),
            ),
            _NavBtn(
              icon: Icons.chevron_right_rounded,
              onTap: canGoNext ? () => setState(() => _offset++) : null,
            ),
          ],
        ),
        const SizedBox(height: 14),

        // ------------------------------------------------ headline
        BentoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _range == Range.day
                              ? 'SCREEN TIME'
                              : _range == Range.year
                              ? 'DAILY AVERAGE'
                              : 'TOTAL · ${_range == Range.week ? '7' : period.dates.length} DAYS',
                          style: TextStyle(
                            fontSize: 10.5,
                            letterSpacing: 1,
                            fontWeight: FontWeight.w700,
                            color: C.muted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          withData.isEmpty
                              ? '—'
                              : fmtDuration(
                                  (_range == Range.year
                                          ? (avg ?? 0)
                                          : totalMin) *
                                      60000,
                                  compact: true,
                                ),
                          style: num(40),
                        ),
                      ],
                    ),
                  ),
                  if (delta != null && _range != Range.day)
                    _DeltaChip(delta: delta, label: 'vs prev'),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 190,
                child: _UsageBars(
                  period: period,
                  range: _range,
                  onTapBucket: (b) {
                    if (b.date == null) return;
                    if (_range == Range.year) {
                      final p = b.date!.split('-');
                      // jump into that month
                      final now = DateTime.now();
                      final off =
                          (int.parse(p[0]) - now.year) * 12 +
                          int.parse(p[1]) -
                          now.month;
                      setState(() {
                        _range = Range.month;
                        _offset = off;
                      });
                    } else {
                      showDaySheet(context, b.date!);
                    }
                  },
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _Legend(
                    color: C.sky,
                    label: _flaggedOnly ? 'Limited apps' : 'Other apps',
                  ),
                  const SizedBox(width: 14),
                  if (_range != Range.day)
                    _Legend(color: C.coral, label: 'Limited apps'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: _Mini(
                label: _range == Range.day ? 'Unlocks' : 'Unlocks / day',
                value:
                    '${_range == Range.day ? (s.usageOn(period.dates.first)?.unlocks ?? 0) : unlocksAvg}',
                color: C.amber,
                icon: Icons.lock_open_rounded,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Mini(
                label: _range == Range.day || _range == Range.year
                    ? 'Avg / day'
                    : 'Avg / day',
                value: avg == null ? '—' : fmtMinutes(avg),
                color: C.sky,
                icon: Icons.schedule_rounded,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Mini(
                label: 'Scrolls',
                value: s.accessibilityOn || s.sampleMode ? '$scrolls' : 'Off',
                color: C.coral,
                icon: Icons.swipe_vertical_rounded,
              ),
            ),
          ],
        ),

        // ------------------------------------------------ filter
        const SizedBox(height: 14),
        Row(
          children: [
            Pill(
              'All apps',
              selected: !_flaggedOnly,
              onTap: () => setState(() => _flaggedOnly = false),
            ),
            const SizedBox(width: 8),
            Pill(
              'Limited apps only',
              icon: Icons.flag_rounded,
              color: C.coral,
              selected: _flaggedOnly,
              onTap: () => setState(() => _flaggedOnly = true),
            ),
          ],
        ),

        // ------------------------------------------------ ranked apps
        SectionTitle(
          'APP USAGE · RANKED',
          trailing: Text(
            '${ranked.length} apps',
            style: TextStyle(fontSize: 12, color: C.faint),
          ),
        ),
        BentoCard(
          child: ranked.isEmpty
              ? Padding(
                  padding: EdgeInsets.all(14),
                  child: Center(
                    child: Text(
                      'No usage recorded in this period.',
                      style: TextStyle(color: C.muted),
                    ),
                  ),
                )
              : Column(
                  children: [
                    for (final e in ranked.take(8))
                      _AppBarRow(
                        pkg: e.key,
                        ms: e.value,
                        maxMs: ranked.first.value,
                        days: withData.length,
                        flagged: s.flagged.contains(e.key),
                        share:
                            e.value /
                            max(1, ranked.fold<int>(0, (a, b) => a + b.value)),
                        onTap: () => showAppSheet(context, e.key, period.dates),
                      ),
                  ],
                ),
        ),

        // ------------------------------------------------ categories
        if (ranked.isNotEmpty) ...[
          const SectionTitle('BY CATEGORY'),
          _CategoryCard(sums: sums),
        ],

        // ------------------------------------------------ heatmap
        SectionTitle('CONSISTENCY HEATMAP'),
        BentoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SegToggle<bool>(
                value: heatHabits,
                items: const {true: 'Habits done', false: 'Scroll vs limit'},
                onChanged: (v) => setState(() => _heatHabitsPref = v),
              ),
              const SizedBox(height: 14),
              Heatmap(
                days: s.isPro ? _heatDays : 30,
                color: heatHabits ? C.mint : C.coral,
                intensity: (k) {
                  if (heatHabits) return s.completionOn(k);
                  if (!s.usage.containsKey(k)) return null;
                  return (s.flaggedMinOn(k) / max(1, s.scrollBudgetMin)).clamp(
                    0.0,
                    1.0,
                  );
                },
                onTapDay: (k) => showDaySheet(context, k),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  for (final d in const [30, 90, 365])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Pill(
                        (d == 365 ? 'Year' : '${d}D') +
                            (s.isPro || d == 30 ? '' : ' 🔒'),
                        selected: (s.isPro ? _heatDays : 30) == d,
                        color: C.sky,
                        onTap: () {
                          if (!s.isPro && d != 30) {
                            openPlans(context);
                            return;
                          }
                          setState(() => _heatDays = d);
                        },
                      ),
                    ),
                  const Spacer(),
                  Text(
                    'less',
                    style: TextStyle(fontSize: 10.5, color: C.faint),
                  ),
                  const SizedBox(width: 4),
                  for (final a in const [.2, .5, .8, 1.0])
                    Container(
                      width: 11,
                      height: 11,
                      margin: const EdgeInsets.only(left: 3),
                      decoration: BoxDecoration(
                        color: Color.lerp(
                          (heatHabits ? C.mint : C.coral).withValues(
                            alpha: .18,
                          ),
                          heatHabits ? C.mint : C.coral,
                          a,
                        ),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  const SizedBox(width: 4),
                  Text(
                    'more',
                    style: TextStyle(fontSize: 10.5, color: C.faint),
                  ),
                ],
              ),
            ],
          ),
        ),

        // ------------------------------------------------ correlation
        const SectionTitle('HABITS vs SCROLLING · 30 DAYS'),
        if (s.isPro)
          _CorrelationCard()
        else
          const ProLockCard(
            title: 'Habits vs scrolling chart',
            body: 'See whether finishing your habits means less scrolling.',
          ),

        const SizedBox(height: 14),
        const _RetentionNote(),
      ],
    );
  }
}

// ---------------------------------------------------------------- widgets
class _NavBtn extends StatelessWidget {
  const _NavBtn({required this.icon, this.onTap});
  final IconData icon;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: C.card,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: C.border),
      ),
      child: Icon(icon, color: onTap == null ? C.faint : C.text),
    ),
  );
}

class _DeltaChip extends StatelessWidget {
  const _DeltaChip({required this.delta, required this.label});
  final double delta;
  final String label;
  @override
  Widget build(BuildContext context) {
    final down = delta <= 0;
    final c = down ? C.mint : C.coral;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: c.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            down ? Icons.south_east_rounded : Icons.north_east_rounded,
            size: 15,
            color: c,
          ),
          const SizedBox(width: 4),
          Text('${(delta.abs() * 100).round()}%', style: num(14, color: c)),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: c.withValues(alpha: .8)),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});
  final Color color;
  final String label;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 9,
        height: 9,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
      const SizedBox(width: 6),
      Text(label, style: TextStyle(fontSize: 11.5, color: C.muted)),
    ],
  );
}

class _Mini extends StatelessWidget {
  const _Mini({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });
  final String label;
  final String value;
  final Color color;
  final IconData icon;
  @override
  Widget build(BuildContext context) => BentoCard(
    padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
    radius: 20,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: color),
        const SizedBox(height: 10),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(value, style: num(20)),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 11, color: C.muted),
        ),
      ],
    ),
  );
}

class _UsageBars extends StatelessWidget {
  const _UsageBars({
    required this.period,
    required this.range,
    required this.onTapBucket,
  });
  final _Period period;
  final Range range;
  final ValueChanged<_Bucket> onTapBucket;

  @override
  Widget build(BuildContext context) {
    final b = period.buckets;
    final maxV = b.fold<double>(0, (a, e) => max(a, e.totalMin));
    final maxY = max(30.0, (maxV * 1.15).ceilToDouble());
    final width = switch (range) {
      Range.day => 7.0,
      Range.week => 22.0,
      Range.month => 6.5,
      Range.year => 18.0,
    };
    String yLabel(double v) {
      if (v >= 60) return '${(v / 60).toStringAsFixed(v % 60 == 0 ? 0 : 1)}h';
      return '${v.round()}m';
    }

    return BarChart(
      duration: const Duration(milliseconds: 350),
      BarChartData(
        maxY: maxY,
        alignment: BarChartAlignment.spaceAround,
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: maxY / 3,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: C.border, strokeWidth: 1, dashArray: [4, 4]),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 34,
              interval: maxY / 3,
              getTitlesWidget: (v, meta) => v == 0 || v > maxY
                  ? const SizedBox.shrink()
                  : SideTitleWidget(
                      meta: meta,
                      child: Text(
                        yLabel(v),
                        style: TextStyle(fontSize: 10, color: C.faint),
                      ),
                    ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 24,
              getTitlesWidget: (v, meta) {
                final i = v.toInt();
                if (i < 0 || i >= b.length) return const SizedBox.shrink();
                final today = dateKey(DateTime.now());
                final isToday = b[i].date == today;
                return SideTitleWidget(
                  meta: meta,
                  child: Text(
                    b[i].label,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
                      color: isToday ? C.text : C.faint,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        barTouchData: BarTouchData(
          touchCallback: (event, resp) {
            if (event is FlTapUpEvent && resp?.spot != null) {
              onTapBucket(b[resp!.spot!.touchedBarGroupIndex]);
            }
          },
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => C.card2,
            tooltipBorder: BorderSide(color: C.border),
            tooltipPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 6,
            ),
            getTooltipItem: (group, gi, rod, ri) {
              final e = b[gi];
              final title = range == Range.day
                  ? '${gi.toString().padLeft(2, '0')}:00'
                  : e.date ?? '';
              return BarTooltipItem(
                '${range == Range.year ? DateFormat('MMMM').format(DateTime(2000, gi + 1)) : title}\n',
                TextStyle(fontSize: 11, color: C.muted),
                children: [
                  TextSpan(
                    text: fmtMinutes(e.totalMin),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: C.text,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        barGroups: [
          for (var i = 0; i < b.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: b[i].totalMin,
                  width: width,
                  borderRadius: BorderRadius.circular(width / 3.2),
                  rodStackItems: [
                    BarChartRodStackItem(0, b[i].flaggedMin, C.coral),
                    BarChartRodStackItem(
                      b[i].flaggedMin,
                      b[i].totalMin,
                      C.sky.withValues(alpha: .85),
                    ),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _AppBarRow extends StatelessWidget {
  const _AppBarRow({
    required this.pkg,
    required this.ms,
    required this.maxMs,
    required this.days,
    required this.flagged,
    required this.share,
    required this.onTap,
  });
  final String pkg;
  final int ms;
  final int maxMs;
  final int days;
  final bool flagged;
  final double share;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final col = flagged ? C.coral : (brandOf(pkg)?.category.color ?? C.sky);
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            AppIcon(pkg, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: AppLabel(
                          pkg,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(fmtDuration(ms, compact: true), style: num(14)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: ms / max(1, maxMs),
                      minHeight: 6,
                      backgroundColor: C.card2,
                      color: col,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${fmtDuration(ms / max(1, days), compact: true)}/day · ${(share * 100).round()}% of total',
                    style: TextStyle(fontSize: 11, color: C.faint),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.sums});
  final Map<String, int> sums;
  @override
  Widget build(BuildContext context) {
    final byCat = <AppCategory, int>{};
    sums.forEach((pkg, ms) {
      final c = categoryOf(pkg);
      byCat[c] = (byCat[c] ?? 0) + ms;
    });
    final total = byCat.values.fold<int>(0, (a, b) => a + b);
    final entries = byCat.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return BentoCard(
      child: Row(
        children: [
          SizedBox(
            width: 130,
            height: 130,
            child: PieChart(
              PieChartData(
                sectionsSpace: 3,
                centerSpaceRadius: 38,
                sections: [
                  for (final e in entries)
                    PieChartSectionData(
                      value: e.value.toDouble(),
                      color: e.key.color,
                      radius: 22,
                      showTitle: false,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              children: [
                for (final e in entries)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: e.key.color,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            e.key.label,
                            style: TextStyle(fontSize: 13, color: C.muted),
                          ),
                        ),
                        Text(
                          '${(e.value / max(1, total) * 100).round()}%',
                          style: num(13),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CorrelationCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final t = midnight(DateTime.now());
    const n = 30;
    final habit = <FlSpot>[];
    final scroll = <FlSpot>[];
    final good = <double>[],
        bad = <double>[]; // scroll minutes on high/low habit days
    for (var i = 0; i < n; i++) {
      final k = dateKey(addDays(t, -(n - 1 - i)));
      final c = s.completionOn(k);
      habit.add(c == null ? FlSpot.nullSpot : FlSpot(i.toDouble(), c * 100));
      if (s.usage.containsKey(k)) {
        final r = s.flaggedMinOn(k) / max(1, s.scrollBudgetMin) * 100;
        scroll.add(FlSpot(i.toDouble(), min(150, r)));
        if (c != null) (c >= .7 ? good : bad).add(s.flaggedMinOn(k).toDouble());
      } else {
        scroll.add(FlSpot.nullSpot);
      }
    }
    String? insight;
    if (good.length >= 2 && bad.length >= 2) {
      final g = good.reduce((a, b) => a + b) / good.length;
      final b = bad.reduce((a, b) => a + b) / bad.length;
      if (b > 0) {
        final diff = ((b - g) / b * 100).round();
        insight = diff >= 0
            ? 'On days you finished most habits you scrolled $diff% less (${fmtMinutes(g)} vs ${fmtMinutes(b)}).'
            : 'Scrolling was ${-diff}% higher on your strong habit days — worth a look.';
      }
    }
    final has =
        habit.any((e) => e != FlSpot.nullSpot) ||
        scroll.any((e) => e != FlSpot.nullSpot);
    return BentoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Legend(color: C.mint, label: 'Habits done %'),
              const SizedBox(width: 16),
              _Legend(color: C.coral, label: 'Scroll vs limit %'),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 170,
            child: !has
                ? Center(
                    child: Text(
                      'Check in habits and sync usage to see the link.',
                      style: TextStyle(color: C.muted),
                    ),
                  )
                : LineChart(
                    LineChartData(
                      minY: 0,
                      maxY: 150,
                      minX: 0,
                      maxX: (n - 1).toDouble(),
                      borderData: FlBorderData(show: false),
                      gridData: FlGridData(
                        drawVerticalLine: false,
                        horizontalInterval: 50,
                        getDrawingHorizontalLine: (v) => FlLine(
                          color: v == 100
                              ? C.coral.withValues(alpha: .35)
                              : C.border,
                          strokeWidth: 1,
                          dashArray: [4, 4],
                        ),
                      ),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 44,
                            interval: 50,
                            getTitlesWidget: (v, m) => SideTitleWidget(
                              meta: m,
                              child: Text(
                                '${v.round()}%',
                                style: TextStyle(fontSize: 10, color: C.faint),
                              ),
                            ),
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 22,
                            interval: 7,
                            getTitlesWidget: (v, m) => v.toInt() % 7 != 0
                                ? const SizedBox.shrink()
                                : SideTitleWidget(
                                    meta: m,
                                    child: Text(
                                      DateFormat('d MMM').format(
                                        addDays(t, -(n - 1 - v.toInt())),
                                      ),
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: C.faint,
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                      ),
                      lineTouchData: LineTouchData(
                        touchTooltipData: LineTouchTooltipData(
                          getTooltipColor: (_) => C.card2,
                          getTooltipItems: (spots) => [
                            for (final sp in spots)
                              LineTooltipItem(
                                '${sp.barIndex == 0 ? 'Habits' : 'Scroll'} ${sp.y.round()}%',
                                TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: sp.barIndex == 0 ? C.mint : C.coral,
                                ),
                              ),
                          ],
                        ),
                      ),
                      lineBarsData: [
                        LineChartBarData(
                          spots: habit,
                          isCurved: true,
                          curveSmoothness: .2,
                          color: C.mint,
                          barWidth: 3,
                          dotData: const FlDotData(show: false),
                          belowBarData: BarAreaData(
                            show: true,
                            color: C.mint.withValues(alpha: .08),
                          ),
                        ),
                        LineChartBarData(
                          spots: scroll,
                          isCurved: true,
                          curveSmoothness: .2,
                          color: C.coral,
                          barWidth: 3,
                          dotData: const FlDotData(show: false),
                        ),
                      ],
                    ),
                  ),
          ),
          if (insight != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: C.card2,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(Icons.lightbulb_rounded, size: 18, color: C.amber),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      insight,
                      style: const TextStyle(fontSize: 12.5, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RetentionNote extends StatelessWidget {
  const _RetentionNote();
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.info_outline_rounded, size: 15, color: C.faint),
        SizedBox(width: 8),
        Expanded(
          child: Text(
            'Android only keeps about a week of detailed history. MindShift saves a snapshot every time it syncs, so your weeks, months and year fill in from the day you connect. All data stays on this phone.',
            style: TextStyle(fontSize: 11.5, color: C.faint, height: 1.45),
          ),
        ),
      ],
    ),
  );
}
