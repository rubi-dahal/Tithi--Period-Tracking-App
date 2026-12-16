// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CyclesTable extends Cycles with TableInfo<$CyclesTable, CycleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CyclesTable(this.attachedDatabase, [this._alias]);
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
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, int> startDate =
      GeneratedColumn<int>(
        'start_date',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
      ).withConverter<LocalDate>($CyclesTable.$converterstartDate);
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate?, int> periodEndDate =
      GeneratedColumn<int>(
        'period_end_date',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<LocalDate?>($CyclesTable.$converterperiodEndDaten);
  static const VerificationMeta _excludeFromStatsMeta = const VerificationMeta(
    'excludeFromStats',
  );
  @override
  late final GeneratedColumn<bool> excludeFromStats = GeneratedColumn<bool>(
    'exclude_from_stats',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("exclude_from_stats" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _importBatchIdMeta = const VerificationMeta(
    'importBatchId',
  );
  @override
  late final GeneratedColumn<int> importBatchId = GeneratedColumn<int>(
    'import_batch_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    startDate,
    periodEndDate,
    excludeFromStats,
    note,
    importBatchId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cycles';
  @override
  VerificationContext validateIntegrity(
    Insertable<CycleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('exclude_from_stats')) {
      context.handle(
        _excludeFromStatsMeta,
        excludeFromStats.isAcceptableOrUnknown(
          data['exclude_from_stats']!,
          _excludeFromStatsMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('import_batch_id')) {
      context.handle(
        _importBatchIdMeta,
        importBatchId.isAcceptableOrUnknown(
          data['import_batch_id']!,
          _importBatchIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CycleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CycleRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      startDate: $CyclesTable.$converterstartDate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}start_date'],
        )!,
      ),
      periodEndDate: $CyclesTable.$converterperiodEndDaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}period_end_date'],
        ),
      ),
      excludeFromStats: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}exclude_from_stats'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      importBatchId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}import_batch_id'],
      ),
    );
  }

  @override
  $CyclesTable createAlias(String alias) {
    return $CyclesTable(attachedDatabase, alias);
  }

  static TypeConverter<LocalDate, int> $converterstartDate =
      const LocalDateConverter();
  static TypeConverter<LocalDate, int> $converterperiodEndDate =
      const LocalDateConverter();
  static TypeConverter<LocalDate?, int?> $converterperiodEndDaten =
      NullAwareTypeConverter.wrap($converterperiodEndDate);
}

class CycleRow extends DataClass implements Insertable<CycleRow> {
  final int id;
  final LocalDate startDate;
  final LocalDate? periodEndDate;
  final bool excludeFromStats;
  final String? note;

  /// Added in schema v9 (revision Phase 7): the CSV import that added this
  /// period, so "Undo last import" can take it out again. Null for
  /// periods the user added.
  final int? importBatchId;
  const CycleRow({
    required this.id,
    required this.startDate,
    this.periodEndDate,
    required this.excludeFromStats,
    this.note,
    this.importBatchId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['start_date'] = Variable<int>(
        $CyclesTable.$converterstartDate.toSql(startDate),
      );
    }
    if (!nullToAbsent || periodEndDate != null) {
      map['period_end_date'] = Variable<int>(
        $CyclesTable.$converterperiodEndDaten.toSql(periodEndDate),
      );
    }
    map['exclude_from_stats'] = Variable<bool>(excludeFromStats);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || importBatchId != null) {
      map['import_batch_id'] = Variable<int>(importBatchId);
    }
    return map;
  }

  CyclesCompanion toCompanion(bool nullToAbsent) {
    return CyclesCompanion(
      id: Value(id),
      startDate: Value(startDate),
      periodEndDate: periodEndDate == null && nullToAbsent
          ? const Value.absent()
          : Value(periodEndDate),
      excludeFromStats: Value(excludeFromStats),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      importBatchId: importBatchId == null && nullToAbsent
          ? const Value.absent()
          : Value(importBatchId),
    );
  }

  factory CycleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CycleRow(
      id: serializer.fromJson<int>(json['id']),
      startDate: serializer.fromJson<LocalDate>(json['startDate']),
      periodEndDate: serializer.fromJson<LocalDate?>(json['periodEndDate']),
      excludeFromStats: serializer.fromJson<bool>(json['excludeFromStats']),
      note: serializer.fromJson<String?>(json['note']),
      importBatchId: serializer.fromJson<int?>(json['importBatchId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'startDate': serializer.toJson<LocalDate>(startDate),
      'periodEndDate': serializer.toJson<LocalDate?>(periodEndDate),
      'excludeFromStats': serializer.toJson<bool>(excludeFromStats),
      'note': serializer.toJson<String?>(note),
      'importBatchId': serializer.toJson<int?>(importBatchId),
    };
  }

  CycleRow copyWith({
    int? id,
    LocalDate? startDate,
    Value<LocalDate?> periodEndDate = const Value.absent(),
    bool? excludeFromStats,
    Value<String?> note = const Value.absent(),
    Value<int?> importBatchId = const Value.absent(),
  }) => CycleRow(
    id: id ?? this.id,
    startDate: startDate ?? this.startDate,
    periodEndDate: periodEndDate.present
        ? periodEndDate.value
        : this.periodEndDate,
    excludeFromStats: excludeFromStats ?? this.excludeFromStats,
    note: note.present ? note.value : this.note,
    importBatchId: importBatchId.present
        ? importBatchId.value
        : this.importBatchId,
  );
  CycleRow copyWithCompanion(CyclesCompanion data) {
    return CycleRow(
      id: data.id.present ? data.id.value : this.id,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      periodEndDate: data.periodEndDate.present
          ? data.periodEndDate.value
          : this.periodEndDate,
      excludeFromStats: data.excludeFromStats.present
          ? data.excludeFromStats.value
          : this.excludeFromStats,
      note: data.note.present ? data.note.value : this.note,
      importBatchId: data.importBatchId.present
          ? data.importBatchId.value
          : this.importBatchId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CycleRow(')
          ..write('id: $id, ')
          ..write('startDate: $startDate, ')
          ..write('periodEndDate: $periodEndDate, ')
          ..write('excludeFromStats: $excludeFromStats, ')
          ..write('note: $note, ')
          ..write('importBatchId: $importBatchId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    startDate,
    periodEndDate,
    excludeFromStats,
    note,
    importBatchId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CycleRow &&
          other.id == this.id &&
          other.startDate == this.startDate &&
          other.periodEndDate == this.periodEndDate &&
          other.excludeFromStats == this.excludeFromStats &&
          other.note == this.note &&
          other.importBatchId == this.importBatchId);
}

class CyclesCompanion extends UpdateCompanion<CycleRow> {
  final Value<int> id;
  final Value<LocalDate> startDate;
  final Value<LocalDate?> periodEndDate;
  final Value<bool> excludeFromStats;
  final Value<String?> note;
  final Value<int?> importBatchId;
  const CyclesCompanion({
    this.id = const Value.absent(),
    this.startDate = const Value.absent(),
    this.periodEndDate = const Value.absent(),
    this.excludeFromStats = const Value.absent(),
    this.note = const Value.absent(),
    this.importBatchId = const Value.absent(),
  });
  CyclesCompanion.insert({
    this.id = const Value.absent(),
    required LocalDate startDate,
    this.periodEndDate = const Value.absent(),
    this.excludeFromStats = const Value.absent(),
    this.note = const Value.absent(),
    this.importBatchId = const Value.absent(),
  }) : startDate = Value(startDate);
  static Insertable<CycleRow> custom({
    Expression<int>? id,
    Expression<int>? startDate,
    Expression<int>? periodEndDate,
    Expression<bool>? excludeFromStats,
    Expression<String>? note,
    Expression<int>? importBatchId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startDate != null) 'start_date': startDate,
      if (periodEndDate != null) 'period_end_date': periodEndDate,
      if (excludeFromStats != null) 'exclude_from_stats': excludeFromStats,
      if (note != null) 'note': note,
      if (importBatchId != null) 'import_batch_id': importBatchId,
    });
  }

  CyclesCompanion copyWith({
    Value<int>? id,
    Value<LocalDate>? startDate,
    Value<LocalDate?>? periodEndDate,
    Value<bool>? excludeFromStats,
    Value<String?>? note,
    Value<int?>? importBatchId,
  }) {
    return CyclesCompanion(
      id: id ?? this.id,
      startDate: startDate ?? this.startDate,
      periodEndDate: periodEndDate ?? this.periodEndDate,
      excludeFromStats: excludeFromStats ?? this.excludeFromStats,
      note: note ?? this.note,
      importBatchId: importBatchId ?? this.importBatchId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<int>(
        $CyclesTable.$converterstartDate.toSql(startDate.value),
      );
    }
    if (periodEndDate.present) {
      map['period_end_date'] = Variable<int>(
        $CyclesTable.$converterperiodEndDaten.toSql(periodEndDate.value),
      );
    }
    if (excludeFromStats.present) {
      map['exclude_from_stats'] = Variable<bool>(excludeFromStats.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (importBatchId.present) {
      map['import_batch_id'] = Variable<int>(importBatchId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CyclesCompanion(')
          ..write('id: $id, ')
          ..write('startDate: $startDate, ')
          ..write('periodEndDate: $periodEndDate, ')
          ..write('excludeFromStats: $excludeFromStats, ')
          ..write('note: $note, ')
          ..write('importBatchId: $importBatchId')
          ..write(')'))
        .toString();
  }
}

class $DayLogsTable extends DayLogs with TableInfo<$DayLogsTable, DayLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DayLogsTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, int> date =
      GeneratedColumn<int>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<LocalDate>($DayLogsTable.$converterdate);
  @override
  late final GeneratedColumnWithTypeConverter<FlowLevel?, String> flow =
      GeneratedColumn<String>(
        'flow',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<FlowLevel?>($DayLogsTable.$converterflown);
  static const VerificationMeta _moodMeta = const VerificationMeta('mood');
  @override
  late final GeneratedColumn<int> mood = GeneratedColumn<int>(
    'mood',
    aliasedName,
    true,
    check: () => ComparableExpr(mood).isBetweenValues(1, 5),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _energyMeta = const VerificationMeta('energy');
  @override
  late final GeneratedColumn<int> energy = GeneratedColumn<int>(
    'energy',
    aliasedName,
    true,
    check: () => ComparableExpr(energy).isBetweenValues(1, 5),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stressMeta = const VerificationMeta('stress');
  @override
  late final GeneratedColumn<int> stress = GeneratedColumn<int>(
    'stress',
    aliasedName,
    true,
    check: () => ComparableExpr(stress).isBetweenValues(1, 5),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _libidoMeta = const VerificationMeta('libido');
  @override
  late final GeneratedColumn<int> libido = GeneratedColumn<int>(
    'libido',
    aliasedName,
    true,
    check: () => ComparableExpr(libido).isBetweenValues(1, 5),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sleepHoursMeta = const VerificationMeta(
    'sleepHours',
  );
  @override
  late final GeneratedColumn<double> sleepHours = GeneratedColumn<double>(
    'sleep_hours',
    aliasedName,
    true,
    check: () => ComparableExpr(sleepHours).isBetweenValues(0, 24),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sleepQualityMeta = const VerificationMeta(
    'sleepQuality',
  );
  @override
  late final GeneratedColumn<int> sleepQuality = GeneratedColumn<int>(
    'sleep_quality',
    aliasedName,
    true,
    check: () => ComparableExpr(sleepQuality).isBetweenValues(1, 5),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DischargeType?, String>
  discharge = GeneratedColumn<String>(
    'discharge',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<DischargeType?>($DayLogsTable.$converterdischargen);
  static const VerificationMeta _bbtCelsiusMeta = const VerificationMeta(
    'bbtCelsius',
  );
  @override
  late final GeneratedColumn<double> bbtCelsius = GeneratedColumn<double>(
    'bbt_celsius',
    aliasedName,
    true,
    check: () => ComparableExpr(bbtCelsius).isBetweenValues(34, 43),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<OvulationTestResult?, String>
  ovulationTest = GeneratedColumn<String>(
    'ovulation_test',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<OvulationTestResult?>($DayLogsTable.$converterovulationTestn);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _importBatchIdMeta = const VerificationMeta(
    'importBatchId',
  );
  @override
  late final GeneratedColumn<int> importBatchId = GeneratedColumn<int>(
    'import_batch_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    date,
    flow,
    mood,
    energy,
    stress,
    libido,
    sleepHours,
    sleepQuality,
    discharge,
    bbtCelsius,
    ovulationTest,
    notes,
    updatedAt,
    importBatchId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'day_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<DayLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('mood')) {
      context.handle(
        _moodMeta,
        mood.isAcceptableOrUnknown(data['mood']!, _moodMeta),
      );
    }
    if (data.containsKey('energy')) {
      context.handle(
        _energyMeta,
        energy.isAcceptableOrUnknown(data['energy']!, _energyMeta),
      );
    }
    if (data.containsKey('stress')) {
      context.handle(
        _stressMeta,
        stress.isAcceptableOrUnknown(data['stress']!, _stressMeta),
      );
    }
    if (data.containsKey('libido')) {
      context.handle(
        _libidoMeta,
        libido.isAcceptableOrUnknown(data['libido']!, _libidoMeta),
      );
    }
    if (data.containsKey('sleep_hours')) {
      context.handle(
        _sleepHoursMeta,
        sleepHours.isAcceptableOrUnknown(data['sleep_hours']!, _sleepHoursMeta),
      );
    }
    if (data.containsKey('sleep_quality')) {
      context.handle(
        _sleepQualityMeta,
        sleepQuality.isAcceptableOrUnknown(
          data['sleep_quality']!,
          _sleepQualityMeta,
        ),
      );
    }
    if (data.containsKey('bbt_celsius')) {
      context.handle(
        _bbtCelsiusMeta,
        bbtCelsius.isAcceptableOrUnknown(data['bbt_celsius']!, _bbtCelsiusMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('import_batch_id')) {
      context.handle(
        _importBatchIdMeta,
        importBatchId.isAcceptableOrUnknown(
          data['import_batch_id']!,
          _importBatchIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {date};
  @override
  DayLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DayLogRow(
      date: $DayLogsTable.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}date'],
        )!,
      ),
      flow: $DayLogsTable.$converterflown.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}flow'],
        ),
      ),
      mood: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mood'],
      ),
      energy: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}energy'],
      ),
      stress: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stress'],
      ),
      libido: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}libido'],
      ),
      sleepHours: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sleep_hours'],
      ),
      sleepQuality: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sleep_quality'],
      ),
      discharge: $DayLogsTable.$converterdischargen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}discharge'],
        ),
      ),
      bbtCelsius: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}bbt_celsius'],
      ),
      ovulationTest: $DayLogsTable.$converterovulationTestn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}ovulation_test'],
        ),
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      importBatchId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}import_batch_id'],
      ),
    );
  }

  @override
  $DayLogsTable createAlias(String alias) {
    return $DayLogsTable(attachedDatabase, alias);
  }

  static TypeConverter<LocalDate, int> $converterdate =
      const LocalDateConverter();
  static JsonTypeConverter2<FlowLevel, String, String> $converterflow =
      const EnumNameConverter<FlowLevel>(FlowLevel.values);
  static JsonTypeConverter2<FlowLevel?, String?, String?> $converterflown =
      JsonTypeConverter2.asNullable($converterflow);
  static JsonTypeConverter2<DischargeType, String, String> $converterdischarge =
      const EnumNameConverter<DischargeType>(DischargeType.values);
  static JsonTypeConverter2<DischargeType?, String?, String?>
  $converterdischargen = JsonTypeConverter2.asNullable($converterdischarge);
  static JsonTypeConverter2<OvulationTestResult, String, String>
  $converterovulationTest = const EnumNameConverter<OvulationTestResult>(
    OvulationTestResult.values,
  );
  static JsonTypeConverter2<OvulationTestResult?, String?, String?>
  $converterovulationTestn = JsonTypeConverter2.asNullable(
    $converterovulationTest,
  );
}

class DayLogRow extends DataClass implements Insertable<DayLogRow> {
  final LocalDate date;
  final FlowLevel? flow;
  final int? mood;
  final int? energy;
  final int? stress;
  final int? libido;
  final double? sleepHours;
  final int? sleepQuality;
  final DischargeType? discharge;
  final double? bbtCelsius;
  final OvulationTestResult? ovulationTest;
  final String? notes;
  final DateTime updatedAt;

  /// Added in schema v9: the CSV import that created this day's row (only
  /// ever its flow). Undo clears that flow and removes the row if nothing
  /// else was logged on the day since.
  final int? importBatchId;
  const DayLogRow({
    required this.date,
    this.flow,
    this.mood,
    this.energy,
    this.stress,
    this.libido,
    this.sleepHours,
    this.sleepQuality,
    this.discharge,
    this.bbtCelsius,
    this.ovulationTest,
    this.notes,
    required this.updatedAt,
    this.importBatchId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['date'] = Variable<int>($DayLogsTable.$converterdate.toSql(date));
    }
    if (!nullToAbsent || flow != null) {
      map['flow'] = Variable<String>($DayLogsTable.$converterflown.toSql(flow));
    }
    if (!nullToAbsent || mood != null) {
      map['mood'] = Variable<int>(mood);
    }
    if (!nullToAbsent || energy != null) {
      map['energy'] = Variable<int>(energy);
    }
    if (!nullToAbsent || stress != null) {
      map['stress'] = Variable<int>(stress);
    }
    if (!nullToAbsent || libido != null) {
      map['libido'] = Variable<int>(libido);
    }
    if (!nullToAbsent || sleepHours != null) {
      map['sleep_hours'] = Variable<double>(sleepHours);
    }
    if (!nullToAbsent || sleepQuality != null) {
      map['sleep_quality'] = Variable<int>(sleepQuality);
    }
    if (!nullToAbsent || discharge != null) {
      map['discharge'] = Variable<String>(
        $DayLogsTable.$converterdischargen.toSql(discharge),
      );
    }
    if (!nullToAbsent || bbtCelsius != null) {
      map['bbt_celsius'] = Variable<double>(bbtCelsius);
    }
    if (!nullToAbsent || ovulationTest != null) {
      map['ovulation_test'] = Variable<String>(
        $DayLogsTable.$converterovulationTestn.toSql(ovulationTest),
      );
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || importBatchId != null) {
      map['import_batch_id'] = Variable<int>(importBatchId);
    }
    return map;
  }

  DayLogsCompanion toCompanion(bool nullToAbsent) {
    return DayLogsCompanion(
      date: Value(date),
      flow: flow == null && nullToAbsent ? const Value.absent() : Value(flow),
      mood: mood == null && nullToAbsent ? const Value.absent() : Value(mood),
      energy: energy == null && nullToAbsent
          ? const Value.absent()
          : Value(energy),
      stress: stress == null && nullToAbsent
          ? const Value.absent()
          : Value(stress),
      libido: libido == null && nullToAbsent
          ? const Value.absent()
          : Value(libido),
      sleepHours: sleepHours == null && nullToAbsent
          ? const Value.absent()
          : Value(sleepHours),
      sleepQuality: sleepQuality == null && nullToAbsent
          ? const Value.absent()
          : Value(sleepQuality),
      discharge: discharge == null && nullToAbsent
          ? const Value.absent()
          : Value(discharge),
      bbtCelsius: bbtCelsius == null && nullToAbsent
          ? const Value.absent()
          : Value(bbtCelsius),
      ovulationTest: ovulationTest == null && nullToAbsent
          ? const Value.absent()
          : Value(ovulationTest),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      updatedAt: Value(updatedAt),
      importBatchId: importBatchId == null && nullToAbsent
          ? const Value.absent()
          : Value(importBatchId),
    );
  }

