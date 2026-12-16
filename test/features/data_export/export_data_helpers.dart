import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/time/clock.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/data/drift_cycle_repository.dart';
import 'package:tithi/features/cycle_engine/domain/cycle_engine.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/daily_log/data/drift_day_log_repository.dart';
import 'package:tithi/features/daily_log/data/drift_pain_repository.dart';
import 'package:tithi/features/data_export/data/export_data_loader.dart';
import 'package:tithi/features/data_export/domain/export_data.dart';
import 'package:tithi/features/medications/data/drift_medication_repository.dart';
import 'package:tithi/features/settings/data/drift_settings_repository.dart';
import 'package:tithi/features/tracking/data/drift_product_repository.dart';
import 'package:tithi/features/tracking/data/drift_symptom_repository.dart';
import 'package:tithi/features/weight/data/drift_weight_repository.dart';

ExportDataLoader loaderFor(AppDatabase db, LocalDate today) {
  final clock = FixedClock(today.toDateTimeUtc());
  return ExportDataLoader(
    settings: DriftSettingsRepository(db),
    cycles: DriftCycleRepository(db),
    dayLogs: DriftDayLogRepository(db, clock),
    symptoms: DriftSymptomRepository(db),
    pain: DriftPainRepository(db),
    products: DriftProductRepository(db, clock: clock),
    medications: DriftMedicationRepository(db),
    weights: DriftWeightRepository(db),
  );
}

/// The engine's picture of [data] on its last day, as the app computes it.
CycleSnapshot snapshotFor(ExportData data) => const CycleEngine().analyze(
  EngineInput(
    cycles: data.cycles,
    today: data.to,
    typicalCycleLength: data.settings.averageCycleLength,
    typicalPeriodLength: data.settings.averagePeriodLength,
    lifeStage: data.settings.lifeStage,
  ),
);
