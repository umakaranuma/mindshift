import 'dart:math';

import 'models.dart';

/// Deterministic demo history so every analytics screen can be previewed
/// before Usage Access is granted. Never written to the database.
Map<String, DayUsage> buildSampleUsage({int days = 400}) {
  final rnd = Random(2027);
  final today = midnight(DateTime.now());
  final out = <String, DayUsage>{};
  const base = <String, double>{
    'com.zhiliaoapp.musically': 62,
    'com.instagram.android': 38,
    'com.google.android.youtube': 34,
    'com.facebook.katana': 16,
    'com.snapchat.android': 8,
    'com.whatsapp': 24,
    'com.android.chrome': 18,
    'com.spotify.music': 20,
    'org.telegram.messenger': 9,
  };
  const shortVid = {
    'com.zhiliaoapp.musically',
    'com.instagram.android',
    'com.google.android.youtube',
  };

  for (var i = days - 1; i >= 0; i--) {
    final day = addDays(today, -i);
    final weekend = day.weekday >= 6;
    // gentle improvement trend over the last ~90 days
    final trend = i > 90 ? 1.25 : 0.65 + (i / 90) * 0.6;
    final wave = 0.85 + 0.3 * sin(i / 5.0);
    final apps = <String, AppDay>{};
    var lateTotal = 0;
    for (final e in base.entries) {
      var mins = e.value * trend * wave * (0.7 + rnd.nextDouble() * 0.6);
      if (weekend) mins *= 1.3;
      if (day == today) mins *= 0.55; // day is still in progress
      final ms = (mins * 60000).round();
      if (ms < 60000) continue;
      final late = shortVid.contains(e.key)
          ? (ms * (0.05 + rnd.nextDouble() * 0.18)).round()
          : 0;
      lateTotal += late;
      apps[e.key] = AppDay(
        pkg: e.key,
        ms: ms,
        launches: 4 + rnd.nextInt(22),
        lateMs: late,
        scrolls: shortVid.contains(e.key)
            ? (mins * (3 + rnd.nextDouble() * 2)).round()
            : 0,
      );
    }
    final total = apps.values.fold<int>(0, (a, b) => a + b.ms);
    // hourly shape: morning bump, evening peak
    final shape = List<double>.generate(24, (h) {
      if (h < 6) return h < 2 ? 0.15 : 0.02;
      if (h < 9) return 0.5;
      if (h < 17) return 0.45;
      if (h < 21) return 1.0;
      return 0.8;
    });
    final sum = shape.fold<double>(0, (a, b) => a + b);
    final hourly = [for (final s in shape) (total * s / sum).round()];
    out[dateKey(day)] = DayUsage(
      date: dateKey(day),
      apps: apps,
      unlocks: 38 + rnd.nextInt(60) + (lateTotal > 0 ? 8 : 0),
      hourly: hourly,
    );
  }
  return out;
}
