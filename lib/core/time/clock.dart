import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tithi/core/time/local_date.dart';

/// Source of the current time. Everything that needs "now" or "today" reads
/// it from [clockProvider], so tests can fix the date.
abstract interface class Clock {
  DateTime now();
}

class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}

/// A clock that always returns the same moment. Used in tests.
class FixedClock implements Clock {
  const FixedClock(this.moment);

  final DateTime moment;

  @override
  DateTime now() => moment;
}

extension ClockToday on Clock {
  /// Today's calendar date in the device's local timezone.
  LocalDate today() => LocalDate.fromDateTime(now());
}

final clockProvider = Provider<Clock>((ref) => const SystemClock());
