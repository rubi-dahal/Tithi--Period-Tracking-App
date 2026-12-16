import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/data_import/domain/date_formats.dart';

void main() {
  final april3 = LocalDate(2025, 4, 3);

  group('parse', () {
    test('year first, with any separator or a time after it', () {
      for (final v in [
        '2025-04-03',
        '2025/4/3',
        '2025.04.03',
        '2025-04-03T08:30:00Z',
        '2025-04-03 08:30',
      ]) {
        expect(DateFormats.parse(v, DateLayout.yearFirst), april3, reason: v);
      }
    });

    test('day first and month first read the same digits differently', () {
      expect(DateFormats.parse('03/04/2025', DateLayout.dayFirst), april3);
      expect(
        DateFormats.parse('03/04/2025', DateLayout.monthFirst),
        LocalDate(2025, 3, 4),
      );
      expect(DateFormats.parse('3-4-2025', DateLayout.dayFirst), april3);
      expect(DateFormats.parse('03.04.2025', DateLayout.dayFirst), april3);
    });

    test('English month names', () {
      for (final v in [
        '3 Apr 2025',
        '3rd April 2025',
        '03-Apr-2025',
        'Apr 3, 2025',
        'April 3 2025',
        'apr. 3, 2025',
        'Sept 3, 2025',
      ]) {
        final want = v.startsWith('Sept') ? LocalDate(2025, 9, 3) : april3;
        expect(DateFormats.parse(v, DateLayout.named), want, reason: v);
      }
    });

    test('impossible dates, two-digit years and junk are rejected', () {
      for (final (v, layout) in [
        ('2025-02-30', DateLayout.yearFirst),
        ('2025-13-01', DateLayout.yearFirst),
        ('31/04/2025', DateLayout.dayFirst),
        ('29/02/2025', DateLayout.dayFirst),
        ('13/13/2025', DateLayout.monthFirst),
        ('03/04/25', DateLayout.dayFirst),
        ('Smarch 3, 2025', DateLayout.named),
        ('yesterday', DateLayout.yearFirst),
        ('', DateLayout.yearFirst),
        ('0001-01-01', DateLayout.yearFirst),
      ]) {
        expect(DateFormats.parse(v, layout), isNull, reason: v);
      }
      expect(
        DateFormats.parse('29/02/2024', DateLayout.dayFirst),
        LocalDate(2024, 2, 29),
      );
    });
  });

  group('detect', () {
    test('ISO dates: one clear answer', () {
      final d = DateFormats.detect(['2025-01-03', '2025-02-01', '']);
      expect(d.best, DateLayout.yearFirst);
      expect(d.ambiguous, isFalse);
    });

    test('a day over 12 settles day first', () {
      final d = DateFormats.detect(['03/04/2025', '25/04/2025']);
      expect(d.best, DateLayout.dayFirst);
      expect(d.ambiguous, isFalse);
    });

    test('a day over 12 in the second place settles month first', () {
      final d = DateFormats.detect(['04/03/2025', '04/25/2025']);
      expect(d.best, DateLayout.monthFirst);
    });

    test('only small numbers: ambiguous, the user must choose', () {
      final d = DateFormats.detect(['03/04/2025', '01/02/2025']);
      expect(d.ambiguous, isTrue);
      expect(d.best, isNull);
      expect(
        d.candidates,
        containsAll([DateLayout.dayFirst, DateLayout.monthFirst]),
      );
    });

    test('mostly one format with a bad row: the format that reads most', () {
      final d = DateFormats.detect(['2025-01-03', '2025-02-01', 'oops']);
      expect(d.best, DateLayout.yearFirst);
    });

    test('nothing readable', () {
      final d = DateFormats.detect(['soon', 'later', '']);
      expect(d.candidates, isEmpty);
      expect(d.best, isNull);
      expect(d.ambiguous, isFalse);
    });
  });
}
