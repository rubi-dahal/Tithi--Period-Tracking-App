import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/cycle_engine/domain/stats.dart';

void main() {
  group('Stats', () {
    test('mean, median, weighted mean', () {
      expect(Stats.mean([1, 2, 3, 4]), 2.5);
      expect(Stats.median([5, 1, 3]), 3);
      expect(Stats.median([4, 1, 3, 2]), 2.5);
      expect(Stats.weightedMean([10, 20], [1, 3]), 17.5);
    });

    test('sample standard deviation and CV', () {
      expect(Stats.sampleStdDev([1]), isNull);
      expect(
        Stats.sampleStdDev([2, 4, 4, 4, 5, 5, 7, 9]),
        closeTo(2.138, 1e-3),
      );
      expect(Stats.coefficientOfVariation([10, 10, 10]), 0);
      expect(Stats.coefficientOfVariation([5]), isNull);
      expect(Stats.coefficientOfVariation([0, 0]), isNull);
    });

    test('invalid input is rejected', () {
      expect(() => Stats.mean([]), throwsArgumentError);
      expect(() => Stats.median([]), throwsArgumentError);
      expect(() => Stats.weightedMean([1], [1, 2]), throwsArgumentError);
      expect(() => Stats.weightedMean([1], [0]), throwsArgumentError);
    });
  });

  group('DateRange', () {
    final a = LocalDate(2026, 1, 1);

    test('length, contains, overlaps', () {
      final r = DateRange(a, a.addDays(4));
      expect(r.lengthInDays, 5);
      expect(r.contains(a.addDays(4)), isTrue);
      expect(r.contains(a.addDays(5)), isFalse);
      expect(r.overlaps(DateRange(a.addDays(4), a.addDays(9))), isTrue);
      expect(r.overlaps(DateRange(a.addDays(5), a.addDays(9))), isFalse);
      expect(r.toString(), '2026-01-01..2026-01-05');
    });

    test('end before start is rejected', () {
      expect(() => DateRange(a, a.addDays(-1)), throwsArgumentError);
    });
  });

  test('value types have value equality', () {
    final d = LocalDate(2026, 1, 1);
    const basis = PredictionBasis(
      cyclesUsed: 3,
      usedTypicalLength: false,
      irregular: false,
    );
    expect(
      const PredictionBasis(
        cyclesUsed: 3,
        usedTypicalLength: false,
        irregular: false,
      ),
      basis,
    );
    final sample = CycleSample(start: d, lengthDays: 28);
    expect(sample, CycleSample(start: d, lengthDays: 28));
    expect(sample.toString(), contains('28 d'));
    expect(
      CycleSample(
        start: d,
        lengthDays: 5,
        excludedBecause: ExclusionReason.implausiblyShort,
      ).toString(),
      contains('implausiblyShort'),
    );
    final p = PeriodPrediction(
      range: DateRange(d, d.addDays(2)),
      expected: d.addDays(1),
      confidence: Confidence.medium,
      predictedCycleLength: 28,
      basis: basis,
    );
    expect(p.toString(), contains('medium'));
    expect(p.hashCode, isA<int>());
    expect(const IrregularityReport(), const IrregularityReport());
  });
}
