// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'db.dart';

// ignore_for_file: type=lint
class $UsageDaysTable extends UsageDays
    with TableInfo<$UsageDaysTable, UsageDay> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsageDaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pkgMeta = const VerificationMeta('pkg');
  @override
  late final GeneratedColumn<String> pkg = GeneratedColumn<String>(
    'pkg',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fgMsMeta = const VerificationMeta('fgMs');
  @override
  late final GeneratedColumn<int> fgMs = GeneratedColumn<int>(
    'fg_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _launchesMeta = const VerificationMeta(
    'launches',
  );
  @override
  late final GeneratedColumn<int> launches = GeneratedColumn<int>(
    'launches',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lateMsMeta = const VerificationMeta('lateMs');
  @override
  late final GeneratedColumn<int> lateMs = GeneratedColumn<int>(
    'late_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _scrollsMeta = const VerificationMeta(
    'scrolls',
  );
  @override
  late final GeneratedColumn<int> scrolls = GeneratedColumn<int>(
    'scrolls',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    date,
    pkg,
    fgMs,
    launches,
    lateMs,
    scrolls,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'usage_days';
  @override
  VerificationContext validateIntegrity(
    Insertable<UsageDay> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('pkg')) {
      context.handle(
        _pkgMeta,
        pkg.isAcceptableOrUnknown(data['pkg']!, _pkgMeta),
      );
    } else if (isInserting) {
      context.missing(_pkgMeta);
    }
    if (data.containsKey('fg_ms')) {
      context.handle(
        _fgMsMeta,
        fgMs.isAcceptableOrUnknown(data['fg_ms']!, _fgMsMeta),
      );
    } else if (isInserting) {
      context.missing(_fgMsMeta);
    }
    if (data.containsKey('launches')) {
      context.handle(
        _launchesMeta,
        launches.isAcceptableOrUnknown(data['launches']!, _launchesMeta),
      );
    }
    if (data.containsKey('late_ms')) {
      context.handle(
        _lateMsMeta,
        lateMs.isAcceptableOrUnknown(data['late_ms']!, _lateMsMeta),
      );
    }
    if (data.containsKey('scrolls')) {
      context.handle(
        _scrollsMeta,
        scrolls.isAcceptableOrUnknown(data['scrolls']!, _scrollsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {date, pkg};
  @override
  UsageDay map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UsageDay(
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      pkg: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pkg'],
      )!,
      fgMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fg_ms'],
      )!,
      launches: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}launches'],
      )!,
      lateMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}late_ms'],
      )!,
      scrolls: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}scrolls'],
      )!,
    );
  }

  @override
  $UsageDaysTable createAlias(String alias) {
    return $UsageDaysTable(attachedDatabase, alias);
  }
}

