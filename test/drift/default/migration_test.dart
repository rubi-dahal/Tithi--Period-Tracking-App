import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/data/drift_cycle_repository.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/tracking/domain/symptom.dart';

import 'generated/schema.dart';

/// Schema snapshots live in drift_schemas/. When the schema changes:
///   1. bump `schemaVersion` and add the step in `onUpgrade`
///   2. run `dart run drift_dev make-migrations`
/// That regenerates test/drift/default/generated/ and adds a step-by-step
/// upgrade test for every version pair next to this file.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  test('a new install creates exactly the v1 schema snapshot', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    // Compares every table, column, type and constraint drift expects
    // against what onCreate actually built.
    await db.validateDatabaseSchema();
  });

  test('opening a stored v1 database validates against v1', () async {
    final schema = await verifier.schemaAt(1);
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 1);
  });

  test(
    'reopening an existing database keeps data and does not re-seed',
    () async {
      final dir = await Directory.systemTemp.createTemp('tithi_migration');
      addTearDown(() => dir.delete(recursive: true));
      final file = File(p.join(dir.path, 'test.db'));

      var db = AppDatabase(NativeDatabase(file));
      await DriftCycleRepository(db)
          .add(Cycle(startDate: LocalDate(2026, 1, 5)));
      await db.close();

      db = AppDatabase(NativeDatabase(file));
      addTearDown(db.close);
      final cycles = await DriftCycleRepository(db).getAll();
      expect(cycles.single.startDate, LocalDate(2026, 1, 5));
      final symptomCount = await db.select(db.symptomTypes).get();
      expect(symptomCount, hasLength(builtInSymptoms.length));
      final settingsRows = await db.select(db.settingsEntries).get();
      expect(settingsRows, hasLength(1));
    },
  );

  test('the schema version is recorded in the file', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final row = await db.customSelect('PRAGMA user_version').getSingle();
    expect(row.data.values.single, db.schemaVersion);
  });

  test('foreign keys are enforced after opening', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await expectLater(
      db.customStatement(
        'INSERT INTO symptom_logs (date, symptom_type_id, severity) '
        'VALUES (1, 99999, 1)',
      ),
      throwsA(anything),
    );
  });
}
