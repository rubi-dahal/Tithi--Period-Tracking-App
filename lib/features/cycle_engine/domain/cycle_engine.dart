import 'dart:math' as math;

import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/baseline_predictor.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/cycle_engine/domain/stats.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

/// Everything the engine needs. It never reads the clock or the database,
/// so the same input always gives the same snapshot.
class EngineInput {
  const EngineInput({
    required this.cycles,
    required this.today,
    this.typicalCycleLength = AppSettings.defaultCycleLength,
    this.typicalPeriodLength = AppSettings.defaultPeriodLength,
    this.lifeStage = LifeStage.track,
    this.pauses = const [],
    this.lateGraceDays = 0,
    this.ovulationDates = const [],
  });

  /// In any order; the engine sorts them.
  final List<Cycle> cycles;
  final LocalDate today;
  final int typicalCycleLength;
  final int typicalPeriodLength;
  final LifeStage lifeStage;

  /// Pregnancy / postpartum date ranges. Cycles overlapping them are left
  /// out of the averages.
  final List<DateRange> pauses;

  /// Extra days after the predicted range before the period counts as late.
  /// Wider for conditions where long cycles are expected (see ModeRules).
  final int lateGraceDays;

  /// Ovulation days estimated from logged ovulation tests and temperature
  /// rises (see OvulationDetector), in any order. Only the personal model
  /// uses them.
  final List<LocalDate> ovulationDates;
}

/// Turns period history into today's cycle day, phase, next-period range,
/// fertile window and irregularity report.
class CycleEngine {
  const CycleEngine({this.predictor = const BaselinePredictor()});

  /// Layer A by default; the app wraps the personal model (Layer B) around
  /// it when the model is available.
  final PeriodPredictor predictor;

  /// Typical luteal phase length used to estimate ovulation.
  static const int lutealDays = 14;
  static const int lutealMinDays = 12;
  static const int lutealMaxDays = 16;

  /// Days of the fertile window before and after ovulation.
  static const int fertileDaysBefore = 5;
  static const int fertileDaysAfter = 1;

  static const int shortCycleDays = 21;
  static const int longCycleDays = 35;
  static const int veryLongCycleDays = 90;
  static const int implausiblyShortDays = 10;

  CycleSnapshot analyze(EngineInput input) {
    final today = input.today;
    // A start logged in the future is ignored until that day arrives.
    final cycles =
        input.cycles.where((c) => !c.startDate.isAfter(today)).toList()
          ..sort((a, b) => a.startDate.compareTo(b.startDate));

    final samples = buildSamples(cycles, input.pauses);
    final used = [
      for (final s in samples)
        if (s.isUsed) s.lengthDays,
    ];
    final irregularity = _irregularity(samples);
    final periodLength = estimatePeriodLength(
      cycles,
      input.typicalPeriodLength,
    );

    if (input.lifeStage == LifeStage.pregnancy ||
        input.lifeStage == LifeStage.postpartum) {
      return CycleSnapshot(
        status: EngineStatus.paused,
        today: today,
        estimatedPeriodLength: periodLength,
        currentCycle: cycles.isEmpty ? null : cycles.last,
        samples: samples,
        irregularity: irregularity,
      );
    }
    if (cycles.isEmpty) {
      return CycleSnapshot(
        status: input.lifeStage == LifeStage.menopause
            ? EngineStatus.notPredicting
            : EngineStatus.noData,
        today: today,
        estimatedPeriodLength: periodLength,
      );
    }

    final current = cycles.last;
    final cycleDay = current.startDate.daysUntil(today) + 1;

    if (input.lifeStage == LifeStage.menopause) {
      return CycleSnapshot(
        status: EngineStatus.notPredicting,
        today: today,
        estimatedPeriodLength: periodLength,
        currentCycle: current,
        cycleDay: cycleDay,
        samples: samples,
        irregularity: irregularity,
      );
    }

    final prediction = predictor.predict(
      PredictorInput(
        lastPeriodStart: current.startDate,
        usedCycleLengths: used,
        typicalCycleLength: input.typicalCycleLength,
        ovulationSignalDay: _signalDay(
          input.ovulationDates,
          current.startDate,
          today,
        ),
        lutealHistory: lutealHistory(samples, input.ovulationDates),
      ),
    );
    final isLate = today.isAfter(
      prediction.range.end.addDays(input.lateGraceDays),
    );
    final fertile = fertileWindowFor(
      prediction,
      cycleStart: current.startDate,
      periodLength: periodLength,
    );

    return CycleSnapshot(
      status: isLate ? EngineStatus.late : EngineStatus.active,
      today: today,
      estimatedPeriodLength: periodLength,
      currentCycle: current,
      cycleDay: cycleDay,
      phase: phaseOn(
        today,
        cycle: current,
        periodLength: periodLength,
        estimatedOvulation: fertile.estimatedOvulation,
      ),
      moonFraction: ((cycleDay - 1) / prediction.predictedCycleLength).clamp(
        0.0,
        1.0,
      ),
      daysLate: isLate ? prediction.expected.daysUntil(today) : null,
      nextPeriod: prediction,
      fertileWindow: fertile,
      samples: samples,
      irregularity: irregularity,
    );
  }

