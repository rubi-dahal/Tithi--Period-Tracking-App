import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/home_widget/data/home_widget_gateway.dart';
import 'package:tithi/features/home_widget/domain/widget_payload.dart';

/// Keeps the home-screen widget's data equal to the latest payload, but
/// only while a widget is actually placed: with no widget, nothing about
/// the user's cycle is stored outside the encrypted database.
class WidgetSync {
  WidgetSync(this._gateway);

  final HomeWidgetGateway _gateway;
  WidgetPayload? _published;
  bool _cleared = false;
  Future<void> _queue = Future.value();

  /// Publishes [payload] if a widget is placed and it changed. With
  /// [recheck] (app back in the foreground) it is published again even if
  /// unchanged, in case a widget was just added.
  Future<void> apply(
    WidgetPayload payload, {
    required LocalDate today,
    bool recheck = false,
  }) => _queue = _queue.then((_) => _apply(payload, today, recheck));

  Future<void> _apply(
    WidgetPayload payload,
    LocalDate today,
    bool recheck,
  ) async {
    try {
      if (!await _gateway.hasWidgets()) {
        if (!_cleared) {
          await _gateway.clear();
          _cleared = true;
          _published = null;
        }
        return;
      }
      if (!recheck && payload == _published) return;
      await _gateway.publish(payload.toJson(), midnightsAfter(today));
      _published = payload;
      _cleared = false;
    } on Object catch (e) {
      debugPrint('Tithi: could not update the widget: $e');
    }
  }

  /// A minute past each coming midnight for [WidgetPayload.daysAhead] days,
  /// when the widget should move to the next day's entry.
  static List<DateTime> midnightsAfter(LocalDate today) => [
    for (var i = 1; i <= WidgetPayload.daysAhead; i++)
      () {
        final d = today.addDays(i);
        return DateTime(d.year, d.month, d.day, 0, 1);
      }(),
  ];
}