  factory DayLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DayLogRow(
      date: serializer.fromJson<LocalDate>(json['date']),
      flow: $DayLogsTable.$converterflown.fromJson(
        serializer.fromJson<String?>(json['flow']),
      ),
      mood: serializer.fromJson<int?>(json['mood']),
      energy: serializer.fromJson<int?>(json['energy']),
      stress: serializer.fromJson<int?>(json['stress']),
      libido: serializer.fromJson<int?>(json['libido']),
      sleepHours: serializer.fromJson<double?>(json['sleepHours']),
      sleepQuality: serializer.fromJson<int?>(json['sleepQuality']),
      discharge: $DayLogsTable.$converterdischargen.fromJson(
        serializer.fromJson<String?>(json['discharge']),
      ),
      bbtCelsius: serializer.fromJson<double?>(json['bbtCelsius']),
      ovulationTest: $DayLogsTable.$converterovulationTestn.fromJson(
        serializer.fromJson<String?>(json['ovulationTest']),
      ),
      notes: serializer.fromJson<String?>(json['notes']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      importBatchId: serializer.fromJson<int?>(json['importBatchId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'date': serializer.toJson<LocalDate>(date),
      'flow': serializer.toJson<String?>(
        $DayLogsTable.$converterflown.toJson(flow),
      ),
      'mood': serializer.toJson<int?>(mood),
      'energy': serializer.toJson<int?>(energy),
      'stress': serializer.toJson<int?>(stress),
      'libido': serializer.toJson<int?>(libido),
      'sleepHours': serializer.toJson<double?>(sleepHours),
      'sleepQuality': serializer.toJson<int?>(sleepQuality),
      'discharge': serializer.toJson<String?>(
        $DayLogsTable.$converterdischargen.toJson(discharge),
      ),
      'bbtCelsius': serializer.toJson<double?>(bbtCelsius),
      'ovulationTest': serializer.toJson<String?>(
        $DayLogsTable.$converterovulationTestn.toJson(ovulationTest),
      ),
      'notes': serializer.toJson<String?>(notes),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'importBatchId': serializer.toJson<int?>(importBatchId),
    };
  }

  DayLogRow copyWith({
    LocalDate? date,
    Value<FlowLevel?> flow = const Value.absent(),
    Value<int?> mood = const Value.absent(),
    Value<int?> energy = const Value.absent(),
    Value<int?> stress = const Value.absent(),
    Value<int?> libido = const Value.absent(),
    Value<double?> sleepHours = const Value.absent(),
    Value<int?> sleepQuality = const Value.absent(),
    Value<DischargeType?> discharge = const Value.absent(),
    Value<double?> bbtCelsius = const Value.absent(),
    Value<OvulationTestResult?> ovulationTest = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    DateTime? updatedAt,
    Value<int?> importBatchId = const Value.absent(),
  }) => DayLogRow(
    date: date ?? this.date,
    flow: flow.present ? flow.value : this.flow,
    mood: mood.present ? mood.value : this.mood,
    energy: energy.present ? energy.value : this.energy,
    stress: stress.present ? stress.value : this.stress,
    libido: libido.present ? libido.value : this.libido,
    sleepHours: sleepHours.present ? sleepHours.value : this.sleepHours,
    sleepQuality: sleepQuality.present ? sleepQuality.value : this.sleepQuality,
    discharge: discharge.present ? discharge.value : this.discharge,
    bbtCelsius: bbtCelsius.present ? bbtCelsius.value : this.bbtCelsius,
    ovulationTest: ovulationTest.present
        ? ovulationTest.value
        : this.ovulationTest,
    notes: notes.present ? notes.value : this.notes,
    updatedAt: updatedAt ?? this.updatedAt,
    importBatchId: importBatchId.present
        ? importBatchId.value
        : this.importBatchId,
  );
  DayLogRow copyWithCompanion(DayLogsCompanion data) {
    return DayLogRow(
      date: data.date.present ? data.date.value : this.date,
      flow: data.flow.present ? data.flow.value : this.flow,
      mood: data.mood.present ? data.mood.value : this.mood,
      energy: data.energy.present ? data.energy.value : this.energy,
      stress: data.stress.present ? data.stress.value : this.stress,
      libido: data.libido.present ? data.libido.value : this.libido,
      sleepHours: data.sleepHours.present
          ? data.sleepHours.value
          : this.sleepHours,
      sleepQuality: data.sleepQuality.present
          ? data.sleepQuality.value
          : this.sleepQuality,
      discharge: data.discharge.present ? data.discharge.value : this.discharge,
      bbtCelsius: data.bbtCelsius.present
          ? data.bbtCelsius.value
          : this.bbtCelsius,
      ovulationTest: data.ovulationTest.present
          ? data.ovulationTest.value
          : this.ovulationTest,
      notes: data.notes.present ? data.notes.value : this.notes,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      importBatchId: data.importBatchId.present
          ? data.importBatchId.value
          : this.importBatchId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DayLogRow(')
          ..write('date: $date, ')
          ..write('flow: $flow, ')
          ..write('mood: $mood, ')
          ..write('energy: $energy, ')
          ..write('stress: $stress, ')
          ..write('libido: $libido, ')
          ..write('sleepHours: $sleepHours, ')
          ..write('sleepQuality: $sleepQuality, ')
          ..write('discharge: $discharge, ')
          ..write('bbtCelsius: $bbtCelsius, ')
          ..write('ovulationTest: $ovulationTest, ')
          ..write('notes: $notes, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('importBatchId: $importBatchId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    date,
    flow,
    mood,
    energy,
    stress,
    libido,
    sleepHours,
    sleepQuality,
    discharge,
    bbtCelsius,
    ovulationTest,
    notes,
    updatedAt,
    importBatchId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DayLogRow &&
          other.date == this.date &&
          other.flow == this.flow &&
          other.mood == this.mood &&
          other.energy == this.energy &&
          other.stress == this.stress &&
          other.libido == this.libido &&
          other.sleepHours == this.sleepHours &&
          other.sleepQuality == this.sleepQuality &&
          other.discharge == this.discharge &&
          other.bbtCelsius == this.bbtCelsius &&
          other.ovulationTest == this.ovulationTest &&
          other.notes == this.notes &&
          other.updatedAt == this.updatedAt &&
          other.importBatchId == this.importBatchId);
}

class DayLogsCompanion extends UpdateCompanion<DayLogRow> {
  final Value<LocalDate> date;
  final Value<FlowLevel?> flow;
  final Value<int?> mood;
  final Value<int?> energy;
  final Value<int?> stress;
  final Value<int?> libido;
  final Value<double?> sleepHours;
  final Value<int?> sleepQuality;
  final Value<DischargeType?> discharge;
  final Value<double?> bbtCelsius;
  final Value<OvulationTestResult?> ovulationTest;
  final Value<String?> notes;
  final Value<DateTime> updatedAt;
  final Value<int?> importBatchId;
  const DayLogsCompanion({
    this.date = const Value.absent(),
    this.flow = const Value.absent(),
    this.mood = const Value.absent(),
    this.energy = const Value.absent(),
    this.stress = const Value.absent(),
    this.libido = const Value.absent(),
    this.sleepHours = const Value.absent(),
    this.sleepQuality = const Value.absent(),
    this.discharge = const Value.absent(),
    this.bbtCelsius = const Value.absent(),
    this.ovulationTest = const Value.absent(),
    this.notes = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.importBatchId = const Value.absent(),
  });
  DayLogsCompanion.insert({
    this.date = const Value.absent(),
    this.flow = const Value.absent(),
    this.mood = const Value.absent(),
    this.energy = const Value.absent(),
    this.stress = const Value.absent(),
    this.libido = const Value.absent(),
    this.sleepHours = const Value.absent(),
    this.sleepQuality = const Value.absent(),
    this.discharge = const Value.absent(),
    this.bbtCelsius = const Value.absent(),
    this.ovulationTest = const Value.absent(),
    this.notes = const Value.absent(),
    required DateTime updatedAt,
    this.importBatchId = const Value.absent(),
  }) : updatedAt = Value(updatedAt);
  static Insertable<DayLogRow> custom({
    Expression<int>? date,
    Expression<String>? flow,
    Expression<int>? mood,
    Expression<int>? energy,
    Expression<int>? stress,
    Expression<int>? libido,
    Expression<double>? sleepHours,
    Expression<int>? sleepQuality,
    Expression<String>? discharge,
    Expression<double>? bbtCelsius,
    Expression<String>? ovulationTest,
    Expression<String>? notes,
    Expression<DateTime>? updatedAt,
    Expression<int>? importBatchId,
  }) {
    return RawValuesInsertable({
      if (date != null) 'date': date,
      if (flow != null) 'flow': flow,
      if (mood != null) 'mood': mood,
      if (energy != null) 'energy': energy,
      if (stress != null) 'stress': stress,
      if (libido != null) 'libido': libido,
      if (sleepHours != null) 'sleep_hours': sleepHours,
      if (sleepQuality != null) 'sleep_quality': sleepQuality,
      if (discharge != null) 'discharge': discharge,
      if (bbtCelsius != null) 'bbt_celsius': bbtCelsius,
      if (ovulationTest != null) 'ovulation_test': ovulationTest,
      if (notes != null) 'notes': notes,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (importBatchId != null) 'import_batch_id': importBatchId,
    });
  }

  DayLogsCompanion copyWith({
    Value<LocalDate>? date,
    Value<FlowLevel?>? flow,
    Value<int?>? mood,
    Value<int?>? energy,
    Value<int?>? stress,
    Value<int?>? libido,
    Value<double?>? sleepHours,
    Value<int?>? sleepQuality,
    Value<DischargeType?>? discharge,
    Value<double?>? bbtCelsius,
    Value<OvulationTestResult?>? ovulationTest,
    Value<String?>? notes,
    Value<DateTime>? updatedAt,
    Value<int?>? importBatchId,
  }) {
    return DayLogsCompanion(
      date: date ?? this.date,
      flow: flow ?? this.flow,
      mood: mood ?? this.mood,
      energy: energy ?? this.energy,
      stress: stress ?? this.stress,
      libido: libido ?? this.libido,
      sleepHours: sleepHours ?? this.sleepHours,
      sleepQuality: sleepQuality ?? this.sleepQuality,
      discharge: discharge ?? this.discharge,
      bbtCelsius: bbtCelsius ?? this.bbtCelsius,
      ovulationTest: ovulationTest ?? this.ovulationTest,
      notes: notes ?? this.notes,
      updatedAt: updatedAt ?? this.updatedAt,
      importBatchId: importBatchId ?? this.importBatchId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (date.present) {
      map['date'] = Variable<int>(
        $DayLogsTable.$converterdate.toSql(date.value),
      );
    }
    if (flow.present) {
      map['flow'] = Variable<String>(
        $DayLogsTable.$converterflown.toSql(flow.value),
      );
    }
    if (mood.present) {
      map['mood'] = Variable<int>(mood.value);
    }
    if (energy.present) {
      map['energy'] = Variable<int>(energy.value);
    }
    if (stress.present) {
      map['stress'] = Variable<int>(stress.value);
    }
    if (libido.present) {
      map['libido'] = Variable<int>(libido.value);
    }
    if (sleepHours.present) {
      map['sleep_hours'] = Variable<double>(sleepHours.value);
    }
    if (sleepQuality.present) {
      map['sleep_quality'] = Variable<int>(sleepQuality.value);
    }
    if (discharge.present) {
      map['discharge'] = Variable<String>(
        $DayLogsTable.$converterdischargen.toSql(discharge.value),
      );
    }
    if (bbtCelsius.present) {
      map['bbt_celsius'] = Variable<double>(bbtCelsius.value);
    }
    if (ovulationTest.present) {
      map['ovulation_test'] = Variable<String>(
        $DayLogsTable.$converterovulationTestn.toSql(ovulationTest.value),
      );
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (importBatchId.present) {
      map['import_batch_id'] = Variable<int>(importBatchId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DayLogsCompanion(')
          ..write('date: $date, ')
          ..write('flow: $flow, ')
          ..write('mood: $mood, ')
          ..write('energy: $energy, ')
          ..write('stress: $stress, ')
          ..write('libido: $libido, ')
          ..write('sleepHours: $sleepHours, ')
          ..write('sleepQuality: $sleepQuality, ')
          ..write('discharge: $discharge, ')
          ..write('bbtCelsius: $bbtCelsius, ')
          ..write('ovulationTest: $ovulationTest, ')
          ..write('notes: $notes, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('importBatchId: $importBatchId')
          ..write(')'))
        .toString();
  }
}

class $SymptomTypesTable extends SymptomTypes
    with TableInfo<$SymptomTypesTable, SymptomTypeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SymptomTypesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SymptomCategory, String>
  category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<SymptomCategory>($SymptomTypesTable.$convertercategory);
  static const VerificationMeta _isCustomMeta = const VerificationMeta(
    'isCustom',
  );
  @override
  late final GeneratedColumn<bool> isCustom = GeneratedColumn<bool>(
    'is_custom',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_custom" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    code,
    label,
    category,
    isCustom,
    isArchived,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'symptom_types';
  @override
  VerificationContext validateIntegrity(
    Insertable<SymptomTypeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('is_custom')) {
      context.handle(
        _isCustomMeta,
        isCustom.isAcceptableOrUnknown(data['is_custom']!, _isCustomMeta),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SymptomTypeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SymptomTypeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      ),
      category: $SymptomTypesTable.$convertercategory.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category'],
        )!,
      ),
      isCustom: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_custom'],
      )!,
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $SymptomTypesTable createAlias(String alias) {
    return $SymptomTypesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SymptomCategory, String, String>
  $convertercategory = const EnumNameConverter<SymptomCategory>(
    SymptomCategory.values,
  );
}

class SymptomTypeRow extends DataClass implements Insertable<SymptomTypeRow> {
  final int id;

  /// Stable identifier: built-in code (`cramps`) or `custom_<id>`.
  final String code;

  /// User's own name for a custom symptom; null for built-ins.
  final String? label;
  final SymptomCategory category;
  final bool isCustom;
  final bool isArchived;
  final int sortOrder;
  const SymptomTypeRow({
    required this.id,
    required this.code,
    this.label,
    required this.category,
    required this.isCustom,
    required this.isArchived,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['code'] = Variable<String>(code);
    if (!nullToAbsent || label != null) {
      map['label'] = Variable<String>(label);
    }
    {
      map['category'] = Variable<String>(
        $SymptomTypesTable.$convertercategory.toSql(category),
      );
    }
    map['is_custom'] = Variable<bool>(isCustom);
    map['is_archived'] = Variable<bool>(isArchived);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  SymptomTypesCompanion toCompanion(bool nullToAbsent) {
    return SymptomTypesCompanion(
      id: Value(id),
      code: Value(code),
      label: label == null && nullToAbsent
          ? const Value.absent()
          : Value(label),
      category: Value(category),
      isCustom: Value(isCustom),
      isArchived: Value(isArchived),
      sortOrder: Value(sortOrder),
    );
  }

  factory SymptomTypeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SymptomTypeRow(
      id: serializer.fromJson<int>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      label: serializer.fromJson<String?>(json['label']),
      category: $SymptomTypesTable.$convertercategory.fromJson(
        serializer.fromJson<String>(json['category']),
      ),
      isCustom: serializer.fromJson<bool>(json['isCustom']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'code': serializer.toJson<String>(code),
      'label': serializer.toJson<String?>(label),
      'category': serializer.toJson<String>(
        $SymptomTypesTable.$convertercategory.toJson(category),
      ),
      'isCustom': serializer.toJson<bool>(isCustom),
      'isArchived': serializer.toJson<bool>(isArchived),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  SymptomTypeRow copyWith({
    int? id,
    String? code,
    Value<String?> label = const Value.absent(),
    SymptomCategory? category,
    bool? isCustom,
    bool? isArchived,
    int? sortOrder,
  }) => SymptomTypeRow(
    id: id ?? this.id,
    code: code ?? this.code,
    label: label.present ? label.value : this.label,
    category: category ?? this.category,
    isCustom: isCustom ?? this.isCustom,
    isArchived: isArchived ?? this.isArchived,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  SymptomTypeRow copyWithCompanion(SymptomTypesCompanion data) {
    return SymptomTypeRow(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      label: data.label.present ? data.label.value : this.label,
      category: data.category.present ? data.category.value : this.category,
      isCustom: data.isCustom.present ? data.isCustom.value : this.isCustom,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SymptomTypeRow(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('label: $label, ')
          ..write('category: $category, ')
          ..write('isCustom: $isCustom, ')
          ..write('isArchived: $isArchived, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, code, label, category, isCustom, isArchived, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SymptomTypeRow &&
          other.id == this.id &&
          other.code == this.code &&
          other.label == this.label &&
          other.category == this.category &&
          other.isCustom == this.isCustom &&
          other.isArchived == this.isArchived &&
          other.sortOrder == this.sortOrder);
}

class SymptomTypesCompanion extends UpdateCompanion<SymptomTypeRow> {
  final Value<int> id;
  final Value<String> code;
  final Value<String?> label;
  final Value<SymptomCategory> category;
  final Value<bool> isCustom;
  final Value<bool> isArchived;
  final Value<int> sortOrder;
  const SymptomTypesCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.label = const Value.absent(),
    this.category = const Value.absent(),
    this.isCustom = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  SymptomTypesCompanion.insert({
    this.id = const Value.absent(),
    required String code,
    this.label = const Value.absent(),
    required SymptomCategory category,
    this.isCustom = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.sortOrder = const Value.absent(),
  }) : code = Value(code),
       category = Value(category);
  static Insertable<SymptomTypeRow> custom({
    Expression<int>? id,
    Expression<String>? code,
    Expression<String>? label,
    Expression<String>? category,
    Expression<bool>? isCustom,
    Expression<bool>? isArchived,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (label != null) 'label': label,
      if (category != null) 'category': category,
      if (isCustom != null) 'is_custom': isCustom,
      if (isArchived != null) 'is_archived': isArchived,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  SymptomTypesCompanion copyWith({
    Value<int>? id,
    Value<String>? code,
    Value<String?>? label,
    Value<SymptomCategory>? category,
    Value<bool>? isCustom,
    Value<bool>? isArchived,
    Value<int>? sortOrder,
  }) {
    return SymptomTypesCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      label: label ?? this.label,
      category: category ?? this.category,
      isCustom: isCustom ?? this.isCustom,
      isArchived: isArchived ?? this.isArchived,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(
        $SymptomTypesTable.$convertercategory.toSql(category.value),
      );
    }
    if (isCustom.present) {
      map['is_custom'] = Variable<bool>(isCustom.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SymptomTypesCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('label: $label, ')
          ..write('category: $category, ')
          ..write('isCustom: $isCustom, ')
          ..write('isArchived: $isArchived, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $SymptomLogsTable extends SymptomLogs
    with TableInfo<$SymptomLogsTable, SymptomLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SymptomLogsTable(this.attachedDatabase, [this._alias]);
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
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, int> date =
      GeneratedColumn<int>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<LocalDate>($SymptomLogsTable.$converterdate);
  static const VerificationMeta _symptomTypeIdMeta = const VerificationMeta(
    'symptomTypeId',
  );
  @override
  late final GeneratedColumn<int> symptomTypeId = GeneratedColumn<int>(
    'symptom_type_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES symptom_types (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _severityMeta = const VerificationMeta(
    'severity',
  );
  @override
  late final GeneratedColumn<int> severity = GeneratedColumn<int>(
    'severity',
    aliasedName,
    false,
    check: () => ComparableExpr(severity).isBetweenValues(1, 3),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, date, symptomTypeId, severity];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'symptom_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<SymptomLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('symptom_type_id')) {
      context.handle(
        _symptomTypeIdMeta,
        symptomTypeId.isAcceptableOrUnknown(
          data['symptom_type_id']!,
          _symptomTypeIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_symptomTypeIdMeta);
    }
    if (data.containsKey('severity')) {
      context.handle(
        _severityMeta,
        severity.isAcceptableOrUnknown(data['severity']!, _severityMeta),
      );
    } else if (isInserting) {
      context.missing(_severityMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {date, symptomTypeId},
  ];
  @override
  SymptomLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SymptomLogRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: $SymptomLogsTable.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}date'],
        )!,
      ),
      symptomTypeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}symptom_type_id'],
      )!,
      severity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}severity'],
      )!,
    );
  }

  @override
  $SymptomLogsTable createAlias(String alias) {
    return $SymptomLogsTable(attachedDatabase, alias);
  }

  static TypeConverter<LocalDate, int> $converterdate =
      const LocalDateConverter();
}

class SymptomLogRow extends DataClass implements Insertable<SymptomLogRow> {
  final int id;
  final LocalDate date;
  final int symptomTypeId;
  final int severity;
  const SymptomLogRow({
    required this.id,
    required this.date,
    required this.symptomTypeId,
    required this.severity,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['date'] = Variable<int>($SymptomLogsTable.$converterdate.toSql(date));
    }
    map['symptom_type_id'] = Variable<int>(symptomTypeId);
    map['severity'] = Variable<int>(severity);
    return map;
  }

  SymptomLogsCompanion toCompanion(bool nullToAbsent) {
    return SymptomLogsCompanion(
      id: Value(id),
      date: Value(date),
      symptomTypeId: Value(symptomTypeId),
      severity: Value(severity),
    );
  }

  factory SymptomLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SymptomLogRow(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<LocalDate>(json['date']),
      symptomTypeId: serializer.fromJson<int>(json['symptomTypeId']),
      severity: serializer.fromJson<int>(json['severity']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<LocalDate>(date),
      'symptomTypeId': serializer.toJson<int>(symptomTypeId),
      'severity': serializer.toJson<int>(severity),
    };
  }

  SymptomLogRow copyWith({
    int? id,
    LocalDate? date,
    int? symptomTypeId,
    int? severity,
  }) => SymptomLogRow(
    id: id ?? this.id,
    date: date ?? this.date,
    symptomTypeId: symptomTypeId ?? this.symptomTypeId,
    severity: severity ?? this.severity,
  );
  SymptomLogRow copyWithCompanion(SymptomLogsCompanion data) {
    return SymptomLogRow(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      symptomTypeId: data.symptomTypeId.present
          ? data.symptomTypeId.value
          : this.symptomTypeId,
      severity: data.severity.present ? data.severity.value : this.severity,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SymptomLogRow(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('symptomTypeId: $symptomTypeId, ')
          ..write('severity: $severity')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, date, symptomTypeId, severity);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SymptomLogRow &&
          other.id == this.id &&
          other.date == this.date &&
          other.symptomTypeId == this.symptomTypeId &&
          other.severity == this.severity);
}

class SymptomLogsCompanion extends UpdateCompanion<SymptomLogRow> {
  final Value<int> id;
  final Value<LocalDate> date;
  final Value<int> symptomTypeId;
  final Value<int> severity;
  const SymptomLogsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.symptomTypeId = const Value.absent(),
    this.severity = const Value.absent(),
  });
  SymptomLogsCompanion.insert({
    this.id = const Value.absent(),
    required LocalDate date,
    required int symptomTypeId,
    required int severity,
  }) : date = Value(date),
       symptomTypeId = Value(symptomTypeId),
       severity = Value(severity);
  static Insertable<SymptomLogRow> custom({
    Expression<int>? id,
    Expression<int>? date,
    Expression<int>? symptomTypeId,
    Expression<int>? severity,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (symptomTypeId != null) 'symptom_type_id': symptomTypeId,
      if (severity != null) 'severity': severity,
    });
  }

  SymptomLogsCompanion copyWith({
    Value<int>? id,
    Value<LocalDate>? date,
    Value<int>? symptomTypeId,
    Value<int>? severity,
  }) {
    return SymptomLogsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      symptomTypeId: symptomTypeId ?? this.symptomTypeId,
      severity: severity ?? this.severity,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<int>(
        $SymptomLogsTable.$converterdate.toSql(date.value),
      );
    }
    if (symptomTypeId.present) {
      map['symptom_type_id'] = Variable<int>(symptomTypeId.value);
    }
    if (severity.present) {
      map['severity'] = Variable<int>(severity.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SymptomLogsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('symptomTypeId: $symptomTypeId, ')
          ..write('severity: $severity')
          ..write(')'))
        .toString();
  }
}

class $MedicationsTable extends Medications
    with TableInfo<$MedicationsTable, MedicationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MedicationsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<MedicationKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<MedicationKind>($MedicationsTable.$converterkind);
  static const VerificationMeta _scheduleJsonMeta = const VerificationMeta(
    'scheduleJson',
  );
  @override
  late final GeneratedColumn<String> scheduleJson = GeneratedColumn<String>(
    'schedule_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, int> startDate =
      GeneratedColumn<int>(
        'start_date',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<LocalDate>($MedicationsTable.$converterstartDate);
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate?, int> endDate =
      GeneratedColumn<int>(
        'end_date',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<LocalDate?>($MedicationsTable.$converterendDaten);
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    kind,
    scheduleJson,
    startDate,
    endDate,
    active,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'medications';
  @override
  VerificationContext validateIntegrity(
    Insertable<MedicationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('schedule_json')) {
      context.handle(
        _scheduleJsonMeta,
        scheduleJson.isAcceptableOrUnknown(
          data['schedule_json']!,
          _scheduleJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scheduleJsonMeta);
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MedicationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MedicationRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      kind: $MedicationsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      scheduleJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schedule_json'],
      )!,
      startDate: $MedicationsTable.$converterstartDate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}start_date'],
        )!,
      ),
      endDate: $MedicationsTable.$converterendDaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}end_date'],
        ),
      ),
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $MedicationsTable createAlias(String alias) {
    return $MedicationsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MedicationKind, String, String> $converterkind =
      const EnumNameConverter<MedicationKind>(MedicationKind.values);
  static TypeConverter<LocalDate, int> $converterstartDate =
      const LocalDateConverter();
  static TypeConverter<LocalDate, int> $converterendDate =
      const LocalDateConverter();
  static TypeConverter<LocalDate?, int?> $converterendDaten =
      NullAwareTypeConverter.wrap($converterendDate);
}

class MedicationRow extends DataClass implements Insertable<MedicationRow> {
  final int id;
  final String name;
  final MedicationKind kind;

  /// JSON from `MedicationSchedule.toJson()`.
  final String scheduleJson;
  final LocalDate startDate;
  final LocalDate? endDate;
  final bool active;
  final String? notes;
  const MedicationRow({
    required this.id,
    required this.name,
    required this.kind,
    required this.scheduleJson,
    required this.startDate,
    this.endDate,
    required this.active,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    {
      map['kind'] = Variable<String>(
        $MedicationsTable.$converterkind.toSql(kind),
      );
    }
    map['schedule_json'] = Variable<String>(scheduleJson);
    {
      map['start_date'] = Variable<int>(
        $MedicationsTable.$converterstartDate.toSql(startDate),
      );
    }
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<int>(
        $MedicationsTable.$converterendDaten.toSql(endDate),
      );
    }
    map['active'] = Variable<bool>(active);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  MedicationsCompanion toCompanion(bool nullToAbsent) {
    return MedicationsCompanion(
      id: Value(id),
      name: Value(name),
      kind: Value(kind),
      scheduleJson: Value(scheduleJson),
      startDate: Value(startDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      active: Value(active),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory MedicationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MedicationRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      kind: $MedicationsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      scheduleJson: serializer.fromJson<String>(json['scheduleJson']),
      startDate: serializer.fromJson<LocalDate>(json['startDate']),
      endDate: serializer.fromJson<LocalDate?>(json['endDate']),
      active: serializer.fromJson<bool>(json['active']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<String>(
        $MedicationsTable.$converterkind.toJson(kind),
      ),
      'scheduleJson': serializer.toJson<String>(scheduleJson),
      'startDate': serializer.toJson<LocalDate>(startDate),
      'endDate': serializer.toJson<LocalDate?>(endDate),
      'active': serializer.toJson<bool>(active),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  MedicationRow copyWith({
    int? id,
    String? name,
    MedicationKind? kind,
    String? scheduleJson,
    LocalDate? startDate,
    Value<LocalDate?> endDate = const Value.absent(),
    bool? active,
    Value<String?> notes = const Value.absent(),
  }) => MedicationRow(
    id: id ?? this.id,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    scheduleJson: scheduleJson ?? this.scheduleJson,
    startDate: startDate ?? this.startDate,
    endDate: endDate.present ? endDate.value : this.endDate,
    active: active ?? this.active,
    notes: notes.present ? notes.value : this.notes,
  );
  MedicationRow copyWithCompanion(MedicationsCompanion data) {
    return MedicationRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      scheduleJson: data.scheduleJson.present
          ? data.scheduleJson.value
          : this.scheduleJson,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      active: data.active.present ? data.active.value : this.active,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MedicationRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('scheduleJson: $scheduleJson, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('active: $active, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    kind,
    scheduleJson,
    startDate,
    endDate,
    active,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MedicationRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.scheduleJson == this.scheduleJson &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.active == this.active &&
          other.notes == this.notes);
}

class MedicationsCompanion extends UpdateCompanion<MedicationRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<MedicationKind> kind;
  final Value<String> scheduleJson;
  final Value<LocalDate> startDate;
  final Value<LocalDate?> endDate;
  final Value<bool> active;
  final Value<String?> notes;
  const MedicationsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.scheduleJson = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.active = const Value.absent(),
    this.notes = const Value.absent(),
  });
  MedicationsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required MedicationKind kind,
    required String scheduleJson,
    required LocalDate startDate,
    this.endDate = const Value.absent(),
    this.active = const Value.absent(),
    this.notes = const Value.absent(),
  }) : name = Value(name),
       kind = Value(kind),
       scheduleJson = Value(scheduleJson),
       startDate = Value(startDate);
  static Insertable<MedicationRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<String>? scheduleJson,
    Expression<int>? startDate,
    Expression<int>? endDate,
    Expression<bool>? active,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (scheduleJson != null) 'schedule_json': scheduleJson,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (active != null) 'active': active,
      if (notes != null) 'notes': notes,
    });
  }

  MedicationsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<MedicationKind>? kind,
    Value<String>? scheduleJson,
    Value<LocalDate>? startDate,
    Value<LocalDate?>? endDate,
    Value<bool>? active,
    Value<String?>? notes,
  }) {
    return MedicationsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      scheduleJson: scheduleJson ?? this.scheduleJson,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      active: active ?? this.active,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $MedicationsTable.$converterkind.toSql(kind.value),
      );
    }
    if (scheduleJson.present) {
      map['schedule_json'] = Variable<String>(scheduleJson.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<int>(
        $MedicationsTable.$converterstartDate.toSql(startDate.value),
      );
    }
    if (endDate.present) {
      map['end_date'] = Variable<int>(
        $MedicationsTable.$converterendDaten.toSql(endDate.value),
      );
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MedicationsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('scheduleJson: $scheduleJson, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('active: $active, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $MedicationLogsTable extends MedicationLogs
    with TableInfo<$MedicationLogsTable, MedicationLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MedicationLogsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _medicationIdMeta = const VerificationMeta(
    'medicationId',
  );
  @override
  late final GeneratedColumn<int> medicationId = GeneratedColumn<int>(
    'medication_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES medications (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, int> date =
      GeneratedColumn<int>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<LocalDate>($MedicationLogsTable.$converterdate);
  static const VerificationMeta _doseIndexMeta = const VerificationMeta(
    'doseIndex',
  );
  @override
  late final GeneratedColumn<int> doseIndex = GeneratedColumn<int>(
    'dose_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DoseStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DoseStatus>($MedicationLogsTable.$converterstatus);
  static const VerificationMeta _takenAtMeta = const VerificationMeta(
    'takenAt',
  );
  @override
  late final GeneratedColumn<DateTime> takenAt = GeneratedColumn<DateTime>(
    'taken_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    medicationId,
    date,
    doseIndex,
    status,
    takenAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'medication_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<MedicationLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('medication_id')) {
      context.handle(
        _medicationIdMeta,
        medicationId.isAcceptableOrUnknown(
          data['medication_id']!,
          _medicationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_medicationIdMeta);
    }
    if (data.containsKey('dose_index')) {
      context.handle(
        _doseIndexMeta,
        doseIndex.isAcceptableOrUnknown(data['dose_index']!, _doseIndexMeta),
      );
    }
    if (data.containsKey('taken_at')) {
      context.handle(
        _takenAtMeta,
        takenAt.isAcceptableOrUnknown(data['taken_at']!, _takenAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {medicationId, date, doseIndex},
  ];
  @override
  MedicationLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MedicationLogRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      medicationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}medication_id'],
      )!,
      date: $MedicationLogsTable.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}date'],
        )!,
      ),
      doseIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dose_index'],
      )!,
      status: $MedicationLogsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      takenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}taken_at'],
      ),
    );
  }

  @override
  $MedicationLogsTable createAlias(String alias) {
    return $MedicationLogsTable(attachedDatabase, alias);
  }

  static TypeConverter<LocalDate, int> $converterdate =
      const LocalDateConverter();
  static JsonTypeConverter2<DoseStatus, String, String> $converterstatus =
      const EnumNameConverter<DoseStatus>(DoseStatus.values);
}

class MedicationLogRow extends DataClass
    implements Insertable<MedicationLogRow> {
  final int id;
  final int medicationId;
  final LocalDate date;
  final int doseIndex;
  final DoseStatus status;
  final DateTime? takenAt;
  const MedicationLogRow({
    required this.id,
    required this.medicationId,
    required this.date,
    required this.doseIndex,
    required this.status,
    this.takenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['medication_id'] = Variable<int>(medicationId);
    {
      map['date'] = Variable<int>(
        $MedicationLogsTable.$converterdate.toSql(date),
      );
    }
    map['dose_index'] = Variable<int>(doseIndex);
    {
      map['status'] = Variable<String>(
        $MedicationLogsTable.$converterstatus.toSql(status),
      );
    }
    if (!nullToAbsent || takenAt != null) {
      map['taken_at'] = Variable<DateTime>(takenAt);
    }
    return map;
  }

  MedicationLogsCompanion toCompanion(bool nullToAbsent) {
    return MedicationLogsCompanion(
      id: Value(id),
      medicationId: Value(medicationId),
      date: Value(date),
      doseIndex: Value(doseIndex),
      status: Value(status),
      takenAt: takenAt == null && nullToAbsent
          ? const Value.absent()
          : Value(takenAt),
    );
  }

  factory MedicationLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MedicationLogRow(
      id: serializer.fromJson<int>(json['id']),
      medicationId: serializer.fromJson<int>(json['medicationId']),
      date: serializer.fromJson<LocalDate>(json['date']),
      doseIndex: serializer.fromJson<int>(json['doseIndex']),
      status: $MedicationLogsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      takenAt: serializer.fromJson<DateTime?>(json['takenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'medicationId': serializer.toJson<int>(medicationId),
      'date': serializer.toJson<LocalDate>(date),
      'doseIndex': serializer.toJson<int>(doseIndex),
      'status': serializer.toJson<String>(
        $MedicationLogsTable.$converterstatus.toJson(status),
      ),
      'takenAt': serializer.toJson<DateTime?>(takenAt),
    };
  }

  MedicationLogRow copyWith({
    int? id,
    int? medicationId,
    LocalDate? date,
    int? doseIndex,
    DoseStatus? status,
    Value<DateTime?> takenAt = const Value.absent(),
  }) => MedicationLogRow(
    id: id ?? this.id,
    medicationId: medicationId ?? this.medicationId,
    date: date ?? this.date,
    doseIndex: doseIndex ?? this.doseIndex,
    status: status ?? this.status,
    takenAt: takenAt.present ? takenAt.value : this.takenAt,
  );
  MedicationLogRow copyWithCompanion(MedicationLogsCompanion data) {
    return MedicationLogRow(
      id: data.id.present ? data.id.value : this.id,
      medicationId: data.medicationId.present
          ? data.medicationId.value
          : this.medicationId,
      date: data.date.present ? data.date.value : this.date,
      doseIndex: data.doseIndex.present ? data.doseIndex.value : this.doseIndex,
      status: data.status.present ? data.status.value : this.status,
      takenAt: data.takenAt.present ? data.takenAt.value : this.takenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MedicationLogRow(')
          ..write('id: $id, ')
          ..write('medicationId: $medicationId, ')
          ..write('date: $date, ')
          ..write('doseIndex: $doseIndex, ')
          ..write('status: $status, ')
          ..write('takenAt: $takenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, medicationId, date, doseIndex, status, takenAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MedicationLogRow &&
          other.id == this.id &&
          other.medicationId == this.medicationId &&
          other.date == this.date &&
          other.doseIndex == this.doseIndex &&
          other.status == this.status &&
          other.takenAt == this.takenAt);
}

class MedicationLogsCompanion extends UpdateCompanion<MedicationLogRow> {
  final Value<int> id;
  final Value<int> medicationId;
  final Value<LocalDate> date;
  final Value<int> doseIndex;
  final Value<DoseStatus> status;
  final Value<DateTime?> takenAt;
  const MedicationLogsCompanion({
    this.id = const Value.absent(),
    this.medicationId = const Value.absent(),
    this.date = const Value.absent(),
    this.doseIndex = const Value.absent(),
    this.status = const Value.absent(),
    this.takenAt = const Value.absent(),
  });
  MedicationLogsCompanion.insert({
    this.id = const Value.absent(),
    required int medicationId,
    required LocalDate date,
    this.doseIndex = const Value.absent(),
    required DoseStatus status,
    this.takenAt = const Value.absent(),
  }) : medicationId = Value(medicationId),
       date = Value(date),
       status = Value(status);
  static Insertable<MedicationLogRow> custom({
    Expression<int>? id,
    Expression<int>? medicationId,
    Expression<int>? date,
    Expression<int>? doseIndex,
    Expression<String>? status,
    Expression<DateTime>? takenAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (medicationId != null) 'medication_id': medicationId,
      if (date != null) 'date': date,
      if (doseIndex != null) 'dose_index': doseIndex,
      if (status != null) 'status': status,
      if (takenAt != null) 'taken_at': takenAt,
    });
  }

  MedicationLogsCompanion copyWith({
    Value<int>? id,
    Value<int>? medicationId,
    Value<LocalDate>? date,
    Value<int>? doseIndex,
    Value<DoseStatus>? status,
    Value<DateTime?>? takenAt,
  }) {
    return MedicationLogsCompanion(
      id: id ?? this.id,
      medicationId: medicationId ?? this.medicationId,
      date: date ?? this.date,
      doseIndex: doseIndex ?? this.doseIndex,
      status: status ?? this.status,
      takenAt: takenAt ?? this.takenAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (medicationId.present) {
      map['medication_id'] = Variable<int>(medicationId.value);
    }
    if (date.present) {
      map['date'] = Variable<int>(
        $MedicationLogsTable.$converterdate.toSql(date.value),
      );
    }
    if (doseIndex.present) {
      map['dose_index'] = Variable<int>(doseIndex.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $MedicationLogsTable.$converterstatus.toSql(status.value),
      );
    }
    if (takenAt.present) {
      map['taken_at'] = Variable<DateTime>(takenAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MedicationLogsCompanion(')
          ..write('id: $id, ')
          ..write('medicationId: $medicationId, ')
          ..write('date: $date, ')
          ..write('doseIndex: $doseIndex, ')
          ..write('status: $status, ')
          ..write('takenAt: $takenAt')
          ..write(')'))
        .toString();
  }
}

class $SettingsEntriesTable extends SettingsEntries
    with TableInfo<$SettingsEntriesTable, SettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    check: () => id.equals(1),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _onboardingDoneMeta = const VerificationMeta(
    'onboardingDone',
  );
  @override
  late final GeneratedColumn<bool> onboardingDone = GeneratedColumn<bool>(
    'onboarding_done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("onboarding_done" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _averageCycleLengthMeta =
      const VerificationMeta('averageCycleLength');
  @override
  late final GeneratedColumn<int> averageCycleLength = GeneratedColumn<int>(
    'average_cycle_length',
    aliasedName,
    false,
    check: () => ComparableExpr(
      averageCycleLength,
    ).isBetweenValues(AppSettings.minCycleLength, AppSettings.maxCycleLength),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(AppSettings.defaultCycleLength),
  );
  static const VerificationMeta _averagePeriodLengthMeta =
      const VerificationMeta('averagePeriodLength');
  @override
  late final GeneratedColumn<int> averagePeriodLength = GeneratedColumn<int>(
    'average_period_length',
    aliasedName,
    false,
    check: () => ComparableExpr(
      averagePeriodLength,
    ).isBetweenValues(AppSettings.minPeriodLength, AppSettings.maxPeriodLength),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(AppSettings.defaultPeriodLength),
  );
  @override
  late final GeneratedColumnWithTypeConverter<LifeStage, String> lifeStage =
      GeneratedColumn<String>(
        'life_stage',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(LifeStage.track.name),
      ).withConverter<LifeStage>($SettingsEntriesTable.$converterlifeStage);
  @override
  late final GeneratedColumnWithTypeConverter<Set<ConditionMode>, String>
  conditionModes =
      GeneratedColumn<String>(
        'condition_modes',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      ).withConverter<Set<ConditionMode>>(
        $SettingsEntriesTable.$converterconditionModes,
      );
  @override
  late final GeneratedColumnWithTypeConverter<ThemeChoice, String> theme =
      GeneratedColumn<String>(
        'theme',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(ThemeChoice.dustyRose.name),
      ).withConverter<ThemeChoice>($SettingsEntriesTable.$convertertheme);
  @override
  late final GeneratedColumnWithTypeConverter<AppThemeMode, String> themeMode =
      GeneratedColumn<String>(
        'theme_mode',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(AppThemeMode.system.name),
      ).withConverter<AppThemeMode>($SettingsEntriesTable.$converterthemeMode);
  static const VerificationMeta _discreetModeMeta = const VerificationMeta(
    'discreetMode',
  );
  @override
  late final GeneratedColumn<bool> discreetMode = GeneratedColumn<bool>(
    'discreet_mode',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("discreet_mode" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<LockType, String> lockType =
      GeneratedColumn<String>(
        'lock_type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(LockType.none.name),
      ).withConverter<LockType>($SettingsEntriesTable.$converterlockType);
  static const VerificationMeta _autoLockSecondsMeta = const VerificationMeta(
    'autoLockSeconds',
  );
  @override
  late final GeneratedColumn<int> autoLockSeconds = GeneratedColumn<int>(
    'auto_lock_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(60),
  );
  @override
  late final GeneratedColumnWithTypeConverter<TemperatureUnit, String>
  temperatureUnit =
      GeneratedColumn<String>(
        'temperature_unit',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(TemperatureUnit.celsius.name),
      ).withConverter<TemperatureUnit>(
        $SettingsEntriesTable.$convertertemperatureUnit,
      );
  static const VerificationMeta _localeCodeMeta = const VerificationMeta(
    'localeCode',
  );
  @override
  late final GeneratedColumn<String> localeCode = GeneratedColumn<String>(
    'locale_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aiAssistantEnabledMeta =
      const VerificationMeta('aiAssistantEnabled');
  @override
  late final GeneratedColumn<bool> aiAssistantEnabled = GeneratedColumn<bool>(
    'ai_assistant_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ai_assistant_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate?, int> stageStartedOn =
      GeneratedColumn<int>(
        'stage_started_on',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<LocalDate?>(
        $SettingsEntriesTable.$converterstageStartedOnn,
      );
  static const VerificationMeta _hideInRecentsMeta = const VerificationMeta(
    'hideInRecents',
  );
  @override
  late final GeneratedColumn<bool> hideInRecents = GeneratedColumn<bool>(
    'hide_in_recents',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("hide_in_recents" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _discreetIconMeta = const VerificationMeta(
    'discreetIcon',
  );
  @override
  late final GeneratedColumn<bool> discreetIcon = GeneratedColumn<bool>(
    'discreet_icon',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("discreet_icon" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _userNameMeta = const VerificationMeta(
    'userName',
  );
  @override
  late final GeneratedColumn<String> userName = GeneratedColumn<String>(
    'user_name',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _askTithiSuggestionsSeenMeta =
      const VerificationMeta('askTithiSuggestionsSeen');
  @override
  late final GeneratedColumn<bool> askTithiSuggestionsSeen =
      GeneratedColumn<bool>(
        'ask_tithi_suggestions_seen',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("ask_tithi_suggestions_seen" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _weightEnabledMeta = const VerificationMeta(
    'weightEnabled',
  );
  @override
  late final GeneratedColumn<bool> weightEnabled = GeneratedColumn<bool>(
    'weight_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("weight_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<WeightUnit, String> weightUnit =
      GeneratedColumn<String>(
        'weight_unit',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(WeightUnit.kg.name),
      ).withConverter<WeightUnit>($SettingsEntriesTable.$converterweightUnit);
  static const VerificationMeta _goalWeightKgMeta = const VerificationMeta(
    'goalWeightKg',
  );
  @override
  late final GeneratedColumn<double> goalWeightKg = GeneratedColumn<double>(
    'goal_weight_kg',
    aliasedName,
    true,
    check: () =>
        ComparableExpr(goalWeightKg)
            .isBetweenValues(AppSettings.minWeightKg, AppSettings.maxWeightKg),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hapticsEnabledMeta = const VerificationMeta(
    'hapticsEnabled',
  );
  @override
  late final GeneratedColumn<bool> hapticsEnabled = GeneratedColumn<bool>(
    'haptics_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("haptics_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate?, int>
  lateSnoozedUntil =
      GeneratedColumn<int>(
        'late_snoozed_until',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<LocalDate?>(
        $SettingsEntriesTable.$converterlateSnoozedUntiln,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    onboardingDone,
    averageCycleLength,
    averagePeriodLength,
    lifeStage,
    conditionModes,
    theme,
    themeMode,
    discreetMode,
    lockType,
    autoLockSeconds,
    temperatureUnit,
    localeCode,
    aiAssistantEnabled,
    stageStartedOn,
    hideInRecents,
    discreetIcon,
    userName,
    askTithiSuggestionsSeen,
    weightEnabled,
    weightUnit,
    goalWeightKg,
    hapticsEnabled,
    lateSnoozedUntil,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('onboarding_done')) {
      context.handle(
        _onboardingDoneMeta,
        onboardingDone.isAcceptableOrUnknown(
          data['onboarding_done']!,
          _onboardingDoneMeta,
        ),
      );
    }
    if (data.containsKey('average_cycle_length')) {
      context.handle(
        _averageCycleLengthMeta,
        averageCycleLength.isAcceptableOrUnknown(
          data['average_cycle_length']!,
          _averageCycleLengthMeta,
        ),
      );
    }
    if (data.containsKey('average_period_length')) {
      context.handle(
        _averagePeriodLengthMeta,
        averagePeriodLength.isAcceptableOrUnknown(
          data['average_period_length']!,
          _averagePeriodLengthMeta,
        ),
      );
    }
    if (data.containsKey('discreet_mode')) {
      context.handle(
        _discreetModeMeta,
        discreetMode.isAcceptableOrUnknown(
          data['discreet_mode']!,
          _discreetModeMeta,
        ),
      );
    }
    if (data.containsKey('auto_lock_seconds')) {
      context.handle(
        _autoLockSecondsMeta,
        autoLockSeconds.isAcceptableOrUnknown(
          data['auto_lock_seconds']!,
          _autoLockSecondsMeta,
        ),
      );
    }
    if (data.containsKey('locale_code')) {
      context.handle(
        _localeCodeMeta,
        localeCode.isAcceptableOrUnknown(data['locale_code']!, _localeCodeMeta),
      );
    }
    if (data.containsKey('ai_assistant_enabled')) {
      context.handle(
        _aiAssistantEnabledMeta,
        aiAssistantEnabled.isAcceptableOrUnknown(
          data['ai_assistant_enabled']!,
          _aiAssistantEnabledMeta,
        ),
      );
    }
    if (data.containsKey('hide_in_recents')) {
      context.handle(
        _hideInRecentsMeta,
        hideInRecents.isAcceptableOrUnknown(
          data['hide_in_recents']!,
          _hideInRecentsMeta,
        ),
      );
    }
    if (data.containsKey('discreet_icon')) {
      context.handle(
        _discreetIconMeta,
        discreetIcon.isAcceptableOrUnknown(
          data['discreet_icon']!,
          _discreetIconMeta,
        ),
      );
    }
    if (data.containsKey('user_name')) {
      context.handle(
        _userNameMeta,
        userName.isAcceptableOrUnknown(data['user_name']!, _userNameMeta),
      );
    }
    if (data.containsKey('ask_tithi_suggestions_seen')) {
      context.handle(
        _askTithiSuggestionsSeenMeta,
        askTithiSuggestionsSeen.isAcceptableOrUnknown(
          data['ask_tithi_suggestions_seen']!,
          _askTithiSuggestionsSeenMeta,
        ),
      );
    }
    if (data.containsKey('weight_enabled')) {
      context.handle(
        _weightEnabledMeta,
        weightEnabled.isAcceptableOrUnknown(
          data['weight_enabled']!,
          _weightEnabledMeta,
        ),
      );
    }
    if (data.containsKey('goal_weight_kg')) {
      context.handle(
        _goalWeightKgMeta,
        goalWeightKg.isAcceptableOrUnknown(
          data['goal_weight_kg']!,
          _goalWeightKgMeta,
        ),
      );
    }
    if (data.containsKey('haptics_enabled')) {
      context.handle(
        _hapticsEnabledMeta,
        hapticsEnabled.isAcceptableOrUnknown(
          data['haptics_enabled']!,
          _hapticsEnabledMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      onboardingDone: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}onboarding_done'],
      )!,
      averageCycleLength: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}average_cycle_length'],
      )!,
      averagePeriodLength: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}average_period_length'],
      )!,
      lifeStage: $SettingsEntriesTable.$converterlifeStage.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}life_stage'],
        )!,
      ),
      conditionModes: $SettingsEntriesTable.$converterconditionModes.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}condition_modes'],
        )!,
      ),
      theme: $SettingsEntriesTable.$convertertheme.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}theme'],
        )!,
      ),
      themeMode: $SettingsEntriesTable.$converterthemeMode.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}theme_mode'],
        )!,
      ),
      discreetMode: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}discreet_mode'],
      )!,
      lockType: $SettingsEntriesTable.$converterlockType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}lock_type'],
        )!,
      ),
      autoLockSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}auto_lock_seconds'],
      )!,
      temperatureUnit: $SettingsEntriesTable.$convertertemperatureUnit.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}temperature_unit'],
        )!,
      ),
      localeCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locale_code'],
      ),
      aiAssistantEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ai_assistant_enabled'],
      )!,
      stageStartedOn: $SettingsEntriesTable.$converterstageStartedOnn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}stage_started_on'],
        ),
      ),
      hideInRecents: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}hide_in_recents'],
      )!,
      discreetIcon: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}discreet_icon'],
      )!,
      userName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_name'],
      ),
      askTithiSuggestionsSeen: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ask_tithi_suggestions_seen'],
      )!,
      weightEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}weight_enabled'],
      )!,
      weightUnit: $SettingsEntriesTable.$converterweightUnit.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}weight_unit'],
        )!,
      ),
      goalWeightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}goal_weight_kg'],
      ),
      hapticsEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}haptics_enabled'],
      )!,
      lateSnoozedUntil: $SettingsEntriesTable.$converterlateSnoozedUntiln
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.int,
              data['${effectivePrefix}late_snoozed_until'],
            ),
          ),
    );
  }

  @override
  $SettingsEntriesTable createAlias(String alias) {
    return $SettingsEntriesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<LifeStage, String, String> $converterlifeStage =
      const EnumNameConverter<LifeStage>(LifeStage.values);
  static TypeConverter<Set<ConditionMode>, String> $converterconditionModes =
      const ConditionModesConverter();
  static JsonTypeConverter2<ThemeChoice, String, String> $convertertheme =
      const EnumNameConverter<ThemeChoice>(ThemeChoice.values);
  static JsonTypeConverter2<AppThemeMode, String, String> $converterthemeMode =
      const EnumNameConverter<AppThemeMode>(AppThemeMode.values);
  static JsonTypeConverter2<LockType, String, String> $converterlockType =
      const EnumNameConverter<LockType>(LockType.values);
  static JsonTypeConverter2<TemperatureUnit, String, String>
  $convertertemperatureUnit = const EnumNameConverter<TemperatureUnit>(
    TemperatureUnit.values,
  );
  static TypeConverter<LocalDate, int> $converterstageStartedOn =
      const LocalDateConverter();
  static TypeConverter<LocalDate?, int?> $converterstageStartedOnn =
      NullAwareTypeConverter.wrap($converterstageStartedOn);
  static JsonTypeConverter2<WeightUnit, String, String> $converterweightUnit =
      const EnumNameConverter<WeightUnit>(WeightUnit.values);
  static TypeConverter<LocalDate, int> $converterlateSnoozedUntil =
      const LocalDateConverter();
  static TypeConverter<LocalDate?, int?> $converterlateSnoozedUntiln =
      NullAwareTypeConverter.wrap($converterlateSnoozedUntil);
}

