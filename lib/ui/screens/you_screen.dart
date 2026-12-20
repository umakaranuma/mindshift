// ignore_for_file: prefer_initializing_formals
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/currency.dart';
import '../../core/languages.dart';
import '../../core/plans.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../state/app_state.dart';
import '../widgets/common.dart';
import 'flagged_apps_screen.dart';
import 'plans_screen.dart';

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
        const SectionTitle('PERMISSIONS'),
        _AccessTile(
          icon: Icons.insights_rounded,
          color: C.sky,
          title: 'Usage access',
          subtitle: s.hasUsageAccess
              ? 'Connected · MindShift can read your screen time'
              : (s.usageSupported
                    ? 'Needed so MindShift can show your real screen time'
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
          title: 'Floating score bubble',
          subtitle:
              'Shows your brain score on top of other apps so you can check it without opening MindShift',
          trailing: Switch(
            value: s.overlayRunning,
            onChanged: !s.usageSupported
                ? null
                : (v) async {
                    if (v && !s.can(Feature.floatingBubble)) {
                      openPlans(context);
                      return;
                    }
                    if (v) {
                      final ok = await _disclose(
                        context,
                        title: 'Allow the floating bubble',
                        body:
                            'MindShift shows a small floating bubble with your brain score, scroll count and screen time on top of other apps.\n\n'
                            'Android will now open a settings screen. Turn on “Display over other apps” for MindShift. Everything is worked out on your phone and nothing is sent anywhere.',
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
              ? 'On · counting the posts and reels you scroll past in your limited apps'
              : 'Optional · counts how many posts and reels you scroll past in your limited apps',
          trailing: s.accessibilityOn
              ? _StatusChip('On', C.mint)
              : _ActionChip(
                  'Enable',
                  !s.usageSupported
                      ? null
                      : () async {
                          if (!s.can(Feature.scrollCounter)) {
                            openPlans(context);
                            return;
                          }
                          final ok = await _disclose(
                            context,
                            title: 'Turn on the scroll counter',
                            body:
                                'MindShift counts a scroll each time a new post, reel or short moves past in the apps you chose to limit. To do this it uses Android’s Accessibility setting.\n\n'
                                '• It only watches the apps on your “Apps I want to limit” list.\n'
                                '• It cannot read your screen, messages, passwords or anything you type.\n'
                                '• Counts stay on this phone and are never sent anywhere.\n'
                                '• You can switch it off any time in Accessibility settings.\n\n'
                                'On the next screen, find “MindShift scroll counter” and turn it on.',
                          );
                          if (ok == true) s.native.openAccessibilitySettings();
                        },
                ),
        ),

        // --------------------------------------------- limits
        const SectionTitle('DAILY LIMITS'),
        BentoCard(
          child: Column(
            children: [
              _SliderRow(
                icon: Icons.flag_rounded,
                color: C.coral,
                title: 'Social media limit',
                hint:
                    'How much time a day you are happy to spend in the apps you limit. Your brain score gets worse the closer you get to it.',
                value: s.scrollBudgetMin.toDouble(),
                min: 30,
                max: 360,
                divisions: 22,
                label: fmtMinutes(s.scrollBudgetMin),
                onChangeEnd: (v) => s.setScrollBudget(v.round()),
              ),
              const Divider(height: 28),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.bedtime_rounded, size: 20, color: C.violet),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Phone-free bedtime',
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
                          if (t != null) {
                            s.setSleepCutoff(t.hour * 60 + t.minute);
                          }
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
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.only(left: 32),
                    child: Text(
                      'Tap to change. Time spent in your limited apps after this hour counts as late-night scrolling, which hurts your brain score.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: C.muted,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 28),
              _SliderRow(
                icon: Icons.payments_rounded,
                color: C.amber,
                title: 'Cost of 1 GB of mobile data',
                hint:
                    'Used to estimate how much money your scrolling costs. Check your data plan for the price.',
                value: s.dataPrice,
                min: s.currency.perGbMin,
                max: s.currency.perGbMax,
                divisions: s.currency.divisions,
                label: '${s.currency.fmt(s.dataPrice)} per GB',
                format: (v) => '${s.currency.fmt(v)} per GB',
                onChangeEnd: s.setDataPrice,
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
                      'Apps I want to limit',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      '${s.flagged.length} apps count towards your daily limit · tap to change',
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
        const SectionTitle('HOME-SCREEN WIDGETS (PREVIEW)'),
        const _WidgetPreviews(),
        const SizedBox(height: 12),
        BentoCard(
          child: Column(
            children: [
              _SwitchRow(
                title: 'Show money saved',
                subtitle:
                    'Show the estimated data cost you saved, in ${s.currency.code}',
                value: s.showMoney,
                onChanged: s.setShowMoney,
              ),
              const Divider(height: 24),
              _SwitchRow(
                title: 'Simple Today screen',
                subtitle: 'Hide the small stat tiles on the Today screen',
                value: s.compactMode,
                onChanged: s.setCompact,
              ),
            ],
          ),
        ),

        // --------------------------------------------- circles / plan
        const SectionTitle('FRIENDS & PLAN'),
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
          onTap: () => openPlans(context),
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
                  Icon(Icons.chevron_right_rounded, color: C.muted),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                s.isPro
                    ? 'All Pro features are unlocked for testing. Real subscriptions will go through Google Play.'
                    : '${s.resolutions.length} of ${FreeLimits.resolutions} resolutions used · last ${FreeLimits.historyDays} days of history. Tap to see what Pro adds.',
                style: TextStyle(fontSize: 13, color: C.muted, height: 1.45),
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

        // --------------------------------------------- language & region
        const SectionTitle('LANGUAGE & REGION'),
        BentoCard(
          child: Column(
            children: [
              _PickRow(
                icon: Icons.language_rounded,
                color: C.sky,
                title: 'Language',
                value: s.languageCode.isEmpty
                    ? 'Phone language'
                    : languageByCode(s.languageCode).native,
                onTap: () => _pickLanguage(context),
              ),
              if (s.languageCode.isNotEmpty &&
                  !kTranslated.contains(s.languageCode))
                Padding(
                  padding: const EdgeInsets.only(top: 8, left: 32),
                  child: Text(
                    'Dates, times and system dialogs now use this language. App text is in English for now and will switch when the translation is ready.',
                    style: TextStyle(
                      fontSize: 12,
                      color: C.faint,
                      height: 1.35,
                    ),
                  ),
                ),
              const Divider(height: 28),
              _PickRow(
                icon: Icons.payments_rounded,
                color: C.amber,
                title: 'Currency',
                value: '${s.currency.symbol.trim()} ${s.currency.code}',
                onTap: () => _pickCurrency(context),
              ),
            ],
          ),
        ),

        const SectionTitle('DATA'),
        BentoCard(
          child: Column(
            children: [
              _SwitchRow(
                title: 'Try with demo data',
                subtitle:
                    'Fill the charts with example usage so you can explore',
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
                title: 'Erase all my data',
                subtitle: 'Delete resolutions, check-ins, history and settings',
                onTap: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Erase all data?'),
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
                          Icon(Icons.edit_rounded, size: 14, color: C.faint),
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
                  icon: Icon(Icons.cloud_sync_rounded, color: C.sky, size: 32),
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
                style: TextStyle(fontSize: 12, color: C.muted, height: 1.35),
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
            Text(subtitle, style: TextStyle(fontSize: 12, color: C.muted)),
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
                Text(subtitle, style: TextStyle(fontSize: 12, color: C.muted)),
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
    this.hint,
    this.format,
  });
  final String? hint;
  final String Function(double)? format;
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
        if (widget.hint != null)
          Padding(
            padding: const EdgeInsets.only(left: 32, top: 6),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                widget.hint!,
                style: TextStyle(fontSize: 12.5, color: C.muted, height: 1.35),
              ),
            ),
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

  String _liveLabel(double v) =>
      widget.format?.call(v) ?? fmtMinutes(v.round());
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
            title: 'Brain score',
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
            title: 'Today at a glance',
            locked: !s.can(Feature.allWidgets),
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
            title: 'Streak',
            locked: !s.can(Feature.allWidgets),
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
            title: 'Habit calendar',
            locked: !s.can(Feature.allWidgets),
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
  const _WCard({
    required this.width,
    required this.title,
    required this.child,
    this.locked = false,
  });
  final bool locked;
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
              color: C.dark ? null : C.card,
              gradient: C.dark
                  ? LinearGradient(
                      colors: [C.card2, C.card],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: C.border),
            ),
            child: locked
                ? GestureDetector(
                    onTap: () => openPlans(context),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.lock_outline_rounded, color: C.amber),
                            const SizedBox(height: 6),
                            const ProBadge(),
                          ],
                        ),
                      ],
                    ),
                  )
                : child,
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.only(left: 6),
          child: Text(title, style: TextStyle(fontSize: 11.5, color: C.muted)),
        ),
      ],
    ),
  );
}

