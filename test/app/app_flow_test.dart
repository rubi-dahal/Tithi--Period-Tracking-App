import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/features/cycle_engine/data/drift_cycle_repository.dart';
import 'package:tithi/features/settings/data/drift_settings_repository.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

import '../helpers/app_harness.dart';
import '../helpers/test_database.dart';

/// End-to-end flows on the host (the device run is in integration_test/).
void main() {
  late AppDatabase db;

  setUp(() => db = newTestDatabase());
  tearDown(() => closeTestDatabase(db));

  Future<AppSettings> savedSettings(WidgetTester tester) async =>
      (await tester.runAsync(() => DriftSettingsRepository(db).get()))!;

  testWidgets('first launch shows onboarding with privacy and disclaimer', (
    tester,
  ) async {
    await pumpTithi(tester, db);
    expect(find.text('Welcome to Tithi'), findsOneWidget);
    expect(
      find.text('Your data stays on this phone, encrypted.'),
      findsOneWidget,
    );
    expect(
      find.textContaining('not a method of contraception'),
      findsOneWidget,
    );
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('"Skip setup" goes straight to Today', (tester) async {
    await pumpTithi(tester, db);
    await tester.tap(find.byKey(const Key('onboardingSkipAll')));
    await tester.pumpAndSettle();
    expect(find.text('Log your period to begin'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect((await savedSettings(tester)).onboardingDone, isTrue);
  });

  testWidgets('walking through onboarding saves the answers', (tester) async {
    await pumpTithi(tester, db);
    await tester.tap(find.byKey(const Key('onboardingStart')));
    await tester.pumpAndSettle();
    expect(find.text('What should we call you?'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('nameField')), '  Asha ');
    await tester.tap(find.byKey(const Key('onboardingNext')));
    await tester.pumpAndSettle();
    expect(find.text('When did your last period start?'), findsOneWidget);

    await tester.tap(find.byKey(const Key('onboardingDontRemember')));
    await tester.pumpAndSettle();
    expect(find.text('How long is your cycle, usually?'), findsOneWidget);
    // Each tap needs a frame: the stepper reads its value from the last build.
    for (final tooltip in [
      'Increase Cycle length',
      'Increase Cycle length',
      'Decrease Period length',
    ]) {
      await tester.tap(find.byTooltip(tooltip));
      await tester.pump();
    }
    expect(find.text('30 days'), findsOneWidget);
    expect(find.text('4 days'), findsOneWidget);

    await tester.tap(find.byKey(const Key('onboardingNext')));
    await tester.pumpAndSettle();
    expect(find.text('What brings you to Tithi?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('goal_tryingToConceive')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('onboardingFinish')));
    await tester.pumpAndSettle();

    expect(find.text('Log your period to begin'), findsOneWidget);
    expect(find.text('Good morning, Asha'), findsOneWidget);
    final s = await savedSettings(tester);
    expect(s.onboardingDone, isTrue);
    expect(s.averageCycleLength, 30);
    expect(s.averagePeriodLength, 4);
    expect(s.lifeStage, LifeStage.tryingToConceive);
    expect(s.userName, 'Asha');
  });

  testWidgets('Back returns to the previous onboarding page', (tester) async {
    await pumpTithi(tester, db);
    await tester.tap(find.byKey(const Key('onboardingStart')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('onboardingNameSkip')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('onboardingNext')));
    await tester.pumpAndSettle();
    expect(find.text('How long is your cycle, usually?'), findsOneWidget);
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('When did your last period start?'), findsOneWidget);
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('What should we call you?'), findsOneWidget);
  });

  testWidgets('choosing a last-period date creates the first period', (
    tester,
  ) async {
    await pumpTithi(tester, db);
    await tester.tap(find.byKey(const Key('onboardingStart')));
    await tester.pumpAndSettle();
    // Typing a name and then skipping keeps no name.
    await tester.enterText(find.byKey(const Key('nameField')), 'Asha');
    await tester.tap(find.byKey(const Key('onboardingNameSkip')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('onboardingPickDate')));
    await tester.pumpAndSettle();
    // The picker opens on today; pick the 12th.
    await tester.tap(find.text('12'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Saturday, December 12'), findsOneWidget);

    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byKey(const Key('onboardingNext')));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byKey(const Key('onboardingFinish')));
    await tester.pumpAndSettle();

    expect(find.text('Day 4'), findsOneWidget);
    expect(find.text('Menstrual phase'), findsOneWidget);
    final cycles = (await tester.runAsync(
      () => DriftCycleRepository(db).getAll(),
    ))!;
    expect(cycles.single.startDate, testToday.addDays(-3));
    expect(cycles.single.periodEndDate, isNull, reason: 'still ongoing');
    expect((await savedSettings(tester)).userName, isNull);
    expect(find.text('Good morning'), findsOneWidget);
  });

  testWidgets('logging a period takes 3 taps: Log today, flow, Done', (
    tester,
  ) async {
    await seed(tester, db);
    await pumpTithi(tester, db);

    await tester.tap(find.byKey(const Key('logToday'))); // 1
    await tester.pumpAndSettle();
    expect(find.text('Today'), findsWidgets);
    await tester.tap(find.byKey(const Key('flow_medium'))); // 2
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('logDone'))); // 3
    await tester.pumpAndSettle();

    expect(currentLocation(tester), '/today');
    expect(find.text('Day 1'), findsOneWidget);
    expect(find.text('Menstrual phase'), findsOneWidget);
    expect(find.text("Edit today's log"), findsOneWidget);

    // The calendar shows it too.
    await tester.tap(find.byKey(const Key('navCalendar')));
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel('Tuesday, December 15, today, period, has a log'),
      findsOneWidget,
    );
  });

  testWidgets('bottom navigation switches between the three tabs', (
    tester,
  ) async {
    await seed(tester, db);
    await pumpTithi(tester, db);
    await tester.tap(find.byKey(const Key('navCalendar')));
    await tester.pumpAndSettle();
    expect(currentLocation(tester), '/calendar');
    await tester.tap(find.byKey(const Key('navSettings')));
    await tester.pumpAndSettle();
    expect(currentLocation(tester), '/settings');
    await tester.tap(find.byKey(const Key('navToday')));
    await tester.pumpAndSettle();
    expect(currentLocation(tester), '/today');
  });

  testWidgets('a future or malformed log link falls back to Today', (
    tester,
  ) async {
    await seed(tester, db);
    await pumpTithi(tester, db);
    goTo(tester, '/log/2026-12-20');
    await tester.pumpAndSettle();
    expect(currentLocation(tester), '/today');
    goTo(tester, '/log/not-a-date');
    await tester.pumpAndSettle();
    expect(currentLocation(tester), '/today');
  });
}
