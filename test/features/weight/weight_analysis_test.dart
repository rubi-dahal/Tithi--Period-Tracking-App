import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/insights/domain/pattern_detector.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';
import 'package:tithi/features/weight/domain/weight.dart';
import 'package:tithi/features/weight/presentation/weight_field.dart';

final _day0 = LocalDate(2026, 6, 1);

WeightEntry _w(int day, double kg) =>
    WeightEntry(date: _day0.addDays(day), kg: kg);

/// [count] cycles of [length] days with 5-day periods, starting on day 0.
List<Cycle> _cycles(int count, {int length = 28}) => [
  for (var i = 0; i < count; i++)
    Cycle(
      startDate: _day0.addDays(i * length),
      periodEndDate: _day0.addDays(i * length + 4),
    ),
];

void main() {
  group('kg and lb', () {
    test('converts both ways with the international pound', () {
      expect(WeightUnits.toKg(100, WeightUnit.lb), closeTo(45.359237, 1e-9));
      expect(WeightUnits.fromKg(45.359237, WeightUnit.lb), closeTo(100, 1e-9));
      expect(WeightUnits.toKg(62.5, WeightUnit.kg), 62.5);
      expect(WeightUnits.fromKg(62.5, WeightUnit.kg), 62.5);
    });

    test('a weight typed in lb shows back the same in the field', () {
      for (final typed in ['137.4', '99.9', '250.0', '120.1']) {
        final input = WeightInput.parse(typed, WeightUnit.lb);
        final kg = (input as WeightValid).kg;
        expect(WeightField.editText(kg, WeightUnit.lb), typed);
      }
    });

    test('parsing: empty, comma decimals, out of range and junk', () {
      expect(WeightInput.parse('  ', WeightUnit.kg), isA<WeightEmpty>());
      expect(
        (WeightInput.parse('61,5', WeightUnit.kg) as WeightValid).kg,
        61.5,
      );
      expect(WeightInput.parse('19.9', WeightUnit.kg), isA<WeightInvalid>());
      expect(WeightInput.parse('400.1', WeightUnit.kg), isA<WeightInvalid>());
      expect(WeightInput.parse('20', WeightUnit.kg), isA<WeightValid>());
      expect(WeightInput.parse('400', WeightUnit.kg), isA<WeightValid>());
      expect(WeightInput.parse('1.2.3', WeightUnit.kg), isA<WeightInvalid>());
      // 40 lb is about 18 kg: below the limit.
      expect(WeightInput.parse('40', WeightUnit.lb), isA<WeightInvalid>());
    });

    test('an entry out of range does not validate', () {
      expect(() => _w(0, 10).validate(), throwsArgumentError);
      expect(() => _w(0, double.nan).validate(), throwsArgumentError);
      _w(0, 60).validate();
    });
  });

  group('weight settings', () {
    test('off, kg and no goal by default; a whole-number goal is fine', () {
      const settings = AppSettings();
      expect(settings.weightEnabled, isFalse);
      expect(settings.weightUnit, WeightUnit.kg);
      expect(settings.goalWeightKg, isNull);
      final withGoal = settings.copyWith(goalWeightKg: 58);
      expect(withGoal.goalWeightKg, 58.0);
      expect(withGoal.copyWith(goalWeightKg: null).goalWeightKg, isNull);
      expect(withGoal.copyWith().goalWeightKg, 58.0);
    });

    test('a goal outside 20 to 400 kg does not validate', () {
      expect(
        () => const AppSettings().copyWith(goalWeightKg: 10.0).validate(),
        throwsArgumentError,
      );
      const AppSettings().copyWith(goalWeightKg: 60.0).validate();
    });
  });

  group('changes over 7, 30 and 90 days', () {
    test('compares the latest with the weight on or just before N days', () {
      final entries = [_w(0, 70), _w(60, 68), _w(83, 67.5), _w(90, 66.8)];
      final week = WeightAnalysis.changeOver(entries, 7)!;
      expect(week.from.date, _day0.addDays(83));
      expect(week.kg, closeTo(-0.7, 1e-9));
      final month = WeightAnalysis.changeOver(entries, 30)!;
      expect(month.from.date, _day0.addDays(60));
      expect(month.kg, closeTo(-1.2, 1e-9));
      final quarter = WeightAnalysis.changeOver(entries, 90)!;
      expect(quarter.from.date, _day0);
      expect(quarter.kg, closeTo(-3.2, 1e-9));
    });

    test('a much older weight never stands in for "a week ago"', () {
      final entries = [_w(0, 70), _w(30, 69)];
      expect(WeightAnalysis.changeOver(entries, 7), isNull);
      expect(WeightAnalysis.changeOver(entries, 30)!.kg, closeTo(-1, 1e-9));
    });

    test('a weight a little older than the window still counts', () {
      // 7 days → up to 3 extra days back; 30 → 15; 90 → 45.
      expect(WeightAnalysis.changeOver([_w(0, 70), _w(10, 71)], 7), isNotNull);
      expect(WeightAnalysis.changeOver([_w(0, 70), _w(11, 71)], 7), isNull);
      expect(WeightAnalysis.changeOver([_w(0, 70), _w(45, 71)], 30), isNotNull);
      expect(WeightAnalysis.changeOver([_w(0, 70), _w(46, 71)], 30), isNull);
    });

    test('needs two weights; order of the list does not matter', () {
      expect(WeightAnalysis.changeOver([_w(0, 70)], 7), isNull);
      expect(WeightAnalysis.sinceStart([_w(0, 70)]), isNull);
      final since = WeightAnalysis.sinceStart([
        _w(9, 71),
        _w(0, 70),
        _w(4, 72),
      ]);
      expect(since!.from.date, _day0);
      expect(since.to.date, _day0.addDays(9));
      expect(since.kg, closeTo(1, 1e-9));
    });
  });

  group('sharp change', () {
    test('more than 5% in about 30 days, either way', () {
      expect(WeightAnalysis.sharpChange([_w(0, 60), _w(30, 63.1)]), isTrue);
      expect(WeightAnalysis.sharpChange([_w(0, 60), _w(30, 56.9)]), isTrue);
    });

    test('5% or less, or too little data, is not flagged', () {
      expect(WeightAnalysis.sharpChange([_w(0, 60), _w(30, 63)]), isFalse);
      expect(WeightAnalysis.sharpChange([_w(0, 60), _w(30, 57)]), isFalse);
      expect(WeightAnalysis.sharpChange([_w(30, 80)]), isFalse);
      // A 10% change over a year is spread out: no month baseline.
      expect(WeightAnalysis.sharpChange([_w(0, 60), _w(365, 66)]), isFalse);
    });
  });

  group('goal', () {
    test('progress towards a lower goal', () {
      final g = WeightAnalysis.goal([_w(0, 70), _w(30, 67)], 64)!;
      expect(g.reached, isFalse);
      expect(g.remainingKg, closeTo(3, 1e-9));
      expect(g.fraction, closeTo(0.5, 1e-9));
    });

    test('progress towards a higher goal', () {
      final g = WeightAnalysis.goal([_w(0, 50), _w(30, 51)], 54)!;
      expect(g.reached, isFalse);
      expect(g.remainingKg, closeTo(3, 1e-9));
      expect(g.fraction, closeTo(0.25, 1e-9));
    });

    test('moving away from the goal shows no progress, not negative', () {
      final g = WeightAnalysis.goal([_w(0, 70), _w(30, 71)], 64)!;
      expect(g.fraction, 0);
      expect(g.remainingKg, closeTo(7, 1e-9));
    });

    test('reached, passed, or within 0.1 kg counts as reached', () {
      expect(WeightAnalysis.goal([_w(0, 70), _w(9, 63.5)], 64)!.reached, true);
      expect(WeightAnalysis.goal([_w(0, 70), _w(9, 64.05)], 64)!.reached, true);
      final done = WeightAnalysis.goal([_w(0, 70), _w(9, 64)], 64)!;
      expect(done.fraction, 1);
      expect(done.remainingKg, 0);
    });

    test('no goal or no weights: nothing to show', () {
      expect(WeightAnalysis.goal([_w(0, 70)], null), isNull);
      expect(WeightAnalysis.goal(const [], 60), isNull);
    });
  });

  group('same phase across cycles', () {
    test('averages each phase per finished cycle, latest three', () {
      final cycles = _cycles(6);
      final entries = <WeightEntry>[];
      for (var c = 0; c < 5; c++) {
        final start = c * 28;
        entries
          ..add(_w(start + 1, 60.0 + c)) // menstrual
          ..add(_w(start + 2, 61.0 + c)) // menstrual
          ..add(_w(start + 25, 62.0 + c)); // luteal
      }
      final rows = WeightAnalysis.samePhase(
        cycles: cycles,
        entries: entries,
        typicalPeriodLength: 5,
      );
      expect(rows, hasLength(WeightAnalysis.samePhaseCycles));
      expect(rows.first.cycleStart, _day0.addDays(2 * 28));
      expect(rows.last.cycleStart, _day0.addDays(4 * 28));
      expect(rows.last.averages[CyclePhase.menstrual], closeTo(64.5, 1e-9));
      expect(rows.last.averages[CyclePhase.luteal], closeTo(66, 1e-9));
      expect(rows.last.averages.containsKey(CyclePhase.follicular), isFalse);
    });

    test('the current, unfinished cycle is left out', () {
      final rows = WeightAnalysis.samePhase(
        cycles: _cycles(2),
        entries: [_w(1, 60), _w(30, 61)],
        typicalPeriodLength: 5,
      );
      expect(rows, hasLength(1));
      expect(rows.single.cycleStart, _day0);
    });
  });

  group('weight pattern', () {
    Map<LocalDate, double> weights(
      int cycles, {
      required double before,
      required double after,
    }) => {
      for (var c = 0; c < cycles; c++) ...{
        _day0.addDays(c * 28 + 8): after,
        _day0.addDays(c * 28 + 10): after,
        _day0.addDays(c * 28 + 24): before,
        _day0.addDays(c * 28 + 26): before,
      },
    };

    test('needs weights around the period in 3 finished cycles', () {
      final result = PatternDetector.weightPattern(
        cycles: _cycles(3),
        weightsKg: weights(2, before: 61, after: 60),
        typicalPeriodLength: 5,
      );
      expect(result, isA<NeedsMoreData<WeightPattern>>());
      final needs = result as NeedsMoreData<WeightPattern>;
      expect(needs.have, 2);
      expect(needs.need, PatternDetector.minWeightCycles);
    });

    test('finds a rise before the period, with confidence by count', () {
      final result = PatternDetector.weightPattern(
        cycles: _cycles(7),
        weightsKg: weights(6, before: 60.8, after: 60),
        typicalPeriodLength: 5,
      );
      final ready = result as Ready<WeightPattern>;
      expect(ready.value.compared, 6);
      expect(ready.value.higherBefore, 6);
      expect(ready.value.averageDifferenceKg, closeTo(0.8, 1e-9));
      expect(ready.value.risesBeforePeriod, isTrue);
      expect(ready.confidence, Confidence.high);
      expect(ready.basedOn, 6);
    });

    test('a small or inconsistent difference is not called a pattern', () {
      final small = PatternDetector.weightPattern(
        cycles: _cycles(4),
        weightsKg: weights(3, before: 60.2, after: 60),
        typicalPeriodLength: 5,
      );
      expect((small as Ready<WeightPattern>).value.risesBeforePeriod, isFalse);
      expect(small.confidence, Confidence.low);
    });
  });
}
