import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = newTestDatabase());
  tearDown(() => closeTestDatabase(db));

  testWidgets('with nothing logged, invites the first log', (tester) async {
    await seed(tester, db);
    await pumpTithi(tester, db);
    expect(find.text('Tuesday, December 15'), findsOneWidget);
    expect(find.text('Welcome to Tithi'), findsOneWidget);
    expect(find.byKey(const Key('todayAddPeriod')), findsOneWidget);
    expect(find.byKey(const Key('logToday')), findsOneWidget);
    expect(find.text('Log today'), findsOneWidget);
    expect(find.byKey(const Key('nextPeriodCard')), findsNothing);
  });

  testWidgets('with regular cycles, shows day, phase, range, confidence, '
      'fertile window and tips', (tester) async {
    await seed(tester, db, periodStarts: regularStarts());
    await pumpTithi(tester, db);

    expect(find.text('Day 11'), findsOneWidget);
    expect(find.text('Follicular phase'), findsOneWidget);
    expect(find.byKey(const Key('nextPeriodCard')), findsOneWidget);
    expect(find.textContaining('Likely'), findsOneWidget);
    expect(find.text('In about 18 days'), findsOneWidget);
    expect(find.text('Medium confidence'), findsOneWidget);
    expect(find.text('Based on your last 3 cycles.'), findsOneWidget);

    await tester.scrollUntilVisible(find.byKey(const Key('fertileCard')), 200);
    expect(
      find.text('An estimate only. Not a method of contraception.'),
      findsOneWidget,
    );
    // Nothing logged today: the Today card's next step is to log.
    expect(find.byKey(const Key('todayLog')), findsOneWidget);
  });

  testWidgets('the moon carries a screen-reader description', (tester) async {
    await seed(tester, db, periodStarts: regularStarts());
    await pumpTithi(tester, db);
    expect(
      find.bySemanticsLabel('Cycle day 11, Follicular phase'),
      findsOneWidget,
    );
  });

  testWidgets('one cycle logged: cold-start explanation', (tester) async {
    await seed(tester, db, periodStarts: [testToday.addDays(-3)]);
    await pumpTithi(tester, db);
    expect(find.text('Day 4'), findsOneWidget);
    expect(find.text('Menstrual phase'), findsOneWidget);
    expect(
      find.textContaining('Predictions get more personal'),
      findsOneWidget,
    );
    expect(find.text('Low confidence'), findsOneWidget);
  });

  testWidgets('a late period gets a gentle note, never a diagnosis', (
    tester,
  ) async {
    await seed(
      tester,
      db,
      periodStarts: [
        for (var i = 3; i >= 0; i--) testToday.addDays(-40 - 28 * i),
      ],
    );
    await pumpTithi(tester, db);
    // 40 days after the last start: "Is your period here?" with the calm
    // info card (12 days past the expected date).
    expect(find.byKey(const Key('lateCard')), findsOneWidget);
    expect(find.text('Is your period here?'), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const Key('lateInfo')), 200);
    expect(find.textContaining('This is not a diagnosis.'), findsOneWidget);
  });

  testWidgets('pregnancy pauses predictions', (tester) async {
    await seed(
      tester,
      db,
      stage: LifeStage.pregnancy,
      periodStarts: regularStarts(),
    );
    await pumpTithi(tester, db);
    expect(find.text('Predictions are paused'), findsOneWidget);
    expect(find.byKey(const Key('nextPeriodCard')), findsNothing);
    expect(find.byKey(const Key('fertileCard')), findsNothing);
  });

  testWidgets('menopause mode does not predict', (tester) async {
    await seed(
      tester,
      db,
      stage: LifeStage.menopause,
      periodStarts: regularStarts(),
    );
    await pumpTithi(tester, db);
    expect(find.text('Menopause mode'), findsOneWidget);
    expect(find.byKey(const Key('nextPeriodCard')), findsNothing);
  });

  testWidgets('renders in dark mode', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await seed(tester, db, periodStarts: regularStarts());
    await pumpTithi(tester, db);
    final context = tester.element(find.byKey(const Key('nextPeriodCard')));
    expect(Theme.of(context).brightness, Brightness.dark);
  });
}
