import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/brand.dart';
import '../../core/theme.dart';
import '../../data/db.dart';
import '../../data/models.dart';
import '../../state/app_state.dart';
import '../sheets/add_resolution_sheet.dart';
import '../sheets/brain_sheet.dart';
import '../widgets/common.dart';
import 'resolutions_screen.dart';
import 'focus_screen.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.onOpenYou});
  final VoidCallback onOpenYou;

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 5) return 'Still up';
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    if (h < 21) return 'Good evening';
    return 'Wind down';
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final today = s.today;
    final brain = s.brainToday;
    final streak = s.streak();
    final due = s.dueOn(today);
    final done = s.doneOn(today);
    final comp = due.isEmpty ? 0.0 : done / due.length;
    final flaggedMin = s.flaggedMinOn(today);
    final budget = s.scrollBudgetMin;
    final scrollRatio = flaggedMin / max(1, budget);
    final scrollColor = scrollRatio >= 1
        ? C.coral
        : scrollRatio >= .8
        ? C.amber
        : C.sky;
    final name = s.userName.isEmpty ? '' : ', ${s.userName}';
    final tradeoff = s.tradeoff();
    final showConnect = !s.hasUsageAccess && !s.sampleMode && s.usageSupported;

    return RefreshIndicator(
      color: C.mint,
      backgroundColor: C.card,
      onRefresh: () async {
        await s.refreshPermissions();
        await s.syncUsage();
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          // ------------------------------------------------ header
          SafeArea(
            bottom: false,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_greeting()}$name',
                        style: TextStyle(
                          fontSize: 14,
                          color: C.muted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Day ${s.dayOfYear()} of ${DateTime.now().year}',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -.8,
                        ),
                      ),
                    ],
                  ),
                ),
                _ShieldBadge(count: streak.shields),
              ],
            ),
          ),
          const SizedBox(height: 18),

          if (s.sampleMode)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _SampleStrip(onTap: onOpenYou),
            ),

          // ------------------------------------------------ dual rings
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: BentoCard(
                    child: Column(
                      children: [
                        ProgressRing(
                          value: comp,
                          color: C.mint,
                          size: 112,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('${(comp * 100).round()}%', style: num(26)),
                              Text(
                                'done',
                                style: TextStyle(fontSize: 11, color: C.muted),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Resolutions',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          due.isEmpty
                              ? 'None due today'
                              : '$done of ${due.length} habits',
                          style: TextStyle(fontSize: 12, color: C.muted),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: BentoCard(
                    child: Column(
                      children: [
                        ProgressRing(
                          value: s.hasAnyUsage || s.sampleMode
                              ? scrollRatio
                              : 0,
                          color: scrollColor,
                          size: 112,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                showConnect && !s.hasAnyUsage
                                    ? '—'
                                    : fmtMinutes(flaggedMin),
                                style: num(24),
                              ),
                              Text(
                                'of ${fmtMinutes(budget)}',
                                style: TextStyle(fontSize: 11, color: C.muted),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Social media time',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          showConnect && !s.hasAnyUsage
                              ? 'Usage access needed'
                              : scrollRatio >= 1
                              ? '${flaggedMin - budget}m over limit'
                              : '${budget - flaggedMin}m left',
                          style: TextStyle(
                            fontSize: 12,
                            color: scrollRatio >= 1 ? C.coral : C.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // ------------------------------------------------ brain state
          _BrainCard(score: brain, onTap: () => showBrainSheet(context)),

          if (tradeoff != null) ...[
            const SizedBox(height: 12),
            _TradeoffBanner(text: tradeoff.text, over: tradeoff.over),
          ],

          if (showConnect) ...[
            const SizedBox(height: 12),
            InfoBanner(
              icon: Icons.insights_rounded,
              title: (s.prefs.getBool('usage_synced') ?? false)
                  ? 'Tap to reconnect usage access'
                  : 'Connect usage access',
              body:
                  'MindShift reads screen time from your phone to show real numbers. It stays on this device.',
              action: 'Grant usage access',
              onAction: s.native.openUsageSettings,
              secondary: 'Preview',
              onSecondary: () => s.setSampleMode(true),
            ),
          ],

          // ------------------------------------------------ habits
          SectionTitle(
            "TODAY'S HABITS",
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (s.resolutions.isNotEmpty) ...[
                  GestureDetector(
                    onTap: () => openResolutions(context),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      child: Text(
                        'Manage',
                        style: TextStyle(
                          color: C.muted,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
                _AddButton(onTap: () => showAddResolution(context)),
              ],
            ),
          ),
          if (s.resolutions.isEmpty)
            _EmptyHabits(onAdd: () => showAddResolution(context))
          else if (due.isEmpty)
            BentoCard(
              child: Text(
                'Nothing is due today. Rest day. 🌿',
                style: TextStyle(color: C.muted),
              ),
            )
          else ...[
            for (final r in due)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _HabitRow(res: r),
              ),
          ],

          // ------------------------------------------------ focus timer
          const SizedBox(height: 4),
          BentoCard(
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const FocusScreen())),
            gradient: LinearGradient(
              colors: [C.sky.withValues(alpha: .16), C.card],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderColor: C.sky.withValues(alpha: .35),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: C.sky.withValues(alpha: .18),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(Icons.timer_rounded, color: C.sky),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Focus timer',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        s.focusMinutesToday == 0
                            ? '25 min focus · 5 min break · recharges your brain'
                            : '${s.focusMinutesToday} min focused today · keep going',
                        style: TextStyle(fontSize: 12, color: C.muted),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: C.muted),
              ],
            ),
          ),

          // ------------------------------------------------ usage today
          if (s.hasAnyUsage) ...[
            const SectionTitle('SCREEN TIME TODAY'),
            _UsageToday(compact: s.compactMode),
          ],
        ],
      ),
    );
  }
}

class _ShieldBadge extends StatelessWidget {
  const _ShieldBadge({required this.count});
  final int count;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: C.mint.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: C.mint.withValues(alpha: .35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.shield_rounded, size: 17, color: C.mint),
          const SizedBox(width: 6),
          Text('$count', style: num(15, color: C.mint)),
          const SizedBox(width: 4),
          Text(
            count == 1 ? 'shield' : 'shields',
            style: TextStyle(
              fontSize: 12,
              color: C.mint,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SampleStrip extends StatelessWidget {
  const _SampleStrip({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: C.amber.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: C.amber.withValues(alpha: .3)),
      ),
      child: Row(
        children: [
          Icon(Icons.science_rounded, size: 17, color: C.amber),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Showing sample data — connect usage access in You',
              style: TextStyle(fontSize: 12.5, color: C.amber),
            ),
          ),
          Icon(Icons.chevron_right_rounded, size: 18, color: C.amber),
        ],
      ),
    ),
  );
}

class _BrainCard extends StatelessWidget {
  const _BrainCard({required this.score, required this.onTap});
  final BrainScore score;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final col = brainColor(score.total);
    return BentoCard(
      onTap: onTap,
      gradient: LinearGradient(
        colors: [col.withValues(alpha: .13), C.card],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderColor: col.withValues(alpha: .35),
      child: Row(
        children: [
          BrainAvatar(score: score.total, size: 112),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'BRAIN SCORE',
                  style: TextStyle(
                    fontSize: 10.5,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w700,
                    color: C.muted,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${score.total}', style: num(40, color: col)),
                    Padding(
                      padding: EdgeInsets.only(bottom: 6, left: 4),
                      child: Text(
                        '/100',
                        style: TextStyle(fontSize: 13, color: C.muted),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  score.stage.label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: col,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  score.stage.nudge,
                  style: TextStyle(fontSize: 12.5, color: C.muted),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: C.faint),
        ],
      ),
    );
  }
}

class _TradeoffBanner extends StatelessWidget {
  const _TradeoffBanner({required this.text, required this.over});
  final String text;
  final bool over;
  @override
  Widget build(BuildContext context) {
    final col = over ? C.coral : C.amber;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: C.dark ? col.withValues(alpha: .09) : C.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: col.withValues(alpha: .35)),
      ),
      child: Row(
        children: [
          Icon(Icons.swap_horiz_rounded, color: col),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: C.mint.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.add_rounded, size: 17, color: C.mint),
          SizedBox(width: 4),
          Text(
            'New',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: C.mint,
            ),
          ),
        ],
      ),
    ),
  );
}

