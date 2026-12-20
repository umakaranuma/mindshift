import 'package:flutter/material.dart';

/// Everything that sits behind the Pro plan. One place decides what is Free
/// and what is Pro, so the app, the Plans screen and (later) the Supabase /
/// RevenueCat entitlement check all agree.
enum Feature {
  unlimitedResolutions,
  fullHistory,
  heatmapAndCorrelation,
  moneyAnalytics,
  floatingBubble,
  scrollCounter,
  allWidgets,
  moreShields,
}

/// Free plan limits.
class FreeLimits {
  static const resolutions = 3;
  static const historyDays = 7;
  static const shields = 1;
  static const proShields = 3;
}

enum Availability { ready, soon }

/// One row of the Free vs Pro comparison.
class PlanRow {
  const PlanRow({
    required this.icon,
    required this.title,
    required this.help,
    required this.free,
    required this.pro,
    this.soon = false,
  });
  final IconData icon;
  final String title;
  final String help;

  /// Text shown in the Free column. `null` means not included.
  final String? free;
  final String pro;

  /// Feature is part of the plan but not built into the app yet.
  final bool soon;
}

const kPlanRows = <PlanRow>[
  PlanRow(
    icon: Icons.psychology_rounded,
    title: 'Brain score',
    help: 'Your daily Focus vs Overload score and brain avatar.',
    free: 'Included',
    pro: 'Included',
  ),
  PlanRow(
    icon: Icons.flag_rounded,
    title: 'Resolutions',
    help:
        'Goals you check in on every day, with automatic Day 7, 14, 21 and 30 milestones.',
    free: 'Up to 3 active',
    pro: 'Unlimited',
  ),
  PlanRow(
    icon: Icons.history_rounded,
    title: 'Screen-time history',
    help: 'Look back at past days, weeks, months and the whole year.',
    free: 'Last 7 days',
    pro: 'Day, week, month, year',
  ),
  PlanRow(
    icon: Icons.grid_view_rounded,
    title: 'Habit calendar & trends',
    help:
        'Colour calendar of your days and a chart comparing habits with social media time.',
    free: '30-day calendar',
    pro: '30D, 90D, year + trend chart',
  ),
  PlanRow(
    icon: Icons.timer_rounded,
    title: 'Focus timer',
    help:
        '25-minute focus and 5-minute break timer that recharges your brain score.',
    free: 'Basic timer',
    pro: 'Linked to every resolution',
  ),
  PlanRow(
    icon: Icons.shield_rounded,
    title: 'Streak shields',
    help: 'A shield forgives one slip so a bad day does not reset your streak.',
    free: '1 shield',
    pro: 'Up to 3 shields',
  ),
  PlanRow(
    icon: Icons.swap_horiz_rounded,
    title: 'Scroll vs goal',
    help: 'Shows what your scrolling time cost your goals.',
    free: 'Included',
    pro: 'Included',
  ),
  PlanRow(
    icon: Icons.payments_rounded,
    title: 'Money & data cost',
    help:
        'Estimates how much mobile data and money your scrolling uses and how much you save.',
    free: null,
    pro: 'Included',
  ),
  PlanRow(
    icon: Icons.bubble_chart_rounded,
    title: 'Floating score bubble',
    help: 'Live brain score shown on top of other apps (Android).',
    free: null,
    pro: 'Included',
  ),
  PlanRow(
    icon: Icons.swipe_vertical_rounded,
    title: 'Scroll counter',
    help:
        'Counts the posts and reels you scroll past in apps you limit (Android).',
    free: null,
    pro: 'Included',
  ),
  PlanRow(
    icon: Icons.widgets_rounded,
    title: 'Home-screen widgets',
    help:
        'Brain score, today at a glance, streak timeline and habit calendar on your home screen.',
    free: '1 widget (brain score)',
    pro: 'All 4 widgets',
    soon: true,
  ),
  PlanRow(
    icon: Icons.pause_circle_rounded,
    title: '10-second pause gate',
    help:
        'A calm breathing pause that appears when you reach your daily limit, with a 5-minute snooze.',
    free: null,
    pro: 'Included',
    soon: true,
  ),
  PlanRow(
    icon: Icons.tune_rounded,
    title: 'Limits for each app',
    help:
        'Set a different daily limit for TikTok, Instagram, YouTube and others.',
    free: 'One shared limit',
    pro: 'Per-app limits',
    soon: true,
  ),
  PlanRow(
    icon: Icons.groups_rounded,
    title: 'Accountability circles',
    help:
        'Private groups of 2 to 5 friends who see each other\'s streaks, not each other\'s apps.',
    free: null,
    pro: 'Included',
    soon: true,
  ),
  PlanRow(
    icon: Icons.cloud_sync_rounded,
    title: 'Account backup & sync',
    help:
        'Sign in with email to back up resolutions and check-ins and restore them on a new phone.',
    free: 'Included',
    pro: 'Included',
    soon: true,
  ),
];
