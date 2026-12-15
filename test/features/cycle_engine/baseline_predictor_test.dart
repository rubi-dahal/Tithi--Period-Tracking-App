import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/baseline_predictor.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/cycle_engine/domain/stats.dart';

import '../../fixtures/cycle_profiles.dart';

void main() {
  const predictor = BaselinePredictor();
  final last = LocalDate(2026, 12, 1);

  PeriodPrediction predict(List<int> lengths, {int typical = 28}) =>
      predictor.predict(
        PredictorInput(
          lastPeriodStart: last,
          usedCycleLengths: lengths,
          typicalCycleLength: typical,
        ),
      );

  group('cold start', () {
    test('no history uses the typical length, low confidence, ±4 days', () {
      final p = predict([], typical: 30);
      expect(p.predictedCycleLength, 30);
      expect(p.expected, last.addDays(30));
      expect(p.range, DateRange(last.addDays(26), last.addDays(34)));
      expect(p.confidence, Confidence.low);
      expect(p.basis.usedTypicalLength, isTrue);
      expect(p.basis.isColdStart, isTrue);
      expect(p.basis.cyclesUsed, 0);
    });

    test('one cycle is blended 1:2 with the typical length', () {
      // (34*1 + 28*2) / 3 = 30
      final p = predict([34]);
      expect(p.predictedCycleLength, 30);
      expect(p.confidence, Confidence.low);
      expect(p.range.lengthInDays, 9); // ±4 (spread 3.5 rounds up)
    });

    test('two cycles are blended with weight 1 for the typical length', () {
      // (30*1 + 32*2 + 28*1) / 4 = 30.5 → 31 (rounds half up)
      final p = predict([30, 32]);
      expect(p.predictedCycleLength, 31);
      expect(p.basis.usedTypicalLength, isTrue);
      expect(p.range.lengthInDays, 7); // spread floor 2.5 → ±3
    });

    test('three cycles no longer use the typical length', () {
      final p = predict([30, 30, 30], typical: 22);
      expect(p.predictedCycleLength, 30);
      expect(p.basis.usedTypicalLength, isFalse);
      expect(p.basis.isColdStart, isFalse);
    });
  });

  group('regular cycles', () {
    test('perfectly regular 28: expected day 28, ±1, high confidence', () {
      final p = predict(CycleProfiles.regular28);
      expect(p.predictedCycleLength, 28);
      expect(p.range, DateRange(last.addDays(27), last.addDays(29)));
      expect(p.confidence, Confidence.high);
      expect(p.basis.irregular, isFalse);
      expect(p.basis.cyclesUsed, 6);
    });

    test('noisy regular stays at 28 with high confidence', () {
      final p = predict(CycleProfiles.regularNoisy);
      expect(p.predictedCycleLength, 28);
      expect(p.confidence, Confidence.high);
    });

    test('recent cycles weigh more than older ones', () {
      final p = predict([30, 30, 30, 26, 26, 26]);
      // weights 1..6: (30*6 + 26*15)/21 = 27.14
      expect(p.predictedCycleLength, 27);
    });

    test('only the last 6 cycles are used', () {
      final p = predict([45, 45, 45, 28, 28, 28, 28, 28, 28]);
      expect(p.predictedCycleLength, 28);
      expect(p.basis.cyclesUsed, 6);
    });

    test('short and long regular profiles predict their own length', () {
      expect(predict(CycleProfiles.short).predictedCycleLength, 22);
      expect(predict(CycleProfiles.long).predictedCycleLength, 38);
    });
  });

  group('irregular cycles', () {
    test('irregular history is flagged and widens the range', () {
      final regular = predict(CycleProfiles.regular28);
      final irregular = predict(CycleProfiles.irregular);
      expect(irregular.basis.irregular, isTrue);
      expect(
        irregular.range.lengthInDays,
        greaterThan(regular.range.lengthInDays),
      );
      expect(irregular.confidence, isNot(Confidence.high));
    });

    test('irregular centre blends weighted mean and median', () {
      const lengths = CycleProfiles.irregular;
      final weights = [for (var i = 1; i <= lengths.length; i++) i];
      final wma = Stats.weightedMean(lengths, weights);
      final median = Stats.median(lengths);
      expect(
        predict(lengths).predictedCycleLength,
        ((wma + median) / 2).round(),
      );
    });

    test('PCOS-like history: low confidence, wide range', () {
      final p = predict(CycleProfiles.pcosLike);
      expect(p.confidence, Confidence.low);
      expect(p.range.lengthInDays, greaterThanOrEqualTo(21));
    });

    test('very irregular history caps the half-width at 14 days', () {
      final p = predict([20, 90, 25, 120, 30, 150]);
      expect(p.range.lengthInDays, 29); // ±14
    });

    test('medium confidence for moderately variable cycles', () {
      final p = predict([26, 30, 28, 32, 27]);
      expect(p.confidence, Confidence.medium);
    });
  });

  group('invariants across all profiles', () {
    for (final MapEntry(key: name, value: lengths)
        in CycleProfiles.all.entries) {
      test('$name: range contains expected, within limits', () {
        final p = predict(lengths);
        expect(p.range.contains(p.expected), isTrue);
        expect(p.range.lengthInDays, inInclusiveRange(3, 29));
        expect(
          p.predictedCycleLength,
          inInclusiveRange(
            BaselinePredictor.minCycleLength,
            BaselinePredictor.maxCycleLength,
          ),
        );
        expect(p.source, PredictionSource.baseline);
      });
    }
  });

  test('predicted length is clamped to 15–180 days', () {
    expect(predict([200, 200, 200]).predictedCycleLength, 180);
    expect(predict([12, 12, 12]).predictedCycleLength, 15);
  });
}
