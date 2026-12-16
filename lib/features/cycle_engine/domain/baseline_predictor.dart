import 'dart:math' as math;

import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/cycle_engine/domain/stats.dart';

/// Input to a period predictor. Personalized predictors (Layer B, Phase 6)
/// receive the same input plus extra signals, and fall back to this one.
class PredictorInput {
  const PredictorInput({
    required this.lastPeriodStart,
    required this.usedCycleLengths,
    required this.typicalCycleLength,
    this.ovulationSignalDay,
    this.lutealHistory = const [],
  });

  final LocalDate lastPeriodStart;

  /// Lengths of cycles that count, oldest first.
  final List<int> usedCycleLengths;

  /// From onboarding; blended in while there are fewer than 3 cycles.
  final int typicalCycleLength;

  /// Cycle day of ovulation in the current cycle, estimated from a logged
  /// ovulation test or temperature rise; null when there is none. The
  /// baseline ignores it.
  final int? ovulationSignalDay;

  /// Past luteal lengths (estimated ovulation to the next period start),
  /// oldest first. The baseline ignores it.
  final List<int> lutealHistory;
}

abstract interface class PeriodPredictor {
  PeriodPrediction predict(PredictorInput input);
}

/// Layer A: weighted moving average of recent cycles, with a window that
/// widens as cycles vary more.
///
/// * Uses the last [window] cycles. Weights 1, 2, …, n favour recent ones.
/// * With fewer than 3 cycles, the typical length from onboarding is blended
///   in with weight (3 − n), so a single odd cycle cannot swing the result.
/// * Irregular history (variation of 8+ days): the centre is the average of
///   the weighted mean and the median, which resists one extreme cycle.
/// * Half-width = spread rounded up, clamped to 1–14 days, where spread is
///   the standard deviation with sensible floors for short histories.
class BaselinePredictor implements PeriodPredictor {
  const BaselinePredictor({this.window = 6});

  final int window;

  static const int minCycleLength = 15;
  static const int maxCycleLength = 180;
  static const int irregularVariationDays = 8;

  @override
  PeriodPrediction predict(PredictorInput input) {
    final all = input.usedCycleLengths;
    final recent = all.length <= window
        ? all
        : all.sublist(all.length - window);
    final n = recent.length;

    final weights = [for (var i = 1; i <= n; i++) i];
    final priorWeight = n >= 3 ? 0 : 3 - n;
    final values = <num>[
      ...recent,
      if (priorWeight > 0) input.typicalCycleLength,
    ];
    final allWeights = <num>[...weights, if (priorWeight > 0) priorWeight];
    final wma = Stats.weightedMean(values, allWeights);

    final variation = n >= 3
        ? recent.reduce(math.max) - recent.reduce(math.min)
        : null;
    final irregular = variation != null && variation >= irregularVariationDays;
    final centre = irregular ? (wma + Stats.median(recent)) / 2 : wma;
    final predictedLength = centre.round().clamp(
      minCycleLength,
      maxCycleLength,
    );

    final sd = Stats.sampleStdDev(recent);
    final spread = switch (n) {
      0 => 4.0,
      1 => 3.5,
      2 => math.max(sd!, 2.5),
      _ => math.max(sd!, 1.0),
    };
    final halfWidth = spread.ceil().clamp(1, 14);

    final Confidence confidence;
    if (n >= 4 && sd! <= 2.0) {
      confidence = Confidence.high;
    } else if (n >= 3 && sd! <= 5.0) {
      confidence = Confidence.medium;
    } else {
      confidence = Confidence.low;
    }

    final expected = input.lastPeriodStart.addDays(predictedLength);
    return PeriodPrediction(
      range: DateRange(
        expected.addDays(-halfWidth),
        expected.addDays(halfWidth),
      ),
      expected: expected,
      confidence: confidence,
      predictedCycleLength: predictedLength,
      basis: PredictionBasis(
        cyclesUsed: n,
        usedTypicalLength: priorWeight > 0,
        irregular: irregular,
        standardDeviation: sd,
      ),
    );
  }
}
