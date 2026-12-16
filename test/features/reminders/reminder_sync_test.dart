import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/features/reminders/domain/reminder.dart';
import 'package:tithi/features/reminders/domain/reminder_planner.dart';
import 'package:tithi/features/reminders/reminder_sync.dart';

import '../../helpers/fake_platform.dart';

void main() {
  PlannedNotification n(int id, {int hour = 9}) => PlannedNotification(
    id: id,
    type: ReminderType.medication,
    at: DateTime(2026, 12, 16, hour),
    title: 'Time for Pill',
    body: 'Open Tithi to mark it taken.',
  );

  test('schedules a plan once; an equal plan is not rescheduled', () async {
    final gateway = FakeNotificationGateway();
    final sync = ReminderSync(gateway);
    await sync.apply([n(100)]);
    await sync.apply([n(100)]);
    expect(gateway.replacements, [
      [n(100)],
    ]);
    expect(gateway.initializeCalls, 1);
  });

  test(
    'a changed plan replaces the old one, including an empty plan',
    () async {
      final gateway = FakeNotificationGateway();
      final sync = ReminderSync(gateway);
      await sync.apply([n(100)]);
      await sync.apply([n(100), n(101, hour: 10)]);
      await sync.apply(const []);
      expect(gateway.replacements, [
        [n(100)],
        [n(100), n(101, hour: 10)],
        <PlannedNotification>[],
      ]);
    },
  );

  test('back in the foreground: same zone, nothing to do', () async {
    final gateway = FakeNotificationGateway();
    final sync = ReminderSync(gateway);
    await sync.apply([n(100)]);
    await sync.refresh([n(100)]);
    expect(gateway.replacements, hasLength(1));
    expect(gateway.initializeCalls, 2, reason: 'the zone is read again');
  });

  test(
    'a new time zone reschedules the same plan (wall-clock times)',
    () async {
      final gateway = FakeNotificationGateway();
      final sync = ReminderSync(gateway);
      await sync.apply([n(100)]);
      gateway.timeZone = 'Europe/London';
      await sync.refresh([n(100)]);
      expect(gateway.replacements, [
        [n(100)],
        [n(100)],
      ]);
    },
  );

  test('calls run one at a time, in order', () async {
    final gateway = FakeNotificationGateway();
    final sync = ReminderSync(gateway);
    final a = sync.apply([n(100)]);
    final b = sync.apply([n(101)]);
    final c = sync.apply([n(102)]);
    await Future.wait([a, b, c]);
    expect(gateway.replacements.map((l) => l.single.id), [100, 101, 102]);
  });

  test('a failure is reported, then retried and cleared', () async {
    final gateway = FakeNotificationGateway()..failWith = StateError('boom');
    final errors = <Object?>[];
    final sync = ReminderSync(gateway, onError: errors.add);
    await sync.apply([n(100)]);
    expect(errors.single, isA<StateError>());
    expect(gateway.replacements, isEmpty);

    gateway.failWith = null;
    // The same plan is tried again: the failed one never counted as done.
    await sync.apply([n(100)]);
    expect(gateway.replacements, [
      [n(100)],
    ]);
    expect(errors.last, isNull);
  });
}
