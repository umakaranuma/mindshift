// ignore_for_file: prefer_initializing_formals
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../state/app_state.dart';
import '../widgets/common.dart';
import 'flagged_apps_screen.dart';

class YouScreen extends StatelessWidget {
  const YouScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
      children: [
        const SafeArea(
          bottom: false,
          child: Text(
            'You',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -.8,
            ),
          ),
        ),
        const SizedBox(height: 14),
        const _ProfileCard(),

        // --------------------------------------------- permissions
        const SectionTitle('DEVICE ACCESS'),
        _AccessTile(
          icon: Icons.insights_rounded,
          color: C.sky,
          title: 'Usage access',
          subtitle: s.hasUsageAccess
              ? 'Connected · reading screen time on this phone'
              : (s.usageSupported
                    ? 'Needed for real screen-time numbers'
                    : 'Available on Android phones'),
          trailing: s.hasUsageAccess
              ? _StatusChip('On', C.mint)
              : _ActionChip(
                  'Connect',
                  s.usageSupported ? s.native.openUsageSettings : null,
                ),
        ),
        const SizedBox(height: 10),
        _AccessTile(
          icon: Icons.bubble_chart_rounded,
          color: C.mint,
          title: 'Floating brain pill',
          subtitle:
              'Live score, scrolls and time over every app (Android overlay)',
          trailing: Switch(
            value: s.overlayRunning,
            onChanged: !s.usageSupported
                ? null
                : (v) async {
                    if (v) {
                      final ok = await _disclose(
                        context,
                        title: 'Display over other apps',
                        body:
                            'MindShift draws a small floating pill showing your brain score, scroll count and screen time on top of other apps.\n\n'
                            'Android will now open a settings screen where you can allow “Display over other apps”. Everything shown is computed on your phone and nothing is sent anywhere.',
                      );
                      if (ok != true) return;
                    }
                    await s.setOverlay(v);
                  },
          ),
        ),
        const SizedBox(height: 10),
        _AccessTile(
          icon: Icons.swipe_vertical_rounded,
          color: C.coral,
          title: 'Scroll counter',
          subtitle: s.accessibilityOn
              ? 'Counting swipes in TikTok, Reels, Shorts & Facebook'
              : 'Optional · counts swipes in short-video apps',
          trailing: s.accessibilityOn
              ? _StatusChip('On', C.mint)
              : _ActionChip(
                  'Enable',
                  !s.usageSupported
                      ? null
                      : () async {
                          final ok = await _disclose(
                            context,
                            title: 'Accessibility permission',
                            body:
                                'To count swipes, MindShift uses an Android Accessibility Service that only listens for “scrolled” events in a short list of video apps (TikTok, Instagram, YouTube, Facebook, Snapchat, X).\n\n'
                                '• Scroll events are processed strictly on this device and never transmitted off the phone.\n'
                                '• It cannot read your screen, messages, passwords or anything you type.\n'
                                '• You can switch it off any time in Accessibility settings.',
                          );
                          if (ok == true) s.native.openAccessibilitySettings();
                        },
                ),
        ),

