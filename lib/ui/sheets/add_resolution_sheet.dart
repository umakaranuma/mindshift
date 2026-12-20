import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/brand.dart';
import '../../core/theme.dart';
import '../../data/db.dart';
import '../../data/models.dart';
import '../../data/templates.dart';
import '../../state/app_state.dart';
import '../screens/focus_screen.dart';
import '../widgets/common.dart';
import '../screens/plans_screen.dart';
import '../screens/resolutions_screen.dart';

Future<void> showAddResolution(BuildContext context) {
  final s = context.read<AppState>();
  if (!s.canAddResolution) {
    return showModalBottomSheet(
      context: context,
      builder: (_) => const _ProLockSheet(),
    );
  }
  return showResolutionEditor(context).then((d) async {
    if (d != null) await s.saveDraft(d);
  });
}

/// Edit a saved resolution (title, goal, cadence, distractor apps...).
Future<void> showEditResolution(BuildContext context, Resolution r) {
  final s = context.read<AppState>();
  final draft = ResolutionDraft(
    id: r.id,
    title: r.title,
    emoji: r.emoji,
    target: r.target,
    targetMinutes: r.targetMinutes,
    cadence: r.cadence,
    targetDays: r.targetDays,
    distractors: r.distractors.split(',').where((e) => e.isNotEmpty).toList(),
  );
  return showResolutionEditor(
    context,
    initial: draft,
    heading: 'Edit resolution',
    submitLabel: 'Save changes',
  ).then((d) async {
    if (d != null) await s.saveDraft(d);
  });
}

/// Opens the resolution form and returns the filled-in draft (or null when
/// dismissed). Used by Today/Timeline, edit, and the onboarding plan builder.
Future<ResolutionDraft?> showResolutionEditor(
  BuildContext context, {
  ResolutionDraft? initial,
  String heading = 'New resolution',
  String? submitLabel,
}) {
  return showModalBottomSheet<ResolutionDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _AddResolutionSheet(
      initial: initial,
      heading: heading,
      submitLabel: submitLabel,
    ),
  );
}

class _ProLockSheet extends StatelessWidget {
  const _ProLockSheet();
  @override
  Widget build(BuildContext context) {
    final s = context.read<AppState>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🔒', style: TextStyle(fontSize: 38)),
          const SizedBox(height: 10),
          const Text(
            'Free plan: 3 active resolutions',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            'Go Pro for unlimited resolutions, custom milestones, the full widget suite and per-app limits. Subscriptions arrive with the RevenueCat integration.',
            textAlign: TextAlign.center,
            style: TextStyle(color: C.muted, height: 1.45),
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            'Preview Pro (testing)',
            icon: Icons.workspace_premium_rounded,
            onTap: () {
              s.setProPreview(true);
              Navigator.pop(context);
            },
          ),
          const SizedBox(height: 8),
          GhostButton(
            'See Free vs Pro',
            expand: true,
            onTap: () {
              final nav = Navigator.of(context);
              nav.pop();
              nav.push(
                MaterialPageRoute<void>(builder: (_) => const PlansScreen()),
              );
            },
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Maybe later', style: TextStyle(color: C.muted)),
          ),
        ],
      ),
    );
  }
}

class _AddResolutionSheet extends StatefulWidget {
  const _AddResolutionSheet({
    this.initial,
    required this.heading,
    this.submitLabel,
  });
  final ResolutionDraft? initial;
  final String heading;
  final String? submitLabel;
  @override
  State<_AddResolutionSheet> createState() => _AddResolutionSheetState();
}

class _AddResolutionSheetState extends State<_AddResolutionSheet> {
  final _title = TextEditingController();
  final _target = TextEditingController();
  String _emoji = '🎯';
  String _cadence = 'daily';
  int _days = 30;
  double _mins = 60;
  final Set<String> _distract = {};

