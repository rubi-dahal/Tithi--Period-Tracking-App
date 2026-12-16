import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/features/reminders/data/drift_reminder_repository.dart';
import 'package:tithi/features/reminders/domain/reminder.dart';
import 'package:tithi/features/settings/data/drift_settings_repository.dart';

import '../helpers/app_harness.dart';
import '../helpers/test_database.dart';

/// Reminders and the home-screen widget are kept in step with the data by
/// the app itself: these tests change data through the UI or the database
/// and check what reached the (fake) platform.
void main() {
  late AppDatabase db;

  setUp(() => db = newTestDatabase());
  tearDown(() => closeTestDatabase(db));

  Future<void> enableAll(WidgetTester tester) => tester.runAsync(() async {
    final repo = DriftReminderRepository(db);
    for (final t in ReminderType.values) {
      await repo.save(ReminderSetting.defaults(t).copyWith(enabled: true));
    }
  });

  Future<void> setDiscreet(WidgetTester tester, bool on) =>
      tester.runAsync(() async {
        final repo = DriftSettingsRepository(db);
        await repo.save((await repo.get()).copyWith(discreetMode: on));
      });

  testWidgets('the widget gets today\'s cycle day; discreet mode removes '
      'every cycle word', (tester) async {
    final widgets = FakeHomeWidgetGateway(placed: true);
    await seed(tester, db, periodStarts: regularStarts());
    await pumpTithi(tester, db, widgets: widgets);
    await tester.pumpAndSettle();
    expect(widgets.stored, contains('Cycle day 11'));
    expect(widgets.stored, contains('Follicular phase'));

    // Through the Settings switch, as a user would.
    await tester.tap(find.byKey(const Key('navSettings')));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('discreetMode')));
    await tester.tap(find.byKey(const Key('discreetMode')));
    await tester.pumpAndSettle();

    final stored = widgets.stored!.toLowerCase();
    expect(stored, contains('day 11'));
    for (final word in ['cycle', 'period', 'follicular', 'luteal', 'phase']) {
      expect(stored, isNot(contains(word)), reason: word);
    }
  });

  testWidgets('no widget placed: nothing about the cycle is stored', (
    tester,
  ) async {
    final widgets = FakeHomeWidgetGateway();
    await seed(tester, db, periodStarts: regularStarts());
    await pumpTithi(tester, db, widgets: widgets);
    await tester.pumpAndSettle();
    expect(widgets.stored, isNull);
    expect(widgets.published, isEmpty);
  });

  testWidgets('a widget placed while Tithi was in the background is filled '
      'when it comes back', (tester) async {
    final widgets = FakeHomeWidgetGateway();
    await seed(tester, db, periodStarts: regularStarts());
    await pumpTithi(tester, db, widgets: widgets);
    await tester.pumpAndSettle();
    widgets.placed = true;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(widgets.stored, contains('Cycle day 11'));
  });

  testWidgets('logging a new period updates both the widget and reminders', (
    tester,
  ) async {
    final widgets = FakeHomeWidgetGateway(placed: true);
    final notifications = FakeNotificationGateway();
    await enableAll(tester);
    await seed(
      tester,
      db,
      periodStarts: [
        // Regular 28-day cycles; today is day 25, so the next period is
        // due in a few days.
        for (var i = 3; i >= 0; i--) testToday.addDays(-24 - 28 * i),
      ],
    );
    await pumpTithi(tester, db, widgets: widgets, notifications: notifications);
    await tester.pumpAndSettle();
    final before = notifications.scheduled
        .where((n) => n.type == ReminderType.period)
        .single
        .at;

    // The period comes a few days early, today.
    goTo(tester, '/log/${testToday.toIso()}');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('flow_medium')));
    await tester.pumpAndSettle();

    expect(widgets.stored, contains('Period · day 1'));
    final after = notifications.scheduled
        .where((n) => n.type == ReminderType.period)
        .single
        .at;
    expect(after.isAfter(before), isTrue);
  });

  testWidgets('discreet mode makes every scheduled notification neutral', (
    tester,
  ) async {
    final notifications = FakeNotificationGateway();
    await enableAll(tester);
    await seed(tester, db, periodStarts: regularStarts());
    await pumpTithi(tester, db, notifications: notifications);
    await tester.pumpAndSettle();
    expect(
      notifications.scheduled.map((n) => n.title),
      contains('Period coming up'),
    );

    await setDiscreet(tester, true);
    await tester.pumpAndSettle();
    expect(notifications.scheduled, isNotEmpty);
    for (final n in notifications.scheduled) {
      expect((n.title, n.body), ('Tithi', 'You have a reminder.'));
    }
  });

  testWidgets('a new time zone found on return reschedules everything', (
    tester,
  ) async {
    final notifications = FakeNotificationGateway();
    await enableAll(tester);
    await seed(tester, db, periodStarts: regularStarts());
    await pumpTithi(tester, db, notifications: notifications);
    await tester.pumpAndSettle();
    final count = notifications.replacements.length;

    // Back with the same zone: nothing to redo.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(notifications.replacements, hasLength(count));

    notifications.timeZone = 'America/New_York';
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(notifications.replacements, hasLength(count + 1));
    expect(notifications.scheduled, notifications.replacements[count - 1]);
  });
}