        // --------------------------------------------- limits
        const SectionTitle('YOUR LIMITS'),
        BentoCard(
          child: Column(
            children: [
              _SliderRow(
                icon: Icons.flag_rounded,
                color: C.coral,
                title: 'Daily scroll budget',
                value: s.scrollBudgetMin.toDouble(),
                min: 30,
                max: 360,
                divisions: 22,
                label: fmtMinutes(s.scrollBudgetMin),
                onChangeEnd: (v) => s.setScrollBudget(v.round()),
              ),
              const Divider(height: 28),
              Row(
                children: [
                  Icon(Icons.bedtime_rounded, size: 20, color: C.violet),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Sleep cutoff',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  GestureDetector(
                    onTap: () async {
                      final t = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay(
                          hour: s.sleepCutoffMin ~/ 60,
                          minute: s.sleepCutoffMin % 60,
                        ),
                        builder: (c, w) => Theme(
                          data: Theme.of(c).copyWith(
                            colorScheme: Theme.of(
                              c,
                            ).colorScheme.copyWith(primary: C.mint),
                          ),
                          child: w!,
                        ),
                      );
                      if (t != null) s.setSleepCutoff(t.hour * 60 + t.minute);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: C.card2,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _fmtTime(s.sleepCutoffMin),
                        style: num(15, color: C.violet),
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 28),
              _SliderRow(
                icon: Icons.payments_rounded,
                color: C.amber,
                title: 'Mobile data price',
                value: s.lkrPerGb.clamp(20, 600),
                min: 20,
                max: 600,
                divisions: 29,
                label: 'Rs ${s.lkrPerGb.round()} / GB',
                onChangeEnd: s.setLkrPerGb,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        BentoCard(
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const FlaggedAppsScreen())),
          child: Row(
            children: [
              Icon(Icons.flag_rounded, color: C.coral),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Flagged apps',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      '${s.flagged.length} apps count towards your scroll limit',
                      style: TextStyle(fontSize: 12.5, color: C.muted),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: C.muted),
            ],
          ),
        ),

        // --------------------------------------------- appearance
        const SectionTitle('APPEARANCE'),
        BentoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SegToggle<AppThemeMode>(
                value: s.themeMode,
                items: const {
                  AppThemeMode.system: 'Auto',
                  AppThemeMode.light: 'Light',
                  AppThemeMode.dark: 'Dark',
                },
                onChanged: s.setThemeMode,
              ),
              const SizedBox(height: 10),
              Text(
                'Auto follows your phone\'s light or dark setting.',
                style: TextStyle(color: C.muted, fontSize: 12.5),
              ),
            ],
          ),
        ),

        // --------------------------------------------- widgets
        const SectionTitle('WIDGET PREVIEWS'),
        const _WidgetPreviews(),
        const SizedBox(height: 12),
        BentoCard(
          child: Column(
            children: [
              _SwitchRow(
                title: 'Show LKR saved',
                subtitle: 'Estimated data cost in Today and Timeline',
                value: s.showLkr,
                onChanged: s.setShowLkr,
              ),
              const Divider(height: 24),
              _SwitchRow(
                title: 'Compact mode',
                subtitle: 'Hide the stat grid on Today',
                value: s.compactMode,
                onChanged: s.setCompact,
              ),
            ],
          ),
        ),

        // --------------------------------------------- circles / plan
        const SectionTitle('COMMUNITY & PLAN'),
        BentoCard(
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: C.violet.withValues(alpha: .14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.groups_rounded, color: C.violet),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Accountability Circles',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Private groups of 2–5 friends. Arrives with cloud sync.',
                      style: TextStyle(fontSize: 12.5, color: C.muted),
                    ),
                  ],
                ),
              ),
              _StatusChip('Soon', C.violet),
            ],
          ),
        ),
        const SizedBox(height: 10),
        BentoCard(
          gradient: LinearGradient(
            colors: [C.amber.withValues(alpha: .13), C.card],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderColor: C.amber.withValues(alpha: .35),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.workspace_premium_rounded, color: C.amber),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      s.isPro ? 'MindShift Pro (preview)' : 'Free plan',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                s.isPro
                    ? 'All Pro features are unlocked for testing. Real subscriptions will go through RevenueCat.'
                    : '3 active resolutions, daily summary, basic Pomodoro and 7-day history. Pro adds unlimited resolutions, full widget suite, per-app limits and circles.',
                style: TextStyle(
                  fontSize: 13,
                  color: C.muted,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 12),
              _SwitchRow(
                title: 'Pro preview (testing)',
                subtitle: 'Billing is not connected yet',
                value: s.proPreview,
                onChanged: s.setProPreview,
              ),
            ],
          ),
        ),

        // --------------------------------------------- language & data
        const SectionTitle('PREFERENCES'),
        BentoCard(
          child: Column(
            children: [
              Row(
                children: [
                  Icon(Icons.language_rounded, color: C.sky, size: 20),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Language',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  DropdownButton<String>(
                    value: s.language,
                    underline: const SizedBox.shrink(),
                    dropdownColor: C.card2,
                    borderRadius: BorderRadius.circular(14),
                    items: const [
                      DropdownMenuItem(
                        value: 'English',
                        child: Text('English'),
                      ),
                      DropdownMenuItem(value: 'සිංහල', child: Text('සිංහල')),
                      DropdownMenuItem(value: 'தமிழ்', child: Text('தமிழ்')),
                    ],
                    onChanged: (v) => v == null ? null : s.setLanguage(v),
                  ),
                ],
              ),
              if (s.language != 'English')
                Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Text(
                    'Sinhala and Tamil screen text is being translated; it will switch on automatically.',
                    style: TextStyle(fontSize: 12, color: C.faint),
                  ),
                ),
            ],
          ),
        ),

        const SectionTitle('DATA'),
        BentoCard(
          child: Column(
            children: [
              _SwitchRow(
                title: 'Use sample data',
                subtitle: 'Preview analytics with 400 days of demo usage',
                value: s.sampleMode,
                onChanged: s.setSampleMode,
              ),
              const Divider(height: 24),
              _TapRow(
                icon: Icons.sync_rounded,
                title: 'Sync usage now',
                subtitle: s.syncing
                    ? 'Syncing…'
                    : 'Pull the latest numbers from your phone',
                onTap: s.hasUsageAccess ? s.syncUsage : null,
              ),
              const Divider(height: 24),
              _TapRow(
                icon: Icons.delete_outline_rounded,
                color: C.coral,
                title: 'Reset everything',
                subtitle: 'Delete resolutions, check-ins, history and settings',
                onTap: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Reset MindShift?'),
                      content: const Text(
                        'This permanently deletes everything stored on this phone. It cannot be undone.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: Text(
                            'Delete all',
                            style: TextStyle(color: C.coral),
                          ),
                        ),
                      ],
                    ),
                  );
                  if (ok == true) await s.resetEverything();
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Center(
          child: Text(
            'MindShift 1.0 · local-first · your data stays on your phone',
            style: TextStyle(fontSize: 11.5, color: C.faint),
          ),
        ),
      ],
    );
  }

  static String _fmtTime(int m) {
    final h = m ~/ 60, mm = m % 60;
    final h12 = h % 12 == 0 ? 12 : h % 12;
    return '$h12:${mm.toString().padLeft(2, '0')} ${h >= 12 ? 'PM' : 'AM'}';
  }

  static Future<bool?> _disclose(
    BuildContext context, {
    required String title,
    required String body,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        icon: Icon(Icons.privacy_tip_rounded, color: C.sky, size: 32),
        title: Text(title, textAlign: TextAlign.center),
        content: SingleChildScrollView(
          child: Text(
            body,
            style: TextStyle(color: C.muted, height: 1.5, fontSize: 14),
          ),
        ),
        actionsAlignment: MainAxisAlignment.spaceBetween,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Not now', style: TextStyle(color: C.muted)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: C.mint,
              foregroundColor: C.onAccent,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('I understand, continue'),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ profile
class _ProfileCard extends StatelessWidget {
  const _ProfileCard();
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final streak = s.streak();
    return BentoCard(
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: C.mint.withValues(alpha: .10),
                  shape: BoxShape.circle,
                  border: Border.all(color: C.mint.withValues(alpha: .35)),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: BrainAvatar(score: 20, size: 48),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: GestureDetector(
                  onTap: () => _editName(context, s),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              s.userName.isEmpty ? 'Guest' : s.userName,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            Icons.edit_rounded,
                            size: 14,
                            color: C.faint,
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Focus: ${s.focusArea} · Local-only',
                        style: TextStyle(fontSize: 12.5, color: C.muted),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _kv('${streak.current}', 'day streak', C.amber)),
              Expanded(child: _kv('${streak.best}', 'best', C.mint)),
              Expanded(
                child: _kv('${s.resolutions.length}', 'resolutions', C.sky),
              ),
              Expanded(
                child: _kv('${s.focus.length}', 'focus blocks', C.violet),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: GhostButton(
              'Sign in / Register',
              icon: Icons.mail_outline_rounded,
              onTap: () => showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  icon: Icon(
                    Icons.cloud_sync_rounded,
                    color: C.sky,
                    size: 32,
                  ),
                  title: const Text(
                    'Cloud sync is coming',
                    textAlign: TextAlign.center,
                  ),
                  content: Text(
                    'Email-OTP sign-in and backup are being connected. Until then everything you do is saved locally and nothing is lost — your guest data will be merged when you sign in.',
                    style: TextStyle(color: C.muted, height: 1.5),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Got it'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kv(String v, String l, Color c) => Column(
    children: [
      Text(v, style: num(22, color: c)),
      const SizedBox(height: 3),
      Text(l, style: TextStyle(fontSize: 11, color: C.muted)),
    ],
  );

  Future<void> _editName(BuildContext context, AppState s) async {
    final c = TextEditingController(text: s.userName);
    final v = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Your name'),
        content: TextField(
          controller: c,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Shown in your greeting'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, c.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (v != null) s.setUserName(v);
  }
}

// ------------------------------------------------------------------ rows
class _AccessTile extends StatelessWidget {
  const _AccessTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.trailing,
  });
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final Widget trailing;
  @override
  Widget build(BuildContext context) => BentoCard(
    padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
    child: Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withValues(alpha: .14),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: color),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: C.muted,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        trailing,
      ],
    ),
  );
}

class _StatusChip extends StatelessWidget {
  const _StatusChip(this.label, this.color);
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .13),
      borderRadius: BorderRadius.circular(30),
    ),
    child: Text(
      label,
      style: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
        color: color,
      ),
    ),
  );
}