  @override
  void initState() {
    super.initState();
    final i = widget.initial;
    if (i != null) {
      _title.text = i.title;
      _target.text = i.target;
      _emoji = i.emoji;
      _cadence = i.cadence;
      _days = i.targetDays;
      _mins = i.targetMinutes.toDouble().clamp(10, 240);
      _distract.addAll(i.distractors);
    } else {
      final s = context.read<AppState>();
      _distract.addAll(s.flagged.where(kSocialShowcase.contains).take(3));
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _target.dispose();
    super.dispose();
  }

  void _apply(ResolutionTemplate t) {
    setState(() {
      _title.text = t.title;
      _target.text = t.target;
      _emoji = t.emoji;
      _cadence = t.cadence;
      _days = t.targetDays;
      _mins = t.targetMinutes.toDouble();
    });
  }

  @override
  Widget build(BuildContext context) {
    final valid = _title.text.trim().isNotEmpty;
    final inset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: inset),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
        children: [
          Text(
            widget.heading,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            widget.initial?.id != null
                ? 'Change anything below, then save.'
                : 'Start from a template or fill in three fields.',
            style: TextStyle(color: C.muted),
          ),
          const SizedBox(height: 16),
          if (widget.initial?.id == null)
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: kTemplates.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final t = kTemplates[i];
                  return Pill(
                    '${t.emoji}  ${t.title}',
                    selected: _title.text == t.title,
                    onTap: () => _apply(t),
                  );
                },
              ),
            ),
          const SizedBox(height: 20),
          const _Label('1 · TARGET'),
          _field(
            _title,
            'Resolution name',
            'e.g. Biology revision',
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 10),
          _field(
            _target,
            'What counts as done?',
            'e.g. 2 hours of focused study',
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Text(
                'Daily goal',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              Text(fmtMinutes(_mins), style: num(16, color: C.mint)),
            ],
          ),
          Slider(
            value: _mins,
            min: 10,
            max: 240,
            divisions: 23,
            onChanged: (v) => setState(() => _mins = v),
          ),
          const SizedBox(height: 4),
          const _Label('2 · CADENCE'),
          SegToggle<String>(
            value: _cadence,
            items: const {
              'daily': 'Daily',
              'weekdays': 'Weekdays',
              'weekly': 'Weekly',
            },
            onChanged: (v) => setState(() => _cadence = v),
          ),
          const SizedBox(height: 12),
          SegToggle<int>(
            value: _days,
            items: const {30: '30-Day Build', 90: '90-Day Reset'},
            onChanged: (v) => setState(() => _days = v),
          ),
          const SizedBox(height: 20),
          const _Label('3 · DISTRACTOR APPS'),
          Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: Text(
              'Apps that compete with this goal. Time in them is shown as missed progress.',
              style: TextStyle(color: C.muted, fontSize: 12.5, height: 1.4),
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final pkg in kSocialShowcase.take(9))
                _AppChip(
                  pkg: pkg,
                  selected: _distract.contains(pkg),
                  onTap: () => setState(
                    () => _distract.contains(pkg)
                        ? _distract.remove(pkg)
                        : _distract.add(pkg),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          const _Label('ICON'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final e in kEmojiChoices)
                GestureDetector(
                  onTap: () => setState(() => _emoji = e),
                  child: Container(
                    width: 46,
                    height: 46,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _emoji == e
                          ? C.mint.withValues(alpha: .14)
                          : C.card2,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: _emoji == e ? C.mint : C.border,
                      ),
                    ),
                    child: Text(e, style: const TextStyle(fontSize: 22)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            widget.submitLabel ?? 'Start $_days-day challenge',
            icon: Icons.flag_rounded,
            onTap: !valid
                ? null
                : () => Navigator.pop(
                    context,
                    ResolutionDraft(
                      id: widget.initial?.id,
                      title: _title.text.trim(),
                      emoji: _emoji,
                      target: _target.text.trim(),
                      targetMinutes: _mins.round(),
                      cadence: _cadence,
                      targetDays: _days,
                      distractors: _distract.toList(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _field(
    TextEditingController c,
    String label,
    String hint, {
    ValueChanged<String>? onChanged,
  }) {
    return TextField(
      controller: c,
      onChanged: onChanged,
      style: const TextStyle(fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: TextStyle(color: C.faint, fontWeight: FontWeight.w400),
        labelStyle: TextStyle(color: C.muted),
        filled: true,
        fillColor: C.card2,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: C.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: C.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: C.mint),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.t);
  final String t;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      t,
      style: TextStyle(
        fontSize: 11.5,
        letterSpacing: 1.1,
        fontWeight: FontWeight.w700,
        color: C.muted,
      ),
    ),
  );
}

class _AppChip extends StatelessWidget {
  const _AppChip({
    required this.pkg,
    required this.selected,
    required this.onTap,
  });
  final String pkg;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      padding: const EdgeInsets.fromLTRB(6, 6, 12, 6),
      decoration: BoxDecoration(
        color: selected ? C.coral.withValues(alpha: .12) : C.card2,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: selected ? C.coral : C.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIcon(pkg, size: 26),
          const SizedBox(width: 8),
          AppLabel(
            pkg,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? C.coral : C.muted,
            ),
          ),
        ],
      ),
    ),
  );
}

// ------------------------------------------------------- resolution options
Future<void> showResolutionOptions(BuildContext context, Resolution r) {
  return showModalBottomSheet(
    context: context,
    builder: (ctx) {
      final s = ctx.read<AppState>();
      final days = s.checks[r.id]?.length ?? 0;
      return Padding(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(r.emoji, style: const TextStyle(fontSize: 40)),
            const SizedBox(height: 8),
            Text(
              r.title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              '$days of ${r.targetDays} days · 🔥 ${s.resolutionStreak(r)}-day streak',
              style: TextStyle(color: C.muted),
            ),
            const SizedBox(height: 14),
            if (r.distractors.isNotEmpty)
              Wrap(
                spacing: 8,
                children: [
                  for (final p
                      in r.distractors.split(',').where((e) => e.isNotEmpty))
                    AppIcon(p, size: 30),
                ],
              ),
            const SizedBox(height: 20),
            PrimaryButton(
              'Start focus block',
              icon: Icons.timer_rounded,
              onTap: () {
                Navigator.pop(ctx);
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => FocusScreen(resolutionId: r.id),
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
            GhostButton(
              'Edit resolution',
              expand: true,
              icon: Icons.edit_outlined,
              onTap: () {
                Navigator.pop(ctx);
                showEditResolution(context, r);
              },
            ),
            const SizedBox(height: 10),
            GhostButton(
              'Archive resolution',
              expand: true,
              icon: Icons.archive_outlined,
              onTap: () {
                Navigator.pop(ctx);
                archiveWithUndo(context, s, r);
              },
            ),
          ],
        ),
      );
    },
  );
}
