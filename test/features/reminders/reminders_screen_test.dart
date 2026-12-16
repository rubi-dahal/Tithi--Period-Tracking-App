import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/widgets/tithi_switch_tile.dart';
import 'package:tithi/features/medications/data/drift_medication_repository.dart';
import 'package:tithi/features/medications/domain/medication.dart';
import 'package:tithi/features/medications/domain/medication_schedule.dart';
import 'package:tithi/features/reminders/data/drift_reminder_repository.dart';
import 'package:tithi/features/reminders/domain/reminder.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = newTestDatabase());
  tearDown(() => closeTestDatabase(db));

  Future<void> openReminders(
    WidgetTester tester, {
    FakeNotificationGateway? notifications,
    LifeStage stage = LifeStage.track,
  }) async {
    await seed(tester, db, periodStarts: regularStarts(), stage: stage);
    await pumpTithi(tester, db, notifications: notifications);
    await tester.tap(find.byKey(const Key('navSettings')));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('openReminders')));
    await tester.tap(find.byKey(const Key('openReminders')));
    await tester.pumpAndSettle();
  }

  Future<List<ReminderSetting>> saved(WidgetTester tester) async =>
      (await tester.runAsync(() => DriftReminderRepository(db).getAll()))!;

  Future<void> toggle(WidgetTester tester, ReminderType type) async {
    await scrollTo(tester, find.byKey(Key('reminder_${type.name}')));
    await tester.tap(find.byKey(Key('reminder_${type.name}')));
    await tester.pumpAndSettle();
  }

  testWidgets('every reminder starts off, and nothing is scheduled', (
    tester,
  ) async {
    final notifications = FakeNotificationGateway();
    await openReminders(tester, notifications: notifications);
    expect(currentLocation(tester), '/settings/reminders');
    for (final type in ReminderType.values) {
      final tile = tester.widget<TithiSwitchTile>(
        find.byKey(Key('reminder_${type.name}')),
      );
      expect(tile.value, isFalse, reason: type.name);
    }
    expect(notifications.scheduled, isEmpty);
    expect(notifications.permissionRequests, 0);
  });

  testWidgets('turning on the period reminder asks permission, saves and '
      'schedules it', (tester) async {
    final notifications = FakeNotificationGateway(granted: false);
    await openReminders(tester, notifications: notifications);
    await toggle(tester, ReminderType.period);

    expect(notifications.permissionRequests, 1);
    expect((await saved(tester)).first.enabled, isTrue);
    final period = notifications.scheduled.single;
    expect(period.type, ReminderType.period);
    expect(period.title, 'Period coming up');
    expect(period.body, 'Your period may start in about 2 days.');
    expect(period.at.hour, 9);

    // Time and lead-day options appear once it is on.
    expect(find.byKey(const Key('reminderTime_period')), findsOneWidget);
    await scrollTo(tester, find.byKey(const Key('lead_period_0')));
    await tester.tap(find.byKey(const Key('lead_period_0')));
    await tester.pumpAndSettle();
    expect((await saved(tester)).first.leadDays, 0);
    expect(notifications.scheduled.single.body, 'Your period may start today.');
  });

  testWidgets('permission refused: the reminder is kept, with a warning', (
    tester,
  ) async {
    final notifications = FakeNotificationGateway(
      granted: false,
      grantOnRequest: false,
    );
    await openReminders(tester, notifications: notifications);
    await toggle(tester, ReminderType.fertileWindow);
    expect(find.byKey(const Key('permissionWarning')), findsOneWidget);
    expect(
      find.textContaining('Notifications are turned off for Tithi'),
      findsOneWidget,
    );
    expect(saved(tester), completion(isNotEmpty));
  });

  testWidgets('product change: interval choices, saved', (tester) async {
    await openReminders(tester);
    await toggle(tester, ReminderType.productChange);
    for (final h in [2, 4, 6, 8]) {
      expect(find.byKey(Key('interval_$h')), findsOneWidget);
    }
    await tester.tap(find.byKey(const Key('interval_4')));
    await tester.pumpAndSettle();
    expect(
      (await saved(tester))
          .firstWhere((r) => r.type == ReminderType.productChange)
          .intervalHours,
      4,
    );
  });

  testWidgets('medications: exact alarms can be allowed when missing', (
    tester,
  ) async {
    final notifications = FakeNotificationGateway(exact: false);
    await tester.runAsync(
      () => DriftMedicationRepository(db).add(
        Medication(
          name: 'Pill',
          kind: MedicationKind.pill,
          schedule: const DailySchedule(time: TimeOfDayValue(21, 0)),
          startDate: testToday.addDays(-5),
        ),
      ),
    );
    await openReminders(tester, notifications: notifications);
    expect(find.byKey(const Key('exactCard')), findsNothing);
    await toggle(tester, ReminderType.medication);
    await scrollTo(tester, find.byKey(const Key('allowExact')));
    await tester.tap(find.byKey(const Key('allowExact')));
    await tester.pumpAndSettle();
    expect(notifications.exactRequests, 1);
    expect(
      notifications.scheduled.where((n) => n.type == ReminderType.medication),
      hasLength(31),
    );
    expect(notifications.scheduled.first.title, 'Time for Pill');
  });

  testWidgets('send a test reminder', (tester) async {
    final notifications = FakeNotificationGateway();
    await openReminders(tester, notifications: notifications);
    await scrollTo(tester, find.byKey(const Key('sendTest')));
    await tester.tap(find.byKey(const Key('sendTest')));
    await tester.pumpAndSettle();
    expect(notifications.shown, [
      ('Test reminder', 'Reminders from Tithi will look like this.'),
    ]);
    expect(find.text('Test reminder sent.'), findsOneWidget);
  });

  testWidgets('not predicting (pregnancy): explains why period reminders '
      'are paused', (tester) async {
    final notifications = FakeNotificationGateway();
    await openReminders(
      tester,
      notifications: notifications,
      stage: LifeStage.pregnancy,
    );
    expect(find.byKey(const Key('notPredicting')), findsOneWidget);
    await toggle(tester, ReminderType.period);
    expect(notifications.scheduled, isEmpty);
  });

  testWidgets('a scheduling failure is shown on the screen', (tester) async {
    final notifications = FakeNotificationGateway()
      ..failWith = StateError('no');
    await openReminders(tester, notifications: notifications);
    await toggle(tester, ReminderType.period);
    await scrollTo(tester, find.byKey(const Key('syncError')));
    expect(find.byKey(const Key('syncError')), findsOneWidget);
  });
}
