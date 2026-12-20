import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../state/app_state.dart';
import '../widgets/common.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _page = PageController();
  int _i = 0;

  String _focus = 'Exam/Study';
  String _drain = 'TikTok/Reels';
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

  static const _steps = 5;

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

  Future<void> _finish() async {
    final s = context.read<AppState>();
    await s.completeOnboarding(
      focusArea: _focus,
      drain: _drain,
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
                      child: const Icon(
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
                onPageChanged: (v) => setState(() => _i = v),
                children: [
                  _step(
                    'What\'s your main 2027 focus?',
                    'We\'ll tailor your first resolutions.',
                    Column(
                      children: [
                        for (final o in _focusOpts)
                          _Option(
                            selected: _focus == o.$1,
                            onTap: () => setState(() => _focus = o.$1),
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
                    'Your biggest time drain?',
                    'Pick the one that eats most of your day.',
                    Column(
                      children: [
                        for (final o in _drainOpts)
                          _Option(
                            selected: _drain == o.$1,
                            onTap: () => setState(() => _drain = o.$1),
                            leading: FaIcon(
                              o.$2,
                              color: _drain == o.$1 ? C.coral : C.muted,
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
                    'Local setup',
                    'Optional. You can change these any time.',
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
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
                        const Text(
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
                child: PrimaryButton('Continue', onTap: _next),
              ),
          ],
        ),
      ),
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
      Text(sub, style: const TextStyle(fontSize: 15, color: C.muted)),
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
        const Text(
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
                style: const TextStyle(fontSize: 15, color: C.muted),
              ),
              const SizedBox(height: 4),
              Text(
                '≈ ${month}h / month lost',
                textAlign: TextAlign.center,
                style: num(34, color: C.coral),
              ),
              const SizedBox(height: 10),
              Text(
                'That\'s about $year full days a year on a screen — time you could give to your ${_focus.toLowerCase()} goals.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: C.muted, height: 1.45),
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
                icon: const Icon(
                  Icons.cloud_sync_rounded,
                  color: C.sky,
                  size: 32,
                ),
                title: const Text(
                  'Sign-in is coming',
                  textAlign: TextAlign.center,
                ),
                content: const Text(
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
    this.color = C.mint,
  });
  final bool selected;
  final VoidCallback onTap;
  final Widget leading;
  final String title;
  final String? subtitle;
  final Color color;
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
                      style: const TextStyle(fontSize: 12.5, color: C.muted),
                    ),
                ],
              ),
            ),
            AnimatedOpacity(
              duration: const Duration(milliseconds: 150),
              opacity: selected ? 1 : 0,
              child: Icon(Icons.check_circle_rounded, color: color),
            ),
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
      const Icon(Icons.lock_rounded, size: 15, color: C.mint),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          text,
          style: const TextStyle(fontSize: 12.5, color: C.muted, height: 1.4),
        ),
      ),
    ],
  );
}
