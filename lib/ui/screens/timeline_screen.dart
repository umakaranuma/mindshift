import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../data/db.dart';
import '../../data/models.dart';
import '../../state/app_state.dart';
import '../sheets/add_resolution_sheet.dart';
import '../widgets/common.dart';
import 'resolutions_screen.dart';

class TimelineScreen extends StatefulWidget {
  const TimelineScreen({super.key});
  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> {
  int _filter = 0; // 0 all, 30, 90

  static const _names = {
    3: 'First steps',
    7: 'First week',
    10: 'Momentum',
    14: 'Rhythm',
    21: 'Habit forms',
    30: 'Locked in',
    60: 'Identity shift',
    90: 'Reset complete',
  };

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final streak = s.streak();
    final cut = s.screenTimeCut();
    final saved = s.lkrSaved();
    final list = s.resolutions
        .where((r) => _filter == 0 || r.targetDays == _filter)
        .toList();
    final status = s.last14Status();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
      children: [
        SafeArea(
          bottom: false,
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Timeline',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -.8,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => openResolutions(context),
                child: Container(
                  width: 42,
                  height: 42,
                  margin: const EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(
                    color: C.card2,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(Icons.checklist_rounded, color: C.muted),
                ),
              ),
              GestureDetector(
                onTap: () => showAddResolution(context),
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: C.mint.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(Icons.add_rounded, color: C.mint),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Pill(
                'All',
                selected: _filter == 0,
                onTap: () => setState(() => _filter = 0),
              ),
              const SizedBox(width: 8),
              Pill(
                '30-Day Build',
                selected: _filter == 30,
                onTap: () => setState(() => _filter = 30),
              ),
              const SizedBox(width: 8),
              Pill(
                '90-Day Reset',
                selected: _filter == 90,
                onTap: () => setState(() => _filter = 90),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          padding: EdgeInsets.zero,
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.45,
          children: [
            _Tile(
              icon: Icons.local_fire_department_rounded,
              color: C.amber,
              label: 'Current streak',
              value: '${streak.current}',
              unit: 'days',
            ),
            _Tile(
              icon: Icons.emoji_events_rounded,
              color: C.mint,
              label: 'Best streak',
              value: '${streak.best}',
              unit: 'days',
            ),
            _Tile(
              icon: Icons.trending_down_rounded,
              color: C.sky,
              label: 'Screen time cut',
              value: s.avgFlaggedLast7() == null
                  ? '—'
                  : '${(cut * 100).round()}',
              unit: s.avgFlaggedLast7() == null ? '' : '%',
            ),
            (s.showLkr && s.isPro)
                ? _Tile(
                    icon: Icons.savings_rounded,
                    color: C.violet,
                    label: 'Money saved (Rs)',
                    value: saved.round().toString(),
                    unit: 'Rs',
                  )
                : _Tile(
                    icon: Icons.data_usage_rounded,
                    color: C.violet,
                    label: 'Data saved',
                    value: (saved / s.lkrPerGb).toStringAsFixed(1),
                    unit: 'GB',
                  ),
          ],
        ),
        const SizedBox(height: 12),
        BentoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Last 14 days',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14.5,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      _dot(C.mint),
                      const SizedBox(width: 4),
                      Text(
                        'clean',
                        style: TextStyle(fontSize: 11, color: C.muted),
                      ),
                      const SizedBox(width: 10),
                      _dot(C.amber),
                      const SizedBox(width: 4),
                      Text(
                        'partial',
                        style: TextStyle(fontSize: 11, color: C.muted),
                      ),
                      const SizedBox(width: 10),
                      _dot(C.coral),
                      const SizedBox(width: 4),
                      Text(
                        'slip',
                        style: TextStyle(fontSize: 11, color: C.muted),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var i = 0; i < status.length; i++)
                    Container(
                      width: 17,
                      height: 34,
                      decoration: BoxDecoration(
                        color: switch (status[i]) {
                          'G' => C.mint,
                          'Y' => C.amber,
                          'R' => C.coral,
                          _ => C.card2,
                        }.withValues(alpha: status[i] == 'N' ? 1 : .9),
                        borderRadius: BorderRadius.circular(6),
                        border: i == status.length - 1
                            ? Border.all(color: C.text, width: 1.4)
                            : null,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.shield_rounded, size: 15, color: C.mint),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      streak.shields > 0
                          ? '${streak.shields} streak shield${streak.shields > 1 ? 's' : ''} ready to absorb a slip. Earn 1 more every 6 clean days.'
                          : 'Earn a streak shield after 6 clean days in a row.',
                      style: TextStyle(
                        fontSize: 12,
                        color: C.muted,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SectionTitle('MILESTONES'),
        if (list.isEmpty)
          BentoCard(
            child: Column(
              children: [
                const Text('🧭', style: TextStyle(fontSize: 32)),
                const SizedBox(height: 8),
                Text(
                  s.resolutions.isEmpty
                      ? 'No resolutions yet'
                      : 'No challenges in this filter',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Milestones at day 7, 14, 21 and 30 appear automatically.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: C.muted, fontSize: 13),
                ),
                const SizedBox(height: 14),
                PrimaryButton(
                  'Create resolution',
                  icon: Icons.add_rounded,
                  onTap: () => showAddResolution(context),
                ),
              ],
            ),
          )
        else
          for (final r in list)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _MilestoneCard(res: r, names: _names),
            ),
      ],
    );
  }

  Widget _dot(Color c) => Container(
    width: 8,
    height: 8,
    decoration: BoxDecoration(color: c, shape: BoxShape.circle),
  );
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.unit,
  });
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final String unit;
  @override
  Widget build(BuildContext context) => BentoCard(
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: color.withValues(alpha: .14),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, size: 19, color: color),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(value, style: num(30)),
                const SizedBox(width: 4),
                Text(unit, style: TextStyle(color: C.muted, fontSize: 13)),
              ],
            ),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 12, color: C.muted)),
          ],
        ),
      ],
    ),
  );
}

