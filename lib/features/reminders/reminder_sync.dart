import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:tithi/features/reminders/data/notification_gateway.dart';
import 'package:tithi/features/reminders/domain/reminder_planner.dart';

/// Keeps the scheduled notifications equal to the latest plan.
///
/// Calls are queued, so two quick changes never interleave. An unchanged
/// plan is not rescheduled, unless the time zone changed: the plan is in
/// wall-clock times, so the same plan means different moments in a new
/// zone.
class ReminderSync {
  ReminderSync(this._gateway, {this.onError});

  final NotificationGateway _gateway;

  /// Called with the error when scheduling fails, and with null after the
  /// next success.
  final void Function(Object? error)? onError;

  List<PlannedNotification>? _applied;
  String? _timeZone;
  Future<void> _queue = Future.value();

  /// Schedules [plan] unless it is already in place.
  Future<void> apply(List<PlannedNotification> plan) =>
      _enqueue(() => _apply(plan));

  /// Re-reads the time zone (after the app returns to the foreground) and
  /// reschedules [plan] if the zone changed.
  Future<void> refresh(List<PlannedNotification> plan) =>
      _enqueue(() => _apply(plan, rereadZone: true));

  Future<void> _enqueue(Future<void> Function() task) =>
      _queue = _queue.then((_) => task());

  Future<void> _apply(
    List<PlannedNotification> plan, {
    bool rereadZone = false,
  }) async {
    try {
      var zoneChanged = false;
      if (_timeZone == null || rereadZone) {
        final zone = await _gateway.initialize();
        zoneChanged = _timeZone != null && zone != _timeZone;
        _timeZone = zone;
      }
      if (!zoneChanged && listEquals(_applied, plan)) return;
      await _gateway.replaceAll(plan);
      _applied = plan;
      onError?.call(null);
    } on Object catch (e) {
      debugPrint('Tithi: could not schedule reminders: $e');
      _applied = null;
      onError?.call(e);
    }
  }
}
