import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../state/app_state.dart';
import '../widgets/common.dart';

Future<void> showBrainSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const _BrainSheet(),
  );
}

class _BrainSheet extends StatelessWidget {
  const _BrainSheet();

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final b = s.brainToday;
    final col = brainColor(b.total);
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 28),
      children: [
        Center(child: BrainAvatar(score: b.total, size: 150)),
        const SizedBox(height: 4),
        Center(
          child: Text(
            b.stage.label,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: col,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: Text(
            'Brain Health ${b.healthPct}% · Load ${b.total}/100',
            style: const TextStyle(color: C.muted),
          ),
        ),
        const SizedBox(height: 22),
        _Row(
          'Scroll ratio',
          'Flagged minutes ÷ daily budget',
          b.scroll,
          50,
          C.coral,
          plus: true,
        ),
        _Row(
          'Late-night spike',
          'Scrolling past ${_fmtCutoff(s.sleepCutoffMin)}',
          b.late,
          20,
          C.amber,
          plus: true,
        ),
        _Row(
          'Session fragmentation',
          'Unlocks and short app opens',
          b.frag,
          15,
          C.violet,
          plus: true,
        ),
        _Row(
          'Habit & focus offset',
          'Resolutions done + 25-min focus blocks',
          -b.offset,
          25,
          C.mint,
          plus: false,
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: C.card2,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Text(
            'This is a Focus vs. Overload Index — a behavioural proxy computed on your phone from app usage and habit check-ins. It is not a medical or clinical measure.',
            style: TextStyle(fontSize: 12.5, color: C.muted, height: 1.45),
          ),
        ),
      ],
    );
  }

  String _fmtCutoff(int m) {
    final h = m ~/ 60, mm = m % 60;
    final h12 = h % 12 == 0 ? 12 : h % 12;
    return '$h12:${mm.toString().padLeft(2, '0')} ${h >= 12 ? 'PM' : 'AM'}';
  }
}

class _Row extends StatelessWidget {
  const _Row(
    this.title,
    this.sub,
    this.value,
    this.max,
    this.color, {
    required this.plus,
  });
  final String title;
  final String sub;
  final double value;
  final double max;
  final Color color;
  final bool plus;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14.5,
                    ),
                  ),
                  Text(
                    sub,
                    style: const TextStyle(fontSize: 12, color: C.muted),
                  ),
                ],
              ),
            ),
            Text(
              '${plus ? '+' : '−'}${value.toStringAsFixed(0)}',
              style: num(18, color: color),
            ),
            Text(
              ' / ${max.toStringAsFixed(0)}',
              style: const TextStyle(color: C.faint, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: (value / max).clamp(0.0, 1.0),
            minHeight: 8,
            backgroundColor: C.card2,
            color: color,
          ),
        ),
      ],
    ),
  );
}
