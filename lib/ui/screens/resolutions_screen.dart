import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/plans.dart';
import '../../core/theme.dart';
import '../../data/db.dart';
import '../../state/app_state.dart';
import '../sheets/add_resolution_sheet.dart';
import '../widgets/common.dart';
import 'plans_screen.dart';

/// "My resolutions": every goal in one place. Add, edit, check in, archive
/// and restore. Reached from Today and Timeline.
Future<void> openResolutions(BuildContext context) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(builder: (_) => const ResolutionsScreen()));

String cadenceLabel(String c) => switch (c) {
  'weekdays' => 'Weekdays',
  'weekly' => 'Weekly',
  _ => 'Every day',
};

/// Archives with an Undo, so a stray tap never loses a goal.
void archiveWithUndo(BuildContext context, AppState s, Resolution r) {
  final messenger = ScaffoldMessenger.of(context);
  s.archiveResolution(r);
  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text('"${r.title}" archived'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () async {
            if (!await s.restoreResolution(r)) {
              messenger.showSnackBar(
                const SnackBar(
                  content: Text(
                    'The free plan holds 3 active resolutions. Archive another one first.',
                  ),
                ),
              );
            }
          },
        ),
      ),
    );
}

class ResolutionsScreen extends StatelessWidget {
  const ResolutionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final list = s.resolutions;
    final limit = FreeLimits.resolutions;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'My resolutions',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 22),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
        children: [
          // ---------------------------------------------------- summary
          BentoCard(
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: C.mint.withValues(alpha: .14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(Icons.flag_rounded, color: C.mint),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.isPro
                            ? '${list.length} active'
                            : '${list.length} of $limit active',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        s.isPro
                            ? 'Pro · unlimited resolutions'
                            : s.canAddResolution
                            ? '${limit - list.length} free slot${limit - list.length == 1 ? '' : 's'} left'
                            : 'Free plan is full. Archive one or go Pro.',
                        style: TextStyle(color: C.muted, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                if (!s.isPro && !s.canAddResolution)
                  const ProBadge()
                else
                  const SizedBox.shrink(),
              ],
            ),
          ),
          const SizedBox(height: 14),
          PrimaryButton(
            'New resolution',
            icon: Icons.add_rounded,
            onTap: () => showAddResolution(context),
          ),

          // ------------------------------------------------------ active
          const SectionTitle('YOUR RESOLUTIONS'),
          if (list.isEmpty)
            BentoCard(
              child: Text(
                'No resolutions yet. Tap "New resolution" to pick a ready-made goal or build your own.',
                style: TextStyle(color: C.muted, height: 1.45),
              ),
            )
          else
            for (final r in list) _ResCard(res: r),

          // ---------------------------------------------------- archived
          if (s.archivedResolutions.isNotEmpty) ...[
            const SectionTitle('ARCHIVED'),
            for (final r in s.archivedResolutions)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: BentoCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Text(r.emoji, style: const TextStyle(fontSize: 24)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          r.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: C.muted,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () async {
                          if (!await s.restoreResolution(r) &&
                              context.mounted) {
                            openPlans(context);
                          }
                        },
                        child: const Text('Restore'),
                      ),
                    ],
                  ),
                ),
              ),
          ],
          const SizedBox(height: 8),
          Text(
            'Archiving keeps your history. You can restore a resolution any time.',
            style: TextStyle(fontSize: 12.5, color: C.muted, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _ResCard extends StatelessWidget {
  const _ResCard({required this.res});
  final Resolution res;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final done = s.isDone(res.id, s.today);
    final due = s.isDue(res, s.today);
    final total = s.checks[res.id]?.length ?? 0;
    final days = total > res.targetDays ? res.targetDays : total;
    final reached = res.targetDays > 0 && total >= res.targetDays;
    final frac = res.targetDays == 0
        ? 0.0
        : (days / res.targetDays).clamp(0.0, 1.0);
    final streak = s.resolutionStreak(res);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: BentoCard(
        onTap: () => showResolutionOptions(context, res),
        borderColor: done ? C.mint.withValues(alpha: .45) : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: C.mint.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(res.emoji, style: const TextStyle(fontSize: 26)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        res.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        res.target.isEmpty
                            ? cadenceLabel(res.cadence)
                            : res.target,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: C.muted, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: due
                      ? () {
                          HapticFeedback.mediumImpact();
                          s.toggleCheckIn(res);
                        }
                      : null,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: done ? C.mint : Colors.transparent,
                      border: Border.all(
                        color: done ? C.mint : C.border,
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      Icons.check_rounded,
                      color: done ? C.onAccent : (due ? C.faint : C.border),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: frac,
                minHeight: 7,
                backgroundColor: C.card2,
                color: C.mint,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  reached
                      ? 'Goal reached · ${res.targetDays} days'
                      : '$days of ${res.targetDays} days · ${cadenceLabel(res.cadence)}',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: reached ? C.mint : C.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  '🔥 $streak-day streak',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: C.amber,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: GhostButton(
                    'Edit',
                    expand: true,
                    icon: Icons.edit_outlined,
                    onTap: () => showEditResolution(context, res),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GhostButton(
                    'Archive',
                    expand: true,
                    icon: Icons.archive_outlined,
                    onTap: () => archiveWithUndo(context, s, res),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
