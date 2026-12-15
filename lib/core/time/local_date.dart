import 'package:meta/meta.dart';

/// A calendar date with no time and no timezone.
///
/// Tithi stores every log by calendar day, so a timezone or daylight-saving
/// change can never move a period by a day. Internally a date is the number
/// of days since 1970-01-01 (the "epoch day"), which is also how it is stored
/// in the database.
@immutable
class LocalDate implements Comparable<LocalDate> {
  /// Creates a date from year, month and day. Out-of-range values roll over
  /// the same way [DateTime] does (e.g. month 13 is January next year).
  factory LocalDate(int year, int month, int day) =>
      LocalDate.fromEpochDay(_epochDayOf(DateTime.utc(year, month, day)));

  /// Creates a date from its day number since 1970-01-01.
  const LocalDate.fromEpochDay(this.epochDay);

  /// Takes the calendar fields of [dateTime] as they are (local or UTC),
  /// ignoring the time of day.
  factory LocalDate.fromDateTime(DateTime dateTime) =>
      LocalDate(dateTime.year, dateTime.month, dateTime.day);

  /// Parses an ISO date such as `2026-12-15`.
  factory LocalDate.parse(String iso) {
    final match = _isoPattern.firstMatch(iso.trim());
    if (match == null) {
      throw FormatException('Expected a date like 2026-12-15', iso);
    }
    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    final date = LocalDate(year, month, day);
    if (date.year != year || date.month != month || date.day != day) {
      throw FormatException('Not a real calendar date', iso);
    }
    return date;
  }

  static final RegExp _isoPattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');
  static final DateTime _epoch = DateTime.utc(1970);

  static int _epochDayOf(DateTime utcMidnight) =>
      utcMidnight.difference(_epoch).inDays;

  /// Days since 1970-01-01.
  final int epochDay;

  DateTime get _utc => _epoch.add(Duration(days: epochDay));

  int get year => _utc.year;
  int get month => _utc.month;
  int get day => _utc.day;

  /// ISO weekday: Monday = 1 … Sunday = 7.
  int get weekday => _utc.weekday;

  /// Midnight UTC of this date. Use for formatting, not for storage.
  DateTime toDateTimeUtc() => _utc;

  LocalDate addDays(int days) => LocalDate.fromEpochDay(epochDay + days);

  /// Signed number of days from this date to [other].
  int daysUntil(LocalDate other) => other.epochDay - epochDay;

  bool isBefore(LocalDate other) => epochDay < other.epochDay;
  bool isAfter(LocalDate other) => epochDay > other.epochDay;

  /// Whether this date lies between [start] and [end], both included.
  bool isWithin(LocalDate start, LocalDate end) =>
      epochDay >= start.epochDay && epochDay <= end.epochDay;

  @override
  int compareTo(LocalDate other) => epochDay.compareTo(other.epochDay);

  @override
  bool operator ==(Object other) =>
      other is LocalDate && other.epochDay == epochDay;

  @override
  int get hashCode => epochDay.hashCode;

  /// ISO format, e.g. `2026-12-15`.
  String toIso() {
    final y = year.toString().padLeft(4, '0');
    final m = month.toString().padLeft(2, '0');
    final d = day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  String toString() => toIso();
}
