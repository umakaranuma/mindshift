import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/env.dart';
import '../../core/plans.dart';
import '../../core/theme.dart';
import '../../state/app_state.dart';
import '../widgets/common.dart';

/// Opens the Free vs Pro screen from anywhere a locked feature is tapped.
Future<void> openPlans(BuildContext context) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(builder: (_) => const PlansScreen()));

class PlansScreen extends StatelessWidget {
  const PlansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final pro = s.isPro;
    final used = s.resolutions.length;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Plans',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 22),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
        children: [
          // ----------------------------------------------------- your plan
          BentoCard(
            borderColor: pro ? C.amber : C.border,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: (pro ? C.amber : C.sky).withValues(alpha: .14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        pro
                            ? Icons.workspace_premium_rounded
                            : Icons.person_outline_rounded,
                        color: pro ? C.amber : C.sky,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'YOUR PLAN',
                            style: TextStyle(
                              fontSize: 11.5,
                              letterSpacing: 1.1,
                              fontWeight: FontWeight.w700,
                              color: C.muted,
                            ),
                          ),
                          Text(
                            pro ? 'MindShift Pro (preview)' : 'Free',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _Meter(
                  label: 'Active resolutions',
                  value: pro
                      ? '$used (no limit)'
                      : '$used of ${FreeLimits.resolutions}',
                  fraction: pro ? 0 : used / FreeLimits.resolutions,
                ),
                const SizedBox(height: 10),
                _Meter(
                  label: 'History you can view',
                  value: pro
                      ? 'Everything'
                      : 'Last ${FreeLimits.historyDays} days',
                  fraction: pro ? 0 : 1,
                ),
              ],
            ),
          ),

          // ------------------------------------------------------- upgrade
          const SizedBox(height: 14),
          BentoCard(
            borderColor: C.mint,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.workspace_premium_rounded, color: C.amber),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'MindShift Pro',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const Pill('7-day free trial', selected: true),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Unlimited resolutions, full history and trends, the floating score bubble, the scroll counter and money tracking. Monthly and yearly options; cancel any time in Google Play.',
                  style: TextStyle(color: C.muted, height: 1.45),
                ),
                const SizedBox(height: 16),
                if (!pro)
                  PrimaryButton(
                    Env.hasBilling
                        ? 'Start 7-day free trial'
                        : 'Try Pro preview',
                    icon: Icons.workspace_premium_rounded,
                    onTap: () => _start(context, s),
                  )
                else
                  GhostButton(
                    'Switch back to Free (testing)',
                    expand: true,
                    icon: Icons.undo_rounded,
                    onTap: () => s.setProPreview(false),
                  ),
                const SizedBox(height: 10),
                Text(
                  Env.hasBilling
                      ? 'Price is shown by Google Play before you confirm.'
                      : 'Billing is not connected yet, so this switches Pro on for testing only. Nothing is charged.',
                  style: TextStyle(fontSize: 12.5, color: C.muted, height: 1.4),
                ),
              ],
            ),
          ),

          // ---------------------------------------------------- comparison
          const SectionTitle('FREE VS PRO'),
          BentoCard(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: Column(
              children: [
                for (var i = 0; i < kPlanRows.length; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  _Row(row: kPlanRows[i]),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Features marked “Soon” are part of the plan and are being added. '
            'Your data is never deleted if you switch plans; Pro features simply lock.',
            style: TextStyle(fontSize: 12.5, color: C.muted, height: 1.45),
          ),
          const SizedBox(height: 10),
          Center(
            child: TextButton(
              onPressed: () => ScaffoldMessenger.of(context)
                ..clearSnackBars()
                ..showSnackBar(
                  SnackBar(
                    content: Text(
                      Env.hasBilling
                          ? 'Looking for your purchases…'
                          : 'Restore purchases works once billing is connected.',
                    ),
                  ),
                ),
              child: Text(
                'Restore purchases',
                style: TextStyle(color: C.muted),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _start(BuildContext context, AppState s) {
    // Real flow: RevenueCat purchase sheet. Until then, preview only.
    s.setProPreview(true);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(const SnackBar(content: Text('Pro preview is on.')));
  }
}

class _Meter extends StatelessWidget {
  const _Meter({
    required this.label,
    required this.value,
    required this.fraction,
  });
  final String label;
  final String value;
  final double fraction;
  @override
  Widget build(BuildContext context) {
    final full = fraction >= 1;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(label, style: TextStyle(color: C.muted)),
            ),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: fraction.clamp(0, 1),
            minHeight: 6,
            backgroundColor: C.card2,
            color: full ? C.amber : C.mint,
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.row});
  final PlanRow row;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(row.icon, size: 20, color: C.sky),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                row.title,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
            if (row.soon) ...[
              const SizedBox(width: 8),
              Text(
                'SOON',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: .8,
                  color: C.violet,
                ),
              ),
            ],
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4, left: 30),
          child: Text(
            row.help,
            style: TextStyle(fontSize: 12.5, color: C.muted, height: 1.4),
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.only(left: 30),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _Cell(
                  label: 'FREE',
                  text: row.free,
                  labelColor: C.muted,
                  tick: C.muted,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Cell(
                  label: 'PRO',
                  text: row.pro,
                  labelColor: C.amber,
                  tick: C.mint,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.label,
    required this.text,
    required this.labelColor,
    required this.tick,
  });
  final String label;
  final String? text;
  final Color labelColor;
  final Color tick;
  @override
  Widget build(BuildContext context) {
    final ok = text != null;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 9),
      decoration: BoxDecoration(
        color: C.card2,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: .9,
              color: labelColor,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                ok ? Icons.check_circle_rounded : Icons.remove_circle_outline,
                size: 16,
                color: ok ? tick : C.faint,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  ok ? text! : 'Not included',
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.3,
                    color: ok ? C.text : C.faint,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Small "PRO" tag for locked things.
class ProBadge extends StatelessWidget {
  const ProBadge({super.key});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(
      color: C.amber.withValues(alpha: .15),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      'PRO',
      style: TextStyle(
        fontSize: 10.5,
        fontWeight: FontWeight.w800,
        letterSpacing: .8,
        color: C.amber,
      ),
    ),
  );
}

/// Replaces a Pro-only card for Free users.
class ProLockCard extends StatelessWidget {
  const ProLockCard({super.key, required this.title, required this.body});
  final String title;
  final String body;
  @override
  Widget build(BuildContext context) => BentoCard(
    onTap: () => openPlans(context),
    child: Row(
      children: [
        Icon(Icons.lock_outline_rounded, color: C.amber),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const ProBadge(),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                body,
                style: TextStyle(fontSize: 12.5, color: C.muted, height: 1.35),
              ),
            ],
          ),
        ),
        Icon(Icons.chevron_right_rounded, color: C.muted),
      ],
    ),
  );
}