class SettingsRow extends DataClass implements Insertable<SettingsRow> {
  final int id;
  final bool onboardingDone;
  final int averageCycleLength;
  final int averagePeriodLength;
  final LifeStage lifeStage;
  final Set<ConditionMode> conditionModes;
  final ThemeChoice theme;
  final AppThemeMode themeMode;
  final bool discreetMode;
  final LockType lockType;
  final int autoLockSeconds;
  final TemperatureUnit temperatureUnit;
  final String? localeCode;
  final bool aiAssistantEnabled;

  /// Added in schema v3 (Phase 4).
  final LocalDate? stageStartedOn;

  /// Added in schema v5 (Phase 9).
  final bool hideInRecents;
  final bool discreetIcon;

  /// Added in schema v6 (revision Phase 2): what the user likes to be
  /// called (null when skipped). `ask_tithi_suggestions_seen` is no longer
  /// read: the suggestions now follow each chat instead of the install. It
  /// stays so the schema (and older backups) need no migration.
  final String? userName;
  final bool askTithiSuggestionsSeen;

  /// Added in schema v7 (revision Phase 4): weight tracking, off by default.
  final bool weightEnabled;
  final WeightUnit weightUnit;
  final double? goalWeightKg;

  /// Added in schema v9 (revision Phase 7): light haptic feedback (on by
  /// default), and the day the "Is your period here?" question may come
  /// back after "Not yet" or "Remind me tomorrow".
  final bool hapticsEnabled;
  final LocalDate? lateSnoozedUntil;
  const SettingsRow({
    required this.id,
    required this.onboardingDone,
    required this.averageCycleLength,
    required this.averagePeriodLength,
    required this.lifeStage,
    required this.conditionModes,
    required this.theme,
    required this.themeMode,
    required this.discreetMode,
    required this.lockType,
    required this.autoLockSeconds,
    required this.temperatureUnit,
    this.localeCode,
    required this.aiAssistantEnabled,
    this.stageStartedOn,
    required this.hideInRecents,
    required this.discreetIcon,
    this.userName,
    required this.askTithiSuggestionsSeen,
    required this.weightEnabled,
    required this.weightUnit,
    this.goalWeightKg,
    required this.hapticsEnabled,
    this.lateSnoozedUntil,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['onboarding_done'] = Variable<bool>(onboardingDone);
    map['average_cycle_length'] = Variable<int>(averageCycleLength);
    map['average_period_length'] = Variable<int>(averagePeriodLength);
    {
      map['life_stage'] = Variable<String>(
        $SettingsEntriesTable.$converterlifeStage.toSql(lifeStage),
      );
    }
    {
      map['condition_modes'] = Variable<String>(
        $SettingsEntriesTable.$converterconditionModes.toSql(conditionModes),
      );
    }
    {
      map['theme'] = Variable<String>(
        $SettingsEntriesTable.$convertertheme.toSql(theme),
      );
    }
    {
      map['theme_mode'] = Variable<String>(
        $SettingsEntriesTable.$converterthemeMode.toSql(themeMode),
      );
    }
    map['discreet_mode'] = Variable<bool>(discreetMode);
    {
      map['lock_type'] = Variable<String>(
        $SettingsEntriesTable.$converterlockType.toSql(lockType),
      );
    }
    map['auto_lock_seconds'] = Variable<int>(autoLockSeconds);
    {
      map['temperature_unit'] = Variable<String>(
        $SettingsEntriesTable.$convertertemperatureUnit.toSql(temperatureUnit),
      );
    }
    if (!nullToAbsent || localeCode != null) {
      map['locale_code'] = Variable<String>(localeCode);
    }
    map['ai_assistant_enabled'] = Variable<bool>(aiAssistantEnabled);
    if (!nullToAbsent || stageStartedOn != null) {
      map['stage_started_on'] = Variable<int>(
        $SettingsEntriesTable.$converterstageStartedOnn.toSql(stageStartedOn),
      );
    }
    map['hide_in_recents'] = Variable<bool>(hideInRecents);
    map['discreet_icon'] = Variable<bool>(discreetIcon);
    if (!nullToAbsent || userName != null) {
      map['user_name'] = Variable<String>(userName);
    }
    map['ask_tithi_suggestions_seen'] = Variable<bool>(askTithiSuggestionsSeen);
    map['weight_enabled'] = Variable<bool>(weightEnabled);
    {
      map['weight_unit'] = Variable<String>(
        $SettingsEntriesTable.$converterweightUnit.toSql(weightUnit),
      );
    }
    if (!nullToAbsent || goalWeightKg != null) {
      map['goal_weight_kg'] = Variable<double>(goalWeightKg);
    }
    map['haptics_enabled'] = Variable<bool>(hapticsEnabled);
    if (!nullToAbsent || lateSnoozedUntil != null) {
      map['late_snoozed_until'] = Variable<int>(
        $SettingsEntriesTable.$converterlateSnoozedUntiln.toSql(
          lateSnoozedUntil,
        ),
      );
    }
    return map;
  }

  SettingsEntriesCompanion toCompanion(bool nullToAbsent) {
    return SettingsEntriesCompanion(
      id: Value(id),
      onboardingDone: Value(onboardingDone),
      averageCycleLength: Value(averageCycleLength),
      averagePeriodLength: Value(averagePeriodLength),
      lifeStage: Value(lifeStage),
      conditionModes: Value(conditionModes),
      theme: Value(theme),
      themeMode: Value(themeMode),
      discreetMode: Value(discreetMode),
      lockType: Value(lockType),
      autoLockSeconds: Value(autoLockSeconds),
      temperatureUnit: Value(temperatureUnit),
      localeCode: localeCode == null && nullToAbsent
          ? const Value.absent()
          : Value(localeCode),
      aiAssistantEnabled: Value(aiAssistantEnabled),
      stageStartedOn: stageStartedOn == null && nullToAbsent
          ? const Value.absent()
          : Value(stageStartedOn),
      hideInRecents: Value(hideInRecents),
      discreetIcon: Value(discreetIcon),
      userName: userName == null && nullToAbsent
          ? const Value.absent()
          : Value(userName),
      askTithiSuggestionsSeen: Value(askTithiSuggestionsSeen),
      weightEnabled: Value(weightEnabled),
      weightUnit: Value(weightUnit),
      goalWeightKg: goalWeightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(goalWeightKg),
      hapticsEnabled: Value(hapticsEnabled),
      lateSnoozedUntil: lateSnoozedUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(lateSnoozedUntil),
    );
  }

  factory SettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingsRow(
      id: serializer.fromJson<int>(json['id']),
      onboardingDone: serializer.fromJson<bool>(json['onboardingDone']),
      averageCycleLength: serializer.fromJson<int>(json['averageCycleLength']),
      averagePeriodLength: serializer.fromJson<int>(
        json['averagePeriodLength'],
      ),
      lifeStage: $SettingsEntriesTable.$converterlifeStage.fromJson(
        serializer.fromJson<String>(json['lifeStage']),
      ),
      conditionModes: serializer.fromJson<Set<ConditionMode>>(
        json['conditionModes'],
      ),
      theme: $SettingsEntriesTable.$convertertheme.fromJson(
        serializer.fromJson<String>(json['theme']),
      ),
      themeMode: $SettingsEntriesTable.$converterthemeMode.fromJson(
        serializer.fromJson<String>(json['themeMode']),
      ),
      discreetMode: serializer.fromJson<bool>(json['discreetMode']),
      lockType: $SettingsEntriesTable.$converterlockType.fromJson(
        serializer.fromJson<String>(json['lockType']),
      ),
      autoLockSeconds: serializer.fromJson<int>(json['autoLockSeconds']),
      temperatureUnit: $SettingsEntriesTable.$convertertemperatureUnit.fromJson(
        serializer.fromJson<String>(json['temperatureUnit']),
      ),
      localeCode: serializer.fromJson<String?>(json['localeCode']),
      aiAssistantEnabled: serializer.fromJson<bool>(json['aiAssistantEnabled']),
      stageStartedOn: serializer.fromJson<LocalDate?>(json['stageStartedOn']),
      hideInRecents: serializer.fromJson<bool>(json['hideInRecents']),
      discreetIcon: serializer.fromJson<bool>(json['discreetIcon']),
      userName: serializer.fromJson<String?>(json['userName']),
      askTithiSuggestionsSeen: serializer.fromJson<bool>(
        json['askTithiSuggestionsSeen'],
      ),
      weightEnabled: serializer.fromJson<bool>(json['weightEnabled']),
      weightUnit: $SettingsEntriesTable.$converterweightUnit.fromJson(
        serializer.fromJson<String>(json['weightUnit']),
      ),
      goalWeightKg: serializer.fromJson<double?>(json['goalWeightKg']),
      hapticsEnabled: serializer.fromJson<bool>(json['hapticsEnabled']),
      lateSnoozedUntil: serializer.fromJson<LocalDate?>(
        json['lateSnoozedUntil'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'onboardingDone': serializer.toJson<bool>(onboardingDone),
      'averageCycleLength': serializer.toJson<int>(averageCycleLength),
      'averagePeriodLength': serializer.toJson<int>(averagePeriodLength),
      'lifeStage': serializer.toJson<String>(
        $SettingsEntriesTable.$converterlifeStage.toJson(lifeStage),
      ),
      'conditionModes': serializer.toJson<Set<ConditionMode>>(conditionModes),
      'theme': serializer.toJson<String>(
        $SettingsEntriesTable.$convertertheme.toJson(theme),
      ),
      'themeMode': serializer.toJson<String>(
        $SettingsEntriesTable.$converterthemeMode.toJson(themeMode),
      ),
      'discreetMode': serializer.toJson<bool>(discreetMode),
      'lockType': serializer.toJson<String>(
        $SettingsEntriesTable.$converterlockType.toJson(lockType),
      ),
      'autoLockSeconds': serializer.toJson<int>(autoLockSeconds),
      'temperatureUnit': serializer.toJson<String>(
        $SettingsEntriesTable.$convertertemperatureUnit.toJson(temperatureUnit),
      ),
      'localeCode': serializer.toJson<String?>(localeCode),
      'aiAssistantEnabled': serializer.toJson<bool>(aiAssistantEnabled),
      'stageStartedOn': serializer.toJson<LocalDate?>(stageStartedOn),
      'hideInRecents': serializer.toJson<bool>(hideInRecents),
      'discreetIcon': serializer.toJson<bool>(discreetIcon),
      'userName': serializer.toJson<String?>(userName),
      'askTithiSuggestionsSeen': serializer.toJson<bool>(
        askTithiSuggestionsSeen,
      ),
      'weightEnabled': serializer.toJson<bool>(weightEnabled),
      'weightUnit': serializer.toJson<String>(
        $SettingsEntriesTable.$converterweightUnit.toJson(weightUnit),
      ),
      'goalWeightKg': serializer.toJson<double?>(goalWeightKg),
      'hapticsEnabled': serializer.toJson<bool>(hapticsEnabled),
      'lateSnoozedUntil': serializer.toJson<LocalDate?>(lateSnoozedUntil),
    };
  }

  SettingsRow copyWith({
    int? id,
    bool? onboardingDone,
    int? averageCycleLength,
    int? averagePeriodLength,
    LifeStage? lifeStage,
    Set<ConditionMode>? conditionModes,
    ThemeChoice? theme,
    AppThemeMode? themeMode,
    bool? discreetMode,
    LockType? lockType,
    int? autoLockSeconds,
    TemperatureUnit? temperatureUnit,
    Value<String?> localeCode = const Value.absent(),
    bool? aiAssistantEnabled,
    Value<LocalDate?> stageStartedOn = const Value.absent(),
    bool? hideInRecents,
    bool? discreetIcon,
    Value<String?> userName = const Value.absent(),
    bool? askTithiSuggestionsSeen,
    bool? weightEnabled,
    WeightUnit? weightUnit,
    Value<double?> goalWeightKg = const Value.absent(),
    bool? hapticsEnabled,
    Value<LocalDate?> lateSnoozedUntil = const Value.absent(),
  }) => SettingsRow(
    id: id ?? this.id,
    onboardingDone: onboardingDone ?? this.onboardingDone,
    averageCycleLength: averageCycleLength ?? this.averageCycleLength,
    averagePeriodLength: averagePeriodLength ?? this.averagePeriodLength,
    lifeStage: lifeStage ?? this.lifeStage,
    conditionModes: conditionModes ?? this.conditionModes,
    theme: theme ?? this.theme,
    themeMode: themeMode ?? this.themeMode,
    discreetMode: discreetMode ?? this.discreetMode,
    lockType: lockType ?? this.lockType,
    autoLockSeconds: autoLockSeconds ?? this.autoLockSeconds,
    temperatureUnit: temperatureUnit ?? this.temperatureUnit,
    localeCode: localeCode.present ? localeCode.value : this.localeCode,
    aiAssistantEnabled: aiAssistantEnabled ?? this.aiAssistantEnabled,
    stageStartedOn: stageStartedOn.present
        ? stageStartedOn.value
        : this.stageStartedOn,
    hideInRecents: hideInRecents ?? this.hideInRecents,
    discreetIcon: discreetIcon ?? this.discreetIcon,
    userName: userName.present ? userName.value : this.userName,
    askTithiSuggestionsSeen:
        askTithiSuggestionsSeen ?? this.askTithiSuggestionsSeen,
    weightEnabled: weightEnabled ?? this.weightEnabled,
    weightUnit: weightUnit ?? this.weightUnit,
    goalWeightKg: goalWeightKg.present ? goalWeightKg.value : this.goalWeightKg,
    hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
    lateSnoozedUntil: lateSnoozedUntil.present
        ? lateSnoozedUntil.value
        : this.lateSnoozedUntil,
  );
  SettingsRow copyWithCompanion(SettingsEntriesCompanion data) {
    return SettingsRow(
      id: data.id.present ? data.id.value : this.id,
      onboardingDone: data.onboardingDone.present
          ? data.onboardingDone.value
          : this.onboardingDone,
      averageCycleLength: data.averageCycleLength.present
          ? data.averageCycleLength.value
          : this.averageCycleLength,
      averagePeriodLength: data.averagePeriodLength.present
          ? data.averagePeriodLength.value
          : this.averagePeriodLength,
      lifeStage: data.lifeStage.present ? data.lifeStage.value : this.lifeStage,
      conditionModes: data.conditionModes.present
          ? data.conditionModes.value
          : this.conditionModes,
      theme: data.theme.present ? data.theme.value : this.theme,
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
      discreetMode: data.discreetMode.present
          ? data.discreetMode.value
          : this.discreetMode,
      lockType: data.lockType.present ? data.lockType.value : this.lockType,
      autoLockSeconds: data.autoLockSeconds.present
          ? data.autoLockSeconds.value
          : this.autoLockSeconds,
      temperatureUnit: data.temperatureUnit.present
          ? data.temperatureUnit.value
          : this.temperatureUnit,
      localeCode: data.localeCode.present
          ? data.localeCode.value
          : this.localeCode,
      aiAssistantEnabled: data.aiAssistantEnabled.present
          ? data.aiAssistantEnabled.value
          : this.aiAssistantEnabled,
      stageStartedOn: data.stageStartedOn.present
          ? data.stageStartedOn.value
          : this.stageStartedOn,
      hideInRecents: data.hideInRecents.present
          ? data.hideInRecents.value
          : this.hideInRecents,
      discreetIcon: data.discreetIcon.present
          ? data.discreetIcon.value
          : this.discreetIcon,
      userName: data.userName.present ? data.userName.value : this.userName,
      askTithiSuggestionsSeen: data.askTithiSuggestionsSeen.present
          ? data.askTithiSuggestionsSeen.value
          : this.askTithiSuggestionsSeen,
      weightEnabled: data.weightEnabled.present
          ? data.weightEnabled.value
          : this.weightEnabled,
      weightUnit: data.weightUnit.present
          ? data.weightUnit.value
          : this.weightUnit,
      goalWeightKg: data.goalWeightKg.present
          ? data.goalWeightKg.value
          : this.goalWeightKg,
      hapticsEnabled: data.hapticsEnabled.present
          ? data.hapticsEnabled.value
          : this.hapticsEnabled,
      lateSnoozedUntil: data.lateSnoozedUntil.present
          ? data.lateSnoozedUntil.value
          : this.lateSnoozedUntil,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingsRow(')
          ..write('id: $id, ')
          ..write('onboardingDone: $onboardingDone, ')
          ..write('averageCycleLength: $averageCycleLength, ')
          ..write('averagePeriodLength: $averagePeriodLength, ')
          ..write('lifeStage: $lifeStage, ')
          ..write('conditionModes: $conditionModes, ')
          ..write('theme: $theme, ')
          ..write('themeMode: $themeMode, ')
          ..write('discreetMode: $discreetMode, ')
          ..write('lockType: $lockType, ')
          ..write('autoLockSeconds: $autoLockSeconds, ')
          ..write('temperatureUnit: $temperatureUnit, ')
          ..write('localeCode: $localeCode, ')
          ..write('aiAssistantEnabled: $aiAssistantEnabled, ')
          ..write('stageStartedOn: $stageStartedOn, ')
          ..write('hideInRecents: $hideInRecents, ')
          ..write('discreetIcon: $discreetIcon, ')
          ..write('userName: $userName, ')
          ..write('askTithiSuggestionsSeen: $askTithiSuggestionsSeen, ')
          ..write('weightEnabled: $weightEnabled, ')
          ..write('weightUnit: $weightUnit, ')
          ..write('goalWeightKg: $goalWeightKg, ')
          ..write('hapticsEnabled: $hapticsEnabled, ')
          ..write('lateSnoozedUntil: $lateSnoozedUntil')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    onboardingDone,
    averageCycleLength,
    averagePeriodLength,
    lifeStage,
    conditionModes,
    theme,
    themeMode,
    discreetMode,
    lockType,
    autoLockSeconds,
    temperatureUnit,
    localeCode,
    aiAssistantEnabled,
    stageStartedOn,
    hideInRecents,
    discreetIcon,
    userName,
    askTithiSuggestionsSeen,
    weightEnabled,
    weightUnit,
    goalWeightKg,
    hapticsEnabled,
    lateSnoozedUntil,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingsRow &&
          other.id == this.id &&
          other.onboardingDone == this.onboardingDone &&
          other.averageCycleLength == this.averageCycleLength &&
          other.averagePeriodLength == this.averagePeriodLength &&
          other.lifeStage == this.lifeStage &&
          other.conditionModes == this.conditionModes &&
          other.theme == this.theme &&
          other.themeMode == this.themeMode &&
          other.discreetMode == this.discreetMode &&
          other.lockType == this.lockType &&
          other.autoLockSeconds == this.autoLockSeconds &&
          other.temperatureUnit == this.temperatureUnit &&
          other.localeCode == this.localeCode &&
          other.aiAssistantEnabled == this.aiAssistantEnabled &&
          other.stageStartedOn == this.stageStartedOn &&
          other.hideInRecents == this.hideInRecents &&
          other.discreetIcon == this.discreetIcon &&
          other.userName == this.userName &&
          other.askTithiSuggestionsSeen == this.askTithiSuggestionsSeen &&
          other.weightEnabled == this.weightEnabled &&
          other.weightUnit == this.weightUnit &&
          other.goalWeightKg == this.goalWeightKg &&
          other.hapticsEnabled == this.hapticsEnabled &&
          other.lateSnoozedUntil == this.lateSnoozedUntil);
}

class SettingsEntriesCompanion extends UpdateCompanion<SettingsRow> {
  final Value<int> id;
  final Value<bool> onboardingDone;
  final Value<int> averageCycleLength;
  final Value<int> averagePeriodLength;
  final Value<LifeStage> lifeStage;
  final Value<Set<ConditionMode>> conditionModes;
  final Value<ThemeChoice> theme;
  final Value<AppThemeMode> themeMode;
  final Value<bool> discreetMode;
  final Value<LockType> lockType;
  final Value<int> autoLockSeconds;
  final Value<TemperatureUnit> temperatureUnit;
  final Value<String?> localeCode;
  final Value<bool> aiAssistantEnabled;
  final Value<LocalDate?> stageStartedOn;
  final Value<bool> hideInRecents;
  final Value<bool> discreetIcon;
  final Value<String?> userName;
  final Value<bool> askTithiSuggestionsSeen;
  final Value<bool> weightEnabled;
  final Value<WeightUnit> weightUnit;
  final Value<double?> goalWeightKg;
  final Value<bool> hapticsEnabled;
  final Value<LocalDate?> lateSnoozedUntil;
  const SettingsEntriesCompanion({
    this.id = const Value.absent(),
    this.onboardingDone = const Value.absent(),
    this.averageCycleLength = const Value.absent(),
    this.averagePeriodLength = const Value.absent(),
    this.lifeStage = const Value.absent(),
    this.conditionModes = const Value.absent(),
    this.theme = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.discreetMode = const Value.absent(),
    this.lockType = const Value.absent(),
    this.autoLockSeconds = const Value.absent(),
    this.temperatureUnit = const Value.absent(),
    this.localeCode = const Value.absent(),
    this.aiAssistantEnabled = const Value.absent(),
    this.stageStartedOn = const Value.absent(),
    this.hideInRecents = const Value.absent(),
    this.discreetIcon = const Value.absent(),
    this.userName = const Value.absent(),
    this.askTithiSuggestionsSeen = const Value.absent(),
    this.weightEnabled = const Value.absent(),
    this.weightUnit = const Value.absent(),
    this.goalWeightKg = const Value.absent(),
    this.hapticsEnabled = const Value.absent(),
    this.lateSnoozedUntil = const Value.absent(),
  });
  SettingsEntriesCompanion.insert({
    this.id = const Value.absent(),
    this.onboardingDone = const Value.absent(),
    this.averageCycleLength = const Value.absent(),
    this.averagePeriodLength = const Value.absent(),
    this.lifeStage = const Value.absent(),
    this.conditionModes = const Value.absent(),
    this.theme = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.discreetMode = const Value.absent(),
    this.lockType = const Value.absent(),
    this.autoLockSeconds = const Value.absent(),
    this.temperatureUnit = const Value.absent(),
    this.localeCode = const Value.absent(),
    this.aiAssistantEnabled = const Value.absent(),
    this.stageStartedOn = const Value.absent(),
    this.hideInRecents = const Value.absent(),
    this.discreetIcon = const Value.absent(),
    this.userName = const Value.absent(),
    this.askTithiSuggestionsSeen = const Value.absent(),
    this.weightEnabled = const Value.absent(),
    this.weightUnit = const Value.absent(),
    this.goalWeightKg = const Value.absent(),
    this.hapticsEnabled = const Value.absent(),
    this.lateSnoozedUntil = const Value.absent(),
  });
  static Insertable<SettingsRow> custom({
    Expression<int>? id,
    Expression<bool>? onboardingDone,
    Expression<int>? averageCycleLength,
    Expression<int>? averagePeriodLength,
    Expression<String>? lifeStage,
    Expression<String>? conditionModes,
    Expression<String>? theme,
    Expression<String>? themeMode,
    Expression<bool>? discreetMode,
    Expression<String>? lockType,
    Expression<int>? autoLockSeconds,
    Expression<String>? temperatureUnit,
    Expression<String>? localeCode,
    Expression<bool>? aiAssistantEnabled,
    Expression<int>? stageStartedOn,
    Expression<bool>? hideInRecents,
    Expression<bool>? discreetIcon,
    Expression<String>? userName,
    Expression<bool>? askTithiSuggestionsSeen,
    Expression<bool>? weightEnabled,
    Expression<String>? weightUnit,
    Expression<double>? goalWeightKg,
    Expression<bool>? hapticsEnabled,
    Expression<int>? lateSnoozedUntil,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (onboardingDone != null) 'onboarding_done': onboardingDone,
      if (averageCycleLength != null)
        'average_cycle_length': averageCycleLength,
      if (averagePeriodLength != null)
        'average_period_length': averagePeriodLength,
      if (lifeStage != null) 'life_stage': lifeStage,
      if (conditionModes != null) 'condition_modes': conditionModes,
      if (theme != null) 'theme': theme,
      if (themeMode != null) 'theme_mode': themeMode,
      if (discreetMode != null) 'discreet_mode': discreetMode,
      if (lockType != null) 'lock_type': lockType,
      if (autoLockSeconds != null) 'auto_lock_seconds': autoLockSeconds,
      if (temperatureUnit != null) 'temperature_unit': temperatureUnit,
      if (localeCode != null) 'locale_code': localeCode,
      if (aiAssistantEnabled != null)
        'ai_assistant_enabled': aiAssistantEnabled,
      if (stageStartedOn != null) 'stage_started_on': stageStartedOn,
      if (hideInRecents != null) 'hide_in_recents': hideInRecents,
      if (discreetIcon != null) 'discreet_icon': discreetIcon,
      if (userName != null) 'user_name': userName,
      if (askTithiSuggestionsSeen != null)
        'ask_tithi_suggestions_seen': askTithiSuggestionsSeen,
      if (weightEnabled != null) 'weight_enabled': weightEnabled,
      if (weightUnit != null) 'weight_unit': weightUnit,
      if (goalWeightKg != null) 'goal_weight_kg': goalWeightKg,
      if (hapticsEnabled != null) 'haptics_enabled': hapticsEnabled,
      if (lateSnoozedUntil != null) 'late_snoozed_until': lateSnoozedUntil,
    });
  }

  SettingsEntriesCompanion copyWith({
    Value<int>? id,
    Value<bool>? onboardingDone,
    Value<int>? averageCycleLength,
    Value<int>? averagePeriodLength,
    Value<LifeStage>? lifeStage,
    Value<Set<ConditionMode>>? conditionModes,
    Value<ThemeChoice>? theme,
    Value<AppThemeMode>? themeMode,
    Value<bool>? discreetMode,
    Value<LockType>? lockType,
    Value<int>? autoLockSeconds,
    Value<TemperatureUnit>? temperatureUnit,
    Value<String?>? localeCode,
    Value<bool>? aiAssistantEnabled,
    Value<LocalDate?>? stageStartedOn,
    Value<bool>? hideInRecents,
    Value<bool>? discreetIcon,
    Value<String?>? userName,
    Value<bool>? askTithiSuggestionsSeen,
    Value<bool>? weightEnabled,
    Value<WeightUnit>? weightUnit,
    Value<double?>? goalWeightKg,
    Value<bool>? hapticsEnabled,
    Value<LocalDate?>? lateSnoozedUntil,
  }) {
    return SettingsEntriesCompanion(
      id: id ?? this.id,
      onboardingDone: onboardingDone ?? this.onboardingDone,
      averageCycleLength: averageCycleLength ?? this.averageCycleLength,
      averagePeriodLength: averagePeriodLength ?? this.averagePeriodLength,
      lifeStage: lifeStage ?? this.lifeStage,
      conditionModes: conditionModes ?? this.conditionModes,
      theme: theme ?? this.theme,
      themeMode: themeMode ?? this.themeMode,
      discreetMode: discreetMode ?? this.discreetMode,
      lockType: lockType ?? this.lockType,
      autoLockSeconds: autoLockSeconds ?? this.autoLockSeconds,
      temperatureUnit: temperatureUnit ?? this.temperatureUnit,
      localeCode: localeCode ?? this.localeCode,
      aiAssistantEnabled: aiAssistantEnabled ?? this.aiAssistantEnabled,
      stageStartedOn: stageStartedOn ?? this.stageStartedOn,
      hideInRecents: hideInRecents ?? this.hideInRecents,
      discreetIcon: discreetIcon ?? this.discreetIcon,
      userName: userName ?? this.userName,
      askTithiSuggestionsSeen:
          askTithiSuggestionsSeen ?? this.askTithiSuggestionsSeen,
      weightEnabled: weightEnabled ?? this.weightEnabled,
      weightUnit: weightUnit ?? this.weightUnit,
      goalWeightKg: goalWeightKg ?? this.goalWeightKg,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      lateSnoozedUntil: lateSnoozedUntil ?? this.lateSnoozedUntil,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (onboardingDone.present) {
      map['onboarding_done'] = Variable<bool>(onboardingDone.value);
    }
    if (averageCycleLength.present) {
      map['average_cycle_length'] = Variable<int>(averageCycleLength.value);
    }
    if (averagePeriodLength.present) {
      map['average_period_length'] = Variable<int>(averagePeriodLength.value);
    }
    if (lifeStage.present) {
      map['life_stage'] = Variable<String>(
        $SettingsEntriesTable.$converterlifeStage.toSql(lifeStage.value),
      );
    }
    if (conditionModes.present) {
      map['condition_modes'] = Variable<String>(
        $SettingsEntriesTable.$converterconditionModes.toSql(
          conditionModes.value,
        ),
      );
    }
    if (theme.present) {
      map['theme'] = Variable<String>(
        $SettingsEntriesTable.$convertertheme.toSql(theme.value),
      );
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(
        $SettingsEntriesTable.$converterthemeMode.toSql(themeMode.value),
      );
    }
    if (discreetMode.present) {
      map['discreet_mode'] = Variable<bool>(discreetMode.value);
    }
    if (lockType.present) {
      map['lock_type'] = Variable<String>(
        $SettingsEntriesTable.$converterlockType.toSql(lockType.value),
      );
    }
    if (autoLockSeconds.present) {
      map['auto_lock_seconds'] = Variable<int>(autoLockSeconds.value);
    }
    if (temperatureUnit.present) {
      map['temperature_unit'] = Variable<String>(
        $SettingsEntriesTable.$convertertemperatureUnit.toSql(
          temperatureUnit.value,
        ),
      );
    }
    if (localeCode.present) {
      map['locale_code'] = Variable<String>(localeCode.value);
    }
    if (aiAssistantEnabled.present) {
      map['ai_assistant_enabled'] = Variable<bool>(aiAssistantEnabled.value);
    }
    if (stageStartedOn.present) {
      map['stage_started_on'] = Variable<int>(
        $SettingsEntriesTable.$converterstageStartedOnn.toSql(
          stageStartedOn.value,
        ),
      );
    }
    if (hideInRecents.present) {
      map['hide_in_recents'] = Variable<bool>(hideInRecents.value);
    }
    if (discreetIcon.present) {
      map['discreet_icon'] = Variable<bool>(discreetIcon.value);
    }
    if (userName.present) {
      map['user_name'] = Variable<String>(userName.value);
    }
    if (askTithiSuggestionsSeen.present) {
      map['ask_tithi_suggestions_seen'] = Variable<bool>(
        askTithiSuggestionsSeen.value,
      );
    }
    if (weightEnabled.present) {
      map['weight_enabled'] = Variable<bool>(weightEnabled.value);
    }
    if (weightUnit.present) {
      map['weight_unit'] = Variable<String>(
        $SettingsEntriesTable.$converterweightUnit.toSql(weightUnit.value),
      );
    }
    if (goalWeightKg.present) {
      map['goal_weight_kg'] = Variable<double>(goalWeightKg.value);
    }
    if (hapticsEnabled.present) {
      map['haptics_enabled'] = Variable<bool>(hapticsEnabled.value);
    }
    if (lateSnoozedUntil.present) {
      map['late_snoozed_until'] = Variable<int>(
        $SettingsEntriesTable.$converterlateSnoozedUntiln.toSql(
          lateSnoozedUntil.value,
        ),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsEntriesCompanion(')
          ..write('id: $id, ')
          ..write('onboardingDone: $onboardingDone, ')
          ..write('averageCycleLength: $averageCycleLength, ')
          ..write('averagePeriodLength: $averagePeriodLength, ')
          ..write('lifeStage: $lifeStage, ')
          ..write('conditionModes: $conditionModes, ')
          ..write('theme: $theme, ')
          ..write('themeMode: $themeMode, ')
          ..write('discreetMode: $discreetMode, ')
          ..write('lockType: $lockType, ')
          ..write('autoLockSeconds: $autoLockSeconds, ')
          ..write('temperatureUnit: $temperatureUnit, ')
          ..write('localeCode: $localeCode, ')
          ..write('aiAssistantEnabled: $aiAssistantEnabled, ')
          ..write('stageStartedOn: $stageStartedOn, ')
          ..write('hideInRecents: $hideInRecents, ')
          ..write('discreetIcon: $discreetIcon, ')
          ..write('userName: $userName, ')
          ..write('askTithiSuggestionsSeen: $askTithiSuggestionsSeen, ')
          ..write('weightEnabled: $weightEnabled, ')
          ..write('weightUnit: $weightUnit, ')
          ..write('goalWeightKg: $goalWeightKg, ')
          ..write('hapticsEnabled: $hapticsEnabled, ')
          ..write('lateSnoozedUntil: $lateSnoozedUntil')
          ..write(')'))
        .toString();
  }
}

class $PainLogsTable extends PainLogs
    with TableInfo<$PainLogsTable, PainLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PainLogsTable(this.attachedDatabase, [this._alias]);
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
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, int> date =
      GeneratedColumn<int>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<LocalDate>($PainLogsTable.$converterdate);
  @override
  late final GeneratedColumnWithTypeConverter<BodyRegion, String> region =
      GeneratedColumn<String>(
        'region',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<BodyRegion>($PainLogsTable.$converterregion);
  static const VerificationMeta _intensityMeta = const VerificationMeta(
    'intensity',
  );
  @override
  late final GeneratedColumn<int> intensity = GeneratedColumn<int>(
    'intensity',
    aliasedName,
    false,
    check: () => ComparableExpr(intensity).isBetweenValues(1, 10),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, date, region, intensity];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pain_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<PainLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('intensity')) {
      context.handle(
        _intensityMeta,
        intensity.isAcceptableOrUnknown(data['intensity']!, _intensityMeta),
      );
    } else if (isInserting) {
      context.missing(_intensityMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {date, region},
  ];
  @override
  PainLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PainLogRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: $PainLogsTable.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}date'],
        )!,
      ),
      region: $PainLogsTable.$converterregion.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}region'],
        )!,
      ),
      intensity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}intensity'],
      )!,
    );
  }

  @override
  $PainLogsTable createAlias(String alias) {
    return $PainLogsTable(attachedDatabase, alias);
  }

  static TypeConverter<LocalDate, int> $converterdate =
      const LocalDateConverter();
  static JsonTypeConverter2<BodyRegion, String, String> $converterregion =
      const EnumNameConverter<BodyRegion>(BodyRegion.values);
}

