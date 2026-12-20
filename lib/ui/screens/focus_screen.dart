import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../state/app_state.dart';
import '../widgets/common.dart';

/// Habit-Anchor Focus Timer — Pomodoro 25/5 tied to a resolution (BRD §2).
class FocusScreen extends StatefulWidget {
  const FocusScreen({super.key, this.resolutionId});
  final int? resolutionId;
  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> {
  static const focusMin = 25;
  static const breakMin = 5;

  bool _isFocus = true;
  bool _running = false;
  DateTime? _endAt;
  Duration _left = const Duration(minutes: focusMin);
  Timer? _t;
  int? _resId;
  int _sessionsThisVisit = 0;

  @override
  void initState() {
    super.initState();
    _resId = widget.resolutionId;
    if (_resId == null) {
      final due = context.read<AppState>().dueOn(
        context.read<AppState>().today,
      );
      if (due.isNotEmpty) _resId = due.first.id;
    }
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  Duration get _total => Duration(minutes: _isFocus ? focusMin : breakMin);

  void _start() {
    _endAt = DateTime.now().add(_left);
    setState(() => _running = true);
    _t?.cancel();
    _t = Timer.periodic(const Duration(milliseconds: 250), (_) => _tick());
    HapticFeedback.lightImpact();
  }

  void _pause() {
    _t?.cancel();
    setState(() => _running = false);
  }

  void _reset() {
    _t?.cancel();
    setState(() {
      _running = false;
      _left = _total;
    });
  }

  void _tick() {
    final rem = _endAt!.difference(DateTime.now());
    if (rem <= Duration.zero) {
      _complete();
    } else {
      setState(() => _left = rem);
    }
  }

  Future<void> _complete() async {
    _t?.cancel();
    HapticFeedback.heavyImpact();
    final s = context.read<AppState>();
    if (_isFocus) {
      await s.addFocusSession(_resId, focusMin);
      _sessionsThisVisit++;
    }
    if (!mounted) return;
    final wasFocus = _isFocus;
    setState(() {
      _isFocus = !_isFocus;
      _running = false;
      _left = _total;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          wasFocus
              ? 'Focus block complete — brain recharged 🧠 (+25 min)'
              : 'Break over. Ready for the next block?',
        ),
      ),
    );
  }

  void _switchMode(bool focus) {
    _t?.cancel();
    setState(() {
      _isFocus = focus;
      _running = false;
      _left = _total;
    });
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    final color = _isFocus ? C.sky : C.mint;
    final progress = 1 - _left.inMilliseconds / _total.inMilliseconds;
    final blocksToday = st.focusMinutesToday ~/ focusMin;
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Focus timer',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          children: [
            SegToggle<bool>(
              value: _isFocus,
              items: const {true: 'Focus · 25', false: 'Break · 5'},
              onChanged: _switchMode,
            ),
            const SizedBox(height: 36),
            Center(
              child: ProgressRing(
                value: _running || progress > 0 ? progress : 0,
                color: color,
                size: 270,
                stroke: 14,
                duration: const Duration(milliseconds: 250),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_fmt(_left), style: num(60, w: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Text(
                      _isFocus ? 'Deep focus' : 'Rest your eyes',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w700,
                        letterSpacing: .4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 36),
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    _running ? 'Pause' : (_left < _total ? 'Resume' : 'Start'),
                    icon: _running
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    color: color,
                    onTap: _running ? _pause : _start,
                  ),
                ),
                const SizedBox(width: 12),
                GhostButton(
                  'Reset',
                  icon: Icons.refresh_rounded,
                  onTap: _reset,
                ),
              ],
            ),
            const SizedBox(height: 28),
            const SectionTitle(
              'ANCHORED TO',
              padding: EdgeInsets.fromLTRB(4, 0, 4, 10),
            ),
            if (st.resolutions.isEmpty)
              const BentoCard(
                child: Text(
                  'Create a resolution to anchor your focus blocks to it.',
                  style: TextStyle(color: C.muted),
                ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Pill(
                    'No anchor',
                    selected: _resId == null,
                    onTap: () => setState(() => _resId = null),
                  ),
                  for (final r in st.resolutions)
                    Pill(
                      '${r.emoji} ${r.title}',
                      selected: _resId == r.id,
                      color: C.sky,
                      onTap: () => setState(() => _resId = r.id),
                    ),
                ],
              ),
            const SizedBox(height: 24),
            BentoCard(
              child: Row(
                children: [
                  Expanded(
                    child: _MiniStat(
                      label: 'Blocks today',
                      value: '$blocksToday',
                      color: C.sky,
                    ),
                  ),
                  Container(width: 1, height: 36, color: C.border),
                  Expanded(
                    child: _MiniStat(
                      label: 'Focus minutes',
                      value: '${st.focusMinutesToday}',
                      color: C.mint,
                    ),
                  ),
                  Container(width: 1, height: 36, color: C.border),
                  Expanded(
                    child: _MiniStat(
                      label: 'Brain recharge',
                      value: blocksToday == 0
                          ? '0'
                          : '−${(blocksToday * 5).clamp(0, 25)}',
                      color: C.violet,
                    ),
                  ),
                ],
              ),
            ),
            if (_sessionsThisVisit > 0)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Text(
                  '$_sessionsThisVisit block${_sessionsThisVisit > 1 ? 's' : ''} finished this visit. Nice.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: C.muted),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    required this.color,
  });
  final String label;
  final String value;
  final Color color;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(value, style: num(24, color: color)),
      const SizedBox(height: 4),
      Text(label, style: const TextStyle(fontSize: 11.5, color: C.muted)),
    ],
  );
}
