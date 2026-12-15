import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/time/clock.dart';
import 'package:tithi/core/time/local_date.dart';

void main() {
  group('LocalDate', () {
    test('epoch day 0 is 1970-01-01', () {
      expect(LocalDate(1970, 1, 1).epochDay, 0);
      expect(const LocalDate.fromEpochDay(0).toIso(), '1970-01-01');
    });

    test('round-trips year, month and day', () {
      final d = LocalDate(2026, 12, 15);
      expect((d.year, d.month, d.day), (2026, 12, 15));
      expect(LocalDate.fromEpochDay(d.epochDay), d);
    });

    test('handles leap days and month ends', () {
      expect(LocalDate(2024, 2, 28).addDays(1).toIso(), '2024-02-29');
      expect(LocalDate(2023, 2, 28).addDays(1).toIso(), '2023-03-01');
      expect(LocalDate(2026, 12, 31).addDays(1).toIso(), '2027-01-01');
    });

    test('daysUntil is signed', () {
      final a = LocalDate(2026, 1, 1);
      final b = LocalDate(2026, 1, 29);
      expect(a.daysUntil(b), 28);
      expect(b.daysUntil(a), -28);
    });

    test('is not shifted by daylight-saving changes', () {
      // 2026-03-08 is a DST change in the US; days must still be exact.
      final before = LocalDate(2026, 3, 7);
      expect(before.addDays(2).toIso(), '2026-03-09');
      expect(before.daysUntil(LocalDate(2026, 3, 9)), 2);
    });

    test('fromDateTime ignores the time of day', () {
      expect(
        LocalDate.fromDateTime(DateTime(2026, 5, 1, 23, 59)),
        LocalDate(2026, 5, 1),
      );
      expect(
        LocalDate.fromDateTime(DateTime(2026, 5, 1)),
        LocalDate(2026, 5, 1),
      );
    });

    test('parse accepts ISO dates and rejects bad input', () {
      expect(LocalDate.parse('2026-02-03'), LocalDate(2026, 2, 3));
      expect(() => LocalDate.parse('2026-2-3'), throwsFormatException);
      expect(() => LocalDate.parse('2026-02-30'), throwsFormatException);
      expect(() => LocalDate.parse('hello'), throwsFormatException);
    });

    test('comparison helpers', () {
      final a = LocalDate(2026, 1, 1);
      final b = LocalDate(2026, 1, 2);
      expect(a.isBefore(b), isTrue);
      expect(b.isAfter(a), isTrue);
      expect(a.compareTo(b), lessThan(0));
      expect(a.isWithin(a, b), isTrue);
      expect(b.isWithin(a, a), isFalse);
      expect([b, a]..sort(), [a, b]);
    });

    test('weekday is ISO', () {
      expect(LocalDate(2026, 12, 14).weekday, DateTime.monday);
      expect(LocalDate(2026, 12, 20).weekday, DateTime.sunday);
    });

    test('equal dates have equal hash codes', () {
      expect(LocalDate(2026, 1, 1).hashCode, LocalDate(2026, 1, 1).hashCode);
      expect(LocalDate(2026, 1, 1).toString(), '2026-01-01');
    });
  });

  group('Clock', () {
    test('FixedClock gives a fixed today', () {
      final clock = FixedClock(DateTime(2026, 12, 15, 8));
      expect(clock.today(), LocalDate(2026, 12, 15));
    });

    test('SystemClock is close to now', () {
      final diff = const SystemClock().now().difference(DateTime.now());
      expect(diff.inSeconds.abs(), lessThan(2));
    });
  });
}
