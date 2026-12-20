import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/brand.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../state/app_state.dart';
import '../widgets/common.dart';

Future<void> showDaySheet(BuildContext context, String date) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: .78,
      minChildSize: .4,
      maxChildSize: .95,
      builder: (ctx, ctl) => _DaySheet(date: date, controller: ctl),
    ),
  );
}

class _DaySheet extends StatelessWidget {
  const _DaySheet({required this.date, required this.controller});
  final String date;
  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final d = parseKey(date);
    final u = s.usageOn(date);
    final brain = s.brainFor(date);
    final col = brainColor(brain.total);
    final apps = u?.ranked() ?? [];
    final comp = s.completionOn(date);
    return ListView(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 28),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat('EEEE').format(d),
                    style: const TextStyle(fontSize: 13, color: C.muted),
                  ),
                  Text(
                    DateFormat('d MMMM yyyy').format(d),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            if (u != null)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: col.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: col.withValues(alpha: .35)),
                ),
                child: Text(
                  '${brain.stage.short} · ${brain.total}',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: col,
                    fontSize: 13,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 18),
        if (u == null)
          const BentoCard(
            child: Padding(
              padding: EdgeInsets.all(8),
              child: Text(
                'No usage was recorded for this day. MindShift can only store days after Usage Access was granted.',
                style: TextStyle(color: C.muted, height: 1.45),
              ),
            ),
          )
        else ...[
          Row(
            children: [
              Expanded(
                child: _Box(
                  'Screen time',
                  fmtDuration(u.totalMs, compact: true),
                  C.sky,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(child: _Box('Unlocks', '${u.unlocks}', C.amber)),
              const SizedBox(width: 10),
              Expanded(
                child: _Box(
                  'Flagged',
                  fmtMinutes(s.flaggedMinOn(date)),
                  C.coral,
                ),
              ),
            ],
          ),
          if (u.hourly.length == 24) ...[
            const SectionTitle(
              'BY HOUR',
              padding: EdgeInsets.fromLTRB(4, 20, 4, 8),
            ),
            SizedBox(height: 120, child: _Hourly(u.hourly)),
          ],
          SectionTitle(
            'APPS · ${apps.length}',
            padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
          ),
          for (final a in apps)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  AppIcon(a.pkg, size: 38),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppLabel(
                          a.pkg,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${a.launches} opens${a.scrolls > 0 ? ' · ${a.scrolls} swipes' : ''}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: C.faint,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (s.flagged.contains(a.pkg))
                    const Padding(
                      padding: EdgeInsets.only(right: 8),
                      child: Icon(Icons.flag_rounded, size: 15, color: C.coral),
                    ),
                  Text(fmtDuration(a.ms, compact: true), style: num(15)),
                ],
              ),
            ),
        ],
        const SectionTitle('HABITS', padding: EdgeInsets.fromLTRB(4, 18, 4, 8)),
        if (comp == null)
          const Text(
            'No resolutions were due this day.',
            style: TextStyle(color: C.muted),
          )
        else
          for (final r in s.dueOn(date))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Icon(
                    s.isDone(r.id, date)
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: s.isDone(r.id, date) ? C.mint : C.faint,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${r.emoji}  ${r.title}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}

class _Box extends StatelessWidget {
  const _Box(this.label, this.value, this.color);
  final String label;
  final String value;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: C.card2,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(value, style: num(20, color: color)),
        ),
        const SizedBox(height: 3),
        Text(label, style: const TextStyle(fontSize: 11.5, color: C.muted)),
      ],
    ),
  );
}

class _Hourly extends StatelessWidget {
  const _Hourly(this.hourly);
  final List<int> hourly;
  @override
  Widget build(BuildContext context) {
    final maxV = hourly.fold<int>(0, (a, b) => max(a, b)) / 60000;
    return BarChart(
      BarChartData(
        maxY: max(10, maxV * 1.1),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 20,
              interval: 6,
              getTitlesWidget: (v, m) => SideTitleWidget(
                meta: m,
                child: Text(
                  v.toInt() % 6 == 0
                      ? '${v == 0 ? 12 : (v > 12 ? v.toInt() - 12 : v.toInt())}${v < 12 ? 'a' : 'p'}'
                      : '',
                  style: const TextStyle(fontSize: 10, color: C.faint),
                ),
              ),
            ),
          ),
        ),
        barTouchData: BarTouchData(enabled: false),
        barGroups: [
          for (var h = 0; h < 24; h++)
            BarChartGroupData(
              x: h,
              barRods: [
                BarChartRodData(
                  toY: hourly[h] / 60000,
                  width: 8,
                  borderRadius: BorderRadius.circular(3),
                  color: (h >= 22 || h < 4) ? C.coral : C.sky,
                ),
              ],
            ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------- per-app sheet
Future<void> showAppSheet(
  BuildContext context,
  String pkg,
  List<String> dates,
) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _AppSheet(pkg: pkg, dates: dates),
  );
}

class _AppSheet extends StatelessWidget {
  const _AppSheet({required this.pkg, required this.dates});
  final String pkg;
  final List<String> dates;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final flagged = s.flagged.contains(pkg);
    final ds = dates.where(s.usage.containsKey).toList();
    final shown = ds.length > 31 ? ds.sublist(ds.length - 31) : ds;
    final vals = [
      for (final k in shown) (s.usageOn(k)?.apps[pkg]?.ms ?? 0) / 60000,
    ];
    final total = ds.fold<int>(
      0,
      (a, k) => a + (s.usageOn(k)?.apps[pkg]?.ms ?? 0),
    );
    final scrolls = ds.fold<int>(
      0,
      (a, k) => a + (s.usageOn(k)?.apps[pkg]?.scrolls ?? 0),
    );
    final launches = ds.fold<int>(
      0,
      (a, k) => a + (s.usageOn(k)?.apps[pkg]?.launches ?? 0),
    );
    final maxV = vals.fold<double>(0, max);
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 28),
      children: [
        Row(
          children: [
            AppIcon(pkg, size: 56),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppLabel(
                    pkg,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    categoryOf(pkg).label,
                    style: const TextStyle(color: C.muted, fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: _Box('Total', fmtDuration(total, compact: true), C.sky),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _Box(
                'Avg / day',
                ds.isEmpty
                    ? '—'
                    : fmtDuration(total / ds.length, compact: true),
                C.mint,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(child: _Box('Opens', '$launches', C.amber)),
          ],
        ),
        if (scrolls > 0) ...[
          const SizedBox(height: 10),
          _Box('Swipes counted', '$scrolls', C.coral),
        ],
        const SizedBox(height: 18),
        if (vals.length > 1)
          SizedBox(
            height: 110,
            child: BarChart(
              BarChartData(
                maxY: max(10, maxV * 1.1),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: const FlTitlesData(show: false),
                barTouchData: BarTouchData(enabled: false),
                barGroups: [
                  for (var i = 0; i < vals.length; i++)
                    BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: vals[i],
                          width: max(3, 240 / vals.length - 2),
                          borderRadius: BorderRadius.circular(3),
                          color: flagged ? C.coral : C.sky,
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 18),
        flagged
            ? GhostButton(
                'Remove from flagged apps',
                icon: Icons.flag_outlined,
                onTap: () => s.setFlagged({...s.flagged}..remove(pkg)),
              )
            : PrimaryButton(
                'Flag as distraction',
                icon: Icons.flag_rounded,
                color: C.coral,
                onTap: () => s.setFlagged({...s.flagged, pkg}),
              ),
      ],
    );
  }
}
