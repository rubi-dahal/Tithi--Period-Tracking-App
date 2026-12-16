import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/time/clock.dart';
import 'package:tithi/features/reminders/data/drift_reminder_repository.dart';
import 'package:tithi/features/reminders/domain/reminder.dart';
import 'package:tithi/features/settings/data/drift_settings_repository.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/test_database.dart';

/// A clock the test can move.
class _MovableClock implements Clock {
  _MovableClock(this.moment);

  DateTime moment;

  @override
  DateTime now() => moment;
}

void main() {
  late AppDatabase db;

  setUp(() => db = newTestDatabase());
  tearDown(() => closeTestDatabase(db));

  Future<void> setName(WidgetTester tester, String? name) =>
      tester.runAsync(() async {
        final repo = DriftSettingsRepository(db);
        await repo.save((await repo.get()).copyWith(userName: name));
      });

  String greetingText(WidgetTester tester) => tester
      .widgetList<Text>(
        find.descendant(
          of: find.byKey(const Key('greeting')),
          matching: find.byType(Text),
        ),
      )
      .first
      .data!;

  testWidgets('greets by name, then shows the date', (tester) async {
    await seed(tester, db, periodStarts: regularStarts());
    await setName(tester, 'Asha');
    await pumpTithi(tester, db); // 10:00
    expect(greetingText(tester), 'Good morning, Asha');
    expect(find.text('Tuesday, December 15'), findsOneWidget);
  });

  testWidgets('without a name, greets without one', (tester) async {
    await seed(tester, db);
    await pumpTithi(tester, db, clock: FixedClock(DateTime(2026, 12, 15, 13)));
    expect(greetingText(tester), 'Good afternoon');
  });

  testWidgets('the greeting follows the clock when the app comes back', (
    tester,
  ) async {
    final clock = _MovableClock(DateTime(2026, 12, 15, 10));
    await seed(tester, db);
    await setName(tester, 'Asha');
    await pumpTithi(tester, db, clock: clock);
    expect(greetingText(tester), 'Good morning, Asha');

    clock.moment = DateTime(2026, 12, 15, 18, 30);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(greetingText(tester), 'Good evening, Asha');
  });

  testWidgets('the greeting changes by itself at the boundary while open', (
    tester,
  ) async {
    final clock = _MovableClock(DateTime(2026, 12, 15, 20, 59, 30));
    await seed(tester, db);
    await pumpTithi(tester, db, clock: clock);
    expect(greetingText(tester), 'Good evening');

    clock.moment = DateTime(2026, 12, 15, 21, 0, 1);
    await tester.pump(const Duration(seconds: 31));
    await tester.pumpAndSettle();
    expect(greetingText(tester), 'Good night');
  });

  testWidgets('a name edited in Settings shows on Today', (tester) async {
    await seed(tester, db);
    await pumpTithi(tester, db);
    await tester.tap(find.byKey(const Key('navSettings')));
    await tester.pumpAndSettle();
    expect(find.text('Not set. Tap to add one'), findsOneWidget);

    await tester.tap(find.byKey(const Key('editName')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('nameField')), '  Mira  ');
    await tester.tap(find.byKey(const Key('saveName')));
    await tester.pumpAndSettle();
    expect(find.text('Mira'), findsOneWidget);

    await tester.tap(find.byKey(const Key('navToday')));
    await tester.pumpAndSettle();
    expect(greetingText(tester), 'Good morning, Mira');

    // Removing it goes back to a greeting without a name.
    await tester.tap(find.byKey(const Key('navSettings')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('editName')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('removeName')));
    await tester.pumpAndSettle();
    final saved = await tester.runAsync(
      () => DriftSettingsRepository(db).get(),
    );
    expect(saved!.userName, isNull);
    await tester.tap(find.byKey(const Key('navToday')));
    await tester.pumpAndSettle();
    expect(greetingText(tester), 'Good morning');
  });

  testWidgets('a long Nepali name at twice the text size wraps without '
      'overflow', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    usePhoneScreen(tester, logicalSize: const Size(360, 780));
    await loadAppFonts();
    await seed(tester, db, periodStarts: regularStarts());
    await setName(tester, 'आशा कुमारी श्रेष्ठ राई 🌸 आशा कुमारी श्रेष्ठ');
    await pumpTithi(tester, db, localeCode: 'ne');
    expect(greetingText(tester), startsWith('शुभ प्रभात, आशा'));
    expect(tester.takeException(), isNull);
  });

  for (final discreet in [false, true]) {
    testWidgets('the name never reaches notifications or the widget '
        '(discreet ${discreet ? 'on' : 'off'})', (tester) async {
      final notifications = FakeNotificationGateway();
      final widgets = FakeHomeWidgetGateway(placed: true);
      await seed(tester, db, periodStarts: regularStarts());
      await tester.runAsync(() async {
        final reminders = DriftReminderRepository(db);
        for (final t in ReminderType.values) {
          await reminders.save(
            ReminderSetting.defaults(t).copyWith(enabled: true),
          );
        }
        final repo = DriftSettingsRepository(db);
        await repo.save(
          (await repo.get()).copyWith(userName: 'Asha', discreetMode: discreet),
        );
      });
      await pumpTithi(
        tester,
        db,
        notifications: notifications,
        widgets: widgets,
      );
      await tester.pumpAndSettle();

      expect(notifications.scheduled, isNotEmpty);
      for (final n in notifications.scheduled) {
        expect(n.title, isNot(contains('Asha')));
        expect(n.body, isNot(contains('Asha')));
      }
      expect(widgets.stored, isNotNull);
      expect(widgets.stored, isNot(contains('Asha')));
      expect(widgets.published.join(), isNot(contains('Asha')));
    });
  }
}
