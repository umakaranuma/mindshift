// TEMPORARY: seeds example content for Play Store screenshots.
// Only runs with --dart-define=STORE_DEMO=true. Not part of the shipped app.
import 'package:drift/drift.dart' show Value;

import '../data/db.dart';
import '../data/models.dart';
import '../state/app_state.dart';

const kStoreDemo = bool.fromEnvironment('STORE_DEMO');

Future<void> seedStoreDemo(AppState s) async {
  if (s.prefs.getBool('store_demo_done') ?? false) return;
  for (final r in await s.db.select(s.db.resolutions).get()) {
    await s.db.archiveResolution(r.id);
  }
  final now = midnight(DateTime.now());
  final items = <(String, String, String, int, int, List<int>)>[
    ('A/L Study Session', '📚', '2 hours of focused study', 120, 34, [0, 1, 2, 3, 4, 5, 6, 7, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33]),
    ('Sleep before 10:30 PM', '😴', 'Phone down by 10:30', 30, 26, [0, 1, 2, 3, 4, 5, 6, 8, 9, 10, 11, 12, 13, 15, 16, 17, 18, 19, 21, 22, 23, 24, 25]),
    ('Morning workout', '💪', '30 minute workout', 30, 19, [0, 1, 2, 3, 4, 6, 7, 8, 9, 10, 12, 13, 14, 15, 17, 18]),
  ];
  var n = 0;
  for (final it in items) {
    final id = await s.db.addResolution(
      ResolutionsCompanion.insert(
        title: it.$1,
        emoji: Value(it.$2),
        target: Value(it.$3),
        targetMinutes: Value(it.$4),
        targetDays: const Value(30),
        startDate: dateKey(addDays(now, -it.$5)),
      ),
    );
    for (final back in it.$6) {
      if (back == 0 && n == 2) continue; // leave one habit open today
      await s.db.toggleCheckIn(id, dateKey(addDays(now, -back)));
    }
    n++;
  }
  for (final (back, mins) in [(0, 25), (1, 50), (2, 25), (3, 75), (5, 50), (6, 25)]) {
    await s.db.addFocus(null, dateKey(addDays(now, -back)), mins);
  }
  await s.prefs.setBool('sample_mode', true);
  await s.prefs.setBool('pro_preview', true);
  await s.prefs.setInt('theme_mode', 1);
  await s.prefs.setBool('store_demo_done', true);
}
