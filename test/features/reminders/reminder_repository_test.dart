import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/features/medications/domain/medication_schedule.dart';
import 'package:tithi/features/reminders/data/drift_reminder_repository.dart';
import 'package:tithi/features/reminders/domain/reminder.dart';

import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late DriftReminderRepository repo;

  setUp(() {
    db = newTestDatabase();
    repo = DriftReminderRepository(db);
  });
  tearDown(() => closeTestDatabase(db));

  test(
    'a new database has one switched-off row per type, with defaults',
    () async {
      final all = await repo.getAll();
      expect(all, [
        for (final t in ReminderType.values) ReminderSetting.defaults(t),
      ]);
      expect(all.every((r) => !r.enabled), isTrue);
      expect(all.first.leadDays, 2, reason: 'period: 2 days before');
      expect(all[1].leadDays, 1, reason: 'fertile window: 1 day before');
      expect(all.last.intervalHours, 6, reason: 'product change: 6 hours');
    },
  );

  test('save updates the row for its type in place', () async {
    final changed = ReminderSetting.defaults(
      ReminderType.period,
    ).copyWith(enabled: true, time: const TimeOfDayValue(7, 45), leadDays: 3);
    await repo.save(changed);
    final all = await repo.getAll();
    expect(all.first, changed);
    expect(
      await db.select(db.reminders).get(),
      hasLength(ReminderType.values.length),
    );
  });

  test('watchAll emits after a change', () async {
    final stream = repo.watchAll();
    expect(await stream.first, hasLength(ReminderType.values.length));
    await repo.save(
      ReminderSetting.defaults(ReminderType.productChange)
          .copyWith(enabled: true, intervalHours: 4),
    );
    final latest = await repo.watchAll().first;
    final product = latest.firstWhere(
      (r) => r.type == ReminderType.productChange,
    );
    expect(product.enabled, isTrue);
    expect(product.intervalHours, 4);
  });

  test('a missing row reads as the defaults', () async {
    await db.delete(db.reminders).go();
    expect(await repo.getAll(), [
      for (final t in ReminderType.values) ReminderSetting.defaults(t),
    ]);
  });

  test('invalid values are refused before they reach the database', () async {
    await expectLater(
      repo.save(
        ReminderSetting.defaults(ReminderType.period).copyWith(leadDays: 30),
      ),
      throwsArgumentError,
    );
  });

  test('the database itself refuses out-of-range values', () async {
    await expectLater(
      db
          .into(db.reminders)
          .insertOnConflictUpdate(
            RemindersCompanion.insert(
              type: ReminderType.period,
              minuteOfDay: const Value(24 * 60),
            ),
          ),
      throwsA(isA<Exception>()),
    );
  });
}