class PainLogRow extends DataClass implements Insertable<PainLogRow> {
  final int id;
  final LocalDate date;
  final BodyRegion region;
  final int intensity;
  const PainLogRow({
    required this.id,
    required this.date,
    required this.region,
    required this.intensity,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['date'] = Variable<int>($PainLogsTable.$converterdate.toSql(date));
    }
    {
      map['region'] = Variable<String>(
        $PainLogsTable.$converterregion.toSql(region),
      );
    }
    map['intensity'] = Variable<int>(intensity);
    return map;
  }

  PainLogsCompanion toCompanion(bool nullToAbsent) {
    return PainLogsCompanion(
      id: Value(id),
      date: Value(date),
      region: Value(region),
      intensity: Value(intensity),
    );
  }

  factory PainLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PainLogRow(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<LocalDate>(json['date']),
      region: $PainLogsTable.$converterregion.fromJson(
        serializer.fromJson<String>(json['region']),
      ),
      intensity: serializer.fromJson<int>(json['intensity']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<LocalDate>(date),
      'region': serializer.toJson<String>(
        $PainLogsTable.$converterregion.toJson(region),
      ),
      'intensity': serializer.toJson<int>(intensity),
    };
  }

  PainLogRow copyWith({
    int? id,
    LocalDate? date,
    BodyRegion? region,
    int? intensity,
  }) => PainLogRow(
    id: id ?? this.id,
    date: date ?? this.date,
    region: region ?? this.region,
    intensity: intensity ?? this.intensity,
  );
  PainLogRow copyWithCompanion(PainLogsCompanion data) {
    return PainLogRow(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      region: data.region.present ? data.region.value : this.region,
      intensity: data.intensity.present ? data.intensity.value : this.intensity,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PainLogRow(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('region: $region, ')
          ..write('intensity: $intensity')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, date, region, intensity);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PainLogRow &&
          other.id == this.id &&
          other.date == this.date &&
          other.region == this.region &&
          other.intensity == this.intensity);
}

class PainLogsCompanion extends UpdateCompanion<PainLogRow> {
  final Value<int> id;
  final Value<LocalDate> date;
  final Value<BodyRegion> region;
  final Value<int> intensity;
  const PainLogsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.region = const Value.absent(),
    this.intensity = const Value.absent(),
  });
  PainLogsCompanion.insert({
    this.id = const Value.absent(),
    required LocalDate date,
    required BodyRegion region,
    required int intensity,
  }) : date = Value(date),
       region = Value(region),
       intensity = Value(intensity);
  static Insertable<PainLogRow> custom({
    Expression<int>? id,
    Expression<int>? date,
    Expression<String>? region,
    Expression<int>? intensity,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (region != null) 'region': region,
      if (intensity != null) 'intensity': intensity,
    });
  }

  PainLogsCompanion copyWith({
    Value<int>? id,
    Value<LocalDate>? date,
    Value<BodyRegion>? region,
    Value<int>? intensity,
  }) {
    return PainLogsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      region: region ?? this.region,
      intensity: intensity ?? this.intensity,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<int>(
        $PainLogsTable.$converterdate.toSql(date.value),
      );
    }
    if (region.present) {
      map['region'] = Variable<String>(
        $PainLogsTable.$converterregion.toSql(region.value),
      );
    }
    if (intensity.present) {
      map['intensity'] = Variable<int>(intensity.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PainLogsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('region: $region, ')
          ..write('intensity: $intensity')
          ..write(')'))
        .toString();
  }
}

