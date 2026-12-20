// ignore_for_file: prefer_initializing_formals
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/templates.dart';
import '../../state/app_state.dart';
import '../sheets/add_resolution_sheet.dart';
import '../widgets/common.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _page = PageController();
  int _i = 0;

  final Set<String> _focus = {'Exam/Study'};
  final Set<String> _drain = {'TikTok/Reels'};
  final List<ResolutionDraft> _plan = [];
  final Set<ResolutionDraft> _auto = {}; // untouched suggestions
  int _baseline = 1;
  String _lang = 'English';
  double _rate = 100;

  static const _focusOpts = [
    ('Exam/Study', '📚', 'A/L, O/L or university'),
    ('Fitness', '💪', 'Move more, scroll less'),
    ('Career', '💼', 'Skills and side projects'),
    ('Sleep', '🌙', 'Earlier nights, better mornings'),
    ('Money/Data', '💸', 'Stop burning mobile data'),
  ];

  static final _drainOpts = <(String, FaIconData)>[
    ('TikTok/Reels', FontAwesomeIcons.tiktok),
    ('Instagram', FontAwesomeIcons.instagram),
    ('YT Shorts', FontAwesomeIcons.youtube),
    ('Gaming', FontAwesomeIcons.gamepad),
    ('Late-Night', FontAwesomeIcons.moon),
  ];

  static const _steps = 6;

  bool get _canContinue => switch (_i) {
    0 => _focus.isNotEmpty,
    1 => _drain.isNotEmpty,
    _ => true,
  };

  void _next() {
    if (_i < _steps - 1) {
      _page.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _back() => _page.previousPage(
    duration: const Duration(milliseconds: 320),
    curve: Curves.easeOutCubic,
  );

  int get _limit {
    final s = context.read<AppState>();
    return s.isPro ? 99 : AppState.freeLimit;
  }

  /// Seeds the plan with one starter per chosen focus area. Suggestions the
  /// user never touched are swapped out when they change their focus areas.
  void _syncPlan() {
    _plan.removeWhere(
      (d) => _auto.contains(d) && !_focus.contains(_areaOf(d)),
    );
    _auto.removeWhere((d) => !_plan.contains(d));
    for (final area in _focus) {
      final t = kTemplates.where((t) => t.focus == area).firstOrNull;
      if (t == null || _plan.length >= _limit) continue;
      if (_plan.any((d) => d.title == t.title)) continue;
      final d = ResolutionDraft.fromTemplate(t);
      _plan.add(d);
      _auto.add(d);
    }
  }

  String _areaOf(ResolutionDraft d) =>
      kTemplates.where((t) => t.title == d.title).firstOrNull?.focus ?? '';

  void _limitHit() {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'The free plan holds $_limit active resolutions. '
            'Remove one, or unlock unlimited with the Pro preview.',
          ),
          action: SnackBarAction(
            label: 'Unlock',
            onPressed: () {
              context.read<AppState>().setProPreview(true);
              setState(() {});
            },
          ),
        ),
      );
  }

  Future<void> _addCustom([ResolutionTemplate? t]) async {
    if (_plan.length >= _limit) return _limitHit();
    final d = await showResolutionEditor(
      context,
      initial: t == null ? null : ResolutionDraft.fromTemplate(t),
      heading: t == null ? 'Add a resolution' : 'Customise',
      submitLabel: 'Add to my plan',
    );
    if (d != null && mounted) setState(() => _plan.add(d));
  }

  Future<void> _edit(ResolutionDraft d) async {
    final r = await showResolutionEditor(
      context,
      initial: d,
      heading: 'Edit resolution',
      submitLabel: 'Save',
    );
    if (r == null || !mounted) return;
    setState(() {
      final i = _plan.indexOf(d);
      _auto.remove(d);
      _plan[i] = r;
    });
  }

  Future<void> _finish() async {
    final s = context.read<AppState>();
    await s.completeOnboarding(
      plan: _plan,
      focusArea: _focus.join(', '),
      drain: _drain.join(', '),
      baselineIdx: _baseline,
      language: _lang,
      lkrPerGb: _rate,
    );
  }

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Row(
                children: [
                  if (_i > 0)
                    GestureDetector(
                      onTap: _back,
                      child: Icon(
                        Icons.arrow_back_rounded,
                        color: C.muted,
                      ),
                    )
                  else
                    const SizedBox(width: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Row(
                      children: [
                        for (var k = 0; k < _steps; k++)
                          Expanded(
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              height: 4,
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              decoration: BoxDecoration(
                                color: k <= _i ? C.mint : C.border,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 36),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _page,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (v) => setState(() {
                  _i = v;
                  if (v == 3) _syncPlan();
                }),
                children: [
                  _step(
                    'What do you want to focus on?',
                    'Pick everything that matters — we\'ll suggest a resolution for each.',
                    Column(
                      children: [
                        for (final o in _focusOpts)
                          _Option(
                            selected: _focus.contains(o.$1),
                            multi: true,
                            onTap: () => setState(
                              () => _focus.contains(o.$1)
                                  ? _focus.remove(o.$1)
                                  : _focus.add(o.$1),
                            ),
                            leading: Text(
                              o.$2,
                              style: const TextStyle(fontSize: 26),
                            ),
                            title: o.$1,
                            subtitle: o.$3,
                          ),
                      ],
                    ),
                  ),
                  _step(
                    'What eats your time?',
                    'Pick all that apply — you can change this any time.',
                    Column(
                      children: [
                        for (final o in _drainOpts)
                          _Option(
                            selected: _drain.contains(o.$1),
                            multi: true,
                            onTap: () => setState(
                              () => _drain.contains(o.$1)
                                  ? _drain.remove(o.$1)
                                  : _drain.add(o.$1),
                            ),
                            leading: FaIcon(
                              o.$2,
                              color: _drain.contains(o.$1) ? C.coral : C.muted,
                              size: 24,
                            ),
                            title: o.$1,
                            color: C.coral,
                          ),
                      ],
                    ),
                  ),
                  _step(
                    'Daily time on social apps?',
                    'A rough guess is fine — or let MindShift measure it.',
                    Column(
                      children: [
                        for (var k = 0; k < kBaselineLabels.length; k++)
                          _Option(
                            selected: _baseline == k,
                            onTap: () => setState(() => _baseline = k),
                            leading: Icon(
                              Icons.schedule_rounded,
                              color: _baseline == k ? C.sky : C.muted,
                            ),
                            title: kBaselineLabels[k],
                            color: C.sky,
                          ),
                        const SizedBox(height: 6),
                        Builder(
                          builder: (ctx) {
                            final s = ctx.watch<AppState>();
                            if (!s.usageSupported) {
                              return const SizedBox.shrink();
                            }
                            return s.hasUsageAccess
                                ? const _StatusLine(
                                    'Usage access connected — real numbers will replace this guess.',
                                  )
                                : GhostButton(
                                    'Auto-detect via Usage Access',
                                    icon: Icons.auto_awesome_rounded,
                                    onTap: s.native.openUsageSettings,
                                  );
                          },
                        ),
                      ],
                    ),
                  ),
                  _step(
                    'Build your plan',
                    'Add as many resolutions as you like. Tap one to edit it.',
                    _planBody(),
                  ),
                  _step(
                    'Local setup',
                    'Optional. You can change these any time.',
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Appearance',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Builder(
                          builder: (ctx) {
                            final st = ctx.watch<AppState>();
                            return SegToggle<AppThemeMode>(
                              value: st.themeMode,
                              items: const {
                                AppThemeMode.system: 'Auto',
                                AppThemeMode.light: 'Light',
                                AppThemeMode.dark: 'Dark',
                              },
                              onChanged: st.setThemeMode,
                            );
                          },
                        ),
                        const SizedBox(height: 26),
                        const Text(
                          'Language',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          children: [
                            for (final l in const ['English', 'සිංහල', 'தமிழ்'])
                              Pill(
                                l,
                                selected: _lang == l,
                                onTap: () => setState(() => _lang = l),
                              ),
                          ],
                        ),
                        const SizedBox(height: 26),
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Mobile data price',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            Text(
                              'Rs ${_rate.round()} / GB',
                              style: num(16, color: C.amber),
                            ),
                          ],
                        ),
                        Slider(
                          value: _rate,
                          min: 20,
                          max: 600,
                          divisions: 29,
                          activeColor: C.amber,
                          onChanged: (v) => setState(() => _rate = v),
                        ),
                        Text(
                          'Used to estimate how much mobile data your scrolling burns.',
                          style: TextStyle(color: C.muted, fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                  _preview(),
                ],
              ),
            ),
            if (_i < _steps - 1)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                child: PrimaryButton(
                  _i == 3 && _plan.isEmpty ? 'Skip for now' : 'Continue',
                  onTap: _canContinue ? _next : null,
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _joinNice(List<String> l) => l.length <= 1
      ? l.join()
      : '${l.sublist(0, l.length - 1).join(', ')} and ${l.last}';

  Widget _planBody() {
    final used = _plan.length;
    final left = kTemplates
        .where((t) => !_plan.any((d) => d.title == t.title))
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'YOUR RESOLUTIONS',
              style: TextStyle(
                fontSize: 11.5,
                letterSpacing: 1.1,
                fontWeight: FontWeight.w700,
                color: C.muted,
              ),
            ),
            const Spacer(),
            Pill(
              _limit >= 99 ? '$used added' : '$used / $_limit free',
              selected: used > 0,
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_plan.isEmpty)
          BentoCard(
            child: Column(
              children: [
                const Text('🎯', style: TextStyle(fontSize: 34)),
                const SizedBox(height: 8),
                const Text(
                  'No resolutions yet',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(
                  'Add one below, or skip and create them later from Today.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: C.muted, height: 1.4),
                ),
              ],
            ),
          ),
        for (final d in _plan)
          _PlanCard(
            d: d,
            onEdit: () => _edit(d),
            onRemove: () => setState(() {
              _plan.remove(d);
              _auto.remove(d);
            }),
          ),
        const SizedBox(height: 6),
        GhostButton(
          'Add your own resolution',
          icon: Icons.add_rounded,
          onTap: _addCustom,
        ),
        if (left.isNotEmpty) ...[
          const SizedBox(height: 22),
          Text(
            'QUICK ADD',
            style: TextStyle(
              fontSize: 11.5,
              letterSpacing: 1.1,
              fontWeight: FontWeight.w700,
              color: C.muted,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in left)
                Pill(
                  '${t.emoji}  ${t.title}',
                  onTap: () {
                    if (_plan.length >= _limit) return _limitHit();
                    setState(() => _plan.add(ResolutionDraft.fromTemplate(t)));
                  },
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _step(String title, String sub, Widget body) => ListView(
    padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
    children: [
      Text(
        title,
        style: const TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w800,
          height: 1.1,
          letterSpacing: -.8,
        ),
      ),
      const SizedBox(height: 8),
      Text(sub, style: TextStyle(fontSize: 15, color: C.muted)),
      const SizedBox(height: 26),
      body,
    ],
  );

  Widget _preview() {
    final h = kBaselineMinutes[_baseline] / 60;
    final month = (h * 30).round();
    final year = (h * 365 / 24).round();
    final hLabel = h < 1
        ? '${kBaselineMinutes[_baseline]} min'
        : '${h.toStringAsFixed(h % 1 == 0 ? 0 : 1)}h';
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      children: [
        Text(
          'Your reality check',
          style: TextStyle(
            fontSize: 14,
            color: C.muted,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 14),
        Center(child: BrainAvatar(score: 78, size: 150)),
        const SizedBox(height: 10),
        BentoCard(
          gradient: LinearGradient(
            colors: [C.coral.withValues(alpha: .12), C.card],
          ),
          borderColor: C.coral.withValues(alpha: .35),
          child: Column(
            children: [
              Text(
                '$hLabel/day scrolling',
                style: TextStyle(fontSize: 15, color: C.muted),
              ),
              const SizedBox(height: 4),
              Text(
                '≈ ${month}h / month lost',
                textAlign: TextAlign.center,
                style: num(34, color: C.coral),
              ),
              const SizedBox(height: 10),
              Text(
                'That\'s about $year full days a year on a screen — time you could give to your ${_joinNice(_focus.map((e) => e.toLowerCase()).toList())} goals.',
                textAlign: TextAlign.center,
                style: TextStyle(color: C.muted, height: 1.45),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const _StatusLine('Everything stays on this phone. No account needed.'),
        const SizedBox(height: 26),
        PrimaryButton(
          'Continue as guest',
          icon: Icons.arrow_forward_rounded,
          onTap: _finish,
        ),
        const SizedBox(height: 10),
        GhostButton(
          'Sign in / Register',
          icon: Icons.mail_outline_rounded,
          onTap: () async {
            await showDialog(
              context: context,
              builder: (_) => AlertDialog(
                icon: Icon(
                  Icons.cloud_sync_rounded,
                  color: C.sky,
                  size: 32,
                ),
                title: const Text(
                  'Sign-in is coming',
                  textAlign: TextAlign.center,
                ),
                content: Text(
                  'Email OTP sign-in and cloud backup are being connected. Start as a guest now — your data will merge into your account later.',
                  style: TextStyle(color: C.muted, height: 1.5),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Continue as guest'),
                  ),
                ],
              ),
            );
            _finish();
          },
        ),
      ],
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.selected,
    required this.onTap,
    required this.leading,
    required this.title,
    this.subtitle,
    this.multi = false,
    Color? color,
  }) : _color = color;
  final bool multi;
  final bool selected;
  final VoidCallback onTap;
  final Widget leading;
  final String title;
  final String? subtitle;
  final Color? _color;
  Color get color => _color ?? C.mint;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: .10) : C.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? color : C.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            SizedBox(width: 34, child: Center(child: leading)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: TextStyle(fontSize: 12.5, color: C.muted),
                    ),
                ],
              ),
            ),
            AnimatedOpacity(
              duration: const Duration(milliseconds: 150),
              opacity: selected ? 1 : 0,
              child: Icon(Icons.check_circle_rounded, color: color),
            ),
            if (multi && !selected)
              Icon(Icons.circle_outlined, color: C.faint),
          ],
        ),
      ),
    ),
  );
}

class _StatusLine extends StatelessWidget {
  const _StatusLine(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(Icons.lock_rounded, size: 15, color: C.mint),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          text,
          style: TextStyle(fontSize: 12.5, color: C.muted, height: 1.4),
        ),
      ),
    ],
  );
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.d,
    required this.onEdit,
    required this.onRemove,
  });
  final ResolutionDraft d;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final cadence = switch (d.cadence) {
      'weekdays' => 'Weekdays',
      'weekly' => 'Weekly',
      _ => 'Daily',
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: onEdit,
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
          decoration: BoxDecoration(
            color: C.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: C.border),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: C.mint.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(d.emoji, style: const TextStyle(fontSize: 24)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      d.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$cadence · ${d.targetDays}-day · ${fmtMinutes(d.targetMinutes.toDouble())}'
                      '${d.target.isEmpty ? '' : '\n${d.target}'}',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: C.muted,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Edit',
                onPressed: onEdit,
                icon: Icon(Icons.edit_outlined, size: 20, color: C.muted),
              ),
              IconButton(
                tooltip: 'Remove',
                onPressed: onRemove,
                icon: Icon(Icons.close_rounded, size: 20, color: C.coral),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