  /// Luteal lengths of used cycles that have an estimated ovulation: days
  /// from ovulation to the next period start. Oldest first.
  static List<int> lutealHistory(
    List<CycleSample> samples,
    List<LocalDate> ovulations,
  ) {
    final out = <int>[];
    for (final s in samples) {
      if (!s.isUsed) continue;
      final next = s.start.addDays(s.lengthDays);
      LocalDate? found;
      for (final o in ovulations) {
        if (o.isWithin(s.start, next.addDays(-1)) &&
            (found == null || o.isAfter(found))) {
          found = o;
        }
      }
      if (found != null) out.add(found.daysUntil(next));
    }
    return out;
  }

  /// Cycle day of the latest estimated ovulation in the current cycle. A
  /// positive test today points to ovulation tomorrow, so that counts too.
  static int? _signalDay(
    List<LocalDate> ovulations,
    LocalDate cycleStart,
    LocalDate today,
  ) {
    LocalDate? found;
    for (final o in ovulations) {
      if (o.isWithin(cycleStart, today.addDays(1)) &&
          (found == null || o.isAfter(found))) {
        found = o;
      }
    }
    return found == null ? null : cycleStart.daysUntil(found) + 1;
  }

  /// Measures each cycle (start to next start) and marks the ones that
  /// should not count, with the reason.
  static List<CycleSample> buildSamples(
    List<Cycle> sortedCycles,
    List<DateRange> pauses,
  ) {
    final raw = <CycleSample>[];
    for (var i = 0; i < sortedCycles.length - 1; i++) {
      final cycle = sortedCycles[i];
      final next = sortedCycles[i + 1];
      final length = cycle.startDate.daysUntil(next.startDate);
      final span = DateRange(cycle.startDate, next.startDate.addDays(-1));
      ExclusionReason? reason;
      if (cycle.excludeFromStats) {
        reason = ExclusionReason.userExcluded;
      } else if (pauses.any(span.overlaps)) {
        reason = ExclusionReason.lifeStagePause;
      } else if (length < implausiblyShortDays) {
        reason = ExclusionReason.implausiblyShort;
      }
      raw.add(
        CycleSample(
          start: cycle.startDate,
          lengthDays: length,
          excludedBecause: reason,
        ),
      );
    }
    return _markMissedLogs(raw);
  }

  /// In a regular history, a gap of about 2 or 3 normal cycles is most
  /// likely a period that was not logged. Longer gaps are kept on purpose:
  /// several missing periods in a row deserve an irregularity alert, not to
  /// be silently ignored. In an irregular history long cycles are real, so
  /// nothing is marked.
  static List<CycleSample> _markMissedLogs(List<CycleSample> samples) {
    final lengths = [
      for (final s in samples)
        if (s.isUsed) s.lengthDays,
    ];
    if (lengths.length < 4) return samples;
    final m = Stats.median(lengths);
    final core = lengths.where((l) => l >= 0.75 * m && l <= 1.25 * m).toList();
    final cv = Stats.coefficientOfVariation(core);
    if (core.length < 3 || cv == null || cv > 0.12) return samples;
    return [
      for (final s in samples)
        if (s.isUsed &&
            s.lengthDays >= 1.6 * m &&
            _nearMultiple(s.lengthDays, m))
          CycleSample(
            start: s.start,
            lengthDays: s.lengthDays,
            excludedBecause: ExclusionReason.likelyMissedLog,
          )
        else
          s,
    ];
  }