class _ActionChip extends StatelessWidget {
  const _ActionChip(this.label, this.onTap);
  final String label;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: onTap == null ? C.card2 : C.mint,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: onTap == null ? C.faint : C.onAccent,
        ),
      ),
    ),
  );
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(fontSize: 12, color: C.muted),
            ),
          ],
        ),
      ),
      Switch(value: value, onChanged: onChanged),
    ],
  );
}

class _TapRow extends StatelessWidget {
  const _TapRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    Color? color,
  }) : _color = color;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Color? _color;
  Color get color => _color ?? C.sky;
  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Opacity(
      opacity: onTap == null ? .5 : 1,
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12, color: C.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _SliderRow extends StatefulWidget {
  const _SliderRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.label,
    required this.onChangeEnd,
  });
  final IconData icon;
  final Color color;
  final String title;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final String label;
  final ValueChanged<double> onChangeEnd;
  @override
  State<_SliderRow> createState() => _SliderRowState();
}

class _SliderRowState extends State<_SliderRow> {
  double? _drag;
  @override
  Widget build(BuildContext context) {
    final v = _drag ?? widget.value;
    return Column(
      children: [
        Row(
          children: [
            Icon(widget.icon, size: 20, color: widget.color),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                widget.title,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            Text(
              _drag == null ? widget.label : _liveLabel(v),
              style: num(15, color: widget.color),
            ),
          ],
        ),
        Slider(
          value: v.clamp(widget.min, widget.max),
          min: widget.min,
          max: widget.max,
          divisions: widget.divisions,
          activeColor: widget.color,
          onChanged: (x) => setState(() => _drag = x),
          onChangeEnd: (x) {
            widget.onChangeEnd(x);
            setState(() => _drag = null);
          },
        ),
      ],
    );
  }

