import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/features/planner/data/drift_planner_repository.dart';
import 'package:tithi/features/planner/domain/plan_event.dart';
import 'package:tithi/features/planner/presentation/planner_screen.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = newTestDatabase());
  tearDown(() => closeTestDatabase(db));

  Future<void> openPlanner(
    WidgetTester tester, {
    LifeStage stage = LifeStage.track,
    bool history = true,
  }) async {
    await seed(
      tester,
      db,
      stage: stage,
      periodStarts: history ? regularStarts() : const [],
    );
    await pumpTithi(tester, db);
    await tester.tap(find.byKey(const Key('navPlanner')));
    await tester.pumpAndSettle();
  }

  Future<List<PlanEvent>> saved(WidgetTester tester) async =>
      (await tester.runAsync(
        () =>
            DriftPlannerRepository(db)
                .watchRange(testToday, testToday.addDays(400))
                .first,
      ))!;

  /// Every text drawn on the Planner screen itself (not the tab bar).
  List<String> screenTexts(WidgetTester tester) => [
    for (final t in tester.widgetList<Text>(
      find.descendant(
        of: find.byType(PlannerScreen),
        matching: find.byType(Text),
      ),
    ))
      t.data ?? t.textSpan?.toPlainText() ?? '',
  ];

  void expectNoForecast(WidgetTester tester) {
    expect(
      find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('planDay_'),
      ),
      findsNothing,
    );
    final all = screenTexts(tester).join('\n').toLowerCase();
    for (final word in [
      'phase',
      'menstrual',
      'follicular',
      'ovulat',
      'luteal',
      'period likely',
      'fertile',
      'rough estimate',
      'later',
      'today',
    ]) {
      expect(all, isNot(contains(word)), reason: word);
    }
  }

  testWidgets('only "Add plan" and an empty state: no days, phases or '
      'dates', (tester) async {
    await openPlanner(tester);
    expect(currentLocation(tester), '/planner');
    expect(find.byKey(const Key('addPlan')), findsOneWidget);
    expect(find.byKey(const Key('plannerEmpty')), findsOneWidget);
    expectNoForecast(tester);
    // No date of any kind: nothing on screen has a digit in it.
    for (final text in screenTexts(tester)) {
      expect(text, isNot(matches(RegExp(r'\d'))), reason: text);
    }
  });

  testWidgets('plans are listed simply, soonest first, each with only its '
      'own date', (tester) async {
    await tester.runAsync(() async {
      final repo = DriftPlannerRepository(db);
      await repo.save(
        PlanEvent(
          date: testToday.addDays(60),
          title: 'Holiday',
          category: PlanCategory.travel,
        ),
      );
      await repo.save(
        PlanEvent(
          date: testToday.addDays(2),
          title: 'Team dinner',
          category: PlanCategory.social,
          notes: 'book table',
        ),
      );
    });
    await openPlanner(tester);
    expect(find.byKey(const Key('plannerEmpty')), findsNothing);
    expectNoForecast(tester);
    expect(find.text('Team dinner'), findsOneWidget);
    expect(find.text('book table'), findsOneWidget);
    expect(find.text('Thu, Dec 17'), findsOneWidget);
    expect(find.text('Holiday'), findsOneWidget);
    expect(find.text('Sat, Feb 13'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Team dinner')).dy,
      lessThan(tester.getTopLeft(find.text('Holiday')).dy),
    );
    // The only dates on screen are the plans' own.
    final dated = [
      for (final t in screenTexts(tester))
        if (RegExp(r'\d').hasMatch(t)) t,
    ];
    expect(dated, ['Thu, Dec 17', 'Sat, Feb 13']);
  });

  testWidgets('no predictions (pregnancy): the same clean screen', (
    tester,
  ) async {
    await openPlanner(tester, stage: LifeStage.pregnancy);
    expect(find.byKey(const Key('addPlan')), findsOneWidget);
    expectNoForecast(tester);
  });

  testWidgets('add a workout on a suggested day', (tester) async {
    await openPlanner(tester);
    await tester.tap(find.byKey(const Key('addPlan')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('planTitle')), 'Long run');
    expect(find.text('Days that often suit this'), findsOneWidget);
    expect(
      find.text(
        'Energy is often higher in the follicular and ovulatory phases.',
      ),
      findsOneWidget,
    );
    final suggestion = find.byWidgetPredicate(
      (w) =>
          w is ChoiceChip &&
          (w.key! as ValueKey<String>).value.startsWith('goodDay_'),
    );
    expect(suggestion, findsWidgets);
    final key =
        tester.widget<ChoiceChip>(suggestion.first).key! as ValueKey<String>;
    await tester.tap(suggestion.first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('savePlan')));
    await tester.pumpAndSettle();

    final plans = await saved(tester);
    expect(plans.single.title, 'Long run');
    expect(plans.single.category, PlanCategory.workout);
    expect('goodDay_${plans.single.date.toIso()}', key.value);
    await scrollTo(tester, find.text('Long run'));
    expect(find.text('Long run'), findsOneWidget);
  });

  testWidgets('self-care suggestions use the period and luteal phases', (
    tester,
  ) async {
    await openPlanner(tester);
    await tester.tap(find.byKey(const Key('addPlan')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('planCategory_selfCare')));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Rest often helps most around your period and late in the luteal '
        'phase.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('planCategory_other')));
    await tester.pumpAndSettle();
    expect(find.text('Days that often suit this'), findsNothing);
  });

  testWidgets('a name is required', (tester) async {
    await openPlanner(tester);
    await tester.tap(find.byKey(const Key('addPlan')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('savePlan')));
    await tester.pumpAndSettle();
    expect(find.text('Give your plan a name.'), findsOneWidget);
    expect(await saved(tester), isEmpty);
  });

  testWidgets('add on a day picked in the form, edit, then delete', (
    tester,
  ) async {
    await openPlanner(tester);
    final day = testToday.addDays(2);
    await tester.tap(find.byKey(const Key('addPlan')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('planTitle')), 'Team dinner');
    await tester.tap(find.byKey(const Key('planCategory_social')));
    await tester.enterText(find.byKey(const Key('planNotes')), 'book table');
    await scrollTo(tester, find.byKey(const Key('planDate')));
    await tester.tap(find.byKey(const Key('planDate')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('17'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('savePlan')));
    await tester.pumpAndSettle();

    var plans = await saved(tester);
    expect(plans.single.date, day);
    expect(plans.single.notes, 'book table');

    final tile = find.byKey(Key('plan_${plans.single.id}'));
    expect(
      find.descendant(of: tile, matching: find.text('book table')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: tile, matching: find.text('Thu, Dec 17')),
      findsOneWidget,
    );
    await tester.tap(tile);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('planTitle')), 'Dinner');
    await tester.tap(find.byKey(const Key('savePlan')));
    await tester.pumpAndSettle();
    plans = await saved(tester);
    expect(plans.single.title, 'Dinner');
    expect(find.text('Dinner'), findsOneWidget);

    await tester.tap(tile);
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('deletePlan')));
    await tester.tap(find.byKey(const Key('deletePlan')));
    await tester.pumpAndSettle();
    expect(await saved(tester), isEmpty);
    expect(find.byKey(const Key('plannerEmpty')), findsOneWidget);
  });
  testWidgets('the form notes a fertile day softly; it never blocks saving '
      'and never shows on the planner', (tester) async {
    await openPlanner(tester);
    await tester.tap(find.byKey(const Key('addPlan')));
    await tester.pumpAndSettle();
    // Today (cycle day 11) is in the estimated fertile window.
    expect(find.byKey(const Key('planNote')), findsOneWidget);
    expect(
      find.textContaining('not a method of contraception'),
      findsOneWidget,
    );

    // A quiet luteal day: no note.
    await scrollTo(tester, find.byKey(const Key('planDate')));
    await tester.tap(find.byKey(const Key('planDate')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('28'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('planNote')), findsNothing);

    // Back to a fertile day, and save anyway.
    await tester.tap(find.byKey(const Key('planDate')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('16'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('planNote')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('planTitle')), 'Trip');
    await tester.tap(find.byKey(const Key('savePlan')));
    await tester.pumpAndSettle();
    expect((await saved(tester)).single.date, testToday.addDays(1));
    expect(find.byKey(const Key('planNote')), findsNothing);
    expectNoForecast(tester);
  });

  testWidgets('no note in the form without predictions', (tester) async {
    await openPlanner(tester, history: false);
    await tester.tap(find.byKey(const Key('addPlan')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('planNote')), findsNothing);
  });
}