class _EmptyHabits extends StatelessWidget {
  const _EmptyHabits({required this.onAdd});
  final VoidCallback onAdd;
  @override
  Widget build(BuildContext context) => BentoCard(
    child: Column(
      children: [
        const Text('🎯', style: TextStyle(fontSize: 34)),
        const SizedBox(height: 8),
        const Text(
          'Start your first 2027 resolution',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          'Pick a 1-tap template or build your own in three fields.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: C.muted),
        ),
        const SizedBox(height: 16),
        PrimaryButton(
          'Create resolution',
          icon: Icons.add_rounded,
          onTap: onAdd,
        ),
      ],
    ),
  );
}

class _HabitRow extends StatelessWidget {
  const _HabitRow({required this.res});
  final Resolution res;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final done = s.isDone(res.id, s.today);
    final streak = s.resolutionStreak(res);
    return BentoCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      borderColor: done ? C.mint.withValues(alpha: .4) : null,
      onTap: () => showResolutionOptions(context, res),
      child: Row(
        children: [
          // Small visible checkbox, but a roomy 44px tap target.
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              HapticFeedback.mediumImpact();
              s.toggleCheckIn(res);
            },
            child: SizedBox(
              width: 36,
              height: 44,
              child: Center(
                // Same 20px box whether ticked or not, so it never jumps.
                child: Container(
                  width: 20,
                  height: 20,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done ? C.mint : Colors.transparent,
                    border: Border.all(
                      color: done ? C.mint : C.faint,
                      width: 1.5,
                    ),
                  ),
                  child: done
                      ? Icon(Icons.check_rounded, color: C.onAccent, size: 13)
                      : null,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(res.emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  res.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: done ? C.muted : C.text,
                    decoration: done ? TextDecoration.lineThrough : null,
                    decorationColor: C.faint,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  res.target.isEmpty ? '${res.targetMinutes} min' : res.target,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: C.muted),
                ),
              ],
            ),
          ),
          if (streak > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: C.amber.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '🔥 $streak',
                style: num(12.5, color: C.amber, w: FontWeight.w700),
              ),
            ),
        ],
      ),
    );
  }
}