  String _liveLabel(double v) => widget.title.contains('data')
      ? 'Rs ${v.round()} / GB'
      : fmtMinutes(v.round());
}

// ----------------------------------------------------------- widget previews
class _WidgetPreviews extends StatelessWidget {
  const _WidgetPreviews();
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final b = s.brainToday;
    final col = brainColor(b.total);
    final status = s.last14Status();
    final streak = s.streak();
    final flagged = s.flaggedMinOn(s.today);
    final ratio = (flagged / max(1, s.scrollBudgetMin)).clamp(0.0, 1.0);
    return SizedBox(
      height: 168,
      child: ListView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        children: [
          // 2x2 brain
          _WCard(
            width: 168,
            title: 'Brain Reclaim 2×2',
            child: Column(
              children: [
                Expanded(child: BrainAvatar(score: b.total, size: 80)),
                Text(
                  '${b.healthPct}% · ${b.stage.short}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: col,
                  ),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: ratio,
                    minHeight: 5,
                    backgroundColor: C.card2,
                    color: ratio >= 1 ? C.coral : C.sky,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${fmtMinutes(flagged)} / ${fmtMinutes(s.scrollBudgetMin)}',
                  style: TextStyle(fontSize: 10.5, color: C.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // reality check
          _WCard(
            width: 168,
            title: 'Reality Check 2×2',
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  fmtDuration(s.totalMsOn(s.today), compact: true),
                  style: num(30, color: C.sky),
                ),
                Text(
                  'screen time today',
                  style: TextStyle(fontSize: 10.5, color: C.muted),
                ),
                const SizedBox(height: 10),
                Text('${s.scrollsOn(s.today)}', style: num(22, color: C.coral)),
                Text(
                  'scrolls',
                  style: TextStyle(fontSize: 10.5, color: C.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // timeline strip
          _WCard(
            width: 290,
            title: 'Resolution Timeline 4×2',
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    const Text('🔥', style: TextStyle(fontSize: 20)),
                    const SizedBox(width: 6),
                    Text(
                      '${streak.current}-day streak',
                      style: num(16, color: C.amber),
                    ),
                    const Spacer(),
                    Icon(Icons.shield_rounded, size: 15, color: C.mint),
                    Text(' ${streak.shields}', style: num(14, color: C.mint)),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final ch in status.split(''))
                      Container(
                        width: 13,
                        height: 26,
                        decoration: BoxDecoration(
                          color: switch (ch) {
                            'G' => C.mint,
                            'Y' => C.amber,
                            'R' => C.coral,
                            _ => C.card2,
                          },
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'last 14 days',
                  style: TextStyle(fontSize: 10.5, color: C.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _WCard(
            width: 290,
            title: 'Heatmap Strip 4×2',
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Heatmap(
                  days: 56,
                  color: C.mint,
                  maxCell: 11,
                  intensity: (k) => s.completionOn(k),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WCard extends StatelessWidget {
  const _WCard({required this.width, required this.title, required this.child});
  final double width;
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Container(
            width: width,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [C.card2, C.card],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: C.border),
            ),
            child: child,
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.only(left: 6),
          child: Text(
            title,
            style: TextStyle(fontSize: 11.5, color: C.muted),
          ),
        ),
      ],
    ),
  );
}