class UsageDay extends DataClass implements Insertable<UsageDay> {
  final String date;
  final String pkg;
  final int fgMs;
  final int launches;
  final int lateMs;
  final int scrolls;
  const UsageDay({
    required this.date,
    required this.pkg,
    required this.fgMs,
    required this.launches,
    required this.lateMs,
    required this.scrolls,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date'] = Variable<String>(date);
    map['pkg'] = Variable<String>(pkg);
    map['fg_ms'] = Variable<int>(fgMs);
    map['launches'] = Variable<int>(launches);
    map['late_ms'] = Variable<int>(lateMs);
    map['scrolls'] = Variable<int>(scrolls);
    return map;
  }

  UsageDaysCompanion toCompanion(bool nullToAbsent) {
    return UsageDaysCompanion(
      date: Value(date),
      pkg: Value(pkg),
      fgMs: Value(fgMs),
      launches: Value(launches),
      lateMs: Value(lateMs),
      scrolls: Value(scrolls),
    );
  }

  factory UsageDay.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UsageDay(
      date: serializer.fromJson<String>(json['date']),
      pkg: serializer.fromJson<String>(json['pkg']),
      fgMs: serializer.fromJson<int>(json['fgMs']),
      launches: serializer.fromJson<int>(json['launches']),
      lateMs: serializer.fromJson<int>(json['lateMs']),
      scrolls: serializer.fromJson<int>(json['scrolls']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'date': serializer.toJson<String>(date),
      'pkg': serializer.toJson<String>(pkg),
      'fgMs': serializer.toJson<int>(fgMs),
      'launches': serializer.toJson<int>(launches),
      'lateMs': serializer.toJson<int>(lateMs),
      'scrolls': serializer.toJson<int>(scrolls),
    };
  }

  UsageDay copyWith({
    String? date,
    String? pkg,
    int? fgMs,
    int? launches,
    int? lateMs,
    int? scrolls,
  }) => UsageDay(
    date: date ?? this.date,
    pkg: pkg ?? this.pkg,
    fgMs: fgMs ?? this.fgMs,
    launches: launches ?? this.launches,
    lateMs: lateMs ?? this.lateMs,
    scrolls: scrolls ?? this.scrolls,
  );
  UsageDay copyWithCompanion(UsageDaysCompanion data) {
    return UsageDay(
      date: data.date.present ? data.date.value : this.date,
      pkg: data.pkg.present ? data.pkg.value : this.pkg,
      fgMs: data.fgMs.present ? data.fgMs.value : this.fgMs,
      launches: data.launches.present ? data.launches.value : this.launches,
      lateMs: data.lateMs.present ? data.lateMs.value : this.lateMs,
      scrolls: data.scrolls.present ? data.scrolls.value : this.scrolls,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UsageDay(')
          ..write('date: $date, ')
          ..write('pkg: $pkg, ')
          ..write('fgMs: $fgMs, ')
          ..write('launches: $launches, ')
          ..write('lateMs: $lateMs, ')
          ..write('scrolls: $scrolls')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(date, pkg, fgMs, launches, lateMs, scrolls);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UsageDay &&
          other.date == this.date &&
          other.pkg == this.pkg &&
          other.fgMs == this.fgMs &&
          other.launches == this.launches &&
          other.lateMs == this.lateMs &&
          other.scrolls == this.scrolls);
}

class UsageDaysCompanion extends UpdateCompanion<UsageDay> {
  final Value<String> date;
  final Value<String> pkg;
  final Value<int> fgMs;
  final Value<int> launches;
  final Value<int> lateMs;
  final Value<int> scrolls;
  final Value<int> rowid;
  const UsageDaysCompanion({
    this.date = const Value.absent(),
    this.pkg = const Value.absent(),
    this.fgMs = const Value.absent(),
    this.launches = const Value.absent(),
    this.lateMs = const Value.absent(),
    this.scrolls = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UsageDaysCompanion.insert({
    required String date,
    required String pkg,
    required int fgMs,
    this.launches = const Value.absent(),
    this.lateMs = const Value.absent(),
    this.scrolls = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : date = Value(date),
       pkg = Value(pkg),
       fgMs = Value(fgMs);
  static Insertable<UsageDay> custom({
    Expression<String>? date,
    Expression<String>? pkg,
    Expression<int>? fgMs,
    Expression<int>? launches,
    Expression<int>? lateMs,
    Expression<int>? scrolls,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (date != null) 'date': date,
      if (pkg != null) 'pkg': pkg,
      if (fgMs != null) 'fg_ms': fgMs,
      if (launches != null) 'launches': launches,
      if (lateMs != null) 'late_ms': lateMs,
      if (scrolls != null) 'scrolls': scrolls,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UsageDaysCompanion copyWith({
    Value<String>? date,
    Value<String>? pkg,
    Value<int>? fgMs,
    Value<int>? launches,
    Value<int>? lateMs,
    Value<int>? scrolls,
    Value<int>? rowid,
  }) {
    return UsageDaysCompanion(
      date: date ?? this.date,
      pkg: pkg ?? this.pkg,
      fgMs: fgMs ?? this.fgMs,
      launches: launches ?? this.launches,
      lateMs: lateMs ?? this.lateMs,
      scrolls: scrolls ?? this.scrolls,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (pkg.present) {
      map['pkg'] = Variable<String>(pkg.value);
    }
    if (fgMs.present) {
      map['fg_ms'] = Variable<int>(fgMs.value);
    }
    if (launches.present) {
      map['launches'] = Variable<int>(launches.value);
    }
    if (lateMs.present) {
      map['late_ms'] = Variable<int>(lateMs.value);
    }
    if (scrolls.present) {
      map['scrolls'] = Variable<int>(scrolls.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsageDaysCompanion(')
          ..write('date: $date, ')
          ..write('pkg: $pkg, ')
          ..write('fgMs: $fgMs, ')
          ..write('launches: $launches, ')
          ..write('lateMs: $lateMs, ')
          ..write('scrolls: $scrolls, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DayStatsTable extends DayStats with TableInfo<$DayStatsTable, DayStat> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DayStatsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unlocksMeta = const VerificationMeta(
    'unlocks',
  );
  @override
  late final GeneratedColumn<int> unlocks = GeneratedColumn<int>(
    'unlocks',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalMsMeta = const VerificationMeta(
    'totalMs',
  );
  @override
  late final GeneratedColumn<int> totalMs = GeneratedColumn<int>(
    'total_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _hourlyMeta = const VerificationMeta('hourly');
  @override
  late final GeneratedColumn<String> hourly = GeneratedColumn<String>(
    'hourly',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [date, unlocks, totalMs, hourly];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'day_stats';
  @override
  VerificationContext validateIntegrity(
    Insertable<DayStat> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('unlocks')) {
      context.handle(
        _unlocksMeta,
        unlocks.isAcceptableOrUnknown(data['unlocks']!, _unlocksMeta),
      );
    }
    if (data.containsKey('total_ms')) {
      context.handle(
        _totalMsMeta,
        totalMs.isAcceptableOrUnknown(data['total_ms']!, _totalMsMeta),
      );
    }
    if (data.containsKey('hourly')) {
      context.handle(
        _hourlyMeta,
        hourly.isAcceptableOrUnknown(data['hourly']!, _hourlyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {date};
  @override
  DayStat map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DayStat(
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      unlocks: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unlocks'],
      )!,
      totalMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_ms'],
      )!,
      hourly: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hourly'],
      )!,
    );
  }

  @override
  $DayStatsTable createAlias(String alias) {
    return $DayStatsTable(attachedDatabase, alias);
  }
}

class DayStat extends DataClass implements Insertable<DayStat> {
  final String date;
  final int unlocks;
  final int totalMs;
  final String hourly;
  const DayStat({
    required this.date,
    required this.unlocks,
    required this.totalMs,
    required this.hourly,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date'] = Variable<String>(date);
    map['unlocks'] = Variable<int>(unlocks);
    map['total_ms'] = Variable<int>(totalMs);
    map['hourly'] = Variable<String>(hourly);
    return map;
  }

  DayStatsCompanion toCompanion(bool nullToAbsent) {
    return DayStatsCompanion(
      date: Value(date),
      unlocks: Value(unlocks),
      totalMs: Value(totalMs),
      hourly: Value(hourly),
    );
  }

  factory DayStat.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DayStat(
      date: serializer.fromJson<String>(json['date']),
      unlocks: serializer.fromJson<int>(json['unlocks']),
      totalMs: serializer.fromJson<int>(json['totalMs']),
      hourly: serializer.fromJson<String>(json['hourly']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'date': serializer.toJson<String>(date),
      'unlocks': serializer.toJson<int>(unlocks),
      'totalMs': serializer.toJson<int>(totalMs),
      'hourly': serializer.toJson<String>(hourly),
    };
  }

  DayStat copyWith({
    String? date,
    int? unlocks,
    int? totalMs,
    String? hourly,
  }) => DayStat(
    date: date ?? this.date,
    unlocks: unlocks ?? this.unlocks,
    totalMs: totalMs ?? this.totalMs,
    hourly: hourly ?? this.hourly,
  );
  DayStat copyWithCompanion(DayStatsCompanion data) {
    return DayStat(
      date: data.date.present ? data.date.value : this.date,
      unlocks: data.unlocks.present ? data.unlocks.value : this.unlocks,
      totalMs: data.totalMs.present ? data.totalMs.value : this.totalMs,
      hourly: data.hourly.present ? data.hourly.value : this.hourly,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DayStat(')
          ..write('date: $date, ')
          ..write('unlocks: $unlocks, ')
          ..write('totalMs: $totalMs, ')
          ..write('hourly: $hourly')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(date, unlocks, totalMs, hourly);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DayStat &&
          other.date == this.date &&
          other.unlocks == this.unlocks &&
          other.totalMs == this.totalMs &&
          other.hourly == this.hourly);
}

class DayStatsCompanion extends UpdateCompanion<DayStat> {
  final Value<String> date;
  final Value<int> unlocks;
  final Value<int> totalMs;
  final Value<String> hourly;
  final Value<int> rowid;
  const DayStatsCompanion({
    this.date = const Value.absent(),
    this.unlocks = const Value.absent(),
    this.totalMs = const Value.absent(),
    this.hourly = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DayStatsCompanion.insert({
    required String date,
    this.unlocks = const Value.absent(),
    this.totalMs = const Value.absent(),
    this.hourly = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : date = Value(date);
  static Insertable<DayStat> custom({
    Expression<String>? date,
    Expression<int>? unlocks,
    Expression<int>? totalMs,
    Expression<String>? hourly,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (date != null) 'date': date,
      if (unlocks != null) 'unlocks': unlocks,
      if (totalMs != null) 'total_ms': totalMs,
      if (hourly != null) 'hourly': hourly,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DayStatsCompanion copyWith({
    Value<String>? date,
    Value<int>? unlocks,
    Value<int>? totalMs,
    Value<String>? hourly,
    Value<int>? rowid,
  }) {
    return DayStatsCompanion(
      date: date ?? this.date,
      unlocks: unlocks ?? this.unlocks,
      totalMs: totalMs ?? this.totalMs,
      hourly: hourly ?? this.hourly,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (unlocks.present) {
      map['unlocks'] = Variable<int>(unlocks.value);
    }
    if (totalMs.present) {
      map['total_ms'] = Variable<int>(totalMs.value);
    }
    if (hourly.present) {
      map['hourly'] = Variable<String>(hourly.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DayStatsCompanion(')
          ..write('date: $date, ')
          ..write('unlocks: $unlocks, ')
          ..write('totalMs: $totalMs, ')
          ..write('hourly: $hourly, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ResolutionsTable extends Resolutions
    with TableInfo<$ResolutionsTable, Resolution> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ResolutionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emojiMeta = const VerificationMeta('emoji');
  @override
  late final GeneratedColumn<String> emoji = GeneratedColumn<String>(
    'emoji',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('🎯'),
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<String> target = GeneratedColumn<String>(
    'target',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _targetMinutesMeta = const VerificationMeta(
    'targetMinutes',
  );
  @override
  late final GeneratedColumn<int> targetMinutes = GeneratedColumn<int>(
    'target_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(60),
  );
  static const VerificationMeta _cadenceMeta = const VerificationMeta(
    'cadence',
  );
  @override
  late final GeneratedColumn<String> cadence = GeneratedColumn<String>(
    'cadence',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('daily'),
  );
  static const VerificationMeta _targetDaysMeta = const VerificationMeta(
    'targetDays',
  );
  @override
  late final GeneratedColumn<int> targetDays = GeneratedColumn<int>(
    'target_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(30),
  );
  static const VerificationMeta _distractorsMeta = const VerificationMeta(
    'distractors',
  );
  @override
  late final GeneratedColumn<String> distractors = GeneratedColumn<String>(
    'distractors',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    emoji,
    target,
    targetMinutes,
    cadence,
    targetDays,
    distractors,
    startDate,
    archived,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'resolutions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Resolution> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('emoji')) {
      context.handle(
        _emojiMeta,
        emoji.isAcceptableOrUnknown(data['emoji']!, _emojiMeta),
      );
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    }
    if (data.containsKey('target_minutes')) {
      context.handle(
        _targetMinutesMeta,
        targetMinutes.isAcceptableOrUnknown(
          data['target_minutes']!,
          _targetMinutesMeta,
        ),
      );
    }
    if (data.containsKey('cadence')) {
      context.handle(
        _cadenceMeta,
        cadence.isAcceptableOrUnknown(data['cadence']!, _cadenceMeta),
      );
    }
    if (data.containsKey('target_days')) {
      context.handle(
        _targetDaysMeta,
        targetDays.isAcceptableOrUnknown(data['target_days']!, _targetDaysMeta),
      );
    }
    if (data.containsKey('distractors')) {
      context.handle(
        _distractorsMeta,
        distractors.isAcceptableOrUnknown(
          data['distractors']!,
          _distractorsMeta,
        ),
      );
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Resolution map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Resolution(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      emoji: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}emoji'],
      )!,
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target'],
      )!,
      targetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_minutes'],
      )!,
      cadence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cadence'],
      )!,
      targetDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_days'],
      )!,
      distractors: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}distractors'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_date'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
    );
  }

  @override
  $ResolutionsTable createAlias(String alias) {
    return $ResolutionsTable(attachedDatabase, alias);
  }
}

class Resolution extends DataClass implements Insertable<Resolution> {
  final int id;
  final String title;
  final String emoji;
  final String target;
  final int targetMinutes;
  final String cadence;
  final int targetDays;
  final String distractors;
  final String startDate;
  final bool archived;
  const Resolution({
    required this.id,
    required this.title,
    required this.emoji,
    required this.target,
    required this.targetMinutes,
    required this.cadence,
    required this.targetDays,
    required this.distractors,
    required this.startDate,
    required this.archived,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['emoji'] = Variable<String>(emoji);
    map['target'] = Variable<String>(target);
    map['target_minutes'] = Variable<int>(targetMinutes);
    map['cadence'] = Variable<String>(cadence);
    map['target_days'] = Variable<int>(targetDays);
    map['distractors'] = Variable<String>(distractors);
    map['start_date'] = Variable<String>(startDate);
    map['archived'] = Variable<bool>(archived);
    return map;
  }

  ResolutionsCompanion toCompanion(bool nullToAbsent) {
    return ResolutionsCompanion(
      id: Value(id),
      title: Value(title),
      emoji: Value(emoji),
      target: Value(target),
      targetMinutes: Value(targetMinutes),
      cadence: Value(cadence),
      targetDays: Value(targetDays),
      distractors: Value(distractors),
      startDate: Value(startDate),
      archived: Value(archived),
    );
  }

  factory Resolution.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Resolution(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      emoji: serializer.fromJson<String>(json['emoji']),
      target: serializer.fromJson<String>(json['target']),
      targetMinutes: serializer.fromJson<int>(json['targetMinutes']),
      cadence: serializer.fromJson<String>(json['cadence']),
      targetDays: serializer.fromJson<int>(json['targetDays']),
      distractors: serializer.fromJson<String>(json['distractors']),
      startDate: serializer.fromJson<String>(json['startDate']),
      archived: serializer.fromJson<bool>(json['archived']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'emoji': serializer.toJson<String>(emoji),
      'target': serializer.toJson<String>(target),
      'targetMinutes': serializer.toJson<int>(targetMinutes),
      'cadence': serializer.toJson<String>(cadence),
      'targetDays': serializer.toJson<int>(targetDays),
      'distractors': serializer.toJson<String>(distractors),
      'startDate': serializer.toJson<String>(startDate),
      'archived': serializer.toJson<bool>(archived),
    };
  }

  Resolution copyWith({
    int? id,
    String? title,
    String? emoji,
    String? target,
    int? targetMinutes,
    String? cadence,
    int? targetDays,
    String? distractors,
    String? startDate,
    bool? archived,
  }) => Resolution(
    id: id ?? this.id,
    title: title ?? this.title,
    emoji: emoji ?? this.emoji,
    target: target ?? this.target,
    targetMinutes: targetMinutes ?? this.targetMinutes,
    cadence: cadence ?? this.cadence,
    targetDays: targetDays ?? this.targetDays,
    distractors: distractors ?? this.distractors,
    startDate: startDate ?? this.startDate,
    archived: archived ?? this.archived,
  );
  Resolution copyWithCompanion(ResolutionsCompanion data) {
    return Resolution(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      emoji: data.emoji.present ? data.emoji.value : this.emoji,
      target: data.target.present ? data.target.value : this.target,
      targetMinutes: data.targetMinutes.present
          ? data.targetMinutes.value
          : this.targetMinutes,
      cadence: data.cadence.present ? data.cadence.value : this.cadence,
      targetDays: data.targetDays.present
          ? data.targetDays.value
          : this.targetDays,
      distractors: data.distractors.present
          ? data.distractors.value
          : this.distractors,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      archived: data.archived.present ? data.archived.value : this.archived,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Resolution(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('emoji: $emoji, ')
          ..write('target: $target, ')
          ..write('targetMinutes: $targetMinutes, ')
          ..write('cadence: $cadence, ')
          ..write('targetDays: $targetDays, ')
          ..write('distractors: $distractors, ')
          ..write('startDate: $startDate, ')
          ..write('archived: $archived')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    emoji,
    target,
    targetMinutes,
    cadence,
    targetDays,
    distractors,
    startDate,
    archived,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Resolution &&
          other.id == this.id &&
          other.title == this.title &&
          other.emoji == this.emoji &&
          other.target == this.target &&
          other.targetMinutes == this.targetMinutes &&
          other.cadence == this.cadence &&
          other.targetDays == this.targetDays &&
          other.distractors == this.distractors &&
          other.startDate == this.startDate &&
          other.archived == this.archived);
}

class ResolutionsCompanion extends UpdateCompanion<Resolution> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> emoji;
  final Value<String> target;
  final Value<int> targetMinutes;
  final Value<String> cadence;
  final Value<int> targetDays;
  final Value<String> distractors;
  final Value<String> startDate;
  final Value<bool> archived;
  const ResolutionsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.emoji = const Value.absent(),
    this.target = const Value.absent(),
    this.targetMinutes = const Value.absent(),
    this.cadence = const Value.absent(),
    this.targetDays = const Value.absent(),
    this.distractors = const Value.absent(),
    this.startDate = const Value.absent(),
    this.archived = const Value.absent(),
  });
  ResolutionsCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    this.emoji = const Value.absent(),
    this.target = const Value.absent(),
    this.targetMinutes = const Value.absent(),
    this.cadence = const Value.absent(),
    this.targetDays = const Value.absent(),
    this.distractors = const Value.absent(),
    required String startDate,
    this.archived = const Value.absent(),
  }) : title = Value(title),
       startDate = Value(startDate);
  static Insertable<Resolution> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? emoji,
    Expression<String>? target,
    Expression<int>? targetMinutes,
    Expression<String>? cadence,
    Expression<int>? targetDays,
    Expression<String>? distractors,
    Expression<String>? startDate,
    Expression<bool>? archived,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (emoji != null) 'emoji': emoji,
      if (target != null) 'target': target,
      if (targetMinutes != null) 'target_minutes': targetMinutes,
      if (cadence != null) 'cadence': cadence,
      if (targetDays != null) 'target_days': targetDays,
      if (distractors != null) 'distractors': distractors,
      if (startDate != null) 'start_date': startDate,
      if (archived != null) 'archived': archived,
    });
  }

  ResolutionsCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String>? emoji,
    Value<String>? target,
    Value<int>? targetMinutes,
    Value<String>? cadence,
    Value<int>? targetDays,
    Value<String>? distractors,
    Value<String>? startDate,
    Value<bool>? archived,
  }) {
    return ResolutionsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      emoji: emoji ?? this.emoji,
      target: target ?? this.target,
      targetMinutes: targetMinutes ?? this.targetMinutes,
      cadence: cadence ?? this.cadence,
      targetDays: targetDays ?? this.targetDays,
      distractors: distractors ?? this.distractors,
      startDate: startDate ?? this.startDate,
      archived: archived ?? this.archived,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (emoji.present) {
      map['emoji'] = Variable<String>(emoji.value);
    }
    if (target.present) {
      map['target'] = Variable<String>(target.value);
    }
    if (targetMinutes.present) {
      map['target_minutes'] = Variable<int>(targetMinutes.value);
    }
    if (cadence.present) {
      map['cadence'] = Variable<String>(cadence.value);
    }
    if (targetDays.present) {
      map['target_days'] = Variable<int>(targetDays.value);
    }
    if (distractors.present) {
      map['distractors'] = Variable<String>(distractors.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ResolutionsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('emoji: $emoji, ')
          ..write('target: $target, ')
          ..write('targetMinutes: $targetMinutes, ')
          ..write('cadence: $cadence, ')
          ..write('targetDays: $targetDays, ')
          ..write('distractors: $distractors, ')
          ..write('startDate: $startDate, ')
          ..write('archived: $archived')
          ..write(')'))
        .toString();
  }
}

class $CheckInsTable extends CheckIns with TableInfo<$CheckInsTable, CheckIn> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CheckInsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _resolutionIdMeta = const VerificationMeta(
    'resolutionId',
  );
  @override
  late final GeneratedColumn<int> resolutionId = GeneratedColumn<int>(
    'resolution_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [resolutionId, date];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'check_ins';
  @override
  VerificationContext validateIntegrity(
    Insertable<CheckIn> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('resolution_id')) {
      context.handle(
        _resolutionIdMeta,
        resolutionId.isAcceptableOrUnknown(
          data['resolution_id']!,
          _resolutionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_resolutionIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {resolutionId, date};
  @override
  CheckIn map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CheckIn(
      resolutionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}resolution_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
    );
  }

  @override
  $CheckInsTable createAlias(String alias) {
    return $CheckInsTable(attachedDatabase, alias);
  }
}

class CheckIn extends DataClass implements Insertable<CheckIn> {
  final int resolutionId;
  final String date;
  const CheckIn({required this.resolutionId, required this.date});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['resolution_id'] = Variable<int>(resolutionId);
    map['date'] = Variable<String>(date);
    return map;
  }

  CheckInsCompanion toCompanion(bool nullToAbsent) {
    return CheckInsCompanion(
      resolutionId: Value(resolutionId),
      date: Value(date),
    );
  }

  factory CheckIn.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CheckIn(
      resolutionId: serializer.fromJson<int>(json['resolutionId']),
      date: serializer.fromJson<String>(json['date']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'resolutionId': serializer.toJson<int>(resolutionId),
      'date': serializer.toJson<String>(date),
    };
  }

  CheckIn copyWith({int? resolutionId, String? date}) => CheckIn(
    resolutionId: resolutionId ?? this.resolutionId,
    date: date ?? this.date,
  );
  CheckIn copyWithCompanion(CheckInsCompanion data) {
    return CheckIn(
      resolutionId: data.resolutionId.present
          ? data.resolutionId.value
          : this.resolutionId,
      date: data.date.present ? data.date.value : this.date,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CheckIn(')
          ..write('resolutionId: $resolutionId, ')
          ..write('date: $date')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(resolutionId, date);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CheckIn &&
          other.resolutionId == this.resolutionId &&
          other.date == this.date);
}

class CheckInsCompanion extends UpdateCompanion<CheckIn> {
  final Value<int> resolutionId;
  final Value<String> date;
  final Value<int> rowid;
  const CheckInsCompanion({
    this.resolutionId = const Value.absent(),
    this.date = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CheckInsCompanion.insert({
    required int resolutionId,
    required String date,
    this.rowid = const Value.absent(),
  }) : resolutionId = Value(resolutionId),
       date = Value(date);
  static Insertable<CheckIn> custom({
    Expression<int>? resolutionId,
    Expression<String>? date,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (resolutionId != null) 'resolution_id': resolutionId,
      if (date != null) 'date': date,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CheckInsCompanion copyWith({
    Value<int>? resolutionId,
    Value<String>? date,
    Value<int>? rowid,
  }) {
    return CheckInsCompanion(
      resolutionId: resolutionId ?? this.resolutionId,
      date: date ?? this.date,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (resolutionId.present) {
      map['resolution_id'] = Variable<int>(resolutionId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CheckInsCompanion(')
          ..write('resolutionId: $resolutionId, ')
          ..write('date: $date, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FocusSessionsTable extends FocusSessions
    with TableInfo<$FocusSessionsTable, FocusSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FocusSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _resolutionIdMeta = const VerificationMeta(
    'resolutionId',
  );
  @override
  late final GeneratedColumn<int> resolutionId = GeneratedColumn<int>(
    'resolution_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minutesMeta = const VerificationMeta(
    'minutes',
  );
  @override
  late final GeneratedColumn<int> minutes = GeneratedColumn<int>(
    'minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, resolutionId, date, minutes];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'focus_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<FocusSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('resolution_id')) {
      context.handle(
        _resolutionIdMeta,
        resolutionId.isAcceptableOrUnknown(
          data['resolution_id']!,
          _resolutionIdMeta,
        ),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('minutes')) {
      context.handle(
        _minutesMeta,
        minutes.isAcceptableOrUnknown(data['minutes']!, _minutesMeta),
      );
    } else if (isInserting) {
      context.missing(_minutesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FocusSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FocusSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      resolutionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}resolution_id'],
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      minutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minutes'],
      )!,
    );
  }

  @override
  $FocusSessionsTable createAlias(String alias) {
    return $FocusSessionsTable(attachedDatabase, alias);
  }
}

class FocusSession extends DataClass implements Insertable<FocusSession> {
  final int id;
  final int? resolutionId;
  final String date;
  final int minutes;
  const FocusSession({
    required this.id,
    this.resolutionId,
    required this.date,
    required this.minutes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || resolutionId != null) {
      map['resolution_id'] = Variable<int>(resolutionId);
    }
    map['date'] = Variable<String>(date);
    map['minutes'] = Variable<int>(minutes);
    return map;
  }

  FocusSessionsCompanion toCompanion(bool nullToAbsent) {
    return FocusSessionsCompanion(
      id: Value(id),
      resolutionId: resolutionId == null && nullToAbsent
          ? const Value.absent()
          : Value(resolutionId),
      date: Value(date),
      minutes: Value(minutes),
    );
  }

  factory FocusSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FocusSession(
      id: serializer.fromJson<int>(json['id']),
      resolutionId: serializer.fromJson<int?>(json['resolutionId']),
      date: serializer.fromJson<String>(json['date']),
      minutes: serializer.fromJson<int>(json['minutes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'resolutionId': serializer.toJson<int?>(resolutionId),
      'date': serializer.toJson<String>(date),
      'minutes': serializer.toJson<int>(minutes),
    };
  }

  FocusSession copyWith({
    int? id,
    Value<int?> resolutionId = const Value.absent(),
    String? date,
    int? minutes,
  }) => FocusSession(
    id: id ?? this.id,
    resolutionId: resolutionId.present ? resolutionId.value : this.resolutionId,
    date: date ?? this.date,
    minutes: minutes ?? this.minutes,
  );
  FocusSession copyWithCompanion(FocusSessionsCompanion data) {
    return FocusSession(
      id: data.id.present ? data.id.value : this.id,
      resolutionId: data.resolutionId.present
          ? data.resolutionId.value
          : this.resolutionId,
      date: data.date.present ? data.date.value : this.date,
      minutes: data.minutes.present ? data.minutes.value : this.minutes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FocusSession(')
          ..write('id: $id, ')
          ..write('resolutionId: $resolutionId, ')
          ..write('date: $date, ')
          ..write('minutes: $minutes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, resolutionId, date, minutes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FocusSession &&
          other.id == this.id &&
          other.resolutionId == this.resolutionId &&
          other.date == this.date &&
          other.minutes == this.minutes);
}

class FocusSessionsCompanion extends UpdateCompanion<FocusSession> {
  final Value<int> id;
  final Value<int?> resolutionId;
  final Value<String> date;
  final Value<int> minutes;
  const FocusSessionsCompanion({
    this.id = const Value.absent(),
    this.resolutionId = const Value.absent(),
    this.date = const Value.absent(),
    this.minutes = const Value.absent(),
  });
  FocusSessionsCompanion.insert({
    this.id = const Value.absent(),
    this.resolutionId = const Value.absent(),
    required String date,
    required int minutes,
  }) : date = Value(date),
       minutes = Value(minutes);
  static Insertable<FocusSession> custom({
    Expression<int>? id,
    Expression<int>? resolutionId,
    Expression<String>? date,
    Expression<int>? minutes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (resolutionId != null) 'resolution_id': resolutionId,
      if (date != null) 'date': date,
      if (minutes != null) 'minutes': minutes,
    });
  }

  FocusSessionsCompanion copyWith({
    Value<int>? id,
    Value<int?>? resolutionId,
    Value<String>? date,
    Value<int>? minutes,
  }) {
    return FocusSessionsCompanion(
      id: id ?? this.id,
      resolutionId: resolutionId ?? this.resolutionId,
      date: date ?? this.date,
      minutes: minutes ?? this.minutes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (resolutionId.present) {
      map['resolution_id'] = Variable<int>(resolutionId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (minutes.present) {
      map['minutes'] = Variable<int>(minutes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FocusSessionsCompanion(')
          ..write('id: $id, ')
          ..write('resolutionId: $resolutionId, ')
          ..write('date: $date, ')
          ..write('minutes: $minutes')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDb extends GeneratedDatabase {
  _$AppDb(QueryExecutor e) : super(e);
  $AppDbManager get managers => $AppDbManager(this);
  late final $UsageDaysTable usageDays = $UsageDaysTable(this);
  late final $DayStatsTable dayStats = $DayStatsTable(this);
  late final $ResolutionsTable resolutions = $ResolutionsTable(this);
  late final $CheckInsTable checkIns = $CheckInsTable(this);
  late final $FocusSessionsTable focusSessions = $FocusSessionsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    usageDays,
    dayStats,
    resolutions,
    checkIns,
    focusSessions,
  ];
}

typedef $$UsageDaysTableCreateCompanionBuilder =
    UsageDaysCompanion Function({
      required String date,
      required String pkg,
      required int fgMs,
      Value<int> launches,
      Value<int> lateMs,
      Value<int> scrolls,
      Value<int> rowid,
    });
typedef $$UsageDaysTableUpdateCompanionBuilder =
    UsageDaysCompanion Function({
      Value<String> date,
      Value<String> pkg,
      Value<int> fgMs,
      Value<int> launches,
      Value<int> lateMs,
      Value<int> scrolls,
      Value<int> rowid,
    });

class $$UsageDaysTableFilterComposer
    extends Composer<_$AppDb, $UsageDaysTable> {
  $$UsageDaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pkg => $composableBuilder(
    column: $table.pkg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fgMs => $composableBuilder(
    column: $table.fgMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get launches => $composableBuilder(
    column: $table.launches,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lateMs => $composableBuilder(
    column: $table.lateMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scrolls => $composableBuilder(
    column: $table.scrolls,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UsageDaysTableOrderingComposer
    extends Composer<_$AppDb, $UsageDaysTable> {
  $$UsageDaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pkg => $composableBuilder(
    column: $table.pkg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fgMs => $composableBuilder(
    column: $table.fgMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get launches => $composableBuilder(
    column: $table.launches,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lateMs => $composableBuilder(
    column: $table.lateMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scrolls => $composableBuilder(
    column: $table.scrolls,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsageDaysTableAnnotationComposer
    extends Composer<_$AppDb, $UsageDaysTable> {
  $$UsageDaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get pkg =>
      $composableBuilder(column: $table.pkg, builder: (column) => column);

  GeneratedColumn<int> get fgMs =>
      $composableBuilder(column: $table.fgMs, builder: (column) => column);

  GeneratedColumn<int> get launches =>
      $composableBuilder(column: $table.launches, builder: (column) => column);

  GeneratedColumn<int> get lateMs =>
      $composableBuilder(column: $table.lateMs, builder: (column) => column);

  GeneratedColumn<int> get scrolls =>
      $composableBuilder(column: $table.scrolls, builder: (column) => column);
}

class $$UsageDaysTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $UsageDaysTable,
          UsageDay,
          $$UsageDaysTableFilterComposer,
          $$UsageDaysTableOrderingComposer,
          $$UsageDaysTableAnnotationComposer,
          $$UsageDaysTableCreateCompanionBuilder,
          $$UsageDaysTableUpdateCompanionBuilder,
          (UsageDay, BaseReferences<_$AppDb, $UsageDaysTable, UsageDay>),
          UsageDay,
          PrefetchHooks Function()
        > {
  $$UsageDaysTableTableManager(_$AppDb db, $UsageDaysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsageDaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsageDaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsageDaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> date = const Value.absent(),
                Value<String> pkg = const Value.absent(),
                Value<int> fgMs = const Value.absent(),
                Value<int> launches = const Value.absent(),
                Value<int> lateMs = const Value.absent(),
                Value<int> scrolls = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsageDaysCompanion(
                date: date,
                pkg: pkg,
                fgMs: fgMs,
                launches: launches,
                lateMs: lateMs,
                scrolls: scrolls,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String date,
                required String pkg,
                required int fgMs,
                Value<int> launches = const Value.absent(),
                Value<int> lateMs = const Value.absent(),
                Value<int> scrolls = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsageDaysCompanion.insert(
                date: date,
                pkg: pkg,
                fgMs: fgMs,
                launches: launches,
                lateMs: lateMs,
                scrolls: scrolls,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UsageDaysTable, UsageDay>(table),
                  BaseReferences<_$AppDb, $UsageDaysTable, UsageDay>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UsageDaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $UsageDaysTable,
      UsageDay,
      $$UsageDaysTableFilterComposer,
      $$UsageDaysTableOrderingComposer,
      $$UsageDaysTableAnnotationComposer,
      $$UsageDaysTableCreateCompanionBuilder,
      $$UsageDaysTableUpdateCompanionBuilder,
      (UsageDay, BaseReferences<_$AppDb, $UsageDaysTable, UsageDay>),
      UsageDay,
      PrefetchHooks Function()
    >;
typedef $$DayStatsTableCreateCompanionBuilder =
    DayStatsCompanion Function({
      required String date,
      Value<int> unlocks,
      Value<int> totalMs,
      Value<String> hourly,
      Value<int> rowid,
    });
typedef $$DayStatsTableUpdateCompanionBuilder =
    DayStatsCompanion Function({
      Value<String> date,
      Value<int> unlocks,
      Value<int> totalMs,
      Value<String> hourly,
      Value<int> rowid,
    });

class $$DayStatsTableFilterComposer extends Composer<_$AppDb, $DayStatsTable> {
  $$DayStatsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unlocks => $composableBuilder(
    column: $table.unlocks,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalMs => $composableBuilder(
    column: $table.totalMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hourly => $composableBuilder(
    column: $table.hourly,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DayStatsTableOrderingComposer
    extends Composer<_$AppDb, $DayStatsTable> {
  $$DayStatsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unlocks => $composableBuilder(
    column: $table.unlocks,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalMs => $composableBuilder(
    column: $table.totalMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hourly => $composableBuilder(
    column: $table.hourly,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DayStatsTableAnnotationComposer
    extends Composer<_$AppDb, $DayStatsTable> {
  $$DayStatsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get unlocks =>
      $composableBuilder(column: $table.unlocks, builder: (column) => column);

  GeneratedColumn<int> get totalMs =>
      $composableBuilder(column: $table.totalMs, builder: (column) => column);

  GeneratedColumn<String> get hourly =>
      $composableBuilder(column: $table.hourly, builder: (column) => column);
}

class $$DayStatsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $DayStatsTable,
          DayStat,
          $$DayStatsTableFilterComposer,
          $$DayStatsTableOrderingComposer,
          $$DayStatsTableAnnotationComposer,
          $$DayStatsTableCreateCompanionBuilder,
          $$DayStatsTableUpdateCompanionBuilder,
          (DayStat, BaseReferences<_$AppDb, $DayStatsTable, DayStat>),
          DayStat,
          PrefetchHooks Function()
        > {
  $$DayStatsTableTableManager(_$AppDb db, $DayStatsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DayStatsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DayStatsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DayStatsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> date = const Value.absent(),
                Value<int> unlocks = const Value.absent(),
                Value<int> totalMs = const Value.absent(),
                Value<String> hourly = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DayStatsCompanion(
                date: date,
                unlocks: unlocks,
                totalMs: totalMs,
                hourly: hourly,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String date,
                Value<int> unlocks = const Value.absent(),
                Value<int> totalMs = const Value.absent(),
                Value<String> hourly = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DayStatsCompanion.insert(
                date: date,
                unlocks: unlocks,
                totalMs: totalMs,
                hourly: hourly,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DayStatsTable, DayStat>(table),
                  BaseReferences<_$AppDb, $DayStatsTable, DayStat>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DayStatsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $DayStatsTable,
      DayStat,
      $$DayStatsTableFilterComposer,
      $$DayStatsTableOrderingComposer,
      $$DayStatsTableAnnotationComposer,
      $$DayStatsTableCreateCompanionBuilder,
      $$DayStatsTableUpdateCompanionBuilder,
      (DayStat, BaseReferences<_$AppDb, $DayStatsTable, DayStat>),
      DayStat,
      PrefetchHooks Function()
    >;
typedef $$ResolutionsTableCreateCompanionBuilder =
    ResolutionsCompanion Function({
      Value<int> id,
      required String title,
      Value<String> emoji,
      Value<String> target,
      Value<int> targetMinutes,
      Value<String> cadence,
      Value<int> targetDays,
      Value<String> distractors,
      required String startDate,
      Value<bool> archived,
    });
typedef $$ResolutionsTableUpdateCompanionBuilder =
    ResolutionsCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<String> emoji,
      Value<String> target,
      Value<int> targetMinutes,
      Value<String> cadence,
      Value<int> targetDays,
      Value<String> distractors,
      Value<String> startDate,
      Value<bool> archived,
    });

class $$ResolutionsTableFilterComposer
    extends Composer<_$AppDb, $ResolutionsTable> {
  $$ResolutionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetMinutes => $composableBuilder(
    column: $table.targetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cadence => $composableBuilder(
    column: $table.cadence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetDays => $composableBuilder(
    column: $table.targetDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get distractors => $composableBuilder(
    column: $table.distractors,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ResolutionsTableOrderingComposer
    extends Composer<_$AppDb, $ResolutionsTable> {
  $$ResolutionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetMinutes => $composableBuilder(
    column: $table.targetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cadence => $composableBuilder(
    column: $table.cadence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetDays => $composableBuilder(
    column: $table.targetDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get distractors => $composableBuilder(
    column: $table.distractors,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ResolutionsTableAnnotationComposer
    extends Composer<_$AppDb, $ResolutionsTable> {
  $$ResolutionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get emoji =>
      $composableBuilder(column: $table.emoji, builder: (column) => column);

  GeneratedColumn<String> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<int> get targetMinutes => $composableBuilder(
    column: $table.targetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cadence =>
      $composableBuilder(column: $table.cadence, builder: (column) => column);

  GeneratedColumn<int> get targetDays => $composableBuilder(
    column: $table.targetDays,
    builder: (column) => column,
  );

  GeneratedColumn<String> get distractors => $composableBuilder(
    column: $table.distractors,
    builder: (column) => column,
  );

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);
}

class $$ResolutionsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $ResolutionsTable,
          Resolution,
          $$ResolutionsTableFilterComposer,
          $$ResolutionsTableOrderingComposer,
          $$ResolutionsTableAnnotationComposer,
          $$ResolutionsTableCreateCompanionBuilder,
          $$ResolutionsTableUpdateCompanionBuilder,
          (Resolution, BaseReferences<_$AppDb, $ResolutionsTable, Resolution>),
          Resolution,
          PrefetchHooks Function()
        > {
  $$ResolutionsTableTableManager(_$AppDb db, $ResolutionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ResolutionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ResolutionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ResolutionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> emoji = const Value.absent(),
                Value<String> target = const Value.absent(),
                Value<int> targetMinutes = const Value.absent(),
                Value<String> cadence = const Value.absent(),
                Value<int> targetDays = const Value.absent(),
                Value<String> distractors = const Value.absent(),
                Value<String> startDate = const Value.absent(),
                Value<bool> archived = const Value.absent(),
              }) => ResolutionsCompanion(
                id: id,
                title: title,
                emoji: emoji,
                target: target,
                targetMinutes: targetMinutes,
                cadence: cadence,
                targetDays: targetDays,
                distractors: distractors,
                startDate: startDate,
                archived: archived,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                Value<String> emoji = const Value.absent(),
                Value<String> target = const Value.absent(),
                Value<int> targetMinutes = const Value.absent(),
                Value<String> cadence = const Value.absent(),
                Value<int> targetDays = const Value.absent(),
                Value<String> distractors = const Value.absent(),
                required String startDate,
                Value<bool> archived = const Value.absent(),
              }) => ResolutionsCompanion.insert(
                id: id,
                title: title,
                emoji: emoji,
                target: target,
                targetMinutes: targetMinutes,
                cadence: cadence,
                targetDays: targetDays,
                distractors: distractors,
                startDate: startDate,
                archived: archived,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ResolutionsTable, Resolution>(table),
                  BaseReferences<_$AppDb, $ResolutionsTable, Resolution>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ResolutionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $ResolutionsTable,
      Resolution,
      $$ResolutionsTableFilterComposer,
      $$ResolutionsTableOrderingComposer,
      $$ResolutionsTableAnnotationComposer,
      $$ResolutionsTableCreateCompanionBuilder,
      $$ResolutionsTableUpdateCompanionBuilder,
      (Resolution, BaseReferences<_$AppDb, $ResolutionsTable, Resolution>),
      Resolution,
      PrefetchHooks Function()
    >;
typedef $$CheckInsTableCreateCompanionBuilder =
    CheckInsCompanion Function({
      required int resolutionId,
      required String date,
      Value<int> rowid,
    });
typedef $$CheckInsTableUpdateCompanionBuilder =
    CheckInsCompanion Function({
      Value<int> resolutionId,
      Value<String> date,
      Value<int> rowid,
    });

class $$CheckInsTableFilterComposer extends Composer<_$AppDb, $CheckInsTable> {
  $$CheckInsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get resolutionId => $composableBuilder(
    column: $table.resolutionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CheckInsTableOrderingComposer
    extends Composer<_$AppDb, $CheckInsTable> {
  $$CheckInsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get resolutionId => $composableBuilder(
    column: $table.resolutionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CheckInsTableAnnotationComposer
    extends Composer<_$AppDb, $CheckInsTable> {
  $$CheckInsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get resolutionId => $composableBuilder(
    column: $table.resolutionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);
}

class $$CheckInsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $CheckInsTable,
          CheckIn,
          $$CheckInsTableFilterComposer,
          $$CheckInsTableOrderingComposer,
          $$CheckInsTableAnnotationComposer,
          $$CheckInsTableCreateCompanionBuilder,
          $$CheckInsTableUpdateCompanionBuilder,
          (CheckIn, BaseReferences<_$AppDb, $CheckInsTable, CheckIn>),
          CheckIn,
          PrefetchHooks Function()
        > {
  $$CheckInsTableTableManager(_$AppDb db, $CheckInsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CheckInsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CheckInsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CheckInsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> resolutionId = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CheckInsCompanion(
                resolutionId: resolutionId,
                date: date,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int resolutionId,
                required String date,
                Value<int> rowid = const Value.absent(),
              }) => CheckInsCompanion.insert(
                resolutionId: resolutionId,
                date: date,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CheckInsTable, CheckIn>(table),
                  BaseReferences<_$AppDb, $CheckInsTable, CheckIn>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CheckInsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $CheckInsTable,
      CheckIn,
      $$CheckInsTableFilterComposer,
      $$CheckInsTableOrderingComposer,
      $$CheckInsTableAnnotationComposer,
      $$CheckInsTableCreateCompanionBuilder,
      $$CheckInsTableUpdateCompanionBuilder,
      (CheckIn, BaseReferences<_$AppDb, $CheckInsTable, CheckIn>),
      CheckIn,
      PrefetchHooks Function()
    >;
typedef $$FocusSessionsTableCreateCompanionBuilder =
    FocusSessionsCompanion Function({
      Value<int> id,
      Value<int?> resolutionId,
      required String date,
      required int minutes,
    });
typedef $$FocusSessionsTableUpdateCompanionBuilder =
    FocusSessionsCompanion Function({
      Value<int> id,
      Value<int?> resolutionId,
      Value<String> date,
      Value<int> minutes,
    });

class $$FocusSessionsTableFilterComposer
    extends Composer<_$AppDb, $FocusSessionsTable> {
  $$FocusSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get resolutionId => $composableBuilder(
    column: $table.resolutionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FocusSessionsTableOrderingComposer
    extends Composer<_$AppDb, $FocusSessionsTable> {
  $$FocusSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get resolutionId => $composableBuilder(
    column: $table.resolutionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FocusSessionsTableAnnotationComposer
    extends Composer<_$AppDb, $FocusSessionsTable> {
  $$FocusSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get resolutionId => $composableBuilder(
    column: $table.resolutionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get minutes =>
      $composableBuilder(column: $table.minutes, builder: (column) => column);
}

class $$FocusSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $FocusSessionsTable,
          FocusSession,
          $$FocusSessionsTableFilterComposer,
          $$FocusSessionsTableOrderingComposer,
          $$FocusSessionsTableAnnotationComposer,
          $$FocusSessionsTableCreateCompanionBuilder,
          $$FocusSessionsTableUpdateCompanionBuilder,
          (
            FocusSession,
            BaseReferences<_$AppDb, $FocusSessionsTable, FocusSession>,
          ),
          FocusSession,
          PrefetchHooks Function()
        > {
  $$FocusSessionsTableTableManager(_$AppDb db, $FocusSessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FocusSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FocusSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FocusSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> resolutionId = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<int> minutes = const Value.absent(),
              }) => FocusSessionsCompanion(
                id: id,
                resolutionId: resolutionId,
                date: date,
                minutes: minutes,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> resolutionId = const Value.absent(),
                required String date,
                required int minutes,
              }) => FocusSessionsCompanion.insert(
                id: id,
                resolutionId: resolutionId,
                date: date,
                minutes: minutes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FocusSessionsTable, FocusSession>(table),
                  BaseReferences<_$AppDb, $FocusSessionsTable, FocusSession>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FocusSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $FocusSessionsTable,
      FocusSession,
      $$FocusSessionsTableFilterComposer,
      $$FocusSessionsTableOrderingComposer,
      $$FocusSessionsTableAnnotationComposer,
      $$FocusSessionsTableCreateCompanionBuilder,
      $$FocusSessionsTableUpdateCompanionBuilder,
      (
        FocusSession,
        BaseReferences<_$AppDb, $FocusSessionsTable, FocusSession>,
      ),
      FocusSession,
      PrefetchHooks Function()
    >;

class $AppDbManager {
  final _$AppDb _db;
  $AppDbManager(this._db);
  $$UsageDaysTableTableManager get usageDays =>
      $$UsageDaysTableTableManager(_db, _db.usageDays);
  $$DayStatsTableTableManager get dayStats =>
      $$DayStatsTableTableManager(_db, _db.dayStats);
  $$ResolutionsTableTableManager get resolutions =>
      $$ResolutionsTableTableManager(_db, _db.resolutions);
  $$CheckInsTableTableManager get checkIns =>
      $$CheckInsTableTableManager(_db, _db.checkIns);
  $$FocusSessionsTableTableManager get focusSessions =>
      $$FocusSessionsTableTableManager(_db, _db.focusSessions);
}
