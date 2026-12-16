import 'package:meta/meta.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';

/// How sure a prediction is. Shown to the user as Low / Medium / High.
enum Confidence { low, medium, high }

/// Which predictor produced a result. The UI never depends on it, but the
/// "why" text and the evaluation report do.
enum PredictionSource { baseline, personalized }

/// Why the personal model (Layer B) was not used for a prediction.
enum FallbackReason {
  /// Fewer than 3 cycles: the baseline only, and the UI says so.
  coldStart,

  /// The model file is missing or could not be loaded.
  unavailable,

  /// The model failed while running.
  error,

  /// The model was too unsure (its typical error was above the limit).
  lowConfidence,

  /// The output was not a number or far outside a sensible range.
  implausible,
}

/// The four cycle phases, each drawn as a moon phase.
enum CyclePhase { menstrual, follicular, ovulatory, luteal }

/// What the engine can say today.
enum EngineStatus {
  /// No period logged yet (or none on or before today).
  noData,

  /// Normal: a next-period range is available.
  active,

  /// Today is after the end of the predicted range.
  late,

  /// Pregnancy or postpartum: predictions are paused.
  paused,

  /// Menopause: no period predictions are made.
  notPredicting,
}

/// Why a cycle was left out of the averages.
enum ExclusionReason {
  /// The user marked it (illness, coming off the pill, ...).
  userExcluded,

  /// It overlaps a pregnancy or postpartum time.
  lifeStagePause,

  /// About two or three normal cycles long in an otherwise regular history:
  /// most likely a period that was not logged.
  likelyMissedLog,

  /// Shorter than 10 days: most likely mid-cycle bleeding logged as a period.
  implausiblyShort,
}

/// An inclusive range of calendar days.
@immutable
class DateRange {
  DateRange(this.start, this.end) {
    if (end.isBefore(start)) {
      throw ArgumentError('DateRange end $end is before start $start');
    }
  }

  final LocalDate start;
  final LocalDate end;

  int get lengthInDays => start.daysUntil(end) + 1;

  bool contains(LocalDate date) => date.isWithin(start, end);

  bool overlaps(DateRange other) =>
      !other.end.isBefore(start) && !other.start.isAfter(end);

  @override
  bool operator ==(Object other) =>
      other is DateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => '$start..$end';
}

/// One measured cycle: from [start] to the next period start.
@immutable
class CycleSample {
  const CycleSample({
    required this.start,
    required this.lengthDays,
    this.excludedBecause,
  });

  final LocalDate start;
  final int lengthDays;

  /// Null when the cycle is used for predictions.
  final ExclusionReason? excludedBecause;

  bool get isUsed => excludedBecause == null;

  @override
  bool operator ==(Object other) =>
      other is CycleSample &&
      other.start == start &&
      other.lengthDays == lengthDays &&
      other.excludedBecause == excludedBecause;

  @override
  int get hashCode => Object.hash(start, lengthDays, excludedBecause);

  @override
  String toString() =>
      'CycleSample($start, $lengthDays d'
      '${excludedBecause == null ? '' : ', excluded: ${excludedBecause!.name}'})';
}

/// The facts behind a prediction, so the UI can explain it
/// ("Based on your last 6 cycles").
@immutable
class PredictionBasis {
  const PredictionBasis({
    required this.cyclesUsed,
    required this.usedTypicalLength,
    required this.irregular,
    this.standardDeviation,
    this.usedOvulationSignal = false,
    this.lutealDays,
  });

  /// How many of the user's own cycles were used (at most 6).
  final int cyclesUsed;

  /// Whether the typical length from onboarding was blended in
  /// (fewer than 3 cycles logged).
  final bool usedTypicalLength;

  /// Whether recent cycles vary by 8 days or more.
  final bool irregular;

  /// Spread of recent cycle lengths in days; null with fewer than 2 cycles.
  final double? standardDeviation;

  /// Whether an ovulation test or temperature rise logged this cycle was
  /// used (personal model only).
  final bool usedOvulationSignal;

  /// The user's own luteal length (ovulation to period) from past logs,
  /// when the personal model used it.
  final int? lutealDays;

  /// Cold start: fewer than 3 cycles. The UI says so.
  bool get isColdStart => cyclesUsed < 3;

  @override
  bool operator ==(Object other) =>
      other is PredictionBasis &&
      other.cyclesUsed == cyclesUsed &&
      other.usedTypicalLength == usedTypicalLength &&
      other.irregular == irregular &&
      other.standardDeviation == standardDeviation &&
      other.usedOvulationSignal == usedOvulationSignal &&
      other.lutealDays == lutealDays;

  @override
  int get hashCode => Object.hash(
    cyclesUsed,
    usedTypicalLength,
    irregular,
    standardDeviation,
    usedOvulationSignal,
    lutealDays,
  );
}

/// When the next period is likely to start. Always a range plus a
/// confidence level, never a single certain date.
@immutable
class PeriodPrediction {
  const PeriodPrediction({
    required this.range,
    required this.expected,
    required this.confidence,
    required this.predictedCycleLength,
    required this.basis,
    this.source = PredictionSource.baseline,
    this.fallbackReason,
  });

  final DateRange range;

  /// The most likely day, always inside [range].
  final LocalDate expected;
  final Confidence confidence;
  final int predictedCycleLength;
  final PredictionBasis basis;
  final PredictionSource source;

  /// Set when a personal model was available but the baseline answered.
  final FallbackReason? fallbackReason;

