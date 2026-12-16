import 'package:meta/meta.dart';
import 'package:tithi/core/time/local_date.dart';

/// The date layouts an import understands. Two-digit years are not
/// accepted: "03/04/25" could be too many different days.
enum DateLayout {
  /// 2025-04-03, 2025/04/03, 2025.04.03, optionally followed by a time.
  yearFirst,

  /// 03/04/2025, 3-4-2025, 03.04.2025: day, month, year.
  dayFirst,

  /// 04/03/2025: month, day, year.
  monthFirst,

  /// English month names: "3 Apr 2025", "Apr 3, 2025", "April 3 2025".
  named,
}

/// What [DateFormats.detect] found in a column of dates.
@immutable
class DateDetection {
  const DateDetection(this.candidates);

  /// The layouts that read the most values, best first. Empty when none
  /// reads any value.
  final List<DateLayout> candidates;

  /// Day-first and month-first both read every value (e.g. only
  /// "03/04/2025"-style dates with both parts ≤ 12): the user must choose.
  bool get ambiguous =>
      candidates.contains(DateLayout.dayFirst) &&
      candidates.contains(DateLayout.monthFirst);

  /// The layout to use when not [ambiguous]; null when nothing was read.
  DateLayout? get best =>
      ambiguous || candidates.isEmpty ? null : candidates.first;
}

abstract final class DateFormats {
  static final _yearFirst = RegExp(
    r'^(\d{4})[-/.](\d{1,2})[-/.](\d{1,2})(?:[T ].*)?$',
  );
  static final _numeric = RegExp(
    r'^(\d{1,2})[-/.](\d{1,2})[-/.](\d{4})(?: .*)?$',
  );
  static final _dayMonthName = RegExp(
    r'^(\d{1,2})(?:st|nd|rd|th)?[ -]([A-Za-z]+)\.?,?[ -](\d{4})$',
  );
  static final _monthNameDay = RegExp(
    r'^([A-Za-z]+)\.? (\d{1,2})(?:st|nd|rd|th)?,? (\d{4})$',
  );

  static const _months = {
    'jan': 1,
    'feb': 2,
    'mar': 3,
    'apr': 4,
    'may': 5,
    'jun': 6,
    'jul': 7,
    'aug': 8,
    'sep': 9,
    'sept': 9,
    'oct': 10,
    'nov': 11,
    'dec': 12,
  };

  /// [value] read with [layout], or null if it isn't a real date in it.
  static LocalDate? parse(String value, DateLayout layout) {
    final v = value.trim();
    if (v.isEmpty) return null;
    switch (layout) {
      case DateLayout.yearFirst:
        final m = _yearFirst.firstMatch(v);
        if (m == null) return null;
        return _date(_int(m[1]), _int(m[2]), _int(m[3]));
      case DateLayout.dayFirst:
        final m = _numeric.firstMatch(v);
        if (m == null) return null;
        return _date(_int(m[3]), _int(m[2]), _int(m[1]));
      case DateLayout.monthFirst:
        final m = _numeric.firstMatch(v);
        if (m == null) return null;
        return _date(_int(m[3]), _int(m[1]), _int(m[2]));
      case DateLayout.named:
        final a = _dayMonthName.firstMatch(v);
        if (a != null) return _date(_int(a[3]), _month(a[2]!), _int(a[1]));
        final b = _monthNameDay.firstMatch(v);
        if (b != null) return _date(_int(b[3]), _month(b[1]!), _int(b[2]));
        return null;
    }
  }

  /// Which layouts read [values] (blank values are ignored). Every layout
  /// that reads as many values as the best one is a candidate.
  static DateDetection detect(Iterable<String> values) {
    final sample = [
      for (final v in values)
        if (v.trim().isNotEmpty) v,
    ];
    final counts = {
      for (final layout in DateLayout.values)
        layout: sample.where((v) => parse(v, layout) != null).length,
    };
    final top = counts.values.fold(0, (a, b) => a > b ? a : b);
    if (top == 0) return const DateDetection([]);
    return DateDetection([
      for (final layout in DateLayout.values)
        if (counts[layout] == top) layout,
    ]);
  }

  static int _int(String? s) => int.parse(s!);

  static int _month(String name) {
    final key = name.toLowerCase();
    final short = key.length >= 3 ? key.substring(0, 3) : key;
    final full = const {
      'january': 1,
      'february': 2,
      'march': 3,
      'april': 4,
      'june': 6,
      'july': 7,
      'august': 8,
      'september': 9,
      'october': 10,
      'november': 11,
      'december': 12,
    }[key];
    return full ??
        (key.length <= 4 ? _months[key] ?? _months[short] : null) ??
        0;
  }

  /// A real calendar date, in a sensible range, or null.
  static LocalDate? _date(int y, int m, int d) {
    if (y < 1900 || y > 2200 || m < 1 || m > 12 || d < 1 || d > 31) {
      return null;
    }
    final dt = DateTime.utc(y, m, d);
    if (dt.year != y || dt.month != m || dt.day != d) return null;
    return LocalDate(y, m, d);
  }
}