class _UsageToday extends StatelessWidget {
  const _UsageToday({required this.compact});
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final u = s.usageOn(s.today);
    final total = u?.totalMs ?? 0;
    final apps = u?.ranked() ?? [];
    final flagged = s.flagged;
    final top = apps.take(compact ? 3 : 5).toList();
    final maxMs = top.isEmpty ? 1 : top.first.ms;
    return Column(
      children: [
        if (!compact)
          GridView.count(
            padding: EdgeInsets.zero,
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.7,
            children: [
              _Stat(
                icon: Icons.phone_android_rounded,
                color: C.sky,
                label: 'Screen time',
                value: fmtDuration(total, compact: true),
              ),
              _Stat(
                icon: Icons.lock_open_rounded,
                color: C.amber,
                label: 'Unlocks',
                value: '${u?.unlocks ?? 0}',
              ),
              _Stat(
                icon: Icons.swipe_vertical_rounded,
                color: C.coral,
                label: 'Scrolls',
                value: s.accessibilityOn || s.sampleMode
                    ? '${s.scrollsOn(s.today)}'
                    : 'Off',
              ),
              if (s.showMoney && s.isPro)
                _Stat(
                  icon: Icons.payments_rounded,
                  color: C.violet,
                  label: 'Data used',
                  value: s.currency.fmt(s.moneyOn(s.today)),
                  sub: '${s.dataMbOn(s.today).round()} MB est.',
                )
              else
                _Stat(
                  icon: Icons.apps_rounded,
                  color: C.violet,
                  label: 'Apps used',
                  value: '${apps.length}',
                ),
            ],
          ),
        const SizedBox(height: 12),
        BentoCard(
          child: Column(
            children: [
              for (final a in top)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(
                    children: [
                      AppIcon(a.pkg, size: 38),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: AppLabel(
                                    a.pkg,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                if (flagged.contains(a.pkg))
                                  Padding(
                                    padding: EdgeInsets.only(right: 8),
                                    child: Icon(
                                      Icons.flag_rounded,
                                      size: 14,
                                      color: C.coral,
                                    ),
                                  ),
                                Text(
                                  fmtDuration(a.ms, compact: true),
                                  style: num(14),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: a.ms / maxMs,
                                minHeight: 6,
                                backgroundColor: C.card2,
                                color: flagged.contains(a.pkg)
                                    ? C.coral
                                    : (brandOf(a.pkg)?.category.color ?? C.sky),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              if (top.isEmpty)
                Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'No app usage recorded yet today.',
                    style: TextStyle(color: C.muted),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    this.sub,
  });
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final String? sub;
  @override
  Widget build(BuildContext context) => BentoCard(
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: C.muted),
              ),
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: num(24)),
            if (sub != null)
              Text(sub!, style: TextStyle(fontSize: 11, color: C.faint)),
          ],
        ),
      ],
    ),
  );
}
