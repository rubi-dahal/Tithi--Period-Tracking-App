import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tithi/core/database/database_providers.dart';
import 'package:tithi/core/time/clock.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/data/drift_cycle_repository.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/cycle_repository.dart';
import 'package:tithi/features/cycle_engine/domain/period_editor.dart';
import 'package:tithi/features/daily_log/data/drift_day_log_repository.dart';
import 'package:tithi/features/daily_log/data/drift_pain_repository.dart';
import 'package:tithi/features/daily_log/domain/daily_log_service.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/daily_log/domain/day_log_repository.dart';
import 'package:tithi/features/daily_log/domain/pain.dart';
import 'package:tithi/features/medications/data/drift_medication_repository.dart';
import 'package:tithi/features/medications/domain/medication.dart';
import 'package:tithi/features/medications/domain/medication_repository.dart';
import 'package:tithi/features/planner/data/drift_planner_repository.dart';
import 'package:tithi/features/planner/domain/plan_event.dart';
import 'package:tithi/features/reminders/data/drift_reminder_repository.dart';
import 'package:tithi/features/reminders/domain/reminder.dart';
import 'package:tithi/features/settings/data/drift_settings_repository.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';
import 'package:tithi/features/settings/domain/settings_repository.dart';
import 'package:tithi/features/tracking/data/drift_product_repository.dart';
import 'package:tithi/features/tracking/data/drift_symptom_repository.dart';
import 'package:tithi/features/tracking/domain/product.dart';
import 'package:tithi/features/tracking/domain/symptom.dart';
import 'package:tithi/features/tracking/domain/symptom_repository.dart';
import 'package:tithi/features/weight/data/drift_weight_repository.dart';
import 'package:tithi/features/weight/domain/weight.dart';

// Repositories. Screens depend on the interfaces, so tests can swap in fakes.

final cycleRepositoryProvider = Provider<CycleRepository>(
  (ref) => DriftCycleRepository(ref.watch(appDatabaseProvider)),
);

final dayLogRepositoryProvider = Provider<DayLogRepository>(
  (ref) => DriftDayLogRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(clockProvider),
  ),
);

final symptomRepositoryProvider = Provider<SymptomRepository>(
  (ref) => DriftSymptomRepository(ref.watch(appDatabaseProvider)),
);

final medicationRepositoryProvider = Provider<MedicationRepository>(
  (ref) => DriftMedicationRepository(ref.watch(appDatabaseProvider)),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => DriftSettingsRepository(ref.watch(appDatabaseProvider)),
);

// Live data streams used by screens.

final settingsProvider = StreamProvider<AppSettings>(
  (ref) => ref.watch(settingsRepositoryProvider).watch(),
);

final cyclesProvider = StreamProvider<List<Cycle>>(
  (ref) => ref.watch(cycleRepositoryProvider).watchAll(),
);

final todayProvider = Provider<LocalDate>(
  (ref) => ref.watch(clockProvider).today(),
);

final todayLogProvider = StreamProvider<DayLog?>(
  (ref) =>
      ref.watch(dayLogRepositoryProvider).watchDay(ref.watch(todayProvider)),
);

final symptomTypesProvider = StreamProvider<List<SymptomType>>(
  (ref) => ref.watch(symptomRepositoryProvider).watchTypes(),
);

final activeMedicationsProvider = StreamProvider<List<Medication>>(
  (ref) => ref.watch(medicationRepositoryProvider).watchAll(activeOnly: true),
);

final painRepositoryProvider = Provider<PainRepository>(
  (ref) => DriftPainRepository(ref.watch(appDatabaseProvider)),
);

/// Saves a day and keeps periods in step with the logged flow.
final dailyLogServiceProvider = Provider<DailyLogService>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return DailyLogService(
    dayLogs: ref.watch(dayLogRepositoryProvider),
    cycles: ref.watch(cycleRepositoryProvider),
    transaction: <T>(action) => db.transaction(action),
  );
});

