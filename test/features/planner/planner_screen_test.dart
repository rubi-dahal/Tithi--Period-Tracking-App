import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/features/planner/data/drift_planner_repository.dart';
import 'package:tithi/features/planner/domain/plan_event.dart';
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

  testWidgets('each day shows its expected phase; today is marked', (
    tester,
  ) async {
    await openPlanner(tester);
    expect(currentLocation(tester), '/planner');
    final today = find.byKey(Key('planDay_${testToday.toIso()}'));
    expect(
      find.descendant(of: today, matching: find.text('Today · Tue, Dec 15')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: today,
        matching: find.textContaining('Follicular phase'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('plannerNoForecast')), findsNothing);
  });

  testWidgets('no predictions (pregnancy): days without phases, and why', (
    tester,
  ) async {
    await openPlanner(tester, stage: LifeStage.pregnancy);
    expect(find.byKey(const Key('plannerNoForecast')), findsOneWidget);
    expect(find.textContaining('phase'), findsNothing);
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

  testWidgets('add on a chosen day, edit, then delete', (tester) async {
    await openPlanner(tester);
    final day = testToday.addDays(2);
    await scrollTo(tester, find.byKey(Key('addPlan_${day.toIso()}')));
    await tester.tap(find.byKey(Key('addPlan_${day.toIso()}')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('planTitle')), 'Team dinner');
    await tester.tap(find.byKey(const Key('planCategory_social')));
    await tester.enterText(find.byKey(const Key('planNotes')), 'book table');
    await tester.tap(find.byKey(const Key('savePlan')));
    await tester.pumpAndSettle();

    var plans = await saved(tester);
    expect(plans.single.date, day);
    expect(plans.single.notes, 'book table');

    final tile = find.byKey(Key('plan_${plans.single.id}'));
    await scrollTo(tester, tile);
    expect(
      find.descendant(of: tile, matching: find.text('Social · book table')),
      findsOneWidget,
    );
    await tester.tap(tile);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('planTitle')), 'Dinner');
    await tester.tap(find.byKey(const Key('savePlan')));
    await tester.pumpAndSettle();
    plans = await saved(tester);
    expect(plans.single.title, 'Dinner');

    await scrollTo(tester, tile);
    await tester.tap(tile);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('deletePlan')));
    await tester.pumpAndSettle();
    expect(await saved(tester), isEmpty);
  });

  testWidgets('plans beyond 4 weeks are listed under "Later"', (tester) async {
    await tester.runAsync(
      () => DriftPlannerRepository(db).save(
        PlanEvent(
          date: testToday.addDays(60),
          title: 'Holiday',
          category: PlanCategory.travel,
        ),
      ),
    );
    await openPlanner(tester);
    await scrollTo(tester, find.text('Holiday'));
    expect(find.text('Later'), findsOneWidget);
    expect(find.textContaining('Sat, Feb 13'), findsOneWidget);
  });
}