// ------------------------------------------------------- language / currency
class _PickRow extends StatelessWidget {
  const _PickRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.value,
    required this.onTap,
  });
  final IconData icon;
  final Color color;
  final String title;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        Text(
          value,
          style: TextStyle(color: C.muted, fontWeight: FontWeight.w600),
        ),
        const SizedBox(width: 4),
        Icon(Icons.chevron_right_rounded, color: C.faint),
      ],
    ),
  );
}

Future<void> _pickSheet(
  BuildContext context, {
  required String title,
  String? subtitle,
  required List<Widget> Function(BuildContext) rows,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  constraints: BoxConstraints(
    maxHeight: MediaQuery.of(context).size.height * .8,
  ),
  builder: (ctx) => SafeArea(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 4),
          child: Text(
            title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
        ),
        if (subtitle != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 0, 22, 8),
            child: Text(
              subtitle,
              style: TextStyle(color: C.muted, height: 1.4),
            ),
          ),
        Flexible(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
            children: rows(ctx),
          ),
        ),
      ],
    ),
  ),
);

Widget _choiceRow(
  BuildContext ctx, {
  required String title,
  String? sub,
  required bool selected,
  required VoidCallback onTap,
}) => ListTile(
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
  subtitle: sub == null ? null : Text(sub),
  trailing: selected ? Icon(Icons.check_circle_rounded, color: C.mint) : null,
  onTap: () {
    onTap();
    Navigator.pop(ctx);
  },
);

Future<void> _pickLanguage(BuildContext context) {
  final s = context.read<AppState>();
  return _pickSheet(
    context,
    title: 'Language',
    subtitle:
        'Dates, times and system dialogs follow your choice. Full app translations are coming.',
    rows: (ctx) => [
      for (final l in kLanguages)
        _choiceRow(
          ctx,
          title: l.native,
          sub: l.code.isEmpty
              ? l.english
              : (l.native == l.english ? null : l.english),
          selected: s.languageCode == l.code,
          onTap: () => s.setLanguage(l.code),
        ),
    ],
  );
}

Future<void> _pickCurrency(BuildContext context) {
  final s = context.read<AppState>();
  return _pickSheet(
    context,
    title: 'Currency',
    subtitle: 'Used for the data cost and money-saved estimates.',
    rows: (ctx) => [
      for (final c in kCurrencies)
        _choiceRow(
          ctx,
          title: '${c.symbol.trim()}  ${c.code}',
          sub: c.name,
          selected: s.currency.code == c.code,
          onTap: () => s.setCurrency(c),
        ),
    ],
  );
}
