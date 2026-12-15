import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tithi/core/database/database_providers.dart';
import 'package:tithi/core/time/clock.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/data/drift_cycle_repository.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/cycle_repository.dart';
import 'package:tithi/features/daily_log/data/drift_day_log_repository.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/daily_log/domain/day_log_repository.dart';
import 'package:tithi/features/medications/data/drift_medication_repository.dart';
import 'package:tithi/features/medications/domain/medication.dart';
import 'package:tithi/features/medications/domain/medication_repository.dart';
import 'package:tithi/features/settings/data/drift_settings_repository.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';
import 'package:tithi/features/settings/domain/settings_repository.dart';
import 'package:tithi/features/tracking/data/drift_symptom_repository.dart';
import 'package:tithi/features/tracking/domain/symptom.dart';
import 'package:tithi/features/tracking/domain/symptom_repository.dart';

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
