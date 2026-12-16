import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/data/drift_cycle_repository.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/reminders/domain/reminder.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';
import 'package:tithi/features/tracking/domain/symptom.dart';

import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;
import 'generated/schema_v3.dart' as v3;
import 'generated/schema_v4.dart' as v4;
import 'generated/schema_v5.dart' as v5;
import 'generated/schema_v6.dart' as v6;
import 'generated/schema_v7.dart' as v7;
import 'generated/schema_v8.dart' as v8;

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

  for (final (from, to) in [
    (1, 2),
    (1, 3),
    (2, 3),
    (1, 4),
    (2, 4),
    (3, 4),
    (1, 5),
    (2, 5),
    (3, 5),
    (4, 5),
    (1, 6),
    (3, 6),
    (4, 6),
    (5, 6),
    (1, 7),
    (3, 7),
    (5, 7),
    (6, 7),
    (1, 8),
    (6, 8),
    (7, 8),
    (1, 9),
    (6, 9),
    (8, 9),
  ]) {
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
    // Straight to the latest version: these tables are read with the
    // current table classes.
    await verifier.migrateAndValidate(db, db.schemaVersion);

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

  test('upgrading v2 → v3 keeps every row and adds the new symptoms', () async {
    final schema = await verifier.schemaAt(2);

    final old = v2.DatabaseAtV2(schema.newConnection());
    // A v2 install: settings, the 18 v2 built-ins, a custom symptom with a
    // log, a pain entry and a period.
    await old
        .into(old.settings)
        .insert(
          v2.SettingsCompanion.insert(
            lifeStage: const Value('pregnancy'),
            conditionModes: const Value('pcos'),
          ),
        );
    for (final (i, (code, category)) in builtInSymptoms.take(18).indexed) {
      await old
          .into(old.symptomTypes)
          .insert(
            v2.SymptomTypesCompanion.insert(
              code: code,
              category: category.name,
              sortOrder: Value(i),
            ),
          );
    }
    final customId = await old
        .into(old.symptomTypes)
        .insert(
          v2.SymptomTypesCompanion.insert(
            code: 'custom_1',
            label: const Value('Jaw pain'),
            category: 'pain',
            isCustom: const Value(1), // stored as 0/1 in the v2 snapshot
            sortOrder: const Value(100),
          ),
        );
    await old
        .into(old.symptomLogs)
        .insert(
          v2.SymptomLogsCompanion.insert(
            date: 20500,
            symptomTypeId: customId,
            severity: 2,
          ),
        );
    await old
        .into(old.painLogs)
        .insert(
          v2.PainLogsCompanion.insert(
            date: 20500,
            region: 'pelvis',
            intensity: 6,
          ),
        );
    await old
        .into(old.cycles)
        .insert(v2.CyclesCompanion.insert(startDate: 20480));
    await old.close();

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    // Straight to the latest version: these tables are read with the
    // current table classes.
    await verifier.migrateAndValidate(db, db.schemaVersion);

    final settings = await db.select(db.settingsEntries).getSingle();
    expect(settings.lifeStage.name, 'pregnancy');
    expect(settings.conditionModes.map((m) => m.name), ['pcos']);
    expect(settings.stageStartedOn, isNull);

    final types = await db.select(db.symptomTypes).get();
    expect(
      types.where((t) => !t.isCustom).map((t) => t.code).toSet(),
      builtInSymptoms.map((s) => s.$1).toSet(),
      reason: 'new built-ins are added once',
    );
    final custom = types.singleWhere((t) => t.isCustom);
    expect(custom.id, customId);
    expect(custom.label, 'Jaw pain');
    final log = await db.select(db.symptomLogs).getSingle();
    expect(log.symptomTypeId, customId);

    final pain = await db.select(db.painLogs).getSingle();
    expect(pain.intensity, 6);
    expect(await db.select(db.cycles).get(), hasLength(1));
    expect(await db.select(db.productLogs).get(), isEmpty);
  });

  test(
    'upgrading v3 → v4 keeps every row and adds switched-off reminders',
    () async {
      final schema = await verifier.schemaAt(3);

      final old = v3.DatabaseAtV3(schema.newConnection());
      await old
          .into(old.settings)
          .insert(
            v3.SettingsCompanion.insert(
              discreetMode: const Value(1),
              stageStartedOn: const Value(20400),
            ),
          );
      await old
          .into(old.productLogs)
          .insert(
            v3.ProductLogsCompanion.insert(
              date: 20500,
              product: 'tampon',
              count: 4,
            ),
          );
      await old
          .into(old.cycles)
          .insert(v3.CyclesCompanion.insert(startDate: 20480));
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      // Straight to the latest version: these tables are read with the
      // current table classes.
      await verifier.migrateAndValidate(db, db.schemaVersion);

      final settings = await db.select(db.settingsEntries).getSingle();
      expect(settings.discreetMode, isTrue);
      expect(settings.stageStartedOn, const LocalDate.fromEpochDay(20400));
      final product = await db.select(db.productLogs).getSingle();
      expect(product.count, 4);
      expect(product.lastChangedAt, isNull);
      expect(await db.select(db.cycles).get(), hasLength(1));

      final reminders = await db.select(db.reminders).get();
      expect(reminders.map((r) => r.type).toSet(), ReminderType.values.toSet());
      expect(reminders.every((r) => !r.enabled), isTrue);
      expect(await db.select(db.plannerEvents).get(), isEmpty);
    },
  );

  test(
    'upgrading v4 → v5 keeps settings and turns on hiding in recent apps',
    () async {
      final schema = await verifier.schemaAt(4);

      final old = v4.DatabaseAtV4(schema.newConnection());
      await old
          .into(old.settings)
          .insert(
            v4.SettingsCompanion.insert(
              discreetMode: const Value(1),
              lockType: const Value('pin'),
              localeCode: const Value('ne'),
            ),
          );
      await old
          .into(old.cycles)
          .insert(v4.CyclesCompanion.insert(startDate: 20480));
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, 5);

      // Read as v5 (the app's own classes already expect v6 columns).
      final row = await db
          .customSelect(
            'SELECT discreet_mode, locale_code, hide_in_recents, '
            'discreet_icon FROM settings',
          )
          .getSingle();
      expect(row.read<bool>('discreet_mode'), isTrue);
      expect(row.read<String>('locale_code'), 'ne');
      expect(row.read<bool>('hide_in_recents'), isTrue);
      expect(row.read<bool>('discreet_icon'), isFalse);
      expect(await db.select(db.cycles).get(), hasLength(1));
    },
  );

  test(
    'upgrading v5 → v6 keeps every setting; no name, suggestions not seen',
    () async {
      final schema = await verifier.schemaAt(5);

      final old = v5.DatabaseAtV5(schema.newConnection());
      await old
          .into(old.settings)
          .insert(
            v5.SettingsCompanion.insert(
              onboardingDone: const Value(1),
              discreetMode: const Value(1),
              lockType: const Value('pin'),
              localeCode: const Value('ne'),
              aiAssistantEnabled: const Value(1),
              hideInRecents: const Value(0),
              discreetIcon: const Value(1),
            ),
          );
      await old
          .into(old.cycles)
          .insert(
            v5.CyclesCompanion.insert(
              startDate: 20480,
              periodEndDate: const Value(20484),
            ),
          );
      await old
          .into(old.plannerEvents)
          .insert(
            v5.PlannerEventsCompanion.insert(
              date: 20500,
              title: 'Trip',
              category: 'travel',
            ),
          );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, 6);

      // Read with plain SQL: the app's classes expect later columns.
      final settings =
          (await db
                  .customSelect('SELECT * FROM settings WHERE id = 1')
                  .getSingle())
              .data;
      expect(settings['onboarding_done'], 1);
      expect(settings['discreet_mode'], 1);
      expect(settings['lock_type'], 'pin');
      expect(settings['locale_code'], 'ne');
      expect(settings['ai_assistant_enabled'], 1);
      expect(settings['hide_in_recents'], 0);
      expect(settings['discreet_icon'], 1);
      expect(settings['user_name'], isNull);
      expect(settings['ask_tithi_suggestions_seen'], 0);
      final cycles = await db.customSelect('SELECT * FROM cycles').get();
      expect(cycles, hasLength(1));
      final plans = await db
          .customSelect('SELECT title FROM planner_events')
          .getSingle();
      expect(plans.data['title'], 'Trip');
    },
  );

  test('upgrading v6 → v7 keeps every setting; weight off, kg, no goal, no weights', () async {
    final schema = await verifier.schemaAt(6);

    final old = v6.DatabaseAtV6(schema.newConnection());
    await old
        .into(old.settings)
        .insert(
          v6.SettingsCompanion.insert(
            onboardingDone: const Value(1),
            discreetMode: const Value(1),
            lockType: const Value('pin'),
            localeCode: const Value('ne'),
            userName: const Value('Asha'),
            askTithiSuggestionsSeen: const Value(1),
          ),
        );
    await old
        .into(old.cycles)
        .insert(
          v6.CyclesCompanion.insert(
            startDate: 20480,
            periodEndDate: const Value(20484),
          ),
        );
    await old
        .into(old.dayLogs)
        .insert(
          v6.DayLogsCompanion.insert(
            date: const Value(20481),
            flow: const Value('medium'),
            updatedAt: 1700000000,
          ),
        );
    await old.close();

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 7);

    // Read with plain SQL: the app's classes describe the newest schema.
    final settings =
        (await db
                .customSelect(
                  'SELECT onboarding_done, discreet_mode, lock_type, locale_code, '
                  'user_name, ask_tithi_suggestions_seen, weight_enabled, '
                  'weight_unit, goal_weight_kg FROM settings',
                )
                .getSingle())
            .data;
    expect(settings['onboarding_done'], 1);
    expect(settings['discreet_mode'], 1);
    expect(settings['lock_type'], 'pin');
    expect(settings['locale_code'], 'ne');
    expect(settings['user_name'], 'Asha');
    expect(settings['ask_tithi_suggestions_seen'], 1);
    expect(settings['weight_enabled'], 0);
    expect(settings['weight_unit'], 'kg');
    expect(settings['goal_weight_kg'], isNull);
    expect(await db.customSelect('SELECT * FROM weight_logs').get(), isEmpty);
    final cycle =
        (await db
                .customSelect('SELECT start_date, period_end_date FROM cycles')
                .getSingle())
            .data;
    expect(cycle['start_date'], 20480);
    expect(cycle['period_end_date'], 20484);
    final log =
        (await db.customSelect('SELECT date, flow FROM day_logs').getSingle())
            .data;
    expect(log['date'], 20481);
    expect(log['flow'], 'medium');

    // The new table works and enforces its range.
    await db.customStatement(
      'INSERT INTO weight_logs (date, kg) VALUES (20490, 61.5)',
    );
    await expectLater(
      db.customStatement(
        'INSERT INTO weight_logs (date, kg) VALUES (20491, 5)',
      ),
      throwsA(anything),
    );
  });

  for (final (old, expected) in [
    ('dusk', ThemeChoice.dustyRose),
    ('highContrast', ThemeChoice.dustyRose),
  ]) {
    test('upgrading v7 → v8 maps the old "$old" theme to '
        '${expected.name} and keeps everything else', () async {
      final schema = await verifier.schemaAt(7);

      final before = v7.DatabaseAtV7(schema.newConnection());
      await before
          .into(before.settings)
          .insert(
            v7.SettingsCompanion.insert(
              onboardingDone: const Value(1),
              theme: Value(old),
              themeMode: const Value('dark'),
              discreetMode: const Value(1),
              localeCode: const Value('ne'),
              userName: const Value('Asha'),
              weightEnabled: const Value(1),
              weightUnit: const Value('lb'),
              goalWeightKg: const Value(58.5),
            ),
          );
      await before
          .into(before.cycles)
          .insert(
            v7.CyclesCompanion.insert(
              startDate: 20480,
              periodEndDate: const Value(20484),
            ),
          );
      await before
          .into(before.weightLogs)
          .insert(
            v7.WeightLogsCompanion.insert(date: const Value(20481), kg: 61.2),
          );
      await before.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, 8);

      // Plain SQL: the app's classes describe the newest schema.
      final settings =
          (await db
                  .customSelect(
                    'SELECT theme, theme_mode, onboarding_done, discreet_mode, '
                    'locale_code, user_name, weight_enabled, weight_unit, '
                    'goal_weight_kg FROM settings',
                  )
                  .getSingle())
              .data;
      expect(settings['theme'], expected.name);
      expect(settings['theme_mode'], 'dark');
      expect(settings['onboarding_done'], 1);
      expect(settings['discreet_mode'], 1);
      expect(settings['locale_code'], 'ne');
      expect(settings['user_name'], 'Asha');
      expect(settings['weight_enabled'], 1);
      expect(settings['weight_unit'], 'lb');
      expect(settings['goal_weight_kg'], 58.5);
      final cycle =
          (await db.customSelect('SELECT start_date FROM cycles').getSingle())
              .data;
      expect(cycle['start_date'], 20480);
      final weight =
          (await db.customSelect('SELECT kg FROM weight_logs').getSingle())
              .data;
      expect(weight['kg'], 61.2);
    });
  }

  for (final kept in ['plum', 'lavender', 'dustyRose']) {
    test('upgrading v7 → v8 keeps a "$kept" theme', () async {
      final schema = await verifier.schemaAt(7);
      final before = v7.DatabaseAtV7(schema.newConnection());
      await before
          .into(before.settings)
          .insert(v7.SettingsCompanion.insert(theme: Value(kept)));
      await before.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, 8);
      final settings =
          (await db.customSelect('SELECT theme FROM settings').getSingle())
              .data;
      expect(settings['theme'], kept);
    });
  }

  test('upgrading v8 → v9 keeps every row; haptics on, no snooze, no '
      'imports, and a switched-off late-period reminder at 19:00', () async {
    final schema = await verifier.schemaAt(8);
    final before = v8.DatabaseAtV8(schema.newConnection());
    await before
        .into(before.settings)
        .insert(
          v8.SettingsCompanion.insert(
            onboardingDone: const Value(1),
            theme: const Value('plum'),
            userName: const Value('Asha'),
            weightEnabled: const Value(1),
          ),
        );
    await before
        .into(before.cycles)
        .insert(
          v8.CyclesCompanion.insert(
            startDate: 20480,
            periodEndDate: const Value(20484),
          ),
        );
    await before
        .into(before.dayLogs)
        .insert(
          v8.DayLogsCompanion.insert(
            date: const Value(20481),
            flow: const Value('heavy'),
            updatedAt: 1700000000,
          ),
        );
    for (final type in ['period', 'fertileWindow', 'medication']) {
      await before
          .into(before.reminders)
          .insert(
            v8.RemindersCompanion.insert(
              type: type,
              enabled: Value(type == 'period' ? 1 : 0),
            ),
          );
    }
    await before.close();

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 9);

    final settings = await db.select(db.settingsEntries).getSingle();
    expect(settings.theme, ThemeChoice.plum);
    expect(settings.userName, 'Asha');
    expect(settings.weightEnabled, isTrue);
    expect(settings.hapticsEnabled, isTrue);
    expect(settings.lateSnoozedUntil, isNull);
    final cycle = await db.select(db.cycles).getSingle();
    expect(cycle.startDate, const LocalDate.fromEpochDay(20480));
    expect(cycle.importBatchId, isNull);
    final log = await db.select(db.dayLogs).getSingle();
    expect(log.flow, FlowLevel.heavy);
    expect(log.importBatchId, isNull);
    expect(await db.select(db.importBatches).get(), isEmpty);
    final reminders = {
      for (final r in await db.select(db.reminders).get()) r.type: r,
    };
    expect(reminders[ReminderType.period]!.enabled, isTrue);
    final late = reminders[ReminderType.latePeriod]!;
    expect(late.enabled, isFalse);
    expect(late.minuteOfDay, 19 * 60);
    expect(reminders, hasLength(ReminderType.values.length));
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
