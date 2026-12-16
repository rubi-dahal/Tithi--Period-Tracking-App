import 'dart:convert';

import 'package:meta/meta.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/planner/domain/phase_forecast.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

/// The words of the home-screen widget.
abstract interface class WidgetCopy {
  String get appName;

  /// Shown when there is nothing to forecast for the day.
  String get fallbackBody;
  String cycleDay(int day);
  String discreetDay(int day);
  String phaseLine(CyclePhase phase, int daysUntilPeriod);

  /// A period day: logged ([expected] false) or predicted.
  String periodLine(int periodDay, {required bool expected});
}

/// One line pair for one day.
@immutable
class WidgetDay {
  const WidgetDay(this.title, this.body);

  final String title;
  final String body;

  @override
  bool operator ==(Object other) =>
      other is WidgetDay && other.title == title && other.body == body;

  @override
  int get hashCode => Object.hash(title, body);

  @override
  String toString() => 'WidgetDay($title | $body)';
}

/// What the widget shows on each of the coming days, worked out in Dart so
/// the native widget only has to pick today's entry. That way it is right
/// after midnight even if Tithi has not been opened.
///
/// The widget stores this outside the encrypted database (Android keeps it
/// in the app's private storage), so it holds only the words it shows, and
/// in discreet mode those never mention periods or phases.
@immutable
class WidgetPayload {
  const WidgetPayload({
    required this.days,
    required this.fallback,
    this.palette = ThemeChoice.dustyRose,
  });

  /// Days ahead to prepare. After that the widget shows [fallback] until
  /// Tithi is opened again.
  static const int daysAhead = 35;

  /// Keyed by epoch day.
  final Map<int, WidgetDay> days;
  final WidgetDay fallback;

  /// The app's palette: the widget uses the matching layout and colours.
  final ThemeChoice palette;

  static WidgetPayload build({
    required CycleSnapshot? snapshot,
    required bool discreet,
    required LocalDate today,
    required WidgetCopy copy,
    ThemeChoice palette = ThemeChoice.dustyRose,
  }) {
    final fallback = WidgetDay(copy.appName, copy.fallbackBody);
    final days = <int, WidgetDay>{};
    if (snapshot != null) {
      final next = snapshot.nextPeriod;
      for (final f in PhaseForecast.range(snapshot, today, daysAhead)) {
        if (f == null) break;
        if (discreet) {
          days[f.date.epochDay] = WidgetDay(
            copy.discreetDay(f.cycleDay),
            copy.appName,
          );
          continue;
        }
        final String body;
        if (f.periodLikely) {
          body = copy.periodLine(f.cycleDay, expected: f.projected);
        } else {
          final length = next!.predictedCycleLength;
          final untilPeriod = f.projected
              ? length - f.cycleDay + 1
              : f.date.daysUntil(next.expected);
          body = copy.phaseLine(f.phase, untilPeriod);
        }
        days[f.date.epochDay] = WidgetDay(copy.cycleDay(f.cycleDay), body);
      }
    }
    return WidgetPayload(days: days, fallback: fallback, palette: palette);
  }

  /// The JSON the native widget reads: a version `v`, the `palette`, a
  /// `fallback` pair and `days`, mapping each epoch day (as a string) to a
  /// title and body.
  String toJson() => jsonEncode({
    'v': 1,
    'palette': palette.name,
    'fallback': [fallback.title, fallback.body],
    'days': {
      for (final MapEntry(:key, :value) in days.entries)
        '$key': [value.title, value.body],
    },
  });

  @override
  bool operator ==(Object other) =>
      other is WidgetPayload &&
      other.palette == palette &&
      other.fallback == fallback &&
      other.days.length == days.length &&
      days.entries.every((e) => other.days[e.key] == e.value);

  @override
  int get hashCode => Object.hash(
    palette,
    fallback,
    Object.hashAllUnordered(
      days.entries.map((e) => Object.hash(e.key, e.value)),
    ),
  );
}
