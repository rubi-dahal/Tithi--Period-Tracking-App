// drift's documented way to add a CHECK constraint refers to the column
// getter inside its own definition (e.g. `mood.isBetweenValues(1, 5)`), which
// the recursive_getters lint flags even though drift never calls it at runtime.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';
import 'package:tithi/core/database/converters.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/daily_log/domain/pain.dart';
import 'package:tithi/features/medications/domain/medication.dart';
import 'package:tithi/features/planner/domain/plan_event.dart';
import 'package:tithi/features/reminders/domain/reminder.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';
import 'package:tithi/features/tracking/domain/product.dart';
import 'package:tithi/features/tracking/domain/symptom.dart';

// Schema v1. Enums are stored by name (textEnum) so adding values later
// never changes the meaning of existing rows. Dates are epoch days.

@DataClassName('CycleRow')
class Cycles extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get startDate =>
      integer().map(const LocalDateConverter()).unique()();
  IntColumn get periodEndDate =>
      integer().map(const LocalDateConverter()).nullable()();
  BoolColumn get excludeFromStats =>
      boolean().withDefault(const Constant(false))();
  TextColumn get note => text().nullable()();

  /// Added in schema v9 (revision Phase 7): the CSV import that added this
  /// period, so "Undo last import" can take it out again. Null for
  /// periods the user added.
  IntColumn get importBatchId => integer().nullable()();

  @override
  List<String> get customConstraints => [
    'CHECK (period_end_date IS NULL OR period_end_date >= start_date)',
  ];
}

@DataClassName('DayLogRow')
class DayLogs extends Table {
  IntColumn get date => integer().map(const LocalDateConverter())();
  TextColumn get flow => textEnum<FlowLevel>().nullable()();
  IntColumn get mood =>
      integer().nullable().check(mood.isBetweenValues(1, 5))();
  IntColumn get energy =>
      integer().nullable().check(energy.isBetweenValues(1, 5))();
  IntColumn get stress =>
      integer().nullable().check(stress.isBetweenValues(1, 5))();
  IntColumn get libido =>
      integer().nullable().check(libido.isBetweenValues(1, 5))();
  RealColumn get sleepHours =>
      real().nullable().check(sleepHours.isBetweenValues(0, 24))();
  IntColumn get sleepQuality =>
      integer().nullable().check(sleepQuality.isBetweenValues(1, 5))();
  TextColumn get discharge => textEnum<DischargeType>().nullable()();
  RealColumn get bbtCelsius =>
      real().nullable().check(bbtCelsius.isBetweenValues(34, 43))();
  TextColumn get ovulationTest => textEnum<OvulationTestResult>().nullable()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  /// Added in schema v9: the CSV import that created this day's row (only
  /// ever its flow). Undo clears that flow and removes the row if nothing
  /// else was logged on the day since.
  IntColumn get importBatchId => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {date};
}

@DataClassName('SymptomTypeRow')
class SymptomTypes extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Stable identifier: built-in code (`cramps`) or `custom_<id>`.
  TextColumn get code => text().unique()();

  /// User's own name for a custom symptom; null for built-ins.
  TextColumn get label => text().nullable()();
  TextColumn get category => textEnum<SymptomCategory>()();
  BoolColumn get isCustom => boolean().withDefault(const Constant(false))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

@DataClassName('SymptomLogRow')
class SymptomLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get date => integer().map(const LocalDateConverter())();
  IntColumn get symptomTypeId =>
      integer().references(SymptomTypes, #id, onDelete: KeyAction.restrict)();
  IntColumn get severity => integer().check(severity.isBetweenValues(1, 3))();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {date, symptomTypeId},
  ];
}

@DataClassName('MedicationRow')
class Medications extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get kind => textEnum<MedicationKind>()();

  /// JSON from `MedicationSchedule.toJson()`.
  TextColumn get scheduleJson => text()();
  IntColumn get startDate => integer().map(const LocalDateConverter())();
  IntColumn get endDate =>
      integer().map(const LocalDateConverter()).nullable()();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
  TextColumn get notes => text().nullable()();
}

@DataClassName('MedicationLogRow')
class MedicationLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get medicationId =>
      integer().references(Medications, #id, onDelete: KeyAction.cascade)();
  IntColumn get date => integer().map(const LocalDateConverter())();
  IntColumn get doseIndex => integer().withDefault(const Constant(0))();
  TextColumn get status => textEnum<DoseStatus>()();
  DateTimeColumn get takenAt => dateTime().nullable()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {medicationId, date, doseIndex},
  ];
}

/// Single-row table (id is always 1).
@DataClassName('SettingsRow')
class SettingsEntries extends Table {
  @override
  String get tableName => 'settings';

  IntColumn get id =>
      integer().withDefault(const Constant(1)).check(id.equals(1))();
  BoolColumn get onboardingDone =>
      boolean().withDefault(const Constant(false))();
  IntColumn get averageCycleLength => integer()
      .withDefault(const Constant(AppSettings.defaultCycleLength))
      .check(
        averageCycleLength.isBetweenValues(
          AppSettings.minCycleLength,
          AppSettings.maxCycleLength,
        ),
      )();
  IntColumn get averagePeriodLength => integer()
      .withDefault(const Constant(AppSettings.defaultPeriodLength))
      .check(
        averagePeriodLength.isBetweenValues(
          AppSettings.minPeriodLength,
          AppSettings.maxPeriodLength,
        ),
      )();
  TextColumn get lifeStage =>
      textEnum<LifeStage>().withDefault(Constant(LifeStage.track.name))();
  TextColumn get conditionModes => text()
      .map(const ConditionModesConverter())
      .withDefault(const Constant(''))();
  TextColumn get theme => textEnum<ThemeChoice>().withDefault(
    Constant(ThemeChoice.dustyRose.name),
  )();
  TextColumn get themeMode => textEnum<AppThemeMode>().withDefault(
    Constant(AppThemeMode.system.name),
  )();
  BoolColumn get discreetMode => boolean().withDefault(const Constant(false))();
  TextColumn get lockType =>
      textEnum<LockType>().withDefault(Constant(LockType.none.name))();
  IntColumn get autoLockSeconds => integer().withDefault(const Constant(60))();
  TextColumn get temperatureUnit => textEnum<TemperatureUnit>().withDefault(
    Constant(TemperatureUnit.celsius.name),
  )();
  TextColumn get localeCode => text().nullable()();
  BoolColumn get aiAssistantEnabled =>
      boolean().withDefault(const Constant(false))();

