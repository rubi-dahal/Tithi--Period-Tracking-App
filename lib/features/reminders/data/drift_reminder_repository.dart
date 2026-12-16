import 'package:drift/drift.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/features/medications/domain/medication_schedule.dart';
import 'package:tithi/features/reminders/domain/reminder.dart';

class DriftReminderRepository implements ReminderRepository {
  DriftReminderRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<ReminderSetting>> watchAll() =>
      _db.select(_db.reminders).watch().map(_complete);

  @override
  Future<List<ReminderSetting>> getAll() async =>
      _complete(await _db.select(_db.reminders).get());

  /// One setting per type, in enum order. A missing row (never expected:
  /// rows are seeded with the database) reads as the defaults.
  List<ReminderSetting> _complete(List<ReminderRow> rows) {
    final byType = {for (final r in rows) r.type: r};
    return [
      for (final type in ReminderType.values)
        if (byType[type] case final row?)
          _toDomain(row)
        else
          ReminderSetting.defaults(type),
    ];
  }

  @override
  Future<void> save(ReminderSetting setting) async {
    setting.validate();
    await _db
        .into(_db.reminders)
        .insert(
          RemindersCompanion.insert(
            type: setting.type,
            enabled: Value(setting.enabled),
            minuteOfDay: Value(setting.time.hour * 60 + setting.time.minute),
            leadDays: Value(setting.leadDays),
            intervalHours: Value(setting.intervalHours),
          ),
          onConflict: DoUpdate(
            (_) => RemindersCompanion(
              enabled: Value(setting.enabled),
              minuteOfDay: Value(setting.time.hour * 60 + setting.time.minute),
              leadDays: Value(setting.leadDays),
              intervalHours: Value(setting.intervalHours),
            ),
            target: [_db.reminders.type],
          ),
        );
  }

  ReminderSetting _toDomain(ReminderRow row) => ReminderSetting(
    type: row.type,
    enabled: row.enabled,
    time: TimeOfDayValue(row.minuteOfDay ~/ 60, row.minuteOfDay % 60),
    leadDays: row.leadDays,
    intervalHours: row.intervalHours,
  );
}