class _MilestoneCard extends StatelessWidget {
  const _MilestoneCard({required this.res, required this.names});
  final Resolution res;
  final Map<int, String> names;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final ms = s.milestones(res);
    final done = s.checks[res.id]?.length ?? 0;
    final pct = (done / res.targetDays).clamp(0.0, 1.0);
    return BentoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(res.emoji, style: const TextStyle(fontSize: 26)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      res.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      '${res.targetDays}-day ${res.targetDays >= 90 ? 'reset' : 'build'} · $done done',
                      style: TextStyle(fontSize: 12, color: C.muted),
                    ),
                  ],
                ),
              ),
              Text('${(pct * 100).round()}%', style: num(18, color: C.sky)),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 7,
              backgroundColor: C.card2,
              color: C.sky,
            ),
          ),
          const SizedBox(height: 18),
          for (var i = 0; i < ms.length; i++)
            _Step(
              m: ms[i],
              last: i == ms.length - 1,
              name: names[ms[i].day] ?? 'Day ${ms[i].day}',
            ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.m, required this.last, required this.name});
  final Milestone m;
  final bool last;
  final String name;

  @override
  Widget build(BuildContext context) {
    final col = m.done ? C.mint : (m.current ? C.sky : C.faint);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 32,
            child: Column(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: m.done ? C.mint : Colors.transparent,
                    border: Border.all(color: col, width: 2),
                    boxShadow: (m.current && C.dark)
                        ? [
                            BoxShadow(
                              color: C.sky.withValues(alpha: .45),
                              blurRadius: 12,
                            ),
                          ]
                        : null,
                  ),
                  child: m.done
                      ? Icon(Icons.check_rounded, size: 16, color: C.onAccent)
                      : (m.current
                            ? Center(
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: C.sky,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              )
                            : null),
                ),
                if (!last)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: m.done ? C.mint.withValues(alpha: .6) : C.border,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 18, top: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Day ${m.day} · $name',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: m.done || m.current ? C.text : C.muted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    m.done
                        ? 'Achieved'
                        : (m.current
                              ? '${m.progress} of ${m.day} days · ${m.day - m.progress} to go'
                              : 'Locked'),
                    style: TextStyle(
                      fontSize: 12,
                      color: m.current ? C.sky : C.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
