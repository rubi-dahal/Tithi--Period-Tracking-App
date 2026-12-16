import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tithi/core/time/clock.dart';

/// The part of the day used for the home greeting.
enum DayPart { morning, afternoon, evening, night }

/// When each part of the day begins, on the device's local clock:
/// morning 05:00–11:59, afternoon 12:00–16:59, evening 17:00–20:59,
/// night 21:00–04:59.
abstract final class Greeting {
  static const int morningStartsAt = 5;
  static const int afternoonStartsAt = 12;
  static const int eveningStartsAt = 17;
  static const int nightStartsAt = 21;

  static const List<int> _boundaries = [
    morningStartsAt,
    afternoonStartsAt,
    eveningStartsAt,
    nightStartsAt,
  ];

  static DayPart partOf(DateTime localTime) {
    final h = localTime.hour;
    if (h >= nightStartsAt || h < morningStartsAt) return DayPart.night;
    if (h >= eveningStartsAt) return DayPart.evening;
    if (h >= afternoonStartsAt) return DayPart.afternoon;
    return DayPart.morning;
  }

  /// The next moment the part of the day changes, strictly after
  /// [localTime]. Built from calendar fields, so daylight-saving changes
  /// land on the right wall-clock hour.
  static DateTime nextChange(DateTime localTime) {
    for (final h in _boundaries) {
      final at = DateTime(localTime.year, localTime.month, localTime.day, h);
      if (at.isAfter(localTime)) return at;
    }
    return DateTime(
      localTime.year,
      localTime.month,
      localTime.day + 1,
      morningStartsAt,
    );
  }
}

/// The current part of the day. It recomputes itself at the next boundary,
/// and the app also refreshes it when it comes back to the foreground
/// (timers do not run while the phone sleeps).
final dayPartProvider = Provider<DayPart>((ref) {
  final now = ref.watch(clockProvider).now();
  // One second late, so the new value is always past the boundary.
  final wait =
      Greeting.nextChange(now).difference(now) + const Duration(seconds: 1);
  final timer = Timer(wait, ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return Greeting.partOf(now);
});