class $ProductLogsTable extends ProductLogs
    with TableInfo<$ProductLogsTable, ProductLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductLogsTable(this.attachedDatabase, [this._alias]);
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
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, int> date =
      GeneratedColumn<int>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<LocalDate>($ProductLogsTable.$converterdate);
  @override
  late final GeneratedColumnWithTypeConverter<PeriodProduct, String> product =
      GeneratedColumn<String>(
        'product',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<PeriodProduct>($ProductLogsTable.$converterproduct);
  static const VerificationMeta _countMeta = const VerificationMeta('count');
  @override
  late final GeneratedColumn<int> count = GeneratedColumn<int>(
    'count',
    aliasedName,
    false,
    check: () => ComparableExpr(count).isBetweenValues(1, ProductLog.maxCount),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastChangedAtMeta = const VerificationMeta(
    'lastChangedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastChangedAt =
      GeneratedColumn<DateTime>(
        'last_changed_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    date,
    product,
    count,
    lastChangedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'product_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('count')) {
      context.handle(
        _countMeta,
        count.isAcceptableOrUnknown(data['count']!, _countMeta),
      );
    } else if (isInserting) {
      context.missing(_countMeta);
    }
    if (data.containsKey('last_changed_at')) {
      context.handle(
        _lastChangedAtMeta,
        lastChangedAt.isAcceptableOrUnknown(
          data['last_changed_at']!,
          _lastChangedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {date, product},
  ];
  @override
  ProductLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductLogRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: $ProductLogsTable.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}date'],
        )!,
      ),
      product: $ProductLogsTable.$converterproduct.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}product'],
        )!,
      ),
      count: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}count'],
      )!,
      lastChangedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_changed_at'],
      ),
    );
  }

  @override
  $ProductLogsTable createAlias(String alias) {
    return $ProductLogsTable(attachedDatabase, alias);
  }

  static TypeConverter<LocalDate, int> $converterdate =
      const LocalDateConverter();
  static JsonTypeConverter2<PeriodProduct, String, String> $converterproduct =
      const EnumNameConverter<PeriodProduct>(PeriodProduct.values);
}

class ProductLogRow extends DataClass implements Insertable<ProductLogRow> {
  final int id;
  final LocalDate date;
  final PeriodProduct product;
  final int count;

  /// Added in v4: when the count last went up today, for the change
  /// reminder. Null for older rows and for days other than today.
  final DateTime? lastChangedAt;
  const ProductLogRow({
    required this.id,
    required this.date,
    required this.product,
    required this.count,
    this.lastChangedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['date'] = Variable<int>($ProductLogsTable.$converterdate.toSql(date));
    }
    {
      map['product'] = Variable<String>(
        $ProductLogsTable.$converterproduct.toSql(product),
      );
    }
    map['count'] = Variable<int>(count);
    if (!nullToAbsent || lastChangedAt != null) {
      map['last_changed_at'] = Variable<DateTime>(lastChangedAt);
    }
    return map;
  }

  ProductLogsCompanion toCompanion(bool nullToAbsent) {
    return ProductLogsCompanion(
      id: Value(id),
      date: Value(date),
      product: Value(product),
      count: Value(count),
      lastChangedAt: lastChangedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastChangedAt),
    );
  }

  factory ProductLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductLogRow(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<LocalDate>(json['date']),
      product: $ProductLogsTable.$converterproduct.fromJson(
        serializer.fromJson<String>(json['product']),
      ),
      count: serializer.fromJson<int>(json['count']),
      lastChangedAt: serializer.fromJson<DateTime?>(json['lastChangedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<LocalDate>(date),
      'product': serializer.toJson<String>(
        $ProductLogsTable.$converterproduct.toJson(product),
      ),
      'count': serializer.toJson<int>(count),
      'lastChangedAt': serializer.toJson<DateTime?>(lastChangedAt),
    };
  }

  ProductLogRow copyWith({
    int? id,
    LocalDate? date,
    PeriodProduct? product,
    int? count,
    Value<DateTime?> lastChangedAt = const Value.absent(),
  }) => ProductLogRow(
    id: id ?? this.id,
    date: date ?? this.date,
    product: product ?? this.product,
    count: count ?? this.count,
    lastChangedAt: lastChangedAt.present
        ? lastChangedAt.value
        : this.lastChangedAt,
  );
  ProductLogRow copyWithCompanion(ProductLogsCompanion data) {
    return ProductLogRow(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      product: data.product.present ? data.product.value : this.product,
      count: data.count.present ? data.count.value : this.count,
      lastChangedAt: data.lastChangedAt.present
          ? data.lastChangedAt.value
          : this.lastChangedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductLogRow(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('product: $product, ')
          ..write('count: $count, ')
          ..write('lastChangedAt: $lastChangedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, date, product, count, lastChangedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductLogRow &&
          other.id == this.id &&
          other.date == this.date &&
          other.product == this.product &&
          other.count == this.count &&
          other.lastChangedAt == this.lastChangedAt);
}

class ProductLogsCompanion extends UpdateCompanion<ProductLogRow> {
  final Value<int> id;
  final Value<LocalDate> date;
  final Value<PeriodProduct> product;
  final Value<int> count;
  final Value<DateTime?> lastChangedAt;
  const ProductLogsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.product = const Value.absent(),
    this.count = const Value.absent(),
    this.lastChangedAt = const Value.absent(),
  });
  ProductLogsCompanion.insert({
    this.id = const Value.absent(),
    required LocalDate date,
    required PeriodProduct product,
    required int count,
    this.lastChangedAt = const Value.absent(),
  }) : date = Value(date),
       product = Value(product),
       count = Value(count);
  static Insertable<ProductLogRow> custom({
    Expression<int>? id,
    Expression<int>? date,
    Expression<String>? product,
    Expression<int>? count,
    Expression<DateTime>? lastChangedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (product != null) 'product': product,
      if (count != null) 'count': count,
      if (lastChangedAt != null) 'last_changed_at': lastChangedAt,
    });
  }

  ProductLogsCompanion copyWith({
    Value<int>? id,
    Value<LocalDate>? date,
    Value<PeriodProduct>? product,
    Value<int>? count,
    Value<DateTime?>? lastChangedAt,
  }) {
    return ProductLogsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      product: product ?? this.product,
      count: count ?? this.count,
      lastChangedAt: lastChangedAt ?? this.lastChangedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<int>(
        $ProductLogsTable.$converterdate.toSql(date.value),
      );
    }
    if (product.present) {
      map['product'] = Variable<String>(
        $ProductLogsTable.$converterproduct.toSql(product.value),
      );
    }
    if (count.present) {
      map['count'] = Variable<int>(count.value);
    }
    if (lastChangedAt.present) {
      map['last_changed_at'] = Variable<DateTime>(lastChangedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductLogsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('product: $product, ')
          ..write('count: $count, ')
          ..write('lastChangedAt: $lastChangedAt')
          ..write(')'))
        .toString();
  }
}

class $RemindersTable extends Reminders
    with TableInfo<$RemindersTable, ReminderRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RemindersTable(this.attachedDatabase, [this._alias]);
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
  @override
  late final GeneratedColumnWithTypeConverter<ReminderType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
      ).withConverter<ReminderType>($RemindersTable.$convertertype);
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _minuteOfDayMeta = const VerificationMeta(
    'minuteOfDay',
  );
  @override
  late final GeneratedColumn<int> minuteOfDay = GeneratedColumn<int>(
    'minute_of_day',
    aliasedName,
    false,
    check: () => ComparableExpr(minuteOfDay).isBetweenValues(0, 24 * 60 - 1),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(9 * 60),
  );
  static const VerificationMeta _leadDaysMeta = const VerificationMeta(
    'leadDays',
  );
  @override
  late final GeneratedColumn<int> leadDays = GeneratedColumn<int>(
    'lead_days',
    aliasedName,
    false,
    check: () =>
        ComparableExpr(leadDays)
            .isBetweenValues(0, ReminderSetting.maxLeadDays),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _intervalHoursMeta = const VerificationMeta(
    'intervalHours',
  );
  @override
  late final GeneratedColumn<int> intervalHours = GeneratedColumn<int>(
    'interval_hours',
    aliasedName,
    false,
    check: () => ComparableExpr(intervalHours).isBetweenValues(
      ReminderSetting.minIntervalHours,
      ReminderSetting.maxIntervalHours,
    ),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(ReminderSetting.defaultIntervalHours),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    enabled,
    minuteOfDay,
    leadDays,
    intervalHours,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminders';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReminderRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('minute_of_day')) {
      context.handle(
        _minuteOfDayMeta,
        minuteOfDay.isAcceptableOrUnknown(
          data['minute_of_day']!,
          _minuteOfDayMeta,
        ),
      );
    }
    if (data.containsKey('lead_days')) {
      context.handle(
        _leadDaysMeta,
        leadDays.isAcceptableOrUnknown(data['lead_days']!, _leadDaysMeta),
      );
    }
    if (data.containsKey('interval_hours')) {
      context.handle(
        _intervalHoursMeta,
        intervalHours.isAcceptableOrUnknown(
          data['interval_hours']!,
          _intervalHoursMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReminderRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReminderRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      type: $RemindersTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      minuteOfDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minute_of_day'],
      )!,
      leadDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lead_days'],
      )!,
      intervalHours: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_hours'],
      )!,
    );
  }

  @override
  $RemindersTable createAlias(String alias) {
    return $RemindersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ReminderType, String, String> $convertertype =
      const EnumNameConverter<ReminderType>(ReminderType.values);
}

class ReminderRow extends DataClass implements Insertable<ReminderRow> {
  final int id;
  final ReminderType type;
  final bool enabled;

  /// Minutes after midnight.
  final int minuteOfDay;
  final int leadDays;
  final int intervalHours;
  const ReminderRow({
    required this.id,
    required this.type,
    required this.enabled,
    required this.minuteOfDay,
    required this.leadDays,
    required this.intervalHours,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['type'] = Variable<String>(
        $RemindersTable.$convertertype.toSql(type),
      );
    }
    map['enabled'] = Variable<bool>(enabled);
    map['minute_of_day'] = Variable<int>(minuteOfDay);
    map['lead_days'] = Variable<int>(leadDays);
    map['interval_hours'] = Variable<int>(intervalHours);
    return map;
  }

  RemindersCompanion toCompanion(bool nullToAbsent) {
    return RemindersCompanion(
      id: Value(id),
      type: Value(type),
      enabled: Value(enabled),
      minuteOfDay: Value(minuteOfDay),
      leadDays: Value(leadDays),
      intervalHours: Value(intervalHours),
    );
  }

  factory ReminderRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReminderRow(
      id: serializer.fromJson<int>(json['id']),
      type: $RemindersTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      enabled: serializer.fromJson<bool>(json['enabled']),
      minuteOfDay: serializer.fromJson<int>(json['minuteOfDay']),
      leadDays: serializer.fromJson<int>(json['leadDays']),
      intervalHours: serializer.fromJson<int>(json['intervalHours']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'type': serializer.toJson<String>(
        $RemindersTable.$convertertype.toJson(type),
      ),
      'enabled': serializer.toJson<bool>(enabled),
      'minuteOfDay': serializer.toJson<int>(minuteOfDay),
      'leadDays': serializer.toJson<int>(leadDays),
      'intervalHours': serializer.toJson<int>(intervalHours),
    };
  }

  ReminderRow copyWith({
    int? id,
    ReminderType? type,
    bool? enabled,
    int? minuteOfDay,
    int? leadDays,
    int? intervalHours,
  }) => ReminderRow(
    id: id ?? this.id,
    type: type ?? this.type,
    enabled: enabled ?? this.enabled,
    minuteOfDay: minuteOfDay ?? this.minuteOfDay,
    leadDays: leadDays ?? this.leadDays,
    intervalHours: intervalHours ?? this.intervalHours,
  );
  ReminderRow copyWithCompanion(RemindersCompanion data) {
    return ReminderRow(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      minuteOfDay: data.minuteOfDay.present
          ? data.minuteOfDay.value
          : this.minuteOfDay,
      leadDays: data.leadDays.present ? data.leadDays.value : this.leadDays,
      intervalHours: data.intervalHours.present
          ? data.intervalHours.value
          : this.intervalHours,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReminderRow(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('enabled: $enabled, ')
          ..write('minuteOfDay: $minuteOfDay, ')
          ..write('leadDays: $leadDays, ')
          ..write('intervalHours: $intervalHours')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, type, enabled, minuteOfDay, leadDays, intervalHours);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReminderRow &&
          other.id == this.id &&
          other.type == this.type &&
          other.enabled == this.enabled &&
          other.minuteOfDay == this.minuteOfDay &&
          other.leadDays == this.leadDays &&
          other.intervalHours == this.intervalHours);
}

class RemindersCompanion extends UpdateCompanion<ReminderRow> {
  final Value<int> id;
  final Value<ReminderType> type;
  final Value<bool> enabled;
  final Value<int> minuteOfDay;
  final Value<int> leadDays;
  final Value<int> intervalHours;
  const RemindersCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.enabled = const Value.absent(),
    this.minuteOfDay = const Value.absent(),
    this.leadDays = const Value.absent(),
    this.intervalHours = const Value.absent(),
  });
  RemindersCompanion.insert({
    this.id = const Value.absent(),
    required ReminderType type,
    this.enabled = const Value.absent(),
    this.minuteOfDay = const Value.absent(),
    this.leadDays = const Value.absent(),
    this.intervalHours = const Value.absent(),
  }) : type = Value(type);
  static Insertable<ReminderRow> custom({
    Expression<int>? id,
    Expression<String>? type,
    Expression<bool>? enabled,
    Expression<int>? minuteOfDay,
    Expression<int>? leadDays,
    Expression<int>? intervalHours,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (enabled != null) 'enabled': enabled,
      if (minuteOfDay != null) 'minute_of_day': minuteOfDay,
      if (leadDays != null) 'lead_days': leadDays,
      if (intervalHours != null) 'interval_hours': intervalHours,
    });
  }

  RemindersCompanion copyWith({
    Value<int>? id,
    Value<ReminderType>? type,
    Value<bool>? enabled,
    Value<int>? minuteOfDay,
    Value<int>? leadDays,
    Value<int>? intervalHours,
  }) {
    return RemindersCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      enabled: enabled ?? this.enabled,
      minuteOfDay: minuteOfDay ?? this.minuteOfDay,
      leadDays: leadDays ?? this.leadDays,
      intervalHours: intervalHours ?? this.intervalHours,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $RemindersTable.$convertertype.toSql(type.value),
      );
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (minuteOfDay.present) {
      map['minute_of_day'] = Variable<int>(minuteOfDay.value);
    }
    if (leadDays.present) {
      map['lead_days'] = Variable<int>(leadDays.value);
    }
    if (intervalHours.present) {
      map['interval_hours'] = Variable<int>(intervalHours.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RemindersCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('enabled: $enabled, ')
          ..write('minuteOfDay: $minuteOfDay, ')
          ..write('leadDays: $leadDays, ')
          ..write('intervalHours: $intervalHours')
          ..write(')'))
        .toString();
  }
}

class $PlannerEventsTable extends PlannerEvents
    with TableInfo<$PlannerEventsTable, PlanEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlannerEventsTable(this.attachedDatabase, [this._alias]);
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
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, int> date =
      GeneratedColumn<int>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<LocalDate>($PlannerEventsTable.$converterdate);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<PlanCategory, String> category =
      GeneratedColumn<String>(
        'category',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<PlanCategory>($PlannerEventsTable.$convertercategory);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, date, title, category, notes];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'planner_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanEventRow> instance, {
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
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlanEventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanEventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: $PlannerEventsTable.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}date'],
        )!,
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      category: $PlannerEventsTable.$convertercategory.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category'],
        )!,
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $PlannerEventsTable createAlias(String alias) {
    return $PlannerEventsTable(attachedDatabase, alias);
  }

  static TypeConverter<LocalDate, int> $converterdate =
      const LocalDateConverter();
  static JsonTypeConverter2<PlanCategory, String, String> $convertercategory =
      const EnumNameConverter<PlanCategory>(PlanCategory.values);
}

