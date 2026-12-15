import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/time/clock.dart';
import 'package:tithi/features/daily_log/data/drift_day_log_repository.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';
import 'package:tithi/features/tracking/data/drift_product_repository.dart';
import 'package:tithi/features/tracking/data/drift_symptom_repository.dart';
import 'package:tithi/features/tracking/domain/product.dart';
import 'package:tithi/features/tracking/domain/symptom.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/test_database.dart';

/// Today with condition modes and life stages (Phase 4).
void main() {
  late AppDatabase db;

  setUp(() => db = newTestDatabase());
  tearDown(() => closeTestDatabase(db));

  Future<void> logFlow(WidgetTester tester, int daysAgo, FlowLevel flow) =>
      tester.runAsync(
        () => DriftDayLogRepository(
          db,
          FixedClock(testNow),
        ).save(DayLog(date: testToday.addDays(-daysAgo), flow: flow)),
      );

  Future<void> scrollToKey(WidgetTester tester, String key) =>
      scrollTo(tester, find.byKey(Key(key)));

  testWidgets('with fibroids, one very heavy day shows a gentle note that '
      'is not a diagnosis', (tester) async {
    await seed(
      tester,
      db,
      conditions: {ConditionMode.fibroids},
      periodStarts: [testToday.addDays(-2)],
    );
    await logFlow(tester, 2, FlowLevel.veryHeavy);
    await pumpTithi(tester, db);
    await scrollToKey(tester, 'notice_veryHeavyDays');
    expect(find.text('Worth knowing'), findsOneWidget);
    expect(find.textContaining('1 very heavy day'), findsOneWidget);
    expect(find.text('This is not a diagnosis.'), findsOneWidget);
  });

  testWidgets('without fibroids, one very heavy day is not noted', (
    tester,
  ) async {
    await seed(tester, db, periodStarts: [testToday.addDays(-2)]);
    await logFlow(tester, 2, FlowLevel.veryHeavy);
    await pumpTithi(tester, db);
    expect(find.byKey(const Key('notice_veryHeavyDays')), findsNothing);
  });

  testWidgets('many products in a day get the stronger "please check" card', (
    tester,
  ) async {
    await seed(tester, db, periodStarts: [testToday.addDays(-1)]);
    await tester.runAsync(
      () =>
          DriftProductRepository(db)
              .setCount(testToday.addDays(-1), PeriodProduct.pad, 12),
    );
    await pumpTithi(tester, db);
    await scrollToKey(tester, 'notice_manyProducts');
    expect(find.text('Please check this'), findsOneWidget);
    expect(find.textContaining('12 period products'), findsOneWidget);
  });

  testWidgets('pregnancy: week and due date from the last period; bleeding '
      'asks to contact a midwife or doctor', (tester) async {
    await seed(
      tester,
      db,
      stage: LifeStage.pregnancy,
      stageStartedOn: testToday.addDays(-30),
      periodStarts: [testToday.addDays(-70)],
    );
    await logFlow(tester, 1, FlowLevel.spotting);
    await pumpTithi(tester, db);
    expect(find.text('Predictions are paused'), findsOneWidget);
    await scrollToKey(tester, 'pregnancyCard');
    // Last period 6 Oct 2026, 70 days ago: week 11; due 280 days later.
    expect(find.text('Week 11 of pregnancy'), findsOneWidget);
    expect(find.text('Estimated due date: Tuesday, July 13'), findsOneWidget);
    await scrollToKey(tester, 'notice_bleedingInPregnancy');
    expect(
      find.textContaining('contact your midwife or doctor'),
      findsOneWidget,
    );
  });

  testWidgets('postpartum: weeks since birth, no period notes', (tester) async {
    await seed(
      tester,
      db,
      stage: LifeStage.postpartum,
      stageStartedOn: testToday.addDays(-22),
      periodStarts: [testToday.addDays(-20)],
      periodLength: 15,
    );
    await pumpTithi(tester, db);
    await scrollToKey(tester, 'postpartumCard');
    expect(find.text('3 weeks since birth'), findsOneWidget);
    expect(find.byKey(const Key('notice_longPeriod')), findsNothing);
  });

  testWidgets('menopause as a condition stops predictions; bleeding is '
      'flagged', (tester) async {
    await seed(
      tester,
      db,
      conditions: {ConditionMode.menopause},
      periodStarts: regularStarts(),
    );
    await logFlow(tester, 0, FlowLevel.light);
    await pumpTithi(tester, db);
    expect(find.text('Menopause mode'), findsOneWidget);
    expect(find.byKey(const Key('nextPeriodCard')), findsNothing);
    await scrollToKey(tester, 'notice_bleedingAfterMenopause');
    expect(find.textContaining('after menopause'), findsOneWidget);
  });

  testWidgets('PCOS: two extra weeks before a period is called late', (
    tester,
  ) async {
    // Regular 28-day history; last start 40 days ago: late without PCOS.
    final starts = [
      for (var i = 3; i >= 0; i--) testToday.addDays(-40 - 28 * i),
    ];
    await seed(tester, db, periodStarts: starts);
    await pumpTithi(tester, db);
    expect(find.byKey(const Key('lateCard')), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await closeTestDatabase(db);
    db = newTestDatabase();
    await seed(
      tester,
      db,
      conditions: {ConditionMode.pcos},
      periodStarts: starts,
    );
    await pumpTithi(tester, db);
    expect(find.byKey(const Key('lateCard')), findsNothing);
    expect(find.byKey(const Key('nextPeriodCard')), findsOneWidget);
  });

  testWidgets('a premenstrual symptom pattern shows the PMS card with its '
      'confidence and how it is measured', (tester) async {
    final starts = regularStarts();
    await seed(tester, db, periodStarts: starts);
    await tester.runAsync(() async {
      final logs = DriftDayLogRepository(db, FixedClock(testNow));
      final symptoms = DriftSymptomRepository(db);
      final types = await symptoms.getTypes();
      final bloating = types.firstWhere((t) => t.code == 'bloating');
      final tender = types.firstWhere((t) => t.code == 'breast_tenderness');
      for (var i = 0; i + 1 < starts.length; i++) {
        for (var d = 3; d <= 9; d++) {
          await logs.save(DayLog(date: starts[i].addDays(d), mood: 4));
        }
        for (var d = 7; d >= 1; d--) {
          final date = starts[i + 1].addDays(-d);
          await logs.save(DayLog(date: date, mood: 3));
          for (final t in [bloating, tender]) {
            await symptoms.logSymptom(
              SymptomLog(
                date: date,
                symptomTypeId: t.id,
                severity: SymptomSeverity.moderate,
              ),
            );
          }
        }
      }
    });
    await pumpTithi(tester, db);
    await scrollToKey(tester, 'pmsCard');
    expect(find.text('Before your period'), findsOneWidget);
    expect(find.textContaining('In 3 of your last 3 cycles'), findsOneWidget);
    expect(
      find.text('Most common: Bloating, Breast tenderness'),
      findsOneWidget,
    );
    expect(find.text('Medium confidence'), findsWidgets);
    expect(find.textContaining('Compares the 7 days'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('pmsCard')),
        matching: find.text('This is not a diagnosis.'),
      ),
      findsOneWidget,
    );
  });
}
