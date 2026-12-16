import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/features/home/domain/greeting.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

void main() {
  DateTime at(int h, int m, [int s = 0]) => DateTime(2026, 12, 15, h, m, s);

  group('part of the day', () {
    final cases = {
      at(4, 59, 59): DayPart.night,
      at(5, 0): DayPart.morning,
      at(11, 59, 59): DayPart.morning,
      at(12, 0): DayPart.afternoon,
      at(13, 0): DayPart.afternoon,
      at(16, 59, 59): DayPart.afternoon,
      at(17, 0): DayPart.evening,
      at(20, 59, 59): DayPart.evening,
      at(21, 0): DayPart.night,
      at(0, 0): DayPart.night,
      at(23, 59, 59): DayPart.night,
    };
    for (final MapEntry(key: time, value: part) in cases.entries) {
      final label =
          '${time.hour.toString().padLeft(2, '0')}:'
          '${time.minute.toString().padLeft(2, '0')}:'
          '${time.second.toString().padLeft(2, '0')}';
      test('$label is ${part.name}', () {
        expect(Greeting.partOf(time), part);
      });
    }
  });

  group('next change', () {
    test('before a boundary: that boundary, the same day', () {
      expect(Greeting.nextChange(at(4, 59)), at(5, 0));
      expect(Greeting.nextChange(at(11, 59, 59)), at(12, 0));
      expect(Greeting.nextChange(at(16, 0)), at(17, 0));
      expect(Greeting.nextChange(at(20, 59)), at(21, 0));
      expect(Greeting.nextChange(at(0, 10)), at(5, 0));
    });

    test('exactly on a boundary: the following one', () {
      expect(Greeting.nextChange(at(5, 0)), at(12, 0));
      expect(Greeting.nextChange(at(12, 0)), at(17, 0));
      expect(Greeting.nextChange(at(17, 0)), at(21, 0));
    });

    test('at night: 05:00 the next morning, across months and years', () {
      expect(Greeting.nextChange(at(21, 0)), DateTime(2026, 12, 16, 5));
      expect(Greeting.nextChange(at(23, 30)), DateTime(2026, 12, 16, 5));
      expect(
        Greeting.nextChange(DateTime(2026, 12, 31, 22)),
        DateTime(2027, 1, 1, 5),
      );
    });

    test('the change always moves the greeting on', () {
      for (var minute = 0; minute < 24 * 60; minute += 7) {
        final t = at(0, 0).add(Duration(minutes: minute));
        final next = Greeting.nextChange(t);
        expect(next.isAfter(t), isTrue);
        expect(
          Greeting.partOf(next),
          isNot(Greeting.partOf(t)),
          reason: '$t → $next',
        );
      }
    });
  });

  group('names', () {
    test('empty or blank means no name', () {
      expect(AppSettings.cleanName(''), isNull);
      expect(AppSettings.cleanName('   '), isNull);
      expect(AppSettings.cleanName('\n\t '), isNull);
    });

    test('spaces are trimmed and folded', () {
      expect(AppSettings.cleanName('  Asha   Rai \n'), 'Asha Rai');
    });

    test('long names are cut to 40 characters', () {
      final long = 'Abcdefghij' * 6;
      expect(AppSettings.cleanName(long), long.substring(0, 40));
    });

    test('emoji stay whole, and count as one character each', () {
      expect(AppSettings.cleanName('Asha 🌸'), 'Asha 🌸');
      const family = '👩‍👩‍👧';
      final cut = AppSettings.cleanName(family * 45)!;
      expect(cut, family * 40);
    });

    test('Nepali names stay whole, and are cut by syllable', () {
      expect(AppSettings.cleanName(' आशा राई '), 'आशा राई');
      const syllable = 'क्षि';
      final cut = AppSettings.cleanName(syllable * 50)!;
      expect(cut, syllable * 40);
    });
  });

  group('greeting text', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final ne = lookupAppLocalizations(const Locale('ne'));

    test('English, with and without a name', () {
      expect(en.greeting(DayPart.morning, null), 'Good morning');
      expect(en.greeting(DayPart.afternoon, 'Asha'), 'Good afternoon, Asha');
      expect(en.greeting(DayPart.evening, 'Asha 🌸'), 'Good evening, Asha 🌸');
      expect(en.greeting(DayPart.night, null), 'Good night');
    });

    test('Nepali, with a Nepali name', () {
      expect(ne.greeting(DayPart.morning, 'आशा'), 'शुभ प्रभात, आशा');
      expect(ne.greeting(DayPart.night, null), 'शुभ रात्रि');
    });
  });
}
