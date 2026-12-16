import 'package:drift/drift.dart';
import 'package:tithi/core/database/app_database.steps.dart';
import 'package:tithi/core/database/converters.dart';
import 'package:tithi/core/database/tables.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/daily_log/domain/pain.dart';
import 'package:tithi/features/medications/domain/medication.dart';
import 'package:tithi/features/planner/domain/plan_event.dart';
import 'package:tithi/features/reminders/domain/reminder.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';
import 'package:tithi/features/tracking/domain/product.dart';
import 'package:tithi/features/tracking/domain/symptom.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Cycles,
    DayLogs,
    SymptomTypes,
    SymptomLogs,
    Medications,
    MedicationLogs,
    SettingsEntries,
    PainLogs,
    ProductLogs,
    Reminders,
    PlannerEvents,
    WeightLogs,
    ImportBatches,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Opens a database on [executor]. Production code passes the encrypted
  /// executor from `openEncryptedExecutor`; tests pass an in-memory one.
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 9;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await seedDefaults();
    },
    // One step per schema version. After changing tables: bump
    // schemaVersion, run `dart run drift_dev make-migrations`, add the step
    // here, and extend test/drift/default/migration_test.dart.
    onUpgrade: stepByStep(
      from1To2: (m, schema) async {
        // Phase 3: pain map.
        await m.createTable(schema.painLogs);
      },
      from2To3: (m, schema) async {
        // Phase 4: period products, when the life stage began, and the new
        // built-in symptoms (mood and condition-related).
        await m.createTable(schema.productLogs);
        await m.addColumn(schema.settings, schema.settings.stageStartedOn);
        // Only what exists at v3: the reminders table comes in v4.
        await seedSymptoms();
      },
      from3To4: (m, schema) async {
        // Phase 5: reminders, the planner, and when a product was last
        // changed (for the change reminder).
        await m.createTable(schema.reminders);
        await m.createTable(schema.plannerEvents);
        await m.addColumn(schema.productLogs, schema.productLogs.lastChangedAt);
        await seedReminders();
      },
      from4To5: (m, schema) async {
        // Phase 9: hide the app in recent apps, and the discreet icon.
        await m.addColumn(schema.settings, schema.settings.hideInRecents);
        await m.addColumn(schema.settings, schema.settings.discreetIcon);
      },
      from5To6: (m, schema) async {
        // Revision Phase 2: the user's name, and whether the Ask Tithi
        // suggestions were already shown.
        await m.addColumn(schema.settings, schema.settings.userName);
        await m.addColumn(
          schema.settings,
          schema.settings.askTithiSuggestionsSeen,
        );
      },
      from6To7: (m, schema) async {
        // Revision Phase 4: weight tracking (off by default).
        await m.createTable(schema.weightLogs);
        await m.addColumn(schema.settings, schema.settings.weightEnabled);
        await m.addColumn(schema.settings, schema.settings.weightUnit);
        await m.addColumn(schema.settings, schema.settings.goalWeightKg);
      },
      from7To8: (m, schema) async {
        // Revision Phase 6: the palettes are now Dusty Rose, Plum and
        // Lavender. The table is rebuilt for the new default, and every old
        // value (dusk, sageNight, highContrast) becomes dustyRose.
        await m.alterTable(
          TableMigration(
            schema.settings,
            columnTransformer: {
              schema.settings.theme: const CustomExpression<String>(
                "CASE WHEN theme IN ('dustyRose', 'plum', 'lavender') "
                "THEN theme ELSE 'dustyRose' END",
              ),
            },
          ),
        );
      },
      from8To9: (m, schema) async {
        // Revision Phase 7: CSV import with undo, haptics, the late-period
        // snooze, and the late-period reminder (seeded switched off).
        await m.createTable(schema.importBatches);
        await m.addColumn(schema.cycles, schema.cycles.importBatchId);
        await m.addColumn(schema.dayLogs, schema.dayLogs.importBatchId);
        await m.addColumn(schema.settings, schema.settings.hapticsEnabled);
        await m.addColumn(schema.settings, schema.settings.lateSnoozedUntil);
        await seedReminders();
      },
    ),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Inserts the settings row, the built-in symptoms and one (switched off)
  /// row per reminder type. Safe to run twice.
  Future<void> seedDefaults() async {
    await seedSymptoms();
    await seedReminders();
  }

  /// The settings row and the built-in symptoms (tables of every version).
  Future<void> seedSymptoms() async {
    await into(settingsEntries).insert(
      const SettingsEntriesCompanion(id: Value(1)),
      mode: InsertMode.insertOrIgnore,
    );
    await batch((b) {
      for (final (index, (code, category)) in builtInSymptoms.indexed) {
        b.insert(
          symptomTypes,
          SymptomTypesCompanion.insert(
            code: code,
            category: category,
            sortOrder: Value(index),
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
    });
  }

  /// One switched-off row per reminder type (schema v4 and later).
  Future<void> seedReminders() async {
    await batch((b) {
      for (final type in ReminderType.values) {
        final d = ReminderSetting.defaults(type);
        b.insert(
          reminders,
          RemindersCompanion.insert(
            type: type,
            minuteOfDay: Value(d.time.hour * 60 + d.time.minute),
            leadDays: Value(d.leadDays),
            intervalHours: Value(d.intervalHours),
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
    });
  }
}
