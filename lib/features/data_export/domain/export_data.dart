import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/daily_log/domain/pain.dart';
import 'package:tithi/features/medications/domain/medication.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';
import 'package:tithi/features/tracking/domain/product.dart';
import 'package:tithi/features/tracking/domain/symptom.dart';
import 'package:tithi/features/weight/domain/weight.dart';

/// Everything logged from [from] to [to] (both included), read once for
/// the CSV export and the doctor report.
class ExportData {
  const ExportData({
    required this.from,
    required this.to,
    required this.settings,
    required this.cycles,
    required this.dayLogs,
    required this.symptomLogs,
    required this.symptomTypes,
    required this.painLogs,
    required this.productLogs,
    required this.medications,
    required this.doses,
    this.weights = const [],
  });

  final LocalDate from;
  final LocalDate to;
  final AppSettings settings;

  /// All cycles, oldest first (also those before [from], so cycle days and
  /// lengths near the start are right).
  final List<Cycle> cycles;
  final List<DayLog> dayLogs;
  final List<SymptomLog> symptomLogs;

  /// Every symptom type, archived ones included.
  final List<SymptomType> symptomTypes;
  final List<PainLog> painLogs;
  final List<ProductLog> productLogs;
  final List<Medication> medications;
  final List<MedicationLog> doses;

  /// Weights in the range, oldest first.
  final List<WeightEntry> weights;

  /// Cycles that start within the range, oldest first.
  List<Cycle> get cyclesInRange => [
    for (final c in cycles)
      if (c.startDate.isWithin(from, to)) c,
  ];

  /// The bleeding days of [cycle]: its logged end, or for a period still
  /// going on, up to the last day with bleeding logged (at least the start).
  DateRange periodOf(Cycle cycle) {
    final end = cycle.periodEndDate;
    if (end != null) return DateRange(cycle.startDate, end);
    final next = _nextStart(cycle);
    var last = cycle.startDate;
    for (final log in dayLogs) {
      final bleeding = log.flow != null && log.flow != FlowLevel.none;
      if (bleeding &&
          log.date.isAfter(last) &&
          (next == null || log.date.isBefore(next))) {
        last = log.date;
      }
    }
    return DateRange(cycle.startDate, last);
  }

  /// Days from [cycle]'s start to the next start, or null for the latest.
  int? cycleLength(Cycle cycle) {
    final next = _nextStart(cycle);
    return next == null ? null : cycle.startDate.daysUntil(next);
  }

  /// The 1-based cycle day of [date], or null before the first period.
  int? cycleDay(LocalDate date) {
    Cycle? current;
    for (final c in cycles) {
      if (c.startDate.isAfter(date)) break;
      current = c;
    }
    return current == null ? null : current.startDate.daysUntil(date) + 1;
  }

  /// The symptom type with [id], archived ones included.
  SymptomType? typeOf(int id) {
    for (final t in symptomTypes) {
      if (t.id == id) return t;
    }
    return null;
  }

  LocalDate? _nextStart(Cycle cycle) {
    for (final c in cycles) {
      if (c.startDate.isAfter(cycle.startDate)) return c.startDate;
    }
    return null;
  }
}
