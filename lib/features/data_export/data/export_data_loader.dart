import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/cycle_repository.dart';
import 'package:tithi/features/daily_log/domain/day_log_repository.dart';
import 'package:tithi/features/daily_log/domain/pain.dart';
import 'package:tithi/features/data_export/domain/export_data.dart';
import 'package:tithi/features/medications/domain/medication.dart';
import 'package:tithi/features/medications/domain/medication_repository.dart';
import 'package:tithi/features/settings/domain/settings_repository.dart';
import 'package:tithi/features/tracking/domain/product.dart';
import 'package:tithi/features/tracking/domain/symptom_repository.dart';
import 'package:tithi/features/weight/domain/weight.dart';

/// Reads one date range from every repository.
class ExportDataLoader {
  const ExportDataLoader({
    required this.settings,
    required this.cycles,
    required this.dayLogs,
    required this.symptoms,
    required this.pain,
    required this.products,
    required this.medications,
    required this.weights,
  });

  final SettingsRepository settings;
  final CycleRepository cycles;
  final DayLogRepository dayLogs;
  final SymptomRepository symptoms;
  final PainRepository pain;
  final ProductRepository products;
  final MedicationRepository medications;
  final WeightRepository weights;

  Future<ExportData> load(LocalDate from, LocalDate to) async {
    final meds = await medications.getAll();
    final doses = <MedicationLog>[
      for (final m in meds) ...await medications.getDoses(m.id!, from, to),
    ]..sort((a, b) => a.date.compareTo(b.date));
    return ExportData(
      from: from,
      to: to,
      settings: await settings.get(),
      cycles: await cycles.getAll(),
      dayLogs: await dayLogs.getRange(from, to),
      symptomLogs: await symptoms.getRange(from, to),
      symptomTypes: await symptoms.getTypes(includeArchived: true),
      painLogs: await pain.getRange(from, to),
      productLogs: await products.getRange(from, to),
      medications: meds,
      doses: doses,
      weights: [
        for (final w in await weights.getAll())
          if (w.date.isWithin(from, to)) w,
      ],
    );
  }

  /// The first day with a period or a day log in the last 30 years, or
  /// null when nothing is logged.
  Future<LocalDate?> firstLoggedDay(LocalDate today) async {
    final all = await cycles.getAll();
    final firstCycle = all.isEmpty ? null : all.first.startDate;
    final earlier = await dayLogs.getRange(
      today.addDays(-365 * 30),
      firstCycle ?? today,
    );
    final firstLog = earlier.isEmpty ? null : earlier.first.date;
    if (firstCycle == null) return firstLog;
    if (firstLog == null) return firstCycle;
    return firstLog.isBefore(firstCycle) ? firstLog : firstCycle;
  }
}
