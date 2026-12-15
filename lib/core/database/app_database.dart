import 'package:drift/drift.dart';
import 'package:tithi/core/database/app_database.steps.dart';
import 'package:tithi/core/database/converters.dart';
import 'package:tithi/core/database/tables.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/daily_log/domain/pain.dart';
import 'package:tithi/features/medications/domain/medication.dart';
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
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Opens a database on [executor]. Production code passes the encrypted
  /// executor from `openEncryptedExecutor`; tests pass an in-memory one.
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 3;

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
        await seedDefaults();
      },
    ),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Inserts the settings row and the built-in symptoms. Safe to run twice.
  Future<void> seedDefaults() async {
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
}