class PlanEventRow extends DataClass implements Insertable<PlanEventRow> {
  final int id;
  final LocalDate date;
  final String title;
  final PlanCategory category;
  final String? notes;
  const PlanEventRow({
    required this.id,
    required this.date,
    required this.title,
    required this.category,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['date'] = Variable<int>(
        $PlannerEventsTable.$converterdate.toSql(date),
      );
    }
    map['title'] = Variable<String>(title);
    {
      map['category'] = Variable<String>(
        $PlannerEventsTable.$convertercategory.toSql(category),
      );
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  PlannerEventsCompanion toCompanion(bool nullToAbsent) {
    return PlannerEventsCompanion(
      id: Value(id),
      date: Value(date),
      title: Value(title),
      category: Value(category),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory PlanEventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlanEventRow(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<LocalDate>(json['date']),
      title: serializer.fromJson<String>(json['title']),
      category: $PlannerEventsTable.$convertercategory.fromJson(
        serializer.fromJson<String>(json['category']),
      ),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<LocalDate>(date),
      'title': serializer.toJson<String>(title),
      'category': serializer.toJson<String>(
        $PlannerEventsTable.$convertercategory.toJson(category),
      ),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  PlanEventRow copyWith({
    int? id,
    LocalDate? date,
    String? title,
    PlanCategory? category,
    Value<String?> notes = const Value.absent(),
  }) => PlanEventRow(
    id: id ?? this.id,
    date: date ?? this.date,
    title: title ?? this.title,
    category: category ?? this.category,
    notes: notes.present ? notes.value : this.notes,
  );
  PlanEventRow copyWithCompanion(PlannerEventsCompanion data) {
    return PlanEventRow(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      title: data.title.present ? data.title.value : this.title,
      category: data.category.present ? data.category.value : this.category,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlanEventRow(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('title: $title, ')
          ..write('category: $category, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, date, title, category, notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanEventRow &&
          other.id == this.id &&
          other.date == this.date &&
          other.title == this.title &&
          other.category == this.category &&
          other.notes == this.notes);
}

class PlannerEventsCompanion extends UpdateCompanion<PlanEventRow> {
  final Value<int> id;
  final Value<LocalDate> date;
  final Value<String> title;
  final Value<PlanCategory> category;
  final Value<String?> notes;
  const PlannerEventsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.title = const Value.absent(),
    this.category = const Value.absent(),
    this.notes = const Value.absent(),
  });
  PlannerEventsCompanion.insert({
    this.id = const Value.absent(),
    required LocalDate date,
    required String title,
    required PlanCategory category,
    this.notes = const Value.absent(),
  }) : date = Value(date),
       title = Value(title),
       category = Value(category);
  static Insertable<PlanEventRow> custom({
    Expression<int>? id,
    Expression<int>? date,
    Expression<String>? title,
    Expression<String>? category,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (title != null) 'title': title,
      if (category != null) 'category': category,
      if (notes != null) 'notes': notes,
    });
  }

  PlannerEventsCompanion copyWith({
    Value<int>? id,
    Value<LocalDate>? date,
    Value<String>? title,
    Value<PlanCategory>? category,
    Value<String?>? notes,
  }) {
    return PlannerEventsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      title: title ?? this.title,
      category: category ?? this.category,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<int>(
        $PlannerEventsTable.$converterdate.toSql(date.value),
      );
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(
        $PlannerEventsTable.$convertercategory.toSql(category.value),
      );
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlannerEventsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('title: $title, ')
          ..write('category: $category, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $WeightLogsTable extends WeightLogs
    with TableInfo<$WeightLogsTable, WeightLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WeightLogsTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, int> date =
      GeneratedColumn<int>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<LocalDate>($WeightLogsTable.$converterdate);
  static const VerificationMeta _kgMeta = const VerificationMeta('kg');
  @override
  late final GeneratedColumn<double> kg = GeneratedColumn<double>(
    'kg',
    aliasedName,
    false,
    check: () =>
        ComparableExpr(kg)
            .isBetweenValues(AppSettings.minWeightKg, AppSettings.maxWeightKg),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [date, kg];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'weight_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<WeightLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kg')) {
      context.handle(_kgMeta, kg.isAcceptableOrUnknown(data['kg']!, _kgMeta));
    } else if (isInserting) {
      context.missing(_kgMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {date};
  @override
  WeightLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WeightLogRow(
      date: $WeightLogsTable.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}date'],
        )!,
      ),
      kg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}kg'],
      )!,
    );
  }

  @override
  $WeightLogsTable createAlias(String alias) {
    return $WeightLogsTable(attachedDatabase, alias);
  }

  static TypeConverter<LocalDate, int> $converterdate =
      const LocalDateConverter();
}

class WeightLogRow extends DataClass implements Insertable<WeightLogRow> {
  final LocalDate date;
  final double kg;
  const WeightLogRow({required this.date, required this.kg});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['date'] = Variable<int>($WeightLogsTable.$converterdate.toSql(date));
    }
    map['kg'] = Variable<double>(kg);
    return map;
  }

  WeightLogsCompanion toCompanion(bool nullToAbsent) {
    return WeightLogsCompanion(date: Value(date), kg: Value(kg));
  }

  factory WeightLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WeightLogRow(
      date: serializer.fromJson<LocalDate>(json['date']),
      kg: serializer.fromJson<double>(json['kg']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'date': serializer.toJson<LocalDate>(date),
      'kg': serializer.toJson<double>(kg),
    };
  }

  WeightLogRow copyWith({LocalDate? date, double? kg}) =>
      WeightLogRow(date: date ?? this.date, kg: kg ?? this.kg);
  WeightLogRow copyWithCompanion(WeightLogsCompanion data) {
    return WeightLogRow(
      date: data.date.present ? data.date.value : this.date,
      kg: data.kg.present ? data.kg.value : this.kg,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WeightLogRow(')
          ..write('date: $date, ')
          ..write('kg: $kg')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(date, kg);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WeightLogRow && other.date == this.date && other.kg == this.kg);
}

class WeightLogsCompanion extends UpdateCompanion<WeightLogRow> {
  final Value<LocalDate> date;
  final Value<double> kg;
  const WeightLogsCompanion({
    this.date = const Value.absent(),
    this.kg = const Value.absent(),
  });
  WeightLogsCompanion.insert({
    this.date = const Value.absent(),
    required double kg,
  }) : kg = Value(kg);
  static Insertable<WeightLogRow> custom({
    Expression<int>? date,
    Expression<double>? kg,
  }) {
    return RawValuesInsertable({
      if (date != null) 'date': date,
      if (kg != null) 'kg': kg,
    });
  }

  WeightLogsCompanion copyWith({Value<LocalDate>? date, Value<double>? kg}) {
    return WeightLogsCompanion(date: date ?? this.date, kg: kg ?? this.kg);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (date.present) {
      map['date'] = Variable<int>(
        $WeightLogsTable.$converterdate.toSql(date.value),
      );
    }
    if (kg.present) {
      map['kg'] = Variable<double>(kg.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WeightLogsCompanion(')
          ..write('date: $date, ')
          ..write('kg: $kg')
          ..write(')'))
        .toString();
  }
}

class $ImportBatchesTable extends ImportBatches
    with TableInfo<$ImportBatchesTable, ImportBatchRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ImportBatchesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 255),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodCountMeta = const VerificationMeta(
    'periodCount',
  );
  @override
  late final GeneratedColumn<int> periodCount = GeneratedColumn<int>(
    'period_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _flowDayCountMeta = const VerificationMeta(
    'flowDayCount',
  );
  @override
  late final GeneratedColumn<int> flowDayCount = GeneratedColumn<int>(
    'flow_day_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    fileName,
    periodCount,
    flowDayCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'import_batches';
  @override
  VerificationContext validateIntegrity(
    Insertable<ImportBatchRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('period_count')) {
      context.handle(
        _periodCountMeta,
        periodCount.isAcceptableOrUnknown(
          data['period_count']!,
          _periodCountMeta,
        ),
      );
    }
    if (data.containsKey('flow_day_count')) {
      context.handle(
        _flowDayCountMeta,
        flowDayCount.isAcceptableOrUnknown(
          data['flow_day_count']!,
          _flowDayCountMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ImportBatchRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ImportBatchRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      periodCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}period_count'],
      )!,
      flowDayCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}flow_day_count'],
      )!,
    );
  }

  @override
  $ImportBatchesTable createAlias(String alias) {
    return $ImportBatchesTable(attachedDatabase, alias);
  }
}

class ImportBatchRow extends DataClass implements Insertable<ImportBatchRow> {
  final int id;
  final DateTime createdAt;
  final String fileName;
  final int periodCount;
  final int flowDayCount;
  const ImportBatchRow({
    required this.id,
    required this.createdAt,
    required this.fileName,
    required this.periodCount,
    required this.flowDayCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['file_name'] = Variable<String>(fileName);
    map['period_count'] = Variable<int>(periodCount);
    map['flow_day_count'] = Variable<int>(flowDayCount);
    return map;
  }

  ImportBatchesCompanion toCompanion(bool nullToAbsent) {
    return ImportBatchesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      fileName: Value(fileName),
      periodCount: Value(periodCount),
      flowDayCount: Value(flowDayCount),
    );
  }

