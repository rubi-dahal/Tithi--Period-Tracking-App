import 'dart:math' as math;

import 'package:tithi/features/cycle_engine/domain/baseline_predictor.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/ml/domain/cycle_features.dart';
import 'package:tithi/features/ml/domain/cycle_model.dart';

/// Layer B: the personal model, with the baseline (Layer A) as a safety net.
/// Mirrors `ml/tithi_ml/predict.py`.
///
/// The baseline always runs first. The model's answer is used only when all
/// of these hold; otherwise the baseline's answer is returned, marked with
/// the reason:
///
/// * 3 or more cycles (cold start → [FallbackReason.coldStart])
/// * a model is loaded ([FallbackReason.unavailable])
/// * it runs without throwing ([FallbackReason.error])
/// * the output is finite and the correction is at most 30 days
///   ([FallbackReason.implausible])
/// * its typical error is at most 5 days ([FallbackReason.lowConfidence])
///
/// The range is the prediction ± 1.6 × the typical error, which holds about
/// 80% of outcomes, clamped to 1–14 days like the baseline's.
class PersonalizedPredictor implements PeriodPredictor {
  const PersonalizedPredictor({
    required this.model,
    this.gate = const ModelGate(),
    this.baseline = const BaselinePredictor(),
    this.onError,
  });

  final CycleModel? model;
  final ModelGate gate;
  final PeriodPredictor baseline;

  /// Told about model failures (they are never shown to the user).
  final void Function(Object error, StackTrace stack)? onError;

  static const double rangeScales = 1.6;
  static const double highConfidenceScale = 1.5;
  static const double mediumConfidenceScale = 3.0;

  @override
  PeriodPrediction predict(PredictorInput input) {
    final base = baseline.predict(input);
    final lengths = input.usedCycleLengths;
    if (lengths.length < gate.minCycles) {
      return base.asFallback(FallbackReason.coldStart);
    }
    final m = model;
    if (m == null) return base.asFallback(FallbackReason.unavailable);

    final luteal = CycleFeatures.lutealEstimate(input.lutealHistory);
    final ModelOutput out;
    try {
      out = m.run(
        CycleFeatures.build(
          lengths: lengths,
          baseline: base.predictedCycleLength,
          signalDay: input.ovulationSignalDay,
          lutealHistory: input.lutealHistory,
        ),
      );
    } on Object catch (e, st) {
      onError?.call(e, st);
      return base.asFallback(FallbackReason.error);
    }
    if (!out.shift.isFinite || !out.logScale.isFinite) {
      return base.asFallback(FallbackReason.implausible);
    }
    final shiftDays = out.shift * CycleFeatures.scaleDays;
    final scaleDays = math.exp(out.logScale) * CycleFeatures.scaleDays;
    if (shiftDays.abs() > gate.maxShiftDays) {
      return base.asFallback(FallbackReason.implausible);
    }
    if (scaleDays > gate.maxScaleDays) {
      return base.asFallback(FallbackReason.lowConfidence);
    }

    final length = (base.predictedCycleLength + shiftDays).round().clamp(
      BaselinePredictor.minCycleLength,
      BaselinePredictor.maxCycleLength,
    );
    final halfWidth = (rangeScales * scaleDays).ceil().clamp(1, 14);
    final expected = input.lastPeriodStart.addDays(length);
    final usedSignal = input.ovulationSignalDay != null;
    return PeriodPrediction(
      range: DateRange(
        expected.addDays(-halfWidth),
        expected.addDays(halfWidth),
      ),
      expected: expected,
      confidence: scaleDays <= highConfidenceScale
          ? Confidence.high
          : scaleDays <= mediumConfidenceScale
          ? Confidence.medium
          : Confidence.low,
      predictedCycleLength: length,
      source: PredictionSource.personalized,
      basis: PredictionBasis(
        cyclesUsed: base.basis.cyclesUsed,
        usedTypicalLength: false,
        irregular: base.basis.irregular,
        standardDeviation: base.basis.standardDeviation,
        usedOvulationSignal: usedSignal,
        lutealDays: usedSignal && luteal.known ? luteal.days : null,
      ),
    );
  }
}