  /// Added in schema v3 (Phase 4).
  IntColumn get stageStartedOn =>
      integer().map(const LocalDateConverter()).nullable()();

  /// Added in schema v5 (Phase 9).
  BoolColumn get hideInRecents => boolean().withDefault(const Constant(true))();
  BoolColumn get discreetIcon => boolean().withDefault(const Constant(false))();

  /// Added in schema v6 (revision Phase 2): what the user likes to be
  /// called (null when skipped). `ask_tithi_suggestions_seen` is no longer
  /// read: the suggestions now follow each chat instead of the install. It
  /// stays so the schema (and older backups) need no migration.
  TextColumn get userName =>
      text().withLength(max: AppSettings.maxNameLength).nullable()();
  BoolColumn get askTithiSuggestionsSeen =>
      boolean().withDefault(const Constant(false))();

  /// Added in schema v7 (revision Phase 4): weight tracking, off by default.
  BoolColumn get weightEnabled =>
      boolean().withDefault(const Constant(false))();
  TextColumn get weightUnit =>
      textEnum<WeightUnit>().withDefault(Constant(WeightUnit.kg.name))();
  RealColumn get goalWeightKg => real().nullable().check(
    goalWeightKg.isBetweenValues(
      AppSettings.minWeightKg,
      AppSettings.maxWeightKg,
    ),
  )();

  /// Added in schema v9 (revision Phase 7): light haptic feedback (on by
  /// default), and the day the "Is your period here?" question may come
  /// back after "Not yet" or "Remind me tomorrow".
  BoolColumn get hapticsEnabled =>
      boolean().withDefault(const Constant(true))();
  IntColumn get lateSnoozedUntil =>
      integer().map(const LocalDateConverter()).nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Added in schema v2 (Phase 3): the pain map.
@DataClassName('PainLogRow')
class PainLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get date => integer().map(const LocalDateConverter())();
  TextColumn get region => textEnum<BodyRegion>()();
  IntColumn get intensity =>
      integer().check(intensity.isBetweenValues(1, 10))();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {date, region},
  ];
}

/// Added in schema v3 (Phase 4): period products used per day.
@DataClassName('ProductLogRow')
class ProductLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get date => integer().map(const LocalDateConverter())();
  TextColumn get product => textEnum<PeriodProduct>()();
  IntColumn get count =>
      integer().check(count.isBetweenValues(1, ProductLog.maxCount))();

  /// Added in v4: when the count last went up today, for the change
  /// reminder. Null for older rows and for days other than today.
  DateTimeColumn get lastChangedAt => dateTime().nullable()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {date, product},
  ];
}

/// Added in schema v4 (Phase 5): one settings row per reminder type.
@DataClassName('ReminderRow')
class Reminders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get type => textEnum<ReminderType>().unique()();
  BoolColumn get enabled => boolean().withDefault(const Constant(false))();

  /// Minutes after midnight.
  IntColumn get minuteOfDay => integer()
      .withDefault(const Constant(9 * 60))
      .check(minuteOfDay.isBetweenValues(0, 24 * 60 - 1))();
  IntColumn get leadDays => integer()
      .withDefault(const Constant(0))
      .check(leadDays.isBetweenValues(0, ReminderSetting.maxLeadDays))();
  IntColumn get intervalHours => integer()
      .withDefault(const Constant(ReminderSetting.defaultIntervalHours))
      .check(
        intervalHours.isBetweenValues(
          ReminderSetting.minIntervalHours,
          ReminderSetting.maxIntervalHours,
        ),
      )();
}

/// Added in schema v4 (Phase 5): the cycle-synced planner.
@DataClassName('PlanEventRow')
class PlannerEvents extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get date => integer().map(const LocalDateConverter())();
  TextColumn get title =>
      text().withLength(min: 1, max: PlanEvent.maxTitleLength)();
  TextColumn get category => textEnum<PlanCategory>()();
  TextColumn get notes =>
      text().withLength(max: PlanEvent.maxNotesLength).nullable()();
}

/// Added in schema v7 (revision Phase 4): one weight per day, in kg.
@DataClassName('WeightLogRow')
class WeightLogs extends Table {
  IntColumn get date => integer().map(const LocalDateConverter())();
  RealColumn get kg => real().check(
    kg.isBetweenValues(AppSettings.minWeightKg, AppSettings.maxWeightKg),
  )();

  @override
  Set<Column<Object>> get primaryKey => {date};
}

/// Added in schema v9 (revision Phase 7): one row per CSV import, so the
/// last one can be undone. Holds no health data, only counts.
@DataClassName('ImportBatchRow')
class ImportBatches extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get fileName => text().withLength(max: 255)();
  IntColumn get periodCount => integer().withDefault(const Constant(0))();
  IntColumn get flowDayCount => integer().withDefault(const Constant(0))();
}