  factory ImportBatchRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ImportBatchRow(
      id: serializer.fromJson<int>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      fileName: serializer.fromJson<String>(json['fileName']),
      periodCount: serializer.fromJson<int>(json['periodCount']),
      flowDayCount: serializer.fromJson<int>(json['flowDayCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'fileName': serializer.toJson<String>(fileName),
      'periodCount': serializer.toJson<int>(periodCount),
      'flowDayCount': serializer.toJson<int>(flowDayCount),
    };
  }

  ImportBatchRow copyWith({
    int? id,
    DateTime? createdAt,
    String? fileName,
    int? periodCount,
    int? flowDayCount,
  }) => ImportBatchRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    fileName: fileName ?? this.fileName,
    periodCount: periodCount ?? this.periodCount,
    flowDayCount: flowDayCount ?? this.flowDayCount,
  );
  ImportBatchRow copyWithCompanion(ImportBatchesCompanion data) {
    return ImportBatchRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      periodCount: data.periodCount.present
          ? data.periodCount.value
          : this.periodCount,
      flowDayCount: data.flowDayCount.present
          ? data.flowDayCount.value
          : this.flowDayCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ImportBatchRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('fileName: $fileName, ')
          ..write('periodCount: $periodCount, ')
          ..write('flowDayCount: $flowDayCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, createdAt, fileName, periodCount, flowDayCount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ImportBatchRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.fileName == this.fileName &&
          other.periodCount == this.periodCount &&
          other.flowDayCount == this.flowDayCount);
}

class ImportBatchesCompanion extends UpdateCompanion<ImportBatchRow> {
  final Value<int> id;
  final Value<DateTime> createdAt;
  final Value<String> fileName;
  final Value<int> periodCount;
  final Value<int> flowDayCount;
  const ImportBatchesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.fileName = const Value.absent(),
    this.periodCount = const Value.absent(),
    this.flowDayCount = const Value.absent(),
  });
  ImportBatchesCompanion.insert({
    this.id = const Value.absent(),
    required DateTime createdAt,
    required String fileName,
    this.periodCount = const Value.absent(),
    this.flowDayCount = const Value.absent(),
  }) : createdAt = Value(createdAt),
       fileName = Value(fileName);
  static Insertable<ImportBatchRow> custom({
    Expression<int>? id,
    Expression<DateTime>? createdAt,
    Expression<String>? fileName,
    Expression<int>? periodCount,
    Expression<int>? flowDayCount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (fileName != null) 'file_name': fileName,
      if (periodCount != null) 'period_count': periodCount,
      if (flowDayCount != null) 'flow_day_count': flowDayCount,
    });
  }

  ImportBatchesCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? createdAt,
    Value<String>? fileName,
    Value<int>? periodCount,
    Value<int>? flowDayCount,
  }) {
    return ImportBatchesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      fileName: fileName ?? this.fileName,
      periodCount: periodCount ?? this.periodCount,
      flowDayCount: flowDayCount ?? this.flowDayCount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (periodCount.present) {
      map['period_count'] = Variable<int>(periodCount.value);
    }
    if (flowDayCount.present) {
      map['flow_day_count'] = Variable<int>(flowDayCount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ImportBatchesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('fileName: $fileName, ')
          ..write('periodCount: $periodCount, ')
          ..write('flowDayCount: $flowDayCount')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CyclesTable cycles = $CyclesTable(this);
  late final $DayLogsTable dayLogs = $DayLogsTable(this);
  late final $SymptomTypesTable symptomTypes = $SymptomTypesTable(this);
  late final $SymptomLogsTable symptomLogs = $SymptomLogsTable(this);
  late final $MedicationsTable medications = $MedicationsTable(this);
  late final $MedicationLogsTable medicationLogs = $MedicationLogsTable(this);
  late final $SettingsEntriesTable settingsEntries = $SettingsEntriesTable(
    this,
  );
  late final $PainLogsTable painLogs = $PainLogsTable(this);
  late final $ProductLogsTable productLogs = $ProductLogsTable(this);
  late final $RemindersTable reminders = $RemindersTable(this);
  late final $PlannerEventsTable plannerEvents = $PlannerEventsTable(this);
  late final $WeightLogsTable weightLogs = $WeightLogsTable(this);
  late final $ImportBatchesTable importBatches = $ImportBatchesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    cycles,
    dayLogs,
    symptomTypes,
    symptomLogs,
    medications,
    medicationLogs,
    settingsEntries,
    painLogs,
    productLogs,
    reminders,
    plannerEvents,
    weightLogs,
    importBatches,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'medications',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('medication_logs', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$CyclesTableCreateCompanionBuilder = CyclesCompanion Function({
  Value<int> id,
  required LocalDate startDate,
  Value<LocalDate?> periodEndDate,
  Value<bool> excludeFromStats,
  Value<String?> note,
  Value<int?> importBatchId,
});
typedef $$CyclesTableUpdateCompanionBuilder = CyclesCompanion Function({
  Value<int> id,
  Value<LocalDate> startDate,
  Value<LocalDate?> periodEndDate,
  Value<bool> excludeFromStats,
  Value<String?> note,
  Value<int?> importBatchId,
});

class $$CyclesTableFilterComposer
    extends Composer<_$AppDatabase, $CyclesTable> {
  $$CyclesTableFilterComposer({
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

  ColumnWithTypeConverterFilters<LocalDate, LocalDate, int> get startDate =>
      $composableBuilder(
        column: $table.startDate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<LocalDate?, LocalDate, int>
  get periodEndDate => $composableBuilder(
    column: $table.periodEndDate,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get excludeFromStats => $composableBuilder(
    column: $table.excludeFromStats,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get importBatchId => $composableBuilder(
    column: $table.importBatchId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CyclesTableOrderingComposer
    extends Composer<_$AppDatabase, $CyclesTable> {
  $$CyclesTableOrderingComposer({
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

  ColumnOrderings<int> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get periodEndDate => $composableBuilder(
    column: $table.periodEndDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get excludeFromStats => $composableBuilder(
    column: $table.excludeFromStats,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get importBatchId => $composableBuilder(
    column: $table.importBatchId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CyclesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CyclesTable> {
  $$CyclesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalDate, int> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalDate?, int> get periodEndDate =>
      $composableBuilder(
        column: $table.periodEndDate,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get excludeFromStats => $composableBuilder(
    column: $table.excludeFromStats,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get importBatchId => $composableBuilder(
    column: $table.importBatchId,
    builder: (column) => column,
  );
}

class $$CyclesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CyclesTable,
          CycleRow,
          $$CyclesTableFilterComposer,
          $$CyclesTableOrderingComposer,
          $$CyclesTableAnnotationComposer,
          $$CyclesTableCreateCompanionBuilder,
          $$CyclesTableUpdateCompanionBuilder,
          (CycleRow, BaseReferences<_$AppDatabase, $CyclesTable, CycleRow>),
          CycleRow,
          PrefetchHooks Function()
        > {
  $$CyclesTableTableManager(_$AppDatabase db, $CyclesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CyclesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CyclesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CyclesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<LocalDate> startDate = const Value.absent(),
                Value<LocalDate?> periodEndDate = const Value.absent(),
                Value<bool> excludeFromStats = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int?> importBatchId = const Value.absent(),
              }) => CyclesCompanion(
                id: id,
                startDate: startDate,
                periodEndDate: periodEndDate,
                excludeFromStats: excludeFromStats,
                note: note,
                importBatchId: importBatchId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required LocalDate startDate,
                Value<LocalDate?> periodEndDate = const Value.absent(),
                Value<bool> excludeFromStats = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int?> importBatchId = const Value.absent(),
              }) => CyclesCompanion.insert(
                id: id,
                startDate: startDate,
                periodEndDate: periodEndDate,
                excludeFromStats: excludeFromStats,
                note: note,
                importBatchId: importBatchId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CyclesTable, CycleRow>(table),
                  BaseReferences<_$AppDatabase, $CyclesTable, CycleRow>(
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

typedef $$CyclesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CyclesTable,
      CycleRow,
      $$CyclesTableFilterComposer,
      $$CyclesTableOrderingComposer,
      $$CyclesTableAnnotationComposer,
      $$CyclesTableCreateCompanionBuilder,
      $$CyclesTableUpdateCompanionBuilder,
      (CycleRow, BaseReferences<_$AppDatabase, $CyclesTable, CycleRow>),
      CycleRow,
      PrefetchHooks Function()
    >;
typedef $$DayLogsTableCreateCompanionBuilder = DayLogsCompanion Function({
  Value<LocalDate> date,
  Value<FlowLevel?> flow,
  Value<int?> mood,
  Value<int?> energy,
  Value<int?> stress,
  Value<int?> libido,
  Value<double?> sleepHours,
  Value<int?> sleepQuality,
  Value<DischargeType?> discharge,
  Value<double?> bbtCelsius,
  Value<OvulationTestResult?> ovulationTest,
  Value<String?> notes,
  required DateTime updatedAt,
  Value<int?> importBatchId,
});
typedef $$DayLogsTableUpdateCompanionBuilder = DayLogsCompanion Function({
  Value<LocalDate> date,
  Value<FlowLevel?> flow,
  Value<int?> mood,
  Value<int?> energy,
  Value<int?> stress,
  Value<int?> libido,
  Value<double?> sleepHours,
  Value<int?> sleepQuality,
  Value<DischargeType?> discharge,
  Value<double?> bbtCelsius,
  Value<OvulationTestResult?> ovulationTest,
  Value<String?> notes,
  Value<DateTime> updatedAt,
  Value<int?> importBatchId,
});

class $$DayLogsTableFilterComposer
    extends Composer<_$AppDatabase, $DayLogsTable> {
  $$DayLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<LocalDate, LocalDate, int> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<FlowLevel?, FlowLevel, String> get flow =>
      $composableBuilder(
        column: $table.flow,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get energy => $composableBuilder(
    column: $table.energy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stress => $composableBuilder(
    column: $table.stress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get libido => $composableBuilder(
    column: $table.libido,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sleepHours => $composableBuilder(
    column: $table.sleepHours,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sleepQuality => $composableBuilder(
    column: $table.sleepQuality,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DischargeType?, DischargeType, String>
  get discharge => $composableBuilder(
    column: $table.discharge,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<double> get bbtCelsius => $composableBuilder(
    column: $table.bbtCelsius,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    OvulationTestResult?,
    OvulationTestResult,
    String
  >
  get ovulationTest => $composableBuilder(
    column: $table.ovulationTest,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get importBatchId => $composableBuilder(
    column: $table.importBatchId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DayLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $DayLogsTable> {
  $$DayLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get flow => $composableBuilder(
    column: $table.flow,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get energy => $composableBuilder(
    column: $table.energy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stress => $composableBuilder(
    column: $table.stress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get libido => $composableBuilder(
    column: $table.libido,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sleepHours => $composableBuilder(
    column: $table.sleepHours,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sleepQuality => $composableBuilder(
    column: $table.sleepQuality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get discharge => $composableBuilder(
    column: $table.discharge,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bbtCelsius => $composableBuilder(
    column: $table.bbtCelsius,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ovulationTest => $composableBuilder(
    column: $table.ovulationTest,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get importBatchId => $composableBuilder(
    column: $table.importBatchId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DayLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DayLogsTable> {
  $$DayLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<LocalDate, int> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumnWithTypeConverter<FlowLevel?, String> get flow =>
      $composableBuilder(column: $table.flow, builder: (column) => column);

  GeneratedColumn<int> get mood =>
      $composableBuilder(column: $table.mood, builder: (column) => column);

  GeneratedColumn<int> get energy =>
      $composableBuilder(column: $table.energy, builder: (column) => column);

  GeneratedColumn<int> get stress =>
      $composableBuilder(column: $table.stress, builder: (column) => column);

  GeneratedColumn<int> get libido =>
      $composableBuilder(column: $table.libido, builder: (column) => column);

  GeneratedColumn<double> get sleepHours => $composableBuilder(
    column: $table.sleepHours,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sleepQuality => $composableBuilder(
    column: $table.sleepQuality,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DischargeType?, String> get discharge =>
      $composableBuilder(column: $table.discharge, builder: (column) => column);

  GeneratedColumn<double> get bbtCelsius => $composableBuilder(
    column: $table.bbtCelsius,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<OvulationTestResult?, String>
  get ovulationTest => $composableBuilder(
    column: $table.ovulationTest,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get importBatchId => $composableBuilder(
    column: $table.importBatchId,
    builder: (column) => column,
  );
}

class $$DayLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DayLogsTable,
          DayLogRow,
          $$DayLogsTableFilterComposer,
          $$DayLogsTableOrderingComposer,
          $$DayLogsTableAnnotationComposer,
          $$DayLogsTableCreateCompanionBuilder,
          $$DayLogsTableUpdateCompanionBuilder,
          (DayLogRow, BaseReferences<_$AppDatabase, $DayLogsTable, DayLogRow>),
          DayLogRow,
          PrefetchHooks Function()
        > {
  $$DayLogsTableTableManager(_$AppDatabase db, $DayLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DayLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DayLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DayLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<LocalDate> date = const Value.absent(),
                Value<FlowLevel?> flow = const Value.absent(),
                Value<int?> mood = const Value.absent(),
                Value<int?> energy = const Value.absent(),
                Value<int?> stress = const Value.absent(),
                Value<int?> libido = const Value.absent(),
                Value<double?> sleepHours = const Value.absent(),
                Value<int?> sleepQuality = const Value.absent(),
                Value<DischargeType?> discharge = const Value.absent(),
                Value<double?> bbtCelsius = const Value.absent(),
                Value<OvulationTestResult?> ovulationTest =
                    const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int?> importBatchId = const Value.absent(),
              }) => DayLogsCompanion(
                date: date,
                flow: flow,
                mood: mood,
                energy: energy,
                stress: stress,
                libido: libido,
                sleepHours: sleepHours,
                sleepQuality: sleepQuality,
                discharge: discharge,
                bbtCelsius: bbtCelsius,
                ovulationTest: ovulationTest,
                notes: notes,
                updatedAt: updatedAt,
                importBatchId: importBatchId,
              ),
          createCompanionCallback:
              ({
                Value<LocalDate> date = const Value.absent(),
                Value<FlowLevel?> flow = const Value.absent(),
                Value<int?> mood = const Value.absent(),
                Value<int?> energy = const Value.absent(),
                Value<int?> stress = const Value.absent(),
                Value<int?> libido = const Value.absent(),
                Value<double?> sleepHours = const Value.absent(),
                Value<int?> sleepQuality = const Value.absent(),
                Value<DischargeType?> discharge = const Value.absent(),
                Value<double?> bbtCelsius = const Value.absent(),
                Value<OvulationTestResult?> ovulationTest =
                    const Value.absent(),
                Value<String?> notes = const Value.absent(),
                required DateTime updatedAt,
                Value<int?> importBatchId = const Value.absent(),
              }) => DayLogsCompanion.insert(
                date: date,
                flow: flow,
                mood: mood,
                energy: energy,
                stress: stress,
                libido: libido,
                sleepHours: sleepHours,
                sleepQuality: sleepQuality,
                discharge: discharge,
                bbtCelsius: bbtCelsius,
                ovulationTest: ovulationTest,
                notes: notes,
                updatedAt: updatedAt,
                importBatchId: importBatchId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DayLogsTable, DayLogRow>(table),
                  BaseReferences<_$AppDatabase, $DayLogsTable, DayLogRow>(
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

typedef $$DayLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DayLogsTable,
      DayLogRow,
      $$DayLogsTableFilterComposer,
      $$DayLogsTableOrderingComposer,
      $$DayLogsTableAnnotationComposer,
      $$DayLogsTableCreateCompanionBuilder,
      $$DayLogsTableUpdateCompanionBuilder,
      (DayLogRow, BaseReferences<_$AppDatabase, $DayLogsTable, DayLogRow>),
      DayLogRow,
      PrefetchHooks Function()
    >;
typedef $$SymptomTypesTableCreateCompanionBuilder =
    SymptomTypesCompanion Function({
      Value<int> id,
      required String code,
      Value<String?> label,
      required SymptomCategory category,
      Value<bool> isCustom,
      Value<bool> isArchived,
      Value<int> sortOrder,
    });
typedef $$SymptomTypesTableUpdateCompanionBuilder =
    SymptomTypesCompanion Function({
      Value<int> id,
      Value<String> code,
      Value<String?> label,
      Value<SymptomCategory> category,
      Value<bool> isCustom,
      Value<bool> isArchived,
      Value<int> sortOrder,
    });

final class $$SymptomTypesTableReferences
    extends BaseReferences<_$AppDatabase, $SymptomTypesTable, SymptomTypeRow> {
  $$SymptomTypesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SymptomLogsTable, List<SymptomLogRow>>
  _symptomLogsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.symptomLogs,
    aliasName: 'symptom_types__id__symptom_logs__symptom_type_id',
  );

  $$SymptomLogsTableProcessedTableManager get symptomLogsRefs {
    final manager = $$SymptomLogsTableTableManager(
      $_db,
      $_db.symptomLogs,
    ).filter((f) => f.symptomTypeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_symptomLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SymptomTypesTableFilterComposer
    extends Composer<_$AppDatabase, $SymptomTypesTable> {
  $$SymptomTypesTableFilterComposer({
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

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SymptomCategory, SymptomCategory, String>
  get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get isCustom => $composableBuilder(
    column: $table.isCustom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> symptomLogsRefs(
    Expression<bool> Function($$SymptomLogsTableFilterComposer f) f,
  ) {
    final $$SymptomLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.symptomLogs,
      getReferencedColumn: (t) => t.symptomTypeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SymptomLogsTableFilterComposer(
            $db: $db,
            $table: $db.symptomLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SymptomTypesTableOrderingComposer
    extends Composer<_$AppDatabase, $SymptomTypesTable> {
  $$SymptomTypesTableOrderingComposer({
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

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCustom => $composableBuilder(
    column: $table.isCustom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SymptomTypesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SymptomTypesTable> {
  $$SymptomTypesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SymptomCategory, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<bool> get isCustom =>
      $composableBuilder(column: $table.isCustom, builder: (column) => column);

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  Expression<T> symptomLogsRefs<T extends Object>(
    Expression<T> Function($$SymptomLogsTableAnnotationComposer a) f,
  ) {
    final $$SymptomLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.symptomLogs,
      getReferencedColumn: (t) => t.symptomTypeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SymptomLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.symptomLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SymptomTypesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SymptomTypesTable,
          SymptomTypeRow,
          $$SymptomTypesTableFilterComposer,
          $$SymptomTypesTableOrderingComposer,
          $$SymptomTypesTableAnnotationComposer,
          $$SymptomTypesTableCreateCompanionBuilder,
          $$SymptomTypesTableUpdateCompanionBuilder,
          (SymptomTypeRow, $$SymptomTypesTableReferences),
          SymptomTypeRow,
          PrefetchHooks Function({bool symptomLogsRefs})
        > {
  $$SymptomTypesTableTableManager(_$AppDatabase db, $SymptomTypesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SymptomTypesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SymptomTypesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SymptomTypesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String?> label = const Value.absent(),
                Value<SymptomCategory> category = const Value.absent(),
                Value<bool> isCustom = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => SymptomTypesCompanion(
                id: id,
                code: code,
                label: label,
                category: category,
                isCustom: isCustom,
                isArchived: isArchived,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String code,
                Value<String?> label = const Value.absent(),
                required SymptomCategory category,
                Value<bool> isCustom = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => SymptomTypesCompanion.insert(
                id: id,
                code: code,
                label: label,
                category: category,
                isCustom: isCustom,
                isArchived: isArchived,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SymptomTypesTable, SymptomTypeRow>(table),
                  $$SymptomTypesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({symptomLogsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (symptomLogsRefs) db.symptomLogs],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (symptomLogsRefs)
                    await $_getPrefetchedDataByColumns<
                      SymptomTypeRow,
                      $SymptomTypesTable,
                      SymptomLogRow,
                      $SymptomLogsTable
                    >(
                      currentTable: table,
                      referencedTable: $$SymptomTypesTableReferences
                          ._symptomLogsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$SymptomTypesTableReferences(
                            db,
                            table,
                            p0,
                          ).symptomLogsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'symptom_type_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$SymptomTypesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SymptomTypesTable,
      SymptomTypeRow,
      $$SymptomTypesTableFilterComposer,
      $$SymptomTypesTableOrderingComposer,
      $$SymptomTypesTableAnnotationComposer,
      $$SymptomTypesTableCreateCompanionBuilder,
      $$SymptomTypesTableUpdateCompanionBuilder,
      (SymptomTypeRow, $$SymptomTypesTableReferences),
      SymptomTypeRow,
      PrefetchHooks Function({bool symptomLogsRefs})
    >;
typedef $$SymptomLogsTableCreateCompanionBuilder =
    SymptomLogsCompanion Function({
      Value<int> id,
      required LocalDate date,
      required int symptomTypeId,
      required int severity,
    });
typedef $$SymptomLogsTableUpdateCompanionBuilder =
    SymptomLogsCompanion Function({
      Value<int> id,
      Value<LocalDate> date,
      Value<int> symptomTypeId,
      Value<int> severity,
    });

final class $$SymptomLogsTableReferences
    extends BaseReferences<_$AppDatabase, $SymptomLogsTable, SymptomLogRow> {
  $$SymptomLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SymptomTypesTable _symptomTypeIdTable(_$AppDatabase db) => db
      .symptomTypes
      .createAlias('symptom_logs__symptom_type_id__symptom_types__id');

  $$SymptomTypesTableProcessedTableManager get symptomTypeId {
    final $_column = $_itemColumn<int>('symptom_type_id')!;

    final manager = $$SymptomTypesTableTableManager(
      $_db,
      $_db.symptomTypes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_symptomTypeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SymptomLogsTableFilterComposer
    extends Composer<_$AppDatabase, $SymptomLogsTable> {
  $$SymptomLogsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<LocalDate, LocalDate, int> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get severity => $composableBuilder(
    column: $table.severity,
    builder: (column) => ColumnFilters(column),
  );

  $$SymptomTypesTableFilterComposer get symptomTypeId {
    final $$SymptomTypesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.symptomTypeId,
      referencedTable: $db.symptomTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SymptomTypesTableFilterComposer(
            $db: $db,
            $table: $db.symptomTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SymptomLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $SymptomLogsTable> {
  $$SymptomLogsTableOrderingComposer({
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

  ColumnOrderings<int> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get severity => $composableBuilder(
    column: $table.severity,
    builder: (column) => ColumnOrderings(column),
  );

  $$SymptomTypesTableOrderingComposer get symptomTypeId {
    final $$SymptomTypesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.symptomTypeId,
      referencedTable: $db.symptomTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SymptomTypesTableOrderingComposer(
            $db: $db,
            $table: $db.symptomTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SymptomLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SymptomLogsTable> {
  $$SymptomLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalDate, int> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get severity =>
      $composableBuilder(column: $table.severity, builder: (column) => column);

  $$SymptomTypesTableAnnotationComposer get symptomTypeId {
    final $$SymptomTypesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.symptomTypeId,
      referencedTable: $db.symptomTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SymptomTypesTableAnnotationComposer(
            $db: $db,
            $table: $db.symptomTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SymptomLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SymptomLogsTable,
          SymptomLogRow,
          $$SymptomLogsTableFilterComposer,
          $$SymptomLogsTableOrderingComposer,
          $$SymptomLogsTableAnnotationComposer,
          $$SymptomLogsTableCreateCompanionBuilder,
          $$SymptomLogsTableUpdateCompanionBuilder,
          (SymptomLogRow, $$SymptomLogsTableReferences),
          SymptomLogRow,
          PrefetchHooks Function({bool symptomTypeId})
        > {
  $$SymptomLogsTableTableManager(_$AppDatabase db, $SymptomLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SymptomLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SymptomLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SymptomLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<LocalDate> date = const Value.absent(),
                Value<int> symptomTypeId = const Value.absent(),
                Value<int> severity = const Value.absent(),
              }) => SymptomLogsCompanion(
                id: id,
                date: date,
                symptomTypeId: symptomTypeId,
                severity: severity,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required LocalDate date,
                required int symptomTypeId,
                required int severity,
              }) => SymptomLogsCompanion.insert(
                id: id,
                date: date,
                symptomTypeId: symptomTypeId,
                severity: severity,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SymptomLogsTable, SymptomLogRow>(table),
                  $$SymptomLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({symptomTypeId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (symptomTypeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.symptomTypeId,
                        referencedTable: $$SymptomLogsTableReferences
                            ._symptomTypeIdTable(db),
                        referencedColumn: $$SymptomLogsTableReferences
                            ._symptomTypeIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SymptomLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SymptomLogsTable,
      SymptomLogRow,
      $$SymptomLogsTableFilterComposer,
      $$SymptomLogsTableOrderingComposer,
      $$SymptomLogsTableAnnotationComposer,
      $$SymptomLogsTableCreateCompanionBuilder,
      $$SymptomLogsTableUpdateCompanionBuilder,
      (SymptomLogRow, $$SymptomLogsTableReferences),
      SymptomLogRow,
      PrefetchHooks Function({bool symptomTypeId})
    >;
typedef $$MedicationsTableCreateCompanionBuilder =
    MedicationsCompanion Function({
      Value<int> id,
      required String name,
      required MedicationKind kind,
      required String scheduleJson,
      required LocalDate startDate,
      Value<LocalDate?> endDate,
      Value<bool> active,
      Value<String?> notes,
    });
typedef $$MedicationsTableUpdateCompanionBuilder =
    MedicationsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<MedicationKind> kind,
      Value<String> scheduleJson,
      Value<LocalDate> startDate,
      Value<LocalDate?> endDate,
      Value<bool> active,
      Value<String?> notes,
    });

final class $$MedicationsTableReferences
    extends BaseReferences<_$AppDatabase, $MedicationsTable, MedicationRow> {
  $$MedicationsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MedicationLogsTable, List<MedicationLogRow>>
  _medicationLogsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.medicationLogs,
    aliasName: 'medications__id__medication_logs__medication_id',
  );

  $$MedicationLogsTableProcessedTableManager get medicationLogsRefs {
    final manager = $$MedicationLogsTableTableManager(
      $_db,
      $_db.medicationLogs,
    ).filter((f) => f.medicationId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_medicationLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MedicationsTableFilterComposer
    extends Composer<_$AppDatabase, $MedicationsTable> {
  $$MedicationsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<MedicationKind, MedicationKind, String>
  get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get scheduleJson => $composableBuilder(
    column: $table.scheduleJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate, LocalDate, int> get startDate =>
      $composableBuilder(
        column: $table.startDate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<LocalDate?, LocalDate, int> get endDate =>
      $composableBuilder(
        column: $table.endDate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> medicationLogsRefs(
    Expression<bool> Function($$MedicationLogsTableFilterComposer f) f,
  ) {
    final $$MedicationLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.medicationLogs,
      getReferencedColumn: (t) => t.medicationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationLogsTableFilterComposer(
            $db: $db,
            $table: $db.medicationLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MedicationsTableOrderingComposer
    extends Composer<_$AppDatabase, $MedicationsTable> {
  $$MedicationsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scheduleJson => $composableBuilder(
    column: $table.scheduleJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MedicationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MedicationsTable> {
  $$MedicationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MedicationKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get scheduleJson => $composableBuilder(
    column: $table.scheduleJson,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<LocalDate, int> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalDate?, int> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  Expression<T> medicationLogsRefs<T extends Object>(
    Expression<T> Function($$MedicationLogsTableAnnotationComposer a) f,
  ) {
    final $$MedicationLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.medicationLogs,
      getReferencedColumn: (t) => t.medicationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.medicationLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MedicationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MedicationsTable,
          MedicationRow,
          $$MedicationsTableFilterComposer,
          $$MedicationsTableOrderingComposer,
          $$MedicationsTableAnnotationComposer,
          $$MedicationsTableCreateCompanionBuilder,
          $$MedicationsTableUpdateCompanionBuilder,
          (MedicationRow, $$MedicationsTableReferences),
          MedicationRow,
          PrefetchHooks Function({bool medicationLogsRefs})
        > {
  $$MedicationsTableTableManager(_$AppDatabase db, $MedicationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MedicationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MedicationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MedicationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<MedicationKind> kind = const Value.absent(),
                Value<String> scheduleJson = const Value.absent(),
                Value<LocalDate> startDate = const Value.absent(),
                Value<LocalDate?> endDate = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => MedicationsCompanion(
                id: id,
                name: name,
                kind: kind,
                scheduleJson: scheduleJson,
                startDate: startDate,
                endDate: endDate,
                active: active,
                notes: notes,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required MedicationKind kind,
                required String scheduleJson,
                required LocalDate startDate,
                Value<LocalDate?> endDate = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => MedicationsCompanion.insert(
                id: id,
                name: name,
                kind: kind,
                scheduleJson: scheduleJson,
                startDate: startDate,
                endDate: endDate,
                active: active,
                notes: notes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MedicationsTable, MedicationRow>(table),
                  $$MedicationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({medicationLogsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (medicationLogsRefs) db.medicationLogs,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (medicationLogsRefs)
                    await $_getPrefetchedDataByColumns<
                      MedicationRow,
                      $MedicationsTable,
                      MedicationLogRow,
                      $MedicationLogsTable
                    >(
                      currentTable: table,
                      referencedTable: $$MedicationsTableReferences
                          ._medicationLogsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$MedicationsTableReferences(
                            db,
                            table,
                            p0,
                          ).medicationLogsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'medication_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$MedicationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MedicationsTable,
      MedicationRow,
      $$MedicationsTableFilterComposer,
      $$MedicationsTableOrderingComposer,
      $$MedicationsTableAnnotationComposer,
      $$MedicationsTableCreateCompanionBuilder,
      $$MedicationsTableUpdateCompanionBuilder,
      (MedicationRow, $$MedicationsTableReferences),
      MedicationRow,
      PrefetchHooks Function({bool medicationLogsRefs})
    >;
typedef $$MedicationLogsTableCreateCompanionBuilder =
    MedicationLogsCompanion Function({
      Value<int> id,
      required int medicationId,
      required LocalDate date,
      Value<int> doseIndex,
      required DoseStatus status,
      Value<DateTime?> takenAt,
    });
typedef $$MedicationLogsTableUpdateCompanionBuilder =
    MedicationLogsCompanion Function({
      Value<int> id,
      Value<int> medicationId,
      Value<LocalDate> date,
      Value<int> doseIndex,
      Value<DoseStatus> status,
      Value<DateTime?> takenAt,
    });

final class $$MedicationLogsTableReferences
    extends
        BaseReferences<_$AppDatabase, $MedicationLogsTable, MedicationLogRow> {
  $$MedicationLogsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MedicationsTable _medicationIdTable(_$AppDatabase db) => db
      .medications
      .createAlias('medication_logs__medication_id__medications__id');

  $$MedicationsTableProcessedTableManager get medicationId {
    final $_column = $_itemColumn<int>('medication_id')!;

    final manager = $$MedicationsTableTableManager(
      $_db,
      $_db.medications,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_medicationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MedicationLogsTableFilterComposer
    extends Composer<_$AppDatabase, $MedicationLogsTable> {
  $$MedicationLogsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<LocalDate, LocalDate, int> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get doseIndex => $composableBuilder(
    column: $table.doseIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DoseStatus, DoseStatus, String> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnFilters(column),
  );

  $$MedicationsTableFilterComposer get medicationId {
    final $$MedicationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicationId,
      referencedTable: $db.medications,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationsTableFilterComposer(
            $db: $db,
            $table: $db.medications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MedicationLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $MedicationLogsTable> {
  $$MedicationLogsTableOrderingComposer({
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

  ColumnOrderings<int> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get doseIndex => $composableBuilder(
    column: $table.doseIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$MedicationsTableOrderingComposer get medicationId {
    final $$MedicationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicationId,
      referencedTable: $db.medications,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationsTableOrderingComposer(
            $db: $db,
            $table: $db.medications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MedicationLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MedicationLogsTable> {
  $$MedicationLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalDate, int> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get doseIndex =>
      $composableBuilder(column: $table.doseIndex, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DoseStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get takenAt =>
      $composableBuilder(column: $table.takenAt, builder: (column) => column);

  $$MedicationsTableAnnotationComposer get medicationId {
    final $$MedicationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicationId,
      referencedTable: $db.medications,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationsTableAnnotationComposer(
            $db: $db,
            $table: $db.medications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MedicationLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MedicationLogsTable,
          MedicationLogRow,
          $$MedicationLogsTableFilterComposer,
          $$MedicationLogsTableOrderingComposer,
          $$MedicationLogsTableAnnotationComposer,
          $$MedicationLogsTableCreateCompanionBuilder,
          $$MedicationLogsTableUpdateCompanionBuilder,
          (MedicationLogRow, $$MedicationLogsTableReferences),
          MedicationLogRow,
          PrefetchHooks Function({bool medicationId})
        > {
  $$MedicationLogsTableTableManager(
    _$AppDatabase db,
    $MedicationLogsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MedicationLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MedicationLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MedicationLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> medicationId = const Value.absent(),
                Value<LocalDate> date = const Value.absent(),
                Value<int> doseIndex = const Value.absent(),
                Value<DoseStatus> status = const Value.absent(),
                Value<DateTime?> takenAt = const Value.absent(),
              }) => MedicationLogsCompanion(
                id: id,
                medicationId: medicationId,
                date: date,
                doseIndex: doseIndex,
                status: status,
                takenAt: takenAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int medicationId,
                required LocalDate date,
                Value<int> doseIndex = const Value.absent(),
                required DoseStatus status,
                Value<DateTime?> takenAt = const Value.absent(),
              }) => MedicationLogsCompanion.insert(
                id: id,
                medicationId: medicationId,
                date: date,
                doseIndex: doseIndex,
                status: status,
                takenAt: takenAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MedicationLogsTable, MedicationLogRow>(table),
                  $$MedicationLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({medicationId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (medicationId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.medicationId,
                        referencedTable: $$MedicationLogsTableReferences
                            ._medicationIdTable(db),
                        referencedColumn: $$MedicationLogsTableReferences
                            ._medicationIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MedicationLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MedicationLogsTable,
      MedicationLogRow,
      $$MedicationLogsTableFilterComposer,
      $$MedicationLogsTableOrderingComposer,
      $$MedicationLogsTableAnnotationComposer,
      $$MedicationLogsTableCreateCompanionBuilder,
      $$MedicationLogsTableUpdateCompanionBuilder,
      (MedicationLogRow, $$MedicationLogsTableReferences),
      MedicationLogRow,
      PrefetchHooks Function({bool medicationId})
    >;
typedef $$SettingsEntriesTableCreateCompanionBuilder =
    SettingsEntriesCompanion Function({
      Value<int> id,
      Value<bool> onboardingDone,
      Value<int> averageCycleLength,
      Value<int> averagePeriodLength,
      Value<LifeStage> lifeStage,
      Value<Set<ConditionMode>> conditionModes,
      Value<ThemeChoice> theme,
      Value<AppThemeMode> themeMode,
      Value<bool> discreetMode,
      Value<LockType> lockType,
      Value<int> autoLockSeconds,
      Value<TemperatureUnit> temperatureUnit,
      Value<String?> localeCode,
      Value<bool> aiAssistantEnabled,
      Value<LocalDate?> stageStartedOn,
      Value<bool> hideInRecents,
      Value<bool> discreetIcon,
      Value<String?> userName,
      Value<bool> askTithiSuggestionsSeen,
      Value<bool> weightEnabled,
      Value<WeightUnit> weightUnit,
      Value<double?> goalWeightKg,
      Value<bool> hapticsEnabled,
      Value<LocalDate?> lateSnoozedUntil,
    });
typedef $$SettingsEntriesTableUpdateCompanionBuilder =
    SettingsEntriesCompanion Function({
      Value<int> id,
      Value<bool> onboardingDone,
      Value<int> averageCycleLength,
      Value<int> averagePeriodLength,
      Value<LifeStage> lifeStage,
      Value<Set<ConditionMode>> conditionModes,
      Value<ThemeChoice> theme,
      Value<AppThemeMode> themeMode,
      Value<bool> discreetMode,
      Value<LockType> lockType,
      Value<int> autoLockSeconds,
      Value<TemperatureUnit> temperatureUnit,
      Value<String?> localeCode,
      Value<bool> aiAssistantEnabled,
      Value<LocalDate?> stageStartedOn,
      Value<bool> hideInRecents,
      Value<bool> discreetIcon,
      Value<String?> userName,
      Value<bool> askTithiSuggestionsSeen,
      Value<bool> weightEnabled,
      Value<WeightUnit> weightUnit,
      Value<double?> goalWeightKg,
      Value<bool> hapticsEnabled,
      Value<LocalDate?> lateSnoozedUntil,
    });

class $$SettingsEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsEntriesTable> {
  $$SettingsEntriesTableFilterComposer({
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

  ColumnFilters<bool> get onboardingDone => $composableBuilder(
    column: $table.onboardingDone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get averageCycleLength => $composableBuilder(
    column: $table.averageCycleLength,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get averagePeriodLength => $composableBuilder(
    column: $table.averagePeriodLength,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<LifeStage, LifeStage, String> get lifeStage =>
      $composableBuilder(
        column: $table.lifeStage,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Set<ConditionMode>, Set<ConditionMode>, String>
  get conditionModes => $composableBuilder(
    column: $table.conditionModes,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<ThemeChoice, ThemeChoice, String> get theme =>
      $composableBuilder(
        column: $table.theme,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<AppThemeMode, AppThemeMode, String>
  get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get discreetMode => $composableBuilder(
    column: $table.discreetMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<LockType, LockType, String> get lockType =>
      $composableBuilder(
        column: $table.lockType,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get autoLockSeconds => $composableBuilder(
    column: $table.autoLockSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TemperatureUnit, TemperatureUnit, String>
  get temperatureUnit => $composableBuilder(
    column: $table.temperatureUnit,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get localeCode => $composableBuilder(
    column: $table.localeCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get aiAssistantEnabled => $composableBuilder(
    column: $table.aiAssistantEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate?, LocalDate, int>
  get stageStartedOn => $composableBuilder(
    column: $table.stageStartedOn,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get hideInRecents => $composableBuilder(
    column: $table.hideInRecents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get discreetIcon => $composableBuilder(
    column: $table.discreetIcon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userName => $composableBuilder(
    column: $table.userName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get askTithiSuggestionsSeen => $composableBuilder(
    column: $table.askTithiSuggestionsSeen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get weightEnabled => $composableBuilder(
    column: $table.weightEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<WeightUnit, WeightUnit, String>
  get weightUnit => $composableBuilder(
    column: $table.weightUnit,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<double> get goalWeightKg => $composableBuilder(
    column: $table.goalWeightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hapticsEnabled => $composableBuilder(
    column: $table.hapticsEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate?, LocalDate, int>
  get lateSnoozedUntil => $composableBuilder(
    column: $table.lateSnoozedUntil,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$SettingsEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsEntriesTable> {
  $$SettingsEntriesTableOrderingComposer({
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

  ColumnOrderings<bool> get onboardingDone => $composableBuilder(
    column: $table.onboardingDone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get averageCycleLength => $composableBuilder(
    column: $table.averageCycleLength,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get averagePeriodLength => $composableBuilder(
    column: $table.averagePeriodLength,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lifeStage => $composableBuilder(
    column: $table.lifeStage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conditionModes => $composableBuilder(
    column: $table.conditionModes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get theme => $composableBuilder(
    column: $table.theme,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get discreetMode => $composableBuilder(
    column: $table.discreetMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lockType => $composableBuilder(
    column: $table.lockType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get autoLockSeconds => $composableBuilder(
    column: $table.autoLockSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get temperatureUnit => $composableBuilder(
    column: $table.temperatureUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localeCode => $composableBuilder(
    column: $table.localeCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get aiAssistantEnabled => $composableBuilder(
    column: $table.aiAssistantEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stageStartedOn => $composableBuilder(
    column: $table.stageStartedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hideInRecents => $composableBuilder(
    column: $table.hideInRecents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get discreetIcon => $composableBuilder(
    column: $table.discreetIcon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userName => $composableBuilder(
    column: $table.userName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get askTithiSuggestionsSeen => $composableBuilder(
    column: $table.askTithiSuggestionsSeen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get weightEnabled => $composableBuilder(
    column: $table.weightEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weightUnit => $composableBuilder(
    column: $table.weightUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get goalWeightKg => $composableBuilder(
    column: $table.goalWeightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hapticsEnabled => $composableBuilder(
    column: $table.hapticsEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lateSnoozedUntil => $composableBuilder(
    column: $table.lateSnoozedUntil,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsEntriesTable> {
  $$SettingsEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get onboardingDone => $composableBuilder(
    column: $table.onboardingDone,
    builder: (column) => column,
  );

  GeneratedColumn<int> get averageCycleLength => $composableBuilder(
    column: $table.averageCycleLength,
    builder: (column) => column,
  );

  GeneratedColumn<int> get averagePeriodLength => $composableBuilder(
    column: $table.averagePeriodLength,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<LifeStage, String> get lifeStage =>
      $composableBuilder(column: $table.lifeStage, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Set<ConditionMode>, String>
  get conditionModes => $composableBuilder(
    column: $table.conditionModes,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ThemeChoice, String> get theme =>
      $composableBuilder(column: $table.theme, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AppThemeMode, String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumn<bool> get discreetMode => $composableBuilder(
    column: $table.discreetMode,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<LockType, String> get lockType =>
      $composableBuilder(column: $table.lockType, builder: (column) => column);

  GeneratedColumn<int> get autoLockSeconds => $composableBuilder(
    column: $table.autoLockSeconds,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<TemperatureUnit, String>
  get temperatureUnit => $composableBuilder(
    column: $table.temperatureUnit,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localeCode => $composableBuilder(
    column: $table.localeCode,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get aiAssistantEnabled => $composableBuilder(
    column: $table.aiAssistantEnabled,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<LocalDate?, int> get stageStartedOn =>
      $composableBuilder(
        column: $table.stageStartedOn,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get hideInRecents => $composableBuilder(
    column: $table.hideInRecents,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get discreetIcon => $composableBuilder(
    column: $table.discreetIcon,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userName =>
      $composableBuilder(column: $table.userName, builder: (column) => column);

  GeneratedColumn<bool> get askTithiSuggestionsSeen => $composableBuilder(
    column: $table.askTithiSuggestionsSeen,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get weightEnabled => $composableBuilder(
    column: $table.weightEnabled,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<WeightUnit, String> get weightUnit =>
      $composableBuilder(
        column: $table.weightUnit,
        builder: (column) => column,
      );

  GeneratedColumn<double> get goalWeightKg => $composableBuilder(
    column: $table.goalWeightKg,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hapticsEnabled => $composableBuilder(
    column: $table.hapticsEnabled,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<LocalDate?, int> get lateSnoozedUntil =>
      $composableBuilder(
        column: $table.lateSnoozedUntil,
        builder: (column) => column,
      );
}

class $$SettingsEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsEntriesTable,
          SettingsRow,
          $$SettingsEntriesTableFilterComposer,
          $$SettingsEntriesTableOrderingComposer,
          $$SettingsEntriesTableAnnotationComposer,
          $$SettingsEntriesTableCreateCompanionBuilder,
          $$SettingsEntriesTableUpdateCompanionBuilder,
          (
            SettingsRow,
            BaseReferences<_$AppDatabase, $SettingsEntriesTable, SettingsRow>,
          ),
          SettingsRow,
          PrefetchHooks Function()
        > {
  $$SettingsEntriesTableTableManager(
    _$AppDatabase db,
    $SettingsEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> onboardingDone = const Value.absent(),
                Value<int> averageCycleLength = const Value.absent(),
                Value<int> averagePeriodLength = const Value.absent(),
                Value<LifeStage> lifeStage = const Value.absent(),
                Value<Set<ConditionMode>> conditionModes = const Value.absent(),
                Value<ThemeChoice> theme = const Value.absent(),
                Value<AppThemeMode> themeMode = const Value.absent(),
                Value<bool> discreetMode = const Value.absent(),
                Value<LockType> lockType = const Value.absent(),
                Value<int> autoLockSeconds = const Value.absent(),
                Value<TemperatureUnit> temperatureUnit = const Value.absent(),
                Value<String?> localeCode = const Value.absent(),
                Value<bool> aiAssistantEnabled = const Value.absent(),
                Value<LocalDate?> stageStartedOn = const Value.absent(),
                Value<bool> hideInRecents = const Value.absent(),
                Value<bool> discreetIcon = const Value.absent(),
                Value<String?> userName = const Value.absent(),
                Value<bool> askTithiSuggestionsSeen = const Value.absent(),
                Value<bool> weightEnabled = const Value.absent(),
                Value<WeightUnit> weightUnit = const Value.absent(),
                Value<double?> goalWeightKg = const Value.absent(),
                Value<bool> hapticsEnabled = const Value.absent(),
                Value<LocalDate?> lateSnoozedUntil = const Value.absent(),
              }) => SettingsEntriesCompanion(
                id: id,
                onboardingDone: onboardingDone,
                averageCycleLength: averageCycleLength,
                averagePeriodLength: averagePeriodLength,
                lifeStage: lifeStage,
                conditionModes: conditionModes,
                theme: theme,
                themeMode: themeMode,
                discreetMode: discreetMode,
                lockType: lockType,
                autoLockSeconds: autoLockSeconds,
                temperatureUnit: temperatureUnit,
                localeCode: localeCode,
                aiAssistantEnabled: aiAssistantEnabled,
                stageStartedOn: stageStartedOn,
                hideInRecents: hideInRecents,
                discreetIcon: discreetIcon,
                userName: userName,
                askTithiSuggestionsSeen: askTithiSuggestionsSeen,
                weightEnabled: weightEnabled,
                weightUnit: weightUnit,
                goalWeightKg: goalWeightKg,
                hapticsEnabled: hapticsEnabled,
                lateSnoozedUntil: lateSnoozedUntil,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> onboardingDone = const Value.absent(),
                Value<int> averageCycleLength = const Value.absent(),
                Value<int> averagePeriodLength = const Value.absent(),
                Value<LifeStage> lifeStage = const Value.absent(),
                Value<Set<ConditionMode>> conditionModes = const Value.absent(),
                Value<ThemeChoice> theme = const Value.absent(),
                Value<AppThemeMode> themeMode = const Value.absent(),
                Value<bool> discreetMode = const Value.absent(),
                Value<LockType> lockType = const Value.absent(),
                Value<int> autoLockSeconds = const Value.absent(),
                Value<TemperatureUnit> temperatureUnit = const Value.absent(),
                Value<String?> localeCode = const Value.absent(),
                Value<bool> aiAssistantEnabled = const Value.absent(),
                Value<LocalDate?> stageStartedOn = const Value.absent(),
                Value<bool> hideInRecents = const Value.absent(),
                Value<bool> discreetIcon = const Value.absent(),
                Value<String?> userName = const Value.absent(),
                Value<bool> askTithiSuggestionsSeen = const Value.absent(),
                Value<bool> weightEnabled = const Value.absent(),
                Value<WeightUnit> weightUnit = const Value.absent(),
                Value<double?> goalWeightKg = const Value.absent(),
                Value<bool> hapticsEnabled = const Value.absent(),
                Value<LocalDate?> lateSnoozedUntil = const Value.absent(),
              }) => SettingsEntriesCompanion.insert(
                id: id,
                onboardingDone: onboardingDone,
                averageCycleLength: averageCycleLength,
                averagePeriodLength: averagePeriodLength,
                lifeStage: lifeStage,
                conditionModes: conditionModes,
                theme: theme,
                themeMode: themeMode,
                discreetMode: discreetMode,
                lockType: lockType,
                autoLockSeconds: autoLockSeconds,
                temperatureUnit: temperatureUnit,
                localeCode: localeCode,
                aiAssistantEnabled: aiAssistantEnabled,
                stageStartedOn: stageStartedOn,
                hideInRecents: hideInRecents,
                discreetIcon: discreetIcon,
                userName: userName,
                askTithiSuggestionsSeen: askTithiSuggestionsSeen,
                weightEnabled: weightEnabled,
                weightUnit: weightUnit,
                goalWeightKg: goalWeightKg,
                hapticsEnabled: hapticsEnabled,
                lateSnoozedUntil: lateSnoozedUntil,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsEntriesTable, SettingsRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SettingsEntriesTable,
                    SettingsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsEntriesTable,
      SettingsRow,
      $$SettingsEntriesTableFilterComposer,
      $$SettingsEntriesTableOrderingComposer,
      $$SettingsEntriesTableAnnotationComposer,
      $$SettingsEntriesTableCreateCompanionBuilder,
      $$SettingsEntriesTableUpdateCompanionBuilder,
      (
        SettingsRow,
        BaseReferences<_$AppDatabase, $SettingsEntriesTable, SettingsRow>,
      ),
      SettingsRow,
      PrefetchHooks Function()
    >;
typedef $$PainLogsTableCreateCompanionBuilder = PainLogsCompanion Function({
  Value<int> id,
  required LocalDate date,
  required BodyRegion region,
  required int intensity,
});
typedef $$PainLogsTableUpdateCompanionBuilder = PainLogsCompanion Function({
  Value<int> id,
  Value<LocalDate> date,
  Value<BodyRegion> region,
  Value<int> intensity,
});

class $$PainLogsTableFilterComposer
    extends Composer<_$AppDatabase, $PainLogsTable> {
  $$PainLogsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<LocalDate, LocalDate, int> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<BodyRegion, BodyRegion, String> get region =>
      $composableBuilder(
        column: $table.region,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get intensity => $composableBuilder(
    column: $table.intensity,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PainLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $PainLogsTable> {
  $$PainLogsTableOrderingComposer({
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

  ColumnOrderings<int> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get region => $composableBuilder(
    column: $table.region,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intensity => $composableBuilder(
    column: $table.intensity,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PainLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PainLogsTable> {
  $$PainLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalDate, int> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumnWithTypeConverter<BodyRegion, String> get region =>
      $composableBuilder(column: $table.region, builder: (column) => column);

  GeneratedColumn<int> get intensity =>
      $composableBuilder(column: $table.intensity, builder: (column) => column);
}

class $$PainLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PainLogsTable,
          PainLogRow,
          $$PainLogsTableFilterComposer,
          $$PainLogsTableOrderingComposer,
          $$PainLogsTableAnnotationComposer,
          $$PainLogsTableCreateCompanionBuilder,
          $$PainLogsTableUpdateCompanionBuilder,
          (
            PainLogRow,
            BaseReferences<_$AppDatabase, $PainLogsTable, PainLogRow>,
          ),
          PainLogRow,
          PrefetchHooks Function()
        > {
  $$PainLogsTableTableManager(_$AppDatabase db, $PainLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PainLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PainLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PainLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<LocalDate> date = const Value.absent(),
                Value<BodyRegion> region = const Value.absent(),
                Value<int> intensity = const Value.absent(),
              }) => PainLogsCompanion(
                id: id,
                date: date,
                region: region,
                intensity: intensity,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required LocalDate date,
                required BodyRegion region,
                required int intensity,
              }) => PainLogsCompanion.insert(
                id: id,
                date: date,
                region: region,
                intensity: intensity,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PainLogsTable, PainLogRow>(table),
                  BaseReferences<_$AppDatabase, $PainLogsTable, PainLogRow>(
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

typedef $$PainLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PainLogsTable,
      PainLogRow,
      $$PainLogsTableFilterComposer,
      $$PainLogsTableOrderingComposer,
      $$PainLogsTableAnnotationComposer,
      $$PainLogsTableCreateCompanionBuilder,
      $$PainLogsTableUpdateCompanionBuilder,
      (PainLogRow, BaseReferences<_$AppDatabase, $PainLogsTable, PainLogRow>),
      PainLogRow,
      PrefetchHooks Function()
    >;
typedef $$ProductLogsTableCreateCompanionBuilder =
    ProductLogsCompanion Function({
      Value<int> id,
      required LocalDate date,
      required PeriodProduct product,
      required int count,
      Value<DateTime?> lastChangedAt,
    });
typedef $$ProductLogsTableUpdateCompanionBuilder =
    ProductLogsCompanion Function({
      Value<int> id,
      Value<LocalDate> date,
      Value<PeriodProduct> product,
      Value<int> count,
      Value<DateTime?> lastChangedAt,
    });

class $$ProductLogsTableFilterComposer
    extends Composer<_$AppDatabase, $ProductLogsTable> {
  $$ProductLogsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<LocalDate, LocalDate, int> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<PeriodProduct, PeriodProduct, String>
  get product => $composableBuilder(
    column: $table.product,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastChangedAt => $composableBuilder(
    column: $table.lastChangedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProductLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductLogsTable> {
  $$ProductLogsTableOrderingComposer({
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

  ColumnOrderings<int> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get product => $composableBuilder(
    column: $table.product,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastChangedAt => $composableBuilder(
    column: $table.lastChangedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProductLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductLogsTable> {
  $$ProductLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalDate, int> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PeriodProduct, String> get product =>
      $composableBuilder(column: $table.product, builder: (column) => column);

  GeneratedColumn<int> get count =>
      $composableBuilder(column: $table.count, builder: (column) => column);

  GeneratedColumn<DateTime> get lastChangedAt => $composableBuilder(
    column: $table.lastChangedAt,
    builder: (column) => column,
  );
}

class $$ProductLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductLogsTable,
          ProductLogRow,
          $$ProductLogsTableFilterComposer,
          $$ProductLogsTableOrderingComposer,
          $$ProductLogsTableAnnotationComposer,
          $$ProductLogsTableCreateCompanionBuilder,
          $$ProductLogsTableUpdateCompanionBuilder,
          (
            ProductLogRow,
            BaseReferences<_$AppDatabase, $ProductLogsTable, ProductLogRow>,
          ),
          ProductLogRow,
          PrefetchHooks Function()
        > {
  $$ProductLogsTableTableManager(_$AppDatabase db, $ProductLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<LocalDate> date = const Value.absent(),
                Value<PeriodProduct> product = const Value.absent(),
                Value<int> count = const Value.absent(),
                Value<DateTime?> lastChangedAt = const Value.absent(),
              }) => ProductLogsCompanion(
                id: id,
                date: date,
                product: product,
                count: count,
                lastChangedAt: lastChangedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required LocalDate date,
                required PeriodProduct product,
                required int count,
                Value<DateTime?> lastChangedAt = const Value.absent(),
              }) => ProductLogsCompanion.insert(
                id: id,
                date: date,
                product: product,
                count: count,
                lastChangedAt: lastChangedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProductLogsTable, ProductLogRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ProductLogsTable,
                    ProductLogRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProductLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductLogsTable,
      ProductLogRow,
      $$ProductLogsTableFilterComposer,
      $$ProductLogsTableOrderingComposer,
      $$ProductLogsTableAnnotationComposer,
      $$ProductLogsTableCreateCompanionBuilder,
      $$ProductLogsTableUpdateCompanionBuilder,
      (
        ProductLogRow,
        BaseReferences<_$AppDatabase, $ProductLogsTable, ProductLogRow>,
      ),
      ProductLogRow,
      PrefetchHooks Function()
    >;
typedef $$RemindersTableCreateCompanionBuilder = RemindersCompanion Function({
  Value<int> id,
  required ReminderType type,
  Value<bool> enabled,
  Value<int> minuteOfDay,
  Value<int> leadDays,
  Value<int> intervalHours,
});
typedef $$RemindersTableUpdateCompanionBuilder = RemindersCompanion Function({
  Value<int> id,
  Value<ReminderType> type,
  Value<bool> enabled,
  Value<int> minuteOfDay,
  Value<int> leadDays,
  Value<int> intervalHours,
});

class $$RemindersTableFilterComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableFilterComposer({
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

  ColumnWithTypeConverterFilters<ReminderType, ReminderType, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minuteOfDay => $composableBuilder(
    column: $table.minuteOfDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get leadDays => $composableBuilder(
    column: $table.leadDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervalHours => $composableBuilder(
    column: $table.intervalHours,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RemindersTableOrderingComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableOrderingComposer({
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

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minuteOfDay => $composableBuilder(
    column: $table.minuteOfDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get leadDays => $composableBuilder(
    column: $table.leadDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalHours => $composableBuilder(
    column: $table.intervalHours,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RemindersTableAnnotationComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ReminderType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<int> get minuteOfDay => $composableBuilder(
    column: $table.minuteOfDay,
    builder: (column) => column,
  );

  GeneratedColumn<int> get leadDays =>
      $composableBuilder(column: $table.leadDays, builder: (column) => column);

  GeneratedColumn<int> get intervalHours => $composableBuilder(
    column: $table.intervalHours,
    builder: (column) => column,
  );
}

class $$RemindersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RemindersTable,
          ReminderRow,
          $$RemindersTableFilterComposer,
          $$RemindersTableOrderingComposer,
          $$RemindersTableAnnotationComposer,
          $$RemindersTableCreateCompanionBuilder,
          $$RemindersTableUpdateCompanionBuilder,
          (
            ReminderRow,
            BaseReferences<_$AppDatabase, $RemindersTable, ReminderRow>,
          ),
          ReminderRow,
          PrefetchHooks Function()
        > {
  $$RemindersTableTableManager(_$AppDatabase db, $RemindersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RemindersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RemindersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RemindersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<ReminderType> type = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int> minuteOfDay = const Value.absent(),
                Value<int> leadDays = const Value.absent(),
                Value<int> intervalHours = const Value.absent(),
              }) => RemindersCompanion(
                id: id,
                type: type,
                enabled: enabled,
                minuteOfDay: minuteOfDay,
                leadDays: leadDays,
                intervalHours: intervalHours,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required ReminderType type,
                Value<bool> enabled = const Value.absent(),
                Value<int> minuteOfDay = const Value.absent(),
                Value<int> leadDays = const Value.absent(),
                Value<int> intervalHours = const Value.absent(),
              }) => RemindersCompanion.insert(
                id: id,
                type: type,
                enabled: enabled,
                minuteOfDay: minuteOfDay,
                leadDays: leadDays,
                intervalHours: intervalHours,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RemindersTable, ReminderRow>(table),
                  BaseReferences<_$AppDatabase, $RemindersTable, ReminderRow>(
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

typedef $$RemindersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RemindersTable,
      ReminderRow,
      $$RemindersTableFilterComposer,
      $$RemindersTableOrderingComposer,
      $$RemindersTableAnnotationComposer,
      $$RemindersTableCreateCompanionBuilder,
      $$RemindersTableUpdateCompanionBuilder,
      (
        ReminderRow,
        BaseReferences<_$AppDatabase, $RemindersTable, ReminderRow>,
      ),
      ReminderRow,
      PrefetchHooks Function()
    >;
typedef $$PlannerEventsTableCreateCompanionBuilder =
    PlannerEventsCompanion Function({
      Value<int> id,
      required LocalDate date,
      required String title,
      required PlanCategory category,
      Value<String?> notes,
    });
typedef $$PlannerEventsTableUpdateCompanionBuilder =
    PlannerEventsCompanion Function({
      Value<int> id,
      Value<LocalDate> date,
      Value<String> title,
      Value<PlanCategory> category,
      Value<String?> notes,
    });

class $$PlannerEventsTableFilterComposer
    extends Composer<_$AppDatabase, $PlannerEventsTable> {
  $$PlannerEventsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<LocalDate, LocalDate, int> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PlanCategory, PlanCategory, String>
  get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlannerEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $PlannerEventsTable> {
  $$PlannerEventsTableOrderingComposer({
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

  ColumnOrderings<int> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlannerEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlannerEventsTable> {
  $$PlannerEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalDate, int> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PlanCategory, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$PlannerEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlannerEventsTable,
          PlanEventRow,
          $$PlannerEventsTableFilterComposer,
          $$PlannerEventsTableOrderingComposer,
          $$PlannerEventsTableAnnotationComposer,
          $$PlannerEventsTableCreateCompanionBuilder,
          $$PlannerEventsTableUpdateCompanionBuilder,
          (
            PlanEventRow,
            BaseReferences<_$AppDatabase, $PlannerEventsTable, PlanEventRow>,
          ),
          PlanEventRow,
          PrefetchHooks Function()
        > {
  $$PlannerEventsTableTableManager(_$AppDatabase db, $PlannerEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlannerEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlannerEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlannerEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<LocalDate> date = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<PlanCategory> category = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => PlannerEventsCompanion(
                id: id,
                date: date,
                title: title,
                category: category,
                notes: notes,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required LocalDate date,
                required String title,
                required PlanCategory category,
                Value<String?> notes = const Value.absent(),
              }) => PlannerEventsCompanion.insert(
                id: id,
                date: date,
                title: title,
                category: category,
                notes: notes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlannerEventsTable, PlanEventRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PlannerEventsTable,
                    PlanEventRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlannerEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlannerEventsTable,
      PlanEventRow,
      $$PlannerEventsTableFilterComposer,
      $$PlannerEventsTableOrderingComposer,
      $$PlannerEventsTableAnnotationComposer,
      $$PlannerEventsTableCreateCompanionBuilder,
      $$PlannerEventsTableUpdateCompanionBuilder,
      (
        PlanEventRow,
        BaseReferences<_$AppDatabase, $PlannerEventsTable, PlanEventRow>,
      ),
      PlanEventRow,
      PrefetchHooks Function()
    >;
typedef $$WeightLogsTableCreateCompanionBuilder = WeightLogsCompanion Function({
  Value<LocalDate> date,
  required double kg,
});
typedef $$WeightLogsTableUpdateCompanionBuilder = WeightLogsCompanion Function({
  Value<LocalDate> date,
  Value<double> kg,
});

class $$WeightLogsTableFilterComposer
    extends Composer<_$AppDatabase, $WeightLogsTable> {
  $$WeightLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<LocalDate, LocalDate, int> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get kg => $composableBuilder(
    column: $table.kg,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WeightLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $WeightLogsTable> {
  $$WeightLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get kg => $composableBuilder(
    column: $table.kg,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WeightLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WeightLogsTable> {
  $$WeightLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<LocalDate, int> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get kg =>
      $composableBuilder(column: $table.kg, builder: (column) => column);
}

class $$WeightLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WeightLogsTable,
          WeightLogRow,
          $$WeightLogsTableFilterComposer,
          $$WeightLogsTableOrderingComposer,
          $$WeightLogsTableAnnotationComposer,
          $$WeightLogsTableCreateCompanionBuilder,
          $$WeightLogsTableUpdateCompanionBuilder,
          (
            WeightLogRow,
            BaseReferences<_$AppDatabase, $WeightLogsTable, WeightLogRow>,
          ),
          WeightLogRow,
          PrefetchHooks Function()
        > {
  $$WeightLogsTableTableManager(_$AppDatabase db, $WeightLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WeightLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WeightLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WeightLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<LocalDate> date = const Value.absent(),
            Value<double> kg = const Value.absent(),
          }) => WeightLogsCompanion(date: date, kg: kg),
          createCompanionCallback: ({
            Value<LocalDate> date = const Value.absent(),
            required double kg,
          }) => WeightLogsCompanion.insert(date: date, kg: kg),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WeightLogsTable, WeightLogRow>(table),
                  BaseReferences<_$AppDatabase, $WeightLogsTable, WeightLogRow>(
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

typedef $$WeightLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WeightLogsTable,
      WeightLogRow,
      $$WeightLogsTableFilterComposer,
      $$WeightLogsTableOrderingComposer,
      $$WeightLogsTableAnnotationComposer,
      $$WeightLogsTableCreateCompanionBuilder,
      $$WeightLogsTableUpdateCompanionBuilder,
      (
        WeightLogRow,
        BaseReferences<_$AppDatabase, $WeightLogsTable, WeightLogRow>,
      ),
      WeightLogRow,
      PrefetchHooks Function()
    >;
typedef $$ImportBatchesTableCreateCompanionBuilder =
    ImportBatchesCompanion Function({
      Value<int> id,
      required DateTime createdAt,
      required String fileName,
      Value<int> periodCount,
      Value<int> flowDayCount,
    });
typedef $$ImportBatchesTableUpdateCompanionBuilder =
    ImportBatchesCompanion Function({
      Value<int> id,
      Value<DateTime> createdAt,
      Value<String> fileName,
      Value<int> periodCount,
      Value<int> flowDayCount,
    });

class $$ImportBatchesTableFilterComposer
    extends Composer<_$AppDatabase, $ImportBatchesTable> {
  $$ImportBatchesTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get periodCount => $composableBuilder(
    column: $table.periodCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get flowDayCount => $composableBuilder(
    column: $table.flowDayCount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ImportBatchesTableOrderingComposer
    extends Composer<_$AppDatabase, $ImportBatchesTable> {
  $$ImportBatchesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get periodCount => $composableBuilder(
    column: $table.periodCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get flowDayCount => $composableBuilder(
    column: $table.flowDayCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ImportBatchesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ImportBatchesTable> {
  $$ImportBatchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<int> get periodCount => $composableBuilder(
    column: $table.periodCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get flowDayCount => $composableBuilder(
    column: $table.flowDayCount,
    builder: (column) => column,
  );
}

class $$ImportBatchesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ImportBatchesTable,
          ImportBatchRow,
          $$ImportBatchesTableFilterComposer,
          $$ImportBatchesTableOrderingComposer,
          $$ImportBatchesTableAnnotationComposer,
          $$ImportBatchesTableCreateCompanionBuilder,
          $$ImportBatchesTableUpdateCompanionBuilder,
          (
            ImportBatchRow,
            BaseReferences<_$AppDatabase, $ImportBatchesTable, ImportBatchRow>,
          ),
          ImportBatchRow,
          PrefetchHooks Function()
        > {
  $$ImportBatchesTableTableManager(_$AppDatabase db, $ImportBatchesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ImportBatchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ImportBatchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ImportBatchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<int> periodCount = const Value.absent(),
                Value<int> flowDayCount = const Value.absent(),
              }) => ImportBatchesCompanion(
                id: id,
                createdAt: createdAt,
                fileName: fileName,
                periodCount: periodCount,
                flowDayCount: flowDayCount,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime createdAt,
                required String fileName,
                Value<int> periodCount = const Value.absent(),
                Value<int> flowDayCount = const Value.absent(),
              }) => ImportBatchesCompanion.insert(
                id: id,
                createdAt: createdAt,
                fileName: fileName,
                periodCount: periodCount,
                flowDayCount: flowDayCount,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ImportBatchesTable, ImportBatchRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ImportBatchesTable,
                    ImportBatchRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ImportBatchesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ImportBatchesTable,
      ImportBatchRow,
      $$ImportBatchesTableFilterComposer,
      $$ImportBatchesTableOrderingComposer,
      $$ImportBatchesTableAnnotationComposer,
      $$ImportBatchesTableCreateCompanionBuilder,
      $$ImportBatchesTableUpdateCompanionBuilder,
      (
        ImportBatchRow,
        BaseReferences<_$AppDatabase, $ImportBatchesTable, ImportBatchRow>,
      ),
      ImportBatchRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CyclesTableTableManager get cycles =>
      $$CyclesTableTableManager(_db, _db.cycles);
  $$DayLogsTableTableManager get dayLogs =>
      $$DayLogsTableTableManager(_db, _db.dayLogs);
  $$SymptomTypesTableTableManager get symptomTypes =>
      $$SymptomTypesTableTableManager(_db, _db.symptomTypes);
  $$SymptomLogsTableTableManager get symptomLogs =>
      $$SymptomLogsTableTableManager(_db, _db.symptomLogs);
  $$MedicationsTableTableManager get medications =>
      $$MedicationsTableTableManager(_db, _db.medications);
  $$MedicationLogsTableTableManager get medicationLogs =>
      $$MedicationLogsTableTableManager(_db, _db.medicationLogs);
  $$SettingsEntriesTableTableManager get settingsEntries =>
      $$SettingsEntriesTableTableManager(_db, _db.settingsEntries);
  $$PainLogsTableTableManager get painLogs =>
      $$PainLogsTableTableManager(_db, _db.painLogs);
  $$ProductLogsTableTableManager get productLogs =>
      $$ProductLogsTableTableManager(_db, _db.productLogs);
  $$RemindersTableTableManager get reminders =>
      $$RemindersTableTableManager(_db, _db.reminders);
  $$PlannerEventsTableTableManager get plannerEvents =>
      $$PlannerEventsTableTableManager(_db, _db.plannerEvents);
  $$WeightLogsTableTableManager get weightLogs =>
      $$WeightLogsTableTableManager(_db, _db.weightLogs);
  $$ImportBatchesTableTableManager get importBatches =>
      $$ImportBatchesTableTableManager(_db, _db.importBatches);
}