  static bool _nearMultiple(int length, double typical) {
    final k = (length / typical).round();
    if (k < 2 || k > 3) return false;
    return (length - k * typical).abs() <= 0.12 * k * typical;
  }

  /// Period length: the current period if it has ended, else the median of
  /// logged period lengths, else the typical length from onboarding.
  static int estimatePeriodLength(List<Cycle> sortedCycles, int typical) {
    final ended = [
      for (final c in sortedCycles)
        if (c.periodLength != null) c.periodLength!,
    ];
    final int estimate;
    if (sortedCycles.isNotEmpty && sortedCycles.last.periodLength != null) {
      estimate = sortedCycles.last.periodLength!;
    } else if (ended.isNotEmpty) {
      estimate = Stats.median(ended).round();
    } else {
      estimate = typical;
    }
    return estimate.clamp(
      AppSettings.minPeriodLength,
      AppSettings.maxPeriodLength,
    );
  }

  /// Ovulation is estimated 12–16 days before the next period (14 most
  /// likely); the fertile window is the 5 days before ovulation to 1 after.
  /// Nothing is placed before the end of the current period.
  static FertileWindow fertileWindowFor(
    PeriodPrediction prediction, {
    required LocalDate cycleStart,
    required int periodLength,
  }) {
    final earliest = cycleStart.addDays(periodLength);
    LocalDate notBefore(LocalDate d) => d.isBefore(earliest) ? earliest : d;

    final ovulation = notBefore(prediction.expected.addDays(-lutealDays));
    final ovStart = notBefore(prediction.range.start.addDays(-lutealMaxDays));
    final ovEnd = _max(
      notBefore(prediction.range.end.addDays(-lutealMinDays)),
      ovStart,
    );
    final ovulationRange = DateRange(ovStart, _max(ovEnd, ovulation));
    final windowStart = _max(
      cycleStart,
      ovulationRange.start.addDays(-fertileDaysBefore),
    );
    return FertileWindow(
      window: DateRange(
        windowStart,
        ovulationRange.end.addDays(fertileDaysAfter),
      ),
      ovulationRange: ovulationRange,
      estimatedOvulation: ovulation,
      confidence: prediction.confidence,
    );
  }

  /// Phase on [date] in the cycle that began at [cycle].
  static CyclePhase phaseOn(
    LocalDate date, {
    required Cycle cycle,
    required int periodLength,
    required LocalDate estimatedOvulation,
  }) {
    final periodEnd =
        cycle.periodEndDate ?? cycle.startDate.addDays(periodLength - 1);
    if (!date.isAfter(periodEnd)) return CyclePhase.menstrual;
    final ovulatoryStart = estimatedOvulation.addDays(-1);
    final ovulatoryEnd = estimatedOvulation.addDays(1);
    if (date.isBefore(ovulatoryStart)) return CyclePhase.follicular;
    if (!date.isAfter(ovulatoryEnd)) return CyclePhase.ovulatory;
    return CyclePhase.luteal;
  }

  static IrregularityReport _irregularity(List<CycleSample> samples) {
    final used = [
      for (final s in samples)
        if (s.isUsed) s.lengthDays,
    ];
    final recent = used.length <= 6 ? used : used.sublist(used.length - 6);
    final variation = recent.length >= 3
        ? recent.reduce(math.max) - recent.reduce(math.min)
        : null;
    return IrregularityReport(
      irregular:
          variation != null &&
          variation >= BaselinePredictor.irregularVariationDays,
      variationDays: variation,
      hasShortCycles: recent.any((l) => l < shortCycleDays),
      hasLongCycles: recent.any((l) => l > longCycleDays),
      hasVeryLongCycles: recent.any((l) => l > veryLongCycleDays),
      suspectedMissedLogs: [
        for (final s in samples)
          if (s.excludedBecause == ExclusionReason.likelyMissedLog) s,
      ],
    );
  }

  static LocalDate _max(LocalDate a, LocalDate b) => a.isAfter(b) ? a : b;
}
