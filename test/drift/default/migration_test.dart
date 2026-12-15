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
import 'generated/schema_v1.dart' as v1;

/// Schema snapshots live in drift_schemas/. When the schema changes:
///   1. bump `schemaVersion`, run `dart run drift_dev make-migrations`
///   2. add the step in `onUpgrade` (app_database.dart)
///   3. add an upgrade test below that seeds the old version with data and
///      checks every row survives.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  test('a new install creates exactly the latest schema snapshot', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    // Compares every table, column, type and constraint drift expects
    // against what onCreate actually built.
    await db.validateDatabaseSchema();
  });

  for (final (from, to) in [(1, 2)]) {
    test('schema upgrades cleanly from v$from to v$to', () async {
      final schema = await verifier.schemaAt(from);
      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, to);
    });
  }

  test('upgrading v1 → v2 keeps every existing row', () async {
    final schema = await verifier.schemaAt(1);

    final old = v1.DatabaseAtV1(schema.newConnection());
    await old
        .into(old.cycles)
        .insert(
          v1.CyclesCompanion.insert(
            startDate: 20500,
            periodEndDate: const Value(20504),
            note: const Value('kept'),
          ),
        );
    await old
        .into(old.dayLogs)
        .insert(
          v1.DayLogsCompanion.insert(
            date: const Value(20501),
            flow: const Value('heavy'),
            mood: const Value(2),
            updatedAt: 1765800000,
          ),
        );
    await old
        .into(old.settings)
        .insert(
          v1.SettingsCompanion.insert(averageCycleLength: const Value(33)),
        );
    await old.close();

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 2);

    final cycle = await db.select(db.cycles).getSingle();
    expect(cycle.startDate, const LocalDate.fromEpochDay(20500));
    expect(cycle.periodEndDate, const LocalDate.fromEpochDay(20504));
    expect(cycle.note, 'kept');
    final day = await db.select(db.dayLogs).getSingle();
    expect(day.mood, 2);
    final settings = await db.select(db.settingsEntries).getSingle();
    expect(settings.averageCycleLength, 33);
    // The new table exists and is empty.
    expect(await db.select(db.painLogs).get(), isEmpty);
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
