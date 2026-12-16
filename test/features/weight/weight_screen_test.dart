import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/core/widgets/tithi_switch_tile.dart';
import 'package:tithi/features/settings/data/drift_settings_repository.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';
import 'package:tithi/features/weight/data/drift_weight_repository.dart';
import 'package:tithi/features/weight/domain/weight.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = newTestDatabase());
  tearDown(() => closeTestDatabase(db));

  Future<void> weightSettings(
    WidgetTester tester, {
    bool enabled = true,
    WeightUnit unit = WeightUnit.kg,
    double? goalKg,
  }) => tester.runAsync(() async {
    final repo = DriftSettingsRepository(db);
    await repo.save(
      (await repo.get()).copyWith(
        weightEnabled: enabled,
        weightUnit: unit,
        goalWeightKg: goalKg,
      ),
    );
  });

  Future<void> addWeights(WidgetTester tester, Map<int, double> byDaysAgo) =>
      tester.runAsync(() async {
        final repo = DriftWeightRepository(db);
        for (final MapEntry(key: ago, value: kg) in byDaysAgo.entries) {
          await repo.save(WeightEntry(date: testToday.addDays(-ago), kg: kg));
        }
      });

  Future<List<WeightEntry>> stored(WidgetTester tester) async =>
      (await tester.runAsync(() => DriftWeightRepository(db).getAll()))!;

  group('off by default', () {
    testWidgets('a new install has weight off: nothing shows anywhere', (
      tester,
    ) async {
      await seed(tester, db, periodStarts: regularStarts());
      await pumpTithi(tester, db);

      goTo(tester, '/settings');
      await tester.pumpAndSettle();
      await scrollTo(tester, find.byKey(const Key('weightSwitch')));
      expect(
        tester
            .widget<TithiSwitchTile>(find.byKey(const Key('weightSwitch')))
            .value,
        isFalse,
      );
      expect(find.byKey(const Key('weightUnit')), findsNothing);
      expect(find.byKey(const Key('openWeight')), findsNothing);

      goTo(tester, '/insights');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('insightWeight')), findsNothing);

      goTo(tester, '/settings/report');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('reportWeight')), findsNothing);

      goTo(tester, '/log/${testToday.toIso()}');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('logWeight')), findsNothing);
      expect(find.text('Weight'), findsNothing);
    });

    testWidgets('the Weight screen, if reached, offers to turn it on', (
      tester,
    ) async {
      await seed(tester, db);
      await pumpTithi(tester, db);
      goTo(tester, '/weight');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('weightOff')), findsOneWidget);
      expect(find.byKey(const Key('addWeight')), findsNothing);

      await tester.tap(find.byKey(const Key('weightTurnOn')));
      await settleReal(tester);
      expect(find.byKey(const Key('addWeight')), findsOneWidget);
      expect(find.byKey(const Key('weightEmpty')), findsOneWidget);
    });
  });

  testWidgets('turning it on in Settings shows the unit and the screen', (
    tester,
  ) async {
    await seed(tester, db);
    await pumpTithi(tester, db);
    goTo(tester, '/settings');
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('weightSwitch')));
    await tester.tap(find.byKey(const Key('weightSwitch')));
    await settleReal(tester);
    expect(find.byKey(const Key('weightUnit')), findsOneWidget);

    await scrollTo(tester, find.byKey(const Key('openWeight')));
    await tester.tap(find.byKey(const Key('openWeight')));
    await tester.pumpAndSettle();
    expect(currentLocation(tester), '/weight');
    expect(find.byKey(const Key('weightEmpty')), findsOneWidget);
  });

  testWidgets('add a weight, see it on the screen and in Insights', (
    tester,
  ) async {
    await seed(tester, db);
    await weightSettings(tester);
    await pumpTithi(tester, db);
    goTo(tester, '/weight');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('addWeight')));
    await tester.pumpAndSettle();
    final save = find.byKey(const Key('weightSave'));
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
    await tester.enterText(find.byKey(const Key('weightField')), '19');
    await tester.pump();
    expect(find.text('Enter a weight from 20.0 to 400.0'), findsOneWidget);
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
    await tester.enterText(find.byKey(const Key('weightField')), '62,4');
    await tester.pump();
    await tester.tap(save);
    await settleReal(tester);

    expect(
      (await stored(tester)).single,
      WeightEntry(date: testToday, kg: 62.4),
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('weightLatest')),
        matching: find.text('62.4 kg'),
      ),
      findsOneWidget,
    );
    final entry = find.byKey(Key('weightEntry_${testToday.toIso()}'));
    await scrollTo(tester, entry);
    expect(entry, findsOneWidget);

    goTo(tester, '/insights');
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('insightWeight')));
    expect(find.text('Latest: 62.4 kg'), findsOneWidget);
    await tester.tap(find.byKey(const Key('insightWeight')));
    await tester.pumpAndSettle();
    expect(currentLocation(tester), '/weight');
  });

  testWidgets('edit and delete an entry', (tester) async {
    await seed(tester, db);
    await weightSettings(tester);
    await addWeights(tester, {3: 61, 0: 62});
    await pumpTithi(tester, db);
    goTo(tester, '/weight');
    await tester.pumpAndSettle();

    final older = Key('weightEntry_${testToday.addDays(-3).toIso()}');
    await scrollTo(tester, find.byKey(older));
    await tester.tap(find.byKey(older));
    await tester.pumpAndSettle();
    expect(find.text('Edit weight'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('weightField')), '60.5');
    await tester.pump();
    await tester.tap(find.byKey(const Key('weightSave')));
    await settleReal(tester);
    expect((await stored(tester)).first.kg, 60.5);

    await scrollTo(tester, find.byKey(older));
    await tester.tap(find.byKey(older));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('weightDeleteEntry')));
    await settleReal(tester);
    expect(await stored(tester), [WeightEntry(date: testToday, kg: 62)]);
    expect(find.text('Weight deleted'), findsOneWidget);
  });

  testWidgets('pounds: shown and typed in lb, stored in kg', (tester) async {
    await seed(tester, db);
    await weightSettings(tester, unit: WeightUnit.lb);
    await addWeights(tester, {7: 45.359237});
    await pumpTithi(tester, db);
    goTo(tester, '/weight');
    await tester.pumpAndSettle();
    expect(find.text('100.0 lb'), findsWidgets);

    await tester.tap(find.byKey(const Key('addWeight')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('weightField')), '101.5');
    await tester.pump();
    await tester.tap(find.byKey(const Key('weightSave')));
    await settleReal(tester);
    final latest = (await stored(tester)).last;
    expect(latest.kg, closeTo(101.5 * WeightUnits.kgPerLb, 0.001));
    await scrollTo(tester, find.byKey(const Key('weightChange_7')));
    expect(
      find.descendant(
        of: find.byKey(const Key('weightChange_7')),
        matching: find.text('+1.5 lb'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('changes, a sharp change note and the water note', (
    tester,
  ) async {
    await seed(tester, db);
    await weightSettings(tester);
    await addWeights(tester, {90: 70, 30: 66, 7: 66.5, 0: 66.2});
    await pumpTithi(tester, db);
    goTo(tester, '/weight');
    await tester.pumpAndSettle();

    String change(String key) => tester
        .widgetList<Text>(
          find.descendant(
            of: find.byKey(Key(key)),
            matching: find.byType(Text),
          ),
        )
        .last
        .data!;
    await scrollTo(tester, find.byKey(const Key('weightChange_start')));
    expect(change('weightChange_7'), '−0.3 kg');
    expect(change('weightChange_30'), '+0.2 kg');
    expect(change('weightChange_90'), '−3.8 kg');
    expect(change('weightChange_start'), '−3.8 kg');
    // 70 → 66 is 5.7% but over 60 days; the last 30 days are steady.
    expect(find.byKey(const Key('weightSharpNote')), findsNothing);
    await scrollTo(tester, find.byKey(const Key('weightWaterNote')));
    expect(find.byKey(const Key('weightWaterNote')), findsOneWidget);
  });

  testWidgets('a change of more than 5% in a month is mentioned gently', (
    tester,
  ) async {
    await seed(tester, db);
    await weightSettings(tester);
    await addWeights(tester, {30: 60, 0: 63.5});
    await pumpTithi(tester, db);
    goTo(tester, '/weight');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('weightSharpNote')), findsOneWidget);
    expect(find.textContaining('worth mentioning to a doctor'), findsOneWidget);
  });

  testWidgets('set, follow and remove a goal', (tester) async {
    await seed(tester, db);
    await weightSettings(tester);
    await addWeights(tester, {20: 64, 0: 62.4});
    await pumpTithi(tester, db);
    goTo(tester, '/weight');
    await tester.pumpAndSettle();

    await scrollTo(tester, find.byKey(const Key('weightGoalEdit')));
    expect(find.text('No goal set. A goal is optional.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('weightGoalEdit')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('goalField')), '60');
    await tester.pump();
    await tester.tap(find.byKey(const Key('weightGoalSave')));
    await settleReal(tester);
    final settings = await tester.runAsync(
      () => DriftSettingsRepository(db).get(),
    );
    expect(settings!.goalWeightKg, 60);
    await scrollTo(tester, find.byKey(const Key('weightGoalStatus')));
    expect(find.text('2.4 kg to go'), findsOneWidget);
    expect(find.text('Goal: 60.0 kg'), findsOneWidget);

    await tester.tap(find.byKey(const Key('weightGoalRemove')));
    await settleReal(tester);
    expect(find.byKey(const Key('weightGoalStatus')), findsNothing);
    final after = await tester.runAsync(
      () => DriftSettingsRepository(db).get(),
    );
    expect(after!.goalWeightKg, isNull);
  });

  testWidgets('the cycle pattern card says how sure it is and why', (
    tester,
  ) async {
    // Four regular cycles: three finished, each with weights 0.8 kg higher
    // in the week before the next period.
    final starts = regularStarts();
    await seed(tester, db, periodStarts: starts);
    await weightSettings(tester);
    await tester.runAsync(() async {
      final repo = DriftWeightRepository(db);
      for (final s in starts.take(3)) {
        await repo.save(WeightEntry(date: s.addDays(8), kg: 60));
        await repo.save(WeightEntry(date: s.addDays(24), kg: 60.8));
      }
    });
    await pumpTithi(tester, db);
    goTo(tester, '/weight');
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('weightPatternText')));
    expect(
      find.text(
        'Your weight is usually a little higher in the week before your '
        'period: about 0.8 kg more than in the days after it, in 3 of 3 '
        'cycles.',
      ),
      findsOneWidget,
    );
    expect(find.text('Based on 3 cycles'), findsOneWidget);
    expect(find.textContaining('How this works'), findsOneWidget);
    await scrollTo(tester, find.byKey(const Key('weightSamePhase')));
    expect(find.byKey(const Key('weightSamePhase')), findsOneWidget);
  });

  testWidgets('too little cycle data says what is needed', (tester) async {
    await seed(tester, db);
    await weightSettings(tester);
    await addWeights(tester, {3: 61, 0: 62});
    await pumpTithi(tester, db);
    goTo(tester, '/weight');
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('weightPattern')));
    expect(
      find.text(
        'Needs weights before and after the period in 3 finished cycles; '
        'you have 0 so far.',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('weightSamePhase')), findsNothing);
  });

  group('daily log', () {
    testWidgets('typing a weight saves it; clearing removes it', (
      tester,
    ) async {
      await seed(tester, db);
      await weightSettings(tester);
      await pumpTithi(tester, db);
      final day = testToday.addDays(-2);
      goTo(tester, '/log/${day.toIso()}');
      await tester.pumpAndSettle();
      await scrollTo(tester, find.byKey(const Key('logWeight')));

      await tester.enterText(find.byKey(const Key('logWeight')), '58.7');
      await settleReal(tester);
      expect(await stored(tester), [WeightEntry(date: day, kg: 58.7)]);

      // Out of range: shown as an error and not saved.
      await tester.enterText(find.byKey(const Key('logWeight')), '5');
      await settleReal(tester);
      expect(find.text('Enter a weight from 20.0 to 400.0'), findsOneWidget);
      expect(await stored(tester), [WeightEntry(date: day, kg: 58.7)]);

      await tester.enterText(find.byKey(const Key('logWeight')), '');
      await settleReal(tester);
      expect(await stored(tester), isEmpty);
    });

    testWidgets('shows the saved weight for that day', (tester) async {
      await seed(tester, db);
      await weightSettings(tester);
      await addWeights(tester, {1: 59.25});
      await pumpTithi(tester, db);
      goTo(tester, '/log/${testToday.addDays(-1).toIso()}');
      await tester.pumpAndSettle();
      await scrollTo(tester, find.byKey(const Key('logWeight')));
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('logWeight')))
            .controller!
            .text,
        '59.3',
      );
      await scrollTo(tester, find.byKey(const Key('logOpenWeight')));
      await tester.tap(find.byKey(const Key('logOpenWeight')));
      await tester.pumpAndSettle();
      expect(currentLocation(tester), '/weight');
    });
  });

  testWidgets('the report offers weight only when it is on', (tester) async {
    await seed(tester, db);
    await weightSettings(tester);
    await pumpTithi(tester, db);
    goTo(tester, '/settings/report');
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('reportWeight')));
    expect(
      tester
          .widget<TithiSwitchTile>(find.byKey(const Key('reportWeight')))
          .value,
      isFalse,
    );
  });

  test('LocalDate keys are stable across the screen and the log', () {
    // The entry keys use ISO dates, as the log route does.
    expect(LocalDate(2026, 1, 5).toIso(), '2026-01-05');
  });
}
