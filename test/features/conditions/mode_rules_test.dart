import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/features/conditions/domain/mode_rules.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

void main() {
  ModeRules rules(LifeStage stage, [Set<ConditionMode> modes = const {}]) =>
      ModeRules.forSettings(stage, modes);

  test('plain tracking uses the standard limits', () {
    final r = rules(LifeStage.track);
    expect(r, ModeRules.standard);
    expect(r.predictsPeriods, isTrue);
    expect(r.lateGraceDays, 0);
    expect((r.typicalCycleMin, r.typicalCycleMax), (21, 35));
    expect(r.longPeriodDays, 7);
    expect(r.heavyDaysPerPeriod, 2);
    expect(r.productsPerDay, 10);
    expect(r.severePainDaysPerCycle, 3);
    expect(r.noPeriodDays, 90);
    expect(r.menopauseMilestoneDays, isNull);
    expect(r.anyBleedingIsNotable, isFalse);
    expect(r.ttcCheckInDays, isNull);
  });

  group('per condition', () {
    test('PCOS: two extra weeks before "late", cycles up to 60 days are '
        'expected, long gaps still noted', () {
      final r = rules(LifeStage.track, {ConditionMode.pcos});
      expect(r.lateGraceDays, 14);
      expect(r.typicalCycleMax, 60);
      expect(r.noPeriodDays, 90);
      expect(r.severePainDaysPerCycle, 3);
    });

    test('endometriosis: severe pain noted after 2 days', () {
      final r = rules(LifeStage.track, {ConditionMode.endometriosis});
      expect(r.severePainDaysPerCycle, 2);
      expect(r.lateGraceDays, 0);
    });

    test('fibroids: one very heavy day and 8 products a day are noted', () {
      final r = rules(LifeStage.track, {ConditionMode.fibroids});
      expect(r.heavyDaysPerPeriod, 1);
      expect(r.productsPerDay, 8);
      expect(r.longPeriodDays, 7);
    });

    test('perimenopause: patient with late periods, irregular cycles '
        'expected, a 12-month milestone instead of "no period"', () {
      for (final r in [
        rules(LifeStage.track, {ConditionMode.perimenopause}),
        rules(LifeStage.perimenopause),
      ]) {
        expect(r.lateGraceDays, 21);
        expect((r.typicalCycleMin, r.typicalCycleMax), (18, 60));
        expect(r.noPeriodDays, isNull);
        expect(r.menopauseMilestoneDays, 365);
        expect(r.predictsPeriods, isTrue);
      }
    });

    test('menopause: no predictions; any bleeding is worth checking', () {
      for (final r in [
        rules(LifeStage.track, {ConditionMode.menopause}),
        rules(LifeStage.menopause),
      ]) {
        expect(r.predictsPeriods, isFalse);
        expect(r.anyBleedingIsNotable, isTrue);
        expect(r.noPeriodDays, isNull);
      }
    });
  });

  group('per life stage', () {
    test('trying to conceive: a check-in after 12 months', () {
      expect(rules(LifeStage.tryingToConceive).ttcCheckInDays, 365);
    });

    test('pregnancy: no predictions, no "no period" note, bleeding noted', () {
      final r = rules(LifeStage.pregnancy);
      expect(r.predictsPeriods, isFalse);
      expect(r.noPeriodDays, isNull);
      expect(r.anyBleedingIsNotable, isTrue);
    });

    test('postpartum: no period-length or heavy-day notes (lochia), but '
        'soaking through products is still noted', () {
      final r = rules(LifeStage.postpartum);
      expect(r.predictsPeriods, isFalse);
      expect(r.longPeriodDays, isNull);
      expect(r.heavyDaysPerPeriod, isNull);
      expect(r.noPeriodDays, isNull);
      expect(r.productsPerDay, 10);
    });
  });

  group('combining', () {
    test('each limit takes the most careful value', () {
      final r = rules(LifeStage.track, {
        ConditionMode.pcos,
        ConditionMode.endometriosis,
        ConditionMode.fibroids,
      });
      expect(r.lateGraceDays, 14);
      expect(r.typicalCycleMax, 60);
      expect(r.severePainDaysPerCycle, 2);
      expect(r.heavyDaysPerPeriod, 1);
      expect(r.productsPerDay, 8);
    });

    test('a switched-off note stays off whatever the conditions', () {
      final r = rules(LifeStage.postpartum, {ConditionMode.fibroids});
      expect(r.longPeriodDays, isNull);
      expect(r.heavyDaysPerPeriod, isNull);
      expect(r.productsPerDay, 8, reason: 'still the stricter value');

      final p = rules(LifeStage.pregnancy, {ConditionMode.pcos});
      expect(p.noPeriodDays, isNull);
      expect(p.predictsPeriods, isFalse);

      // Variation is expected with PCOS, so endometriosis does not turn
      // the note back on.
      expect(ModeRules.standard.cycleVariationDays, 10);
      expect(
        rules(LifeStage.track, {
          ConditionMode.pcos,
          ConditionMode.endometriosis,
        }).cycleVariationDays,
        isNull,
      );
      expect(rules(LifeStage.perimenopause, {}).cycleVariationDays, isNull);
    });

    test('order of conditions does not matter', () {
      final a = ModeRules.forSettings(LifeStage.track, {
        ConditionMode.fibroids,
        ConditionMode.perimenopause,
      });
      final b = ModeRules.forSettings(LifeStage.track, {
        ConditionMode.perimenopause,
        ConditionMode.fibroids,
      });
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('every stage and condition combination gives valid limits', () {
      for (final stage in LifeStage.values) {
        for (final c in ConditionMode.values) {
          final r = rules(stage, {c});
          expect(r.lateGraceDays, inInclusiveRange(0, 30));
          expect(r.typicalCycleMin, lessThan(r.typicalCycleMax));
          expect(r.productsPerDay, greaterThan(0));
          expect(r.severePainDaysPerCycle, greaterThan(0));
        }
      }
    });
  });
}
