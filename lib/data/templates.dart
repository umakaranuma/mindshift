class ResolutionTemplate {
  const ResolutionTemplate({
    required this.title,
    required this.emoji,
    required this.target,
    required this.targetMinutes,
    required this.cadence,
    required this.targetDays,
    this.focus = 'Exam/Study',
  });
  final String title;
  final String emoji;
  final String target;
  final int targetMinutes;
  final String cadence; // daily | weekdays | weekly
  final int targetDays; // 30 or 90
  final String focus;
}

/// An editable resolution that has not been saved yet (used by the
/// onboarding plan builder and the add/edit sheet).
class ResolutionDraft {
  ResolutionDraft({
    this.id,
    required this.title,
    this.emoji = '🎯',
    this.target = '',
    this.targetMinutes = 60,
    this.cadence = 'daily',
    this.targetDays = 30,
    List<String>? distractors,
  }) : distractors = distractors ?? [];

  factory ResolutionDraft.fromTemplate(ResolutionTemplate t) => ResolutionDraft(
    title: t.title,
    emoji: t.emoji,
    target: t.target,
    targetMinutes: t.targetMinutes,
    cadence: t.cadence,
    targetDays: t.targetDays,
  );

  final int? id; // set when editing a saved resolution
  String title;
  String emoji;
  String target;
  int targetMinutes;
  String cadence;
  int targetDays;
  List<String> distractors;
}

/// 1-tap starters (BRD §2 – Resolution Planner).
const kTemplates = <ResolutionTemplate>[
  ResolutionTemplate(
    title: 'A/L Study Session',
    emoji: '📚',
    target: '2 hours of focused study',
    targetMinutes: 120,
    cadence: 'daily',
    targetDays: 90,
    focus: 'Exam/Study',
  ),
  ResolutionTemplate(
    title: 'Sleep by 10:30 PM',
    emoji: '🌙',
    target: 'Phone down before 10:30 PM',
    targetMinutes: 30,
    cadence: 'daily',
    targetDays: 30,
    focus: 'Sleep',
  ),
  ResolutionTemplate(
    title: 'Workout',
    emoji: '💪',
    target: '30 minutes of exercise',
    targetMinutes: 30,
    cadence: 'weekdays',
    targetDays: 30,
    focus: 'Fitness',
  ),
  ResolutionTemplate(
    title: 'Read a book',
    emoji: '📖',
    target: '20 pages or 30 minutes',
    targetMinutes: 30,
    cadence: 'daily',
    targetDays: 30,
    focus: 'Career',
  ),
  ResolutionTemplate(
    title: 'Learn a skill',
    emoji: '💻',
    target: '1 hour of practice',
    targetMinutes: 60,
    cadence: 'daily',
    targetDays: 90,
    focus: 'Career',
  ),
  ResolutionTemplate(
    title: 'Save mobile data',
    emoji: '💸',
    target: 'Stay inside the daily scroll budget',
    targetMinutes: 45,
    cadence: 'daily',
    targetDays: 30,
    focus: 'Money/Data',
  ),
];

const kEmojiChoices = [
  '📚',
  '🌙',
  '💪',
  '📖',
  '💻',
  '💸',
  '🧘',
  '🎯',
  '✍️',
  '🎸',
  '🏃',
  '🥗',
];
