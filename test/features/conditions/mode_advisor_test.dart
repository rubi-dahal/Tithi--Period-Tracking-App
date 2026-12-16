import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/conditions/domain/mode_advisor.dart';
import 'package:tithi/features/conditions/domain/mode_rules.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/daily_log/domain/pain.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';
import 'package:tithi/features/tracking/domain/product.dart';
import 'package:tithi/features/tracking/domain/symptom.dart';

void main() {
  final today = LocalDate(2026, 12, 15);
  LocalDate ago(int days) => today.addDays(-days);

  const cramps = SymptomType(
    id: 1,
    code: 'cramps',
    category: SymptomCategory.pain,
  );
  const bloating = SymptomType(
    id: 2,
    code: 'bloating',
    category: SymptomCategory.digestion,
  );

  List<ModeNotice> run({
    LifeStage stage = LifeStage.track,
    Set<ConditionMode> modes = const {},
    List<Cycle> cycles = const [],
    List<DayLog> logs = const [],
    List<SymptomLog> symptoms = const [],
    List<PainLog> pain = const [],
    List<ProductLog> products = const [],
    LocalDate? stageStartedOn,
  }) => ModeAdvisor.evaluate(
    AdvisorInput(
      today: today,
      rules: ModeRules.forSettings(stage, modes),
      lifeStage: stage,
      stageStartedOn: stageStartedOn,
      cycles: cycles,
      dayLogs: logs,
      symptomLogs: symptoms,
      symptomTypes: const [cramps, bloating],
      painLogs: pain,
      productLogs: products,
    ),
  );

  Set<NoticeKind> kinds(List<ModeNotice> n) => n.map((e) => e.kind).toSet();

  Cycle period(int startAgo, int days) => Cycle(
    startDate: ago(startAgo),
    periodEndDate: ago(startAgo).addDays(days - 1),
  );

  test('nothing logged, nothing to say', () {
    expect(run(), isEmpty);
  });

  test('a normal recent period gives no notes', () {
    expect(run(cycles: [period(70, 5), period(42, 5), period(14, 5)]), isEmpty);
  });

  group('long period', () {
    test('8 days is noted with the count; 7 is not', () {
      expect(run(cycles: [period(10, 8)]), [
        const ModeNotice(NoticeKind.longPeriod, 8),
      ]);
      expect(run(cycles: [period(10, 7)]), isEmpty);
    });

    test('an open period is measured by its logged bleeding days', () {
      final notices = run(
        cycles: [Cycle(startDate: ago(9))],
        logs: [
          for (var i = 9; i >= 0; i--)
            DayLog(date: ago(i), flow: FlowLevel.medium),
        ],
      );
      expect(notices, contains(const ModeNotice(NoticeKind.longPeriod, 10)));
    });

    test('an old long period is not brought up again', () {
      expect(run(cycles: [period(60, 9), period(30, 5)]), isEmpty);
    });

    test('postpartum bleeding is never called a long period', () {
      expect(
        run(stage: LifeStage.postpartum, cycles: [period(20, 30)]),
        isEmpty,
      );
    });
  });

  group('very heavy days', () {
    List<DayLog> heavy(int n) => [
      for (var i = 0; i < n; i++)
        DayLog(date: ago(10 - i), flow: FlowLevel.veryHeavy),
    ];

    test('2 very heavy days are noted by default, 1 is not', () {
      expect(kinds(run(cycles: [period(10, 5)], logs: heavy(2))), {
        NoticeKind.veryHeavyDays,
      });
      expect(run(cycles: [period(10, 5)], logs: heavy(1)), isEmpty);
    });

    test('with fibroids, 1 very heavy day is noted', () {
      expect(
        run(
          modes: {ConditionMode.fibroids},
          cycles: [period(10, 5)],
          logs: heavy(1),
        ),
        [const ModeNotice(NoticeKind.veryHeavyDays, 1)],
      );
    });

    test('heavy (not very heavy) days are normal', () {
      final logs = [
        for (var i = 0; i < 4; i++)
          DayLog(date: ago(10 - i), flow: FlowLevel.heavy),
      ];
      expect(run(cycles: [period(10, 5)], logs: logs), isEmpty);
    });
  });

  group('products', () {
    test('10 products in a day are noted; 9 are not', () {
      expect(
        run(
          products: [
            ProductLog(date: ago(2), product: PeriodProduct.pad, count: 6),
            ProductLog(date: ago(2), product: PeriodProduct.tampon, count: 4),
          ],
        ),
        [const ModeNotice(NoticeKind.manyProducts, 10)],
      );
      expect(
        run(
          products: [
            ProductLog(date: ago(2), product: PeriodProduct.pad, count: 9),
          ],
        ),
        isEmpty,
      );
    });

    test('with fibroids, 8 are noted', () {
      expect(
        kinds(
          run(
            modes: {ConditionMode.fibroids},
            products: [
              ProductLog(date: ago(1), product: PeriodProduct.pad, count: 8),
            ],
          ),
        ),
        {NoticeKind.manyProducts},
      );
    });

    test('postpartum: soaking through products is still noted', () {
      expect(
        kinds(
          run(
            stage: LifeStage.postpartum,
            products: [
              ProductLog(date: ago(1), product: PeriodProduct.pad, count: 12),
            ],
          ),
        ),
        {NoticeKind.manyProducts},
      );
    });
  });

  group('severe pain', () {
    SymptomLog severe(int daysAgo, {int type = 1}) => SymptomLog(
      date: ago(daysAgo),
      symptomTypeId: type,
      severity: SymptomSeverity.severe,
    );

    test('3 severe days this cycle are noted by default', () {
      expect(
        run(
          cycles: [period(10, 5)],
          symptoms: [severe(10), severe(9), severe(8)],
        ),
        [const ModeNotice(NoticeKind.severePain, 3)],
      );
      expect(
        run(cycles: [period(10, 5)], symptoms: [severe(10), severe(9)]),
        isEmpty,
      );
    });

    test('with endometriosis, 2 are noted', () {
      expect(
        kinds(
          run(
            modes: {ConditionMode.endometriosis},
            cycles: [period(10, 5)],
            symptoms: [severe(10), severe(9)],
          ),
        ),
        {NoticeKind.severePain},
      );
    });

    test('pain map entries of 8+ count, non-pain symptoms do not', () {
      final notices = run(
        cycles: [period(10, 5)],
        symptoms: [severe(10), severe(9, type: 2), severe(8, type: 2)],
        pain: [
          PainLog(date: ago(7), region: BodyRegion.pelvis, intensity: 9),
          PainLog(date: ago(6), region: BodyRegion.pelvis, intensity: 9),
          PainLog(date: ago(5), region: BodyRegion.head, intensity: 5),
        ],
      );
      expect(notices, [const ModeNotice(NoticeKind.severePain, 3)]);
    });

    test('pain from the previous cycle does not count', () {
      expect(
        run(
          cycles: [period(40, 5), period(10, 5)],
          symptoms: [severe(30), severe(29), severe(28)],
        ),
        isEmpty,
      );
    });
  });

  group('no period', () {
    test('90 days without a period is noted', () {
      expect(run(cycles: [period(90, 5)]), [
        const ModeNotice(NoticeKind.noPeriod, 90),
      ]);
      expect(run(cycles: [period(89, 5)]), isEmpty);
    });

    test('never in pregnancy', () {
      expect(
        run(stage: LifeStage.pregnancy, cycles: [period(200, 5)]),
        isEmpty,
      );
    });

    test('perimenopause: a 12-month milestone instead', () {
      expect(
        run(stage: LifeStage.perimenopause, cycles: [period(200, 5)]),
        isEmpty,
      );
      expect(run(stage: LifeStage.perimenopause, cycles: [period(370, 5)]), [
        const ModeNotice(NoticeKind.menopauseMilestone, 370),
      ]);
    });
  });

  group('cycle lengths', () {
    List<Cycle> lengths(List<int> ls) {
      var start = ago(ls.fold(0, (a, b) => a + b) + 5);
      final cycles = [period(start.daysUntil(today), 4)];
      for (final l in ls) {
        start = start.addDays(l);
        cycles.add(period(start.daysUntil(today), 4));
      }
      return cycles;
    }

    test('2 of the last 3 cycles over 35 days are noted', () {
      expect(kinds(run(cycles: lengths([28, 40, 29, 41]))), {
        NoticeKind.cyclesLong,
      });
    });

    test('2 of the last 3 under 21 days are noted', () {
      expect(kinds(run(cycles: lengths([28, 19, 20, 28]))), {
        NoticeKind.cyclesShort,
      });
    });

    test('one unusual cycle is not', () {
      expect(run(cycles: lengths([28, 28, 45, 28])), isEmpty);
    });

    test('with PCOS, cycles up to 60 days are expected', () {
      expect(
        run(modes: {ConditionMode.pcos}, cycles: lengths([45, 50, 40, 55])),
        isEmpty,
      );
      expect(
        kinds(
          run(modes: {ConditionMode.pcos}, cycles: lengths([45, 65, 40, 70])),
        ),
        {NoticeKind.cyclesLong},
      );
    });

    test('needs at least 3 measured cycles', () {
      expect(run(cycles: lengths([40, 41])), isEmpty);
    });

    test('cycles that keep varying by 10+ days are noted with the spread', () {
      // Without the 36, the rest still span 24..34 = 10 days.
      expect(run(cycles: lengths([24, 34, 26, 36, 25])), [
        const ModeNotice(NoticeKind.cyclesVary, 10),
      ]);
    });

    test('a spread of 9 days is not noted', () {
      expect(run(cycles: lengths([24, 33, 26, 35, 25])), isEmpty);
    });

    test('one unusual cycle among steady ones is not a variation', () {
      expect(run(cycles: lengths([28, 27, 45, 29, 28])), isEmpty);
    });

    test('only the last 6 cycles count', () {
      expect(
        run(cycles: lengths([22, 38, 23, 37, 28, 28, 29, 28, 27, 28])),
        isEmpty,
      );
    });

    test('needs 4 measured cycles', () {
      expect(run(cycles: lengths([24, 34, 25])), isEmpty);
    });

    test('expected with PCOS and in perimenopause', () {
      final varying = lengths([24, 34, 26, 36, 25]);
      expect(run(modes: {ConditionMode.pcos}, cycles: varying), isEmpty);
      expect(run(stage: LifeStage.perimenopause, cycles: varying), isEmpty);
      expect(
        run(modes: {ConditionMode.perimenopause}, cycles: varying),
        isEmpty,
      );
    });

    test('short or long cycles get their own note instead', () {
      expect(kinds(run(cycles: lengths([28, 40, 22, 41]))), {
        NoticeKind.cyclesLong,
      });
    });
  });

  group('bleeding that should be checked', () {
    test('in pregnancy, any bleeding (even spotting) is noted', () {
      expect(
        run(
          stage: LifeStage.pregnancy,
          stageStartedOn: ago(60),
          logs: [DayLog(date: ago(3), flow: FlowLevel.spotting)],
        ),
        [const ModeNotice(NoticeKind.bleedingInPregnancy)],
      );
    });

    test('in menopause, any bleeding is noted', () {
      expect(
        run(
          modes: {ConditionMode.menopause},
          logs: [DayLog(date: ago(1), flow: FlowLevel.light)],
        ),
        [const ModeNotice(NoticeKind.bleedingAfterMenopause)],
      );
    });

    test('bleeding before the stage began, or over 2 weeks ago, is not', () {
      expect(
        run(
          stage: LifeStage.pregnancy,
          stageStartedOn: ago(5),
          logs: [DayLog(date: ago(8), flow: FlowLevel.medium)],
        ),
        isEmpty,
      );
      expect(
        run(
          stage: LifeStage.menopause,
          logs: [DayLog(date: ago(20), flow: FlowLevel.medium)],
        ),
        isEmpty,
      );
    });

    test('"none" flow is not bleeding', () {
      expect(
        run(
          stage: LifeStage.pregnancy,
          logs: [DayLog(date: ago(1), flow: FlowLevel.none)],
        ),
        isEmpty,
      );
    });
  });

  group('trying to conceive', () {
    test('after 12 months a check-in note gives the months', () {
      expect(run(stage: LifeStage.tryingToConceive, stageStartedOn: ago(400)), [
        const ModeNotice(NoticeKind.ttcCheckIn, 13),
      ]);
      expect(
        run(stage: LifeStage.tryingToConceive, stageStartedOn: ago(200)),
        isEmpty,
      );
    });

    test('no start date, no note', () {
      expect(run(stage: LifeStage.tryingToConceive), isEmpty);
    });
  });

  test('future-dated periods are ignored', () {
    expect(run(cycles: [period(-5, 12)]), isEmpty);
  });
}
