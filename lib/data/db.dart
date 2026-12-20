import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'db.g.dart';

/// Per-day, per-app foreground time read from the phone (kept on-device only).
class UsageDays extends Table {
  TextColumn get date => text()(); // yyyy-MM-dd
  TextColumn get pkg => text()();
  IntColumn get fgMs => integer()();
  IntColumn get launches => integer().withDefault(const Constant(0))();
  IntColumn get lateMs => integer().withDefault(const Constant(0))();
  IntColumn get scrolls => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {date, pkg};
}

/// Per-day totals: unlock count + 24 hourly buckets (ms, comma separated).
class DayStats extends Table {
  TextColumn get date => text()();
  IntColumn get unlocks => integer().withDefault(const Constant(0))();
  IntColumn get totalMs => integer().withDefault(const Constant(0))();
  TextColumn get hourly => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {date};
}

class Resolutions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get emoji => text().withDefault(const Constant('🎯'))();
  TextColumn get target => text().withDefault(const Constant(''))();
  IntColumn get targetMinutes => integer().withDefault(const Constant(60))();
  TextColumn get cadence => text().withDefault(const Constant('daily'))();
  IntColumn get targetDays => integer().withDefault(const Constant(30))();
  TextColumn get distractors =>
      text().withDefault(const Constant(''))(); // csv of pkgs
  TextColumn get startDate => text()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
}

class CheckIns extends Table {
  IntColumn get resolutionId => integer()();
  TextColumn get date => text()();

  @override
  Set<Column> get primaryKey => {resolutionId, date};
}

class FocusSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get resolutionId => integer().nullable()();
  TextColumn get date => text()();
  IntColumn get minutes => integer()();
}

@DriftDatabase(
  tables: [UsageDays, DayStats, Resolutions, CheckIns, FocusSessions],
)
class AppDb extends _$AppDb {
  AppDb() : super(driftDatabase(name: 'mindshift'));
  AppDb.forTesting(super.e);

  @override
  int get schemaVersion => 1;

  // ----------------------------------------------------------------- usage
  Future<void> replaceDay({
    required String date,
    required int unlocks,
    required int totalMs,
    required String hourly,
    required List<UsageDaysCompanion> apps,
  }) async {
    await transaction(() async {
      await (delete(usageDays)..where((t) => t.date.equals(date))).go();
      await batch((b) => b.insertAll(usageDays, apps));
      await into(dayStats).insertOnConflictUpdate(
        DayStatsCompanion.insert(
          date: date,
          unlocks: Value(unlocks),
          totalMs: Value(totalMs),
          hourly: Value(hourly),
        ),
      );
    });
  }

  Future<void> setScrolls(String date, String pkg, int scrolls) async {
    await (update(usageDays)
          ..where((t) => t.date.equals(date) & t.pkg.equals(pkg)))
        .write(UsageDaysCompanion(scrolls: Value(scrolls)));
  }

  Future<List<UsageDay>> usageSince(String fromDate) => (select(
    usageDays,
  )..where((t) => t.date.isBiggerOrEqualValue(fromDate))).get();

  Future<List<DayStat>> statsSince(String fromDate) => (select(
    dayStats,
  )..where((t) => t.date.isBiggerOrEqualValue(fromDate))).get();

  Future<void> wipeUsage() async {
    await delete(usageDays).go();
    await delete(dayStats).go();
  }

  // ---------------------------------------------------------- resolutions
  Stream<List<Resolution>> watchResolutions() =>
      (select(resolutions)..where((t) => t.archived.equals(false))).watch();

  Stream<List<Resolution>> watchArchivedResolutions() =>
      (select(resolutions)..where((t) => t.archived.equals(true))).watch();

  Future<void> unarchiveResolution(int id) =>
      (update(resolutions)..where((t) => t.id.equals(id))).write(
        const ResolutionsCompanion(archived: Value(false)),
      );

  Future<int> addResolution(ResolutionsCompanion c) =>
      into(resolutions).insert(c);

  Future<void> updateResolution(int id, ResolutionsCompanion c) =>
      (update(resolutions)..where((t) => t.id.equals(id))).write(c);

  Future<void> archiveResolution(int id) =>
      (update(resolutions)..where((t) => t.id.equals(id))).write(
        const ResolutionsCompanion(archived: Value(true)),
      );

  Future<void> toggleCheckIn(int resolutionId, String date) async {
    final existing =
        await (select(checkIns)..where(
              (t) => t.resolutionId.equals(resolutionId) & t.date.equals(date),
            ))
            .getSingleOrNull();
    if (existing != null) {
      await (delete(checkIns)..where(
            (t) => t.resolutionId.equals(resolutionId) & t.date.equals(date),
          ))
          .go();
    } else {
      await into(checkIns).insert(
        CheckInsCompanion.insert(resolutionId: resolutionId, date: date),
      );
    }
  }

  Stream<List<CheckIn>> watchCheckIns() => select(checkIns).watch();

  Future<void> addFocus(int? resolutionId, String date, int minutes) =>
      into(focusSessions).insert(
        FocusSessionsCompanion.insert(
          resolutionId: Value(resolutionId),
          date: date,
          minutes: minutes,
        ),
      );

  Stream<List<FocusSession>> watchFocus() => select(focusSessions).watch();

  Future<void> wipeAll() async {
    await transaction(() async {
      for (final t in allTables) {
        await delete(t).go();
      }
    });
  }
}
