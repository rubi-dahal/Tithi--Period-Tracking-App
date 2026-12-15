import 'dart:convert';

import 'package:meta/meta.dart';
import 'package:tithi/core/time/local_date.dart';

/// A time of day, minute precision.
@immutable
class TimeOfDayValue {
  const TimeOfDayValue(this.hour, this.minute)
    : assert(hour >= 0 && hour < 24, 'hour 0-23'),
      assert(minute >= 0 && minute < 60, 'minute 0-59');

  factory TimeOfDayValue.parse(String hhmm) {
    final parts = hhmm.split(':');
    if (parts.length != 2) throw FormatException('Expected HH:MM', hhmm);
    final h = int.parse(parts[0]);
    final m = int.parse(parts[1]);
    if (h < 0 || h > 23 || m < 0 || m > 59) {
      throw FormatException('Time out of range', hhmm);
    }
    return TimeOfDayValue(h, m);
  }

  final int hour;
  final int minute;

  String format() =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  @override
  bool operator ==(Object other) =>
      other is TimeOfDayValue && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);

  @override
  String toString() => format();
}

/// When a medication is due. Covers the common birth-control patterns:
/// daily pill, 21/7 pack, weekly patch, monthly ring, 12-week injection.
@immutable
sealed class MedicationSchedule {
  const MedicationSchedule();

  /// Decodes a schedule stored by [toJson].
  factory MedicationSchedule.fromJson(String source) {
    final map = jsonDecode(source) as Map<String, dynamic>;
    final type = map['type'] as String?;
    TimeOfDayValue? time() {
      final t = map['time'] as String?;
      return t == null ? null : TimeOfDayValue.parse(t);
    }

    return switch (type) {
      'daily' => DailySchedule(time: time()!),
      'cyclic' => CyclicSchedule(
        activeDays: map['activeDays'] as int,
        breakDays: map['breakDays'] as int,
        time: time()!,
      ),
      'everyNDays' => EveryNDaysSchedule(
        intervalDays: map['intervalDays'] as int,
        time: time()!,
      ),
      'asNeeded' => const AsNeededSchedule(),
      _ => throw FormatException('Unknown schedule type', type),
    };
  }

  String toJson();

  /// Whether a dose is due on [date] for a medication started on [start].
  bool isDueOn(LocalDate date, LocalDate start);

  /// Reminder time, or null for [AsNeededSchedule].
  TimeOfDayValue? get reminderTime;
}

/// Every day.
final class DailySchedule extends MedicationSchedule {
  const DailySchedule({required this.time});

  final TimeOfDayValue time;

  @override
  TimeOfDayValue get reminderTime => time;

  @override
  bool isDueOn(LocalDate date, LocalDate start) => !date.isBefore(start);

  @override
  String toJson() => jsonEncode({'type': 'daily', 'time': time.format()});

  @override
  bool operator ==(Object other) =>
      other is DailySchedule && other.time == time;

  @override
  int get hashCode => time.hashCode;
}

/// A repeating pack: [activeDays] on, then [breakDays] off (e.g. 21/7 pill,
/// or a ring: 21 in / 7 out).
final class CyclicSchedule extends MedicationSchedule {
  CyclicSchedule({
    required this.activeDays,
    required this.breakDays,
    required this.time,
  }) {
    if (activeDays < 1 || activeDays > 365) {
      throw ArgumentError.value(activeDays, 'activeDays', '1-365');
    }
    if (breakDays < 0 || breakDays > 365) {
      throw ArgumentError.value(breakDays, 'breakDays', '0-365');
    }
  }

  final int activeDays;
  final int breakDays;
  final TimeOfDayValue time;

  @override
  TimeOfDayValue get reminderTime => time;

  @override
  bool isDueOn(LocalDate date, LocalDate start) {
    if (date.isBefore(start)) return false;
    final dayInPack = start.daysUntil(date) % (activeDays + breakDays);
    return dayInPack < activeDays;
  }

  @override
  String toJson() => jsonEncode({
    'type': 'cyclic',
    'activeDays': activeDays,
    'breakDays': breakDays,
    'time': time.format(),
  });

  @override
  bool operator ==(Object other) =>
      other is CyclicSchedule &&
      other.activeDays == activeDays &&
      other.breakDays == breakDays &&
      other.time == time;

  @override
  int get hashCode => Object.hash(activeDays, breakDays, time);
}

/// Once every [intervalDays] days (weekly patch = 7, injection = 84).
final class EveryNDaysSchedule extends MedicationSchedule {
  EveryNDaysSchedule({required this.intervalDays, required this.time}) {
    if (intervalDays < 1 || intervalDays > 366) {
      throw ArgumentError.value(intervalDays, 'intervalDays', '1-366');
    }
  }

  final int intervalDays;
  final TimeOfDayValue time;

  @override
  TimeOfDayValue get reminderTime => time;

  @override
  bool isDueOn(LocalDate date, LocalDate start) =>
      !date.isBefore(start) && start.daysUntil(date) % intervalDays == 0;

  @override
  String toJson() => jsonEncode({
    'type': 'everyNDays',
    'intervalDays': intervalDays,
    'time': time.format(),
  });

  @override
  bool operator ==(Object other) =>
      other is EveryNDaysSchedule &&
      other.intervalDays == intervalDays &&
      other.time == time;

  @override
  int get hashCode => Object.hash(intervalDays, time);
}

/// No fixed schedule and no reminder.
final class AsNeededSchedule extends MedicationSchedule {
  const AsNeededSchedule();

  @override
  TimeOfDayValue? get reminderTime => null;

  @override
  bool isDueOn(LocalDate date, LocalDate start) => false;

  @override
  String toJson() => jsonEncode({'type': 'asNeeded'});

  @override
  bool operator ==(Object other) => other is AsNeededSchedule;

  @override
  int get hashCode => (AsNeededSchedule).hashCode;
}
