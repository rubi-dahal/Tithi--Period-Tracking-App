import 'dart:math';

import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/time/clock.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/data/drift_cycle_repository.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/daily_log/data/drift_day_log_repository.dart';
import 'package:tithi/features/daily_log/data/drift_pain_repository.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/daily_log/domain/pain.dart';
import 'package:tithi/features/medications/data/drift_medication_repository.dart';
import 'package:tithi/features/medications/domain/medication.dart';
import 'package:tithi/features/medications/domain/medication_schedule.dart';
import 'package:tithi/features/planner/data/drift_planner_repository.dart';
import 'package:tithi/features/planner/domain/plan_event.dart';
import 'package:tithi/features/reminders/data/drift_reminder_repository.dart';
import 'package:tithi/features/reminders/domain/reminder.dart';
import 'package:tithi/features/settings/data/drift_settings_repository.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';
import 'package:tithi/features/tracking/data/drift_product_repository.dart';
import 'package:tithi/features/tracking/data/drift_symptom_repository.dart';
import 'package:tithi/features/tracking/domain/product.dart';
import 'package:tithi/features/tracking/domain/symptom.dart';
import 'package:tithi/features/weight/data/drift_weight_repository.dart';
import 'package:tithi/features/weight/domain/weight.dart';

/// Fills [db] with [cycles] cycles of varied, realistic data ending near
/// [today]: every table and every kind of value (nulls, decimals, custom
/// symptoms, notes with commas and quotes, an excluded cycle, doses,
/// plans, weights, changed settings and reminders). Deterministic for a [seed].
Future<void> seedRichHistory(
  AppDatabase db, {
  required LocalDate today,
  int cycles = 8,
  int seed = 7,
}) async {
  final rnd = Random(seed);
  final clock = FixedClock(today.toDateTimeUtc().add(const Duration(hours: 9)));
  final cycleRepo = DriftCycleRepository(db);
  final dayRepo = DriftDayLogRepository(db, clock);
  final symptomRepo = DriftSymptomRepository(db);
  final painRepo = DriftPainRepository(db);
  final productRepo = DriftProductRepository(db, clock: clock);
  final medRepo = DriftMedicationRepository(db);
  final settingsRepo = DriftSettingsRepository(db);

  final settings = await settingsRepo.get();
  await settingsRepo.save(
    settings.copyWith(
      onboardingDone: true,
      averageCycleLength: 29,
      conditionModes: {ConditionMode.pcos},
      temperatureUnit: TemperatureUnit.fahrenheit,
      aiAssistantEnabled: true,
      weightEnabled: true,
      weightUnit: WeightUnit.lb,
      goalWeightKg: 58.5,
    ),
  );
  final custom = await symptomRepo.addCustomType(
    'Jaw ache, "left"',
    SymptomCategory.pain,
  );
  final types = await symptomRepo.getTypes();
  final cramps = types.firstWhere((t) => t.code == 'cramps');
  final headache = types.firstWhere((t) => t.code == 'headache');

  final pill = await medRepo.add(
    Medication(
      name: 'Iron + C',
      kind: MedicationKind.supplement,
      schedule: const DailySchedule(time: TimeOfDayValue(8, 30)),
      startDate: today.addDays(-cycles * 30),
      notes: 'With food',
    ),
  );

  // Cycle starts, oldest first, ending 9 days before today.
  final lengths = [for (var i = 0; i < cycles; i++) 26 + rnd.nextInt(8)];
  var start = today.addDays(-9 - lengths.fold<int>(0, (a, b) => a + b));
  for (final (i, length) in lengths.indexed) {
    final periodDays = 4 + rnd.nextInt(3);
    await cycleRepo.add(
      Cycle(
        startDate: start,
        periodEndDate: start.addDays(periodDays - 1),
        excludeFromStats: i == 1,
        note: i == 1 ? 'Ill with flu; stopped the pill' : null,
      ),
    );
    for (var d = 0; d < length; d++) {
      final date = start.addDays(d);
      if (rnd.nextDouble() < 0.25 && d >= periodDays) continue;
      await dayRepo.save(
        DayLog(
          date: date,
          flow: d < periodDays
              ? FlowLevel.values[2 + rnd.nextInt(3)]
              : (d == periodDays ? FlowLevel.spotting : null),
          mood: 1 + rnd.nextInt(5),
          energy: rnd.nextBool() ? 1 + rnd.nextInt(5) : null,
          stress: 1 + rnd.nextInt(5),
          libido: rnd.nextDouble() < 0.3 ? 1 + rnd.nextInt(5) : null,
          sleepHours: rnd.nextBool() ? 5 + rnd.nextInt(8) / 2 : null,
          sleepQuality: rnd.nextBool() ? 1 + rnd.nextInt(5) : null,
          discharge: d == length - 15 ? DischargeType.eggWhite : null,
          bbtCelsius: rnd.nextDouble() < 0.4
              ? 36.2 + rnd.nextInt(80) / 100
              : null,
          ovulationTest: d == length - 16 ? OvulationTestResult.peak : null,
          notes: d == 2 ? 'Tired, skipped gym; "rough" day' : null,
        ),
      );
      if (d < 3 || d > length - 4) {
        await symptomRepo.logSymptom(
          SymptomLog(
            date: date,
            symptomTypeId: cramps.id,
            severity: SymptomSeverity.fromValue(1 + rnd.nextInt(3)),
          ),
        );
      }
      if (d == length - 2) {
        await symptomRepo.logSymptom(
          SymptomLog(
            date: date,
            symptomTypeId: headache.id,
            severity: SymptomSeverity.moderate,
          ),
        );
        await symptomRepo.logSymptom(
          SymptomLog(
            date: date,
            symptomTypeId: custom.id,
            severity: SymptomSeverity.mild,
          ),
        );
      }
      if (d < 2) {
        await painRepo.setPain(
          date,
          BodyRegion.lowerAbdomenCenter,
          3 + rnd.nextInt(6),
        );
      }
      if (d < periodDays) {
        await productRepo.setCount(date, PeriodProduct.pad, 2 + rnd.nextInt(3));
      }
      if (rnd.nextDouble() < 0.8) {
        await medRepo.logDose(
          MedicationLog(
            medicationId: pill.id!,
            date: date,
            status: rnd.nextDouble() < 0.9
                ? DoseStatus.taken
                : DoseStatus.skipped,
          ),
        );
      }
    }
    start = start.addDays(length);
  }
  // The current period, still open.
  await cycleRepo.add(Cycle(startDate: start));

  await DriftReminderRepository(db).save(
    const ReminderSetting(
      type: ReminderType.period,
      enabled: true,
      time: TimeOfDayValue(20, 15),
      leadDays: 2,
    ),
  );
  await DriftPlannerRepository(db).save(
    PlanEvent(
      date: today.addDays(5),
      title: 'Half marathon',
      category: PlanCategory.workout,
      notes: 'Bring gels',
    ),
  );
  // A weight every few days for the last 120 days, with decimals.
  final weights = DriftWeightRepository(db);
  for (var d = 120; d >= 0; d -= 3) {
    await weights.save(
      WeightEntry(
        date: today.addDays(-d),
        kg: 61 + rnd.nextInt(30) / 10 - (d % 28 < 7 ? 0.4 : 0),
      ),
    );
  }
}