/// Adds, edits, merges and deletes whole periods by date.
final periodServiceProvider = Provider<PeriodService>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return PeriodService(
    cycles: ref.watch(cycleRepositoryProvider),
    dayLogs: ref.watch(dayLogRepositoryProvider),
    transaction: <T>(action) => db.transaction(action),
  );
});

final dayLogProvider = StreamProvider.family<DayLog?, LocalDate>(
  (ref, date) => ref.watch(dayLogRepositoryProvider).watchDay(date),
);

/// Day logs from the first to the second date, inclusive.
final dayLogsInRangeProvider =
    StreamProvider.family<List<DayLog>, (LocalDate, LocalDate)>(
      (ref, range) =>
          ref.watch(dayLogRepositoryProvider).watchRange(range.$1, range.$2),
    );

final symptomLogsForDayProvider =
    StreamProvider.family<List<SymptomLog>, LocalDate>(
      (ref, date) => ref.watch(symptomRepositoryProvider).watchDay(date),
    );

final painForDayProvider = StreamProvider.family<List<PainLog>, LocalDate>(
  (ref, date) => ref.watch(painRepositoryProvider).watchDay(date),
);

final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => DriftProductRepository(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

final productsForDayProvider =
    StreamProvider.family<List<ProductLog>, LocalDate>(
      (ref, date) => ref.watch(productRepositoryProvider).watchDay(date),
    );

/// Symptom, pain and product logs from the first to the second date,
/// inclusive (for insights).
final symptomLogsInRangeProvider =
    StreamProvider.family<List<SymptomLog>, (LocalDate, LocalDate)>(
      (ref, range) =>
          ref.watch(symptomRepositoryProvider).watchRange(range.$1, range.$2),
    );

final painInRangeProvider =
    StreamProvider.family<List<PainLog>, (LocalDate, LocalDate)>(
      (ref, range) =>
          ref.watch(painRepositoryProvider).watchRange(range.$1, range.$2),
    );

final productsInRangeProvider =
    StreamProvider.family<List<ProductLog>, (LocalDate, LocalDate)>(
      (ref, range) =>
          ref.watch(productRepositoryProvider).watchRange(range.$1, range.$2),
    );

/// When a period product was last added today (for the change reminder).
final lastProductChangeProvider = StreamProvider<DateTime?>(
  (ref) => ref.watch(productRepositoryProvider).watchLastChange(),
);

final reminderRepositoryProvider = Provider<ReminderRepository>(
  (ref) => DriftReminderRepository(ref.watch(appDatabaseProvider)),
);

/// One setting per reminder type, in enum order.
final reminderSettingsProvider = StreamProvider<List<ReminderSetting>>(
  (ref) => ref.watch(reminderRepositoryProvider).watchAll(),
);

final plannerRepositoryProvider = Provider<PlannerRepository>(
  (ref) => DriftPlannerRepository(ref.watch(appDatabaseProvider)),
);

/// Plans from the first to the second date, inclusive.
final planEventsInRangeProvider =
    StreamProvider.family<List<PlanEvent>, (LocalDate, LocalDate)>(
      (ref, range) =>
          ref.watch(plannerRepositoryProvider).watchRange(range.$1, range.$2),
    );

/// Doses marked taken or skipped today.
final dosesTodayProvider = StreamProvider<List<MedicationLog>>(
  (ref) => ref
      .watch(medicationRepositoryProvider)
      .watchDosesOn(ref.watch(todayProvider)),
);

final weightRepositoryProvider = Provider<WeightRepository>(
  (ref) => DriftWeightRepository(ref.watch(appDatabaseProvider)),
);

/// Every weight logged, oldest first.
final weightsProvider = StreamProvider<List<WeightEntry>>(
  (ref) => ref.watch(weightRepositoryProvider).watchAll(),
);
