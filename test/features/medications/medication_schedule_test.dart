import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/medications/domain/medication_schedule.dart';

void main() {
  final start = LocalDate(2026, 1, 1);
  const time = TimeOfDayValue(21, 30);

  group('JSON round-trip', () {
    final schedules = <String, MedicationSchedule>{
      'daily': const DailySchedule(time: time),
      'cyclic 21/7': CyclicSchedule(activeDays: 21, breakDays: 7, time: time),
      'every 84 days': EveryNDaysSchedule(intervalDays: 84, time: time),
      'as needed': const AsNeededSchedule(),
    };
    for (final MapEntry(key: name, value: s) in schedules.entries) {
      test(name, () {
        expect(MedicationSchedule.fromJson(s.toJson()), s);
      });
    }

    test('unknown type is a format error', () {
      expect(
        () => MedicationSchedule.fromJson('{"type":"weird"}'),
        throwsFormatException,
      );
    });
  });

  test('daily is due every day from the start', () {
    const s = DailySchedule(time: time);
    expect(s.isDueOn(start.addDays(-1), start), isFalse);
    expect(s.isDueOn(start, start), isTrue);
    expect(s.isDueOn(start.addDays(400), start), isTrue);
    expect(s.reminderTime, time);
  });

  test('21/7 pack: due days 0-20, break days 21-27, repeats', () {
    final s = CyclicSchedule(activeDays: 21, breakDays: 7, time: time);
    expect(s.isDueOn(start, start), isTrue);
    expect(s.isDueOn(start.addDays(20), start), isTrue);
    expect(s.isDueOn(start.addDays(21), start), isFalse);
    expect(s.isDueOn(start.addDays(27), start), isFalse);
    expect(s.isDueOn(start.addDays(28), start), isTrue);
    expect(s.isDueOn(start.addDays(-1), start), isFalse);
  });

  test('every-N-days (weekly patch)', () {
    final s = EveryNDaysSchedule(intervalDays: 7, time: time);
    expect(s.isDueOn(start, start), isTrue);
    expect(s.isDueOn(start.addDays(3), start), isFalse);
    expect(s.isDueOn(start.addDays(14), start), isTrue);
    expect(s.isDueOn(start.addDays(-7), start), isFalse);
  });

  test('as-needed is never due and has no reminder', () {
    const s = AsNeededSchedule();
    expect(s.isDueOn(start, start), isFalse);
    expect(s.reminderTime, isNull);
  });

  test('invalid schedule values are rejected', () {
    expect(
      () => CyclicSchedule(activeDays: 0, breakDays: 7, time: time),
      throwsArgumentError,
    );
    expect(
      () => CyclicSchedule(activeDays: 21, breakDays: -1, time: time),
      throwsArgumentError,
    );
    expect(
      () => EveryNDaysSchedule(intervalDays: 0, time: time),
      throwsArgumentError,
    );
  });

  test('TimeOfDayValue parse and format', () {
    expect(TimeOfDayValue.parse('07:05').format(), '07:05');
    expect(() => TimeOfDayValue.parse('24:00'), throwsFormatException);
    expect(() => TimeOfDayValue.parse('7'), throwsFormatException);
  });
}
