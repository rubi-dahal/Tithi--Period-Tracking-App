import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/time/clock.dart';
import 'package:tithi/features/cycle_engine/data/drift_cycle_repository.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/daily_log/data/drift_day_log_repository.dart';
import 'package:tithi/features/daily_log/data/drift_pain_repository.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/daily_log/domain/pain.dart';
import 'package:tithi/features/medications/data/drift_medication_repository.dart';
import 'package:tithi/features/medications/domain/medication.dart';
import 'package:tithi/features/medications/domain/medication_schedule.dart';
import 'package:tithi/features/settings/data/drift_settings_repository.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';
import 'package:tithi/features/tracking/data/drift_product_repository.dart';
import 'package:tithi/features/tracking/data/drift_symptom_repository.dart';
import 'package:tithi/features/tracking/domain/product.dart';
import 'package:tithi/features/tracking/domain/symptom.dart';

import '../helpers/app_harness.dart';
import '../helpers/test_database.dart';

/// Quality Gate (Phase 4): switching life stages and condition modes never
/// loses or changes logged data. Modes only change how data is read.
void main() {
  late AppDatabase db;

  setUp(() => db = newTestDatabase());
  tearDown(() => closeTestDatabase(db));

  const dataTables = [
    'cycles',
    'day_logs',
    'symptom_types',
    'symptom_logs',
    'medications',
    'medication_logs',
    'pain_logs',
    'product_logs',
  ];

  /// Every row of every data table (not settings).
  Future<Map<String, List<Map<String, Object?>>>> snapshot() async => {
    for (final t in dataTables)
      t: [
        for (final row
            in await db.customSelect('SELECT * FROM $t ORDER BY rowid').get())
          row.data,
      ],
  };

  /// One of everything, over three cycles.
  Future<void> seedEverything() async {
    final cycles = DriftCycleRepository(db);
    final logs = DriftDayLogRepository(db, FixedClock(testNow));
    final symptoms = DriftSymptomRepository(db);
    final pain = DriftPainRepository(db);
    final products = DriftProductRepository(db);
    final meds = DriftMedicationRepository(db);
    for (final start in regularStarts()) {
      await cycles.add(
        Cycle(startDate: start, periodEndDate: start.addDays(4), note: 'n'),
      );
      await logs.save(
        DayLog(
          date: start,
          flow: FlowLevel.heavy,
          mood: 2,
          energy: 3,
          stress: 4,
          libido: 2,
          sleepHours: 6.5,
          sleepQuality: 3,
          discharge: DischargeType.creamy,
          bbtCelsius: 36.45,
          ovulationTest: OvulationTestResult.negative,
          notes: 'day one',
        ),
      );
      await pain.setPain(start, BodyRegion.pelvis, 7);
      await products.setCount(start, PeriodProduct.pad, 5);
    }
    final types = await symptoms.getTypes();
    final custom = await symptoms.addCustomType(
      'Jaw pain',
      SymptomCategory.pain,
    );
    for (final t in [...types.take(5), custom]) {
      await symptoms.logSymptom(
        SymptomLog(
          date: testToday.addDays(-3),
          symptomTypeId: t.id,
          severity: SymptomSeverity.moderate,
        ),
      );
    }
    final pill = await meds.add(
      Medication(
        name: 'Pill',
        kind: MedicationKind.pill,
        schedule: CyclicSchedule(
          activeDays: 21,
          breakDays: 7,
          time: const TimeOfDayValue(9, 0),
        ),
        startDate: testToday.addDays(-30),
      ),
    );
    await meds.logDose(
      MedicationLog(
        medicationId: pill.id!,
        date: testToday.addDays(-1),
        status: DoseStatus.taken,
      ),
    );
  }

  test('every life stage and every condition combination leaves data '
      'untouched (repository level)', () async {
    await seedEverything();
    final before = await snapshot();
    expect(before.values.every((rows) => rows.isNotEmpty), isTrue);

    final settings = DriftSettingsRepository(db);
    // All 6 stages × all 32 condition subsets.
    for (final stage in LifeStage.values) {
      for (var mask = 0; mask < 1 << ConditionMode.values.length; mask++) {
        final modes = {
          for (final (i, m) in ConditionMode.values.indexed)
            if (mask & (1 << i) != 0) m,
        };
        await settings.save(
          (await settings.get()).copyWith(
            lifeStage: stage,
            conditionModes: modes,
            stageStartedOn: testToday,
          ),
        );
        final s = await settings.get();
        expect(s.lifeStage, stage);
        expect(s.conditionModes, modes);
      }
    }
    expect(await snapshot(), before);
  });

  testWidgets('switching modes in Settings, and visiting every screen in '
      'each, leaves data untouched', (tester) async {
    await tester.runAsync(seedEverything);
    final before = (await tester.runAsync(snapshot))!;
    await seed(tester, db);
    await pumpTithi(tester, db);

    for (final stage in LifeStage.values) {
      await tester.tap(find.byKey(const Key('navSettings')));
      await tester.pumpAndSettle();
      await scrollTo(tester, find.byKey(Key('stage_${stage.name}')));
      await tester.tap(find.byKey(Key('stage_${stage.name}')));
      await tester.pumpAndSettle();
      for (final c in ConditionMode.values) {
        await scrollTo(tester, find.byKey(Key('condition_${c.name}')));
        await tester.tap(find.byKey(Key('condition_${c.name}')));
        await tester.pumpAndSettle();
      }
      // Every screen renders in this mode.
      await tester.tap(find.byKey(const Key('navToday')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('navCalendar')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    final settings = (await tester.runAsync(
      () => DriftSettingsRepository(db).get(),
    ))!;
    expect(settings.lifeStage, LifeStage.menopause);
    // Each condition was toggled 6 times (an even number): all off again.
    expect(settings.conditionModes, isEmpty);
    expect(await tester.runAsync(snapshot), before);
  });
}