  /// The same prediction marked as a fallback for [reason].
  PeriodPrediction asFallback(FallbackReason reason) => PeriodPrediction(
    range: range,
    expected: expected,
    confidence: confidence,
    predictedCycleLength: predictedCycleLength,
    basis: basis,
    fallbackReason: reason,
  );

  @override
  bool operator ==(Object other) =>
      other is PeriodPrediction &&
      other.range == range &&
      other.expected == expected &&
      other.confidence == confidence &&
      other.predictedCycleLength == predictedCycleLength &&
      other.basis == basis &&
      other.source == source &&
      other.fallbackReason == fallbackReason;

  @override
  int get hashCode => Object.hash(
    range,
    expected,
    confidence,
    predictedCycleLength,
    basis,
    source,
    fallbackReason,
  );

  @override
  String toString() =>
      'PeriodPrediction($range, expected $expected, ${confidence.name})';
}

/// Estimated fertile days for the current cycle. Informational only: never
/// a contraceptive method, and the UI always says so.
@immutable
class FertileWindow {
  const FertileWindow({
    required this.window,
    required this.ovulationRange,
    required this.estimatedOvulation,
    required this.confidence,
  });

  final DateRange window;
  final DateRange ovulationRange;
  final LocalDate estimatedOvulation;
  final Confidence confidence;

  @override
  bool operator ==(Object other) =>
      other is FertileWindow &&
      other.window == window &&
      other.ovulationRange == ovulationRange &&
      other.estimatedOvulation == estimatedOvulation &&
      other.confidence == confidence;

  @override
  int get hashCode =>
      Object.hash(window, ovulationRange, estimatedOvulation, confidence);
}

/// Patterns in cycle lengths that may be worth noticing. Used by the
/// irregularity alerts in Phase 5, always with "not a diagnosis" wording.
@immutable
class IrregularityReport {
  const IrregularityReport({
    this.irregular = false,
    this.variationDays,
    this.hasShortCycles = false,
    this.hasLongCycles = false,
    this.hasVeryLongCycles = false,
    this.suspectedMissedLogs = const [],
  });

  /// Recent cycles differ by 8 days or more.
  final bool irregular;

  /// Longest minus shortest recent cycle, with 3 or more cycles.
  final int? variationDays;

  /// A recent cycle shorter than 21 days.
  final bool hasShortCycles;

  /// A recent cycle longer than 35 days.
  final bool hasLongCycles;

  /// A recent cycle longer than 90 days.
  final bool hasVeryLongCycles;

  /// Gaps that look like a period was not logged.
  final List<CycleSample> suspectedMissedLogs;

  @override
  bool operator ==(Object other) =>
      other is IrregularityReport &&
      other.irregular == irregular &&
      other.variationDays == variationDays &&
      other.hasShortCycles == hasShortCycles &&
      other.hasLongCycles == hasLongCycles &&
      other.hasVeryLongCycles == hasVeryLongCycles &&
      _listEquals(other.suspectedMissedLogs, suspectedMissedLogs);

  @override
  int get hashCode => Object.hash(
    irregular,
    variationDays,
    hasShortCycles,
    hasLongCycles,
    hasVeryLongCycles,
    Object.hashAll(suspectedMissedLogs),
  );
}

/// Everything the app shows about "today" in the cycle.
@immutable
class CycleSnapshot {
  const CycleSnapshot({
    required this.status,
    required this.today,
    required this.estimatedPeriodLength,
    this.currentCycle,
    this.cycleDay,
    this.phase,
    this.moonFraction,
    this.daysLate,
    this.nextPeriod,
    this.fertileWindow,
    this.samples = const [],
    this.irregularity = const IrregularityReport(),
  });

  final EngineStatus status;
  final LocalDate today;

  /// The most recent period start on or before today.
  final Cycle? currentCycle;

  /// Day 1 is the first day of the current period.
  final int? cycleDay;
  final CyclePhase? phase;

  /// 0 = new moon (period start) … 1 = end of the predicted cycle.
  final double? moonFraction;

  /// Days past the expected date, when [status] is [EngineStatus.late].
  final int? daysLate;
  final PeriodPrediction? nextPeriod;
  final FertileWindow? fertileWindow;
  final int estimatedPeriodLength;

  /// Every measured cycle, oldest first, with exclusion reasons.
  final List<CycleSample> samples;
  final IrregularityReport irregularity;

  /// Days from today to the expected next period (negative when late).
  int? get daysUntilExpected =>
      nextPeriod == null ? null : today.daysUntil(nextPeriod!.expected);

  @override
  bool operator ==(Object other) =>
      other is CycleSnapshot &&
      other.status == status &&
      other.today == today &&
      other.currentCycle == currentCycle &&
      other.cycleDay == cycleDay &&
      other.phase == phase &&
      other.moonFraction == moonFraction &&
      other.daysLate == daysLate &&
      other.nextPeriod == nextPeriod &&
      other.fertileWindow == fertileWindow &&
      other.estimatedPeriodLength == estimatedPeriodLength &&
      _listEquals(other.samples, samples) &&
      other.irregularity == irregularity;

  @override
  int get hashCode => Object.hash(
    status,
    today,
    currentCycle,
    cycleDay,
    phase,
    moonFraction,
    daysLate,
    nextPeriod,
    fertileWindow,
    estimatedPeriodLength,
    Object.hashAll(samples),
    irregularity,
  );
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
