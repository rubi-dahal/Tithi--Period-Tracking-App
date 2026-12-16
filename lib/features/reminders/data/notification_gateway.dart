import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:tithi/core/theme/tithi_tokens.dart';
import 'package:tithi/features/reminders/domain/reminder.dart';
import 'package:tithi/features/reminders/domain/reminder_planner.dart';

/// Everything Tithi asks of the notification system. The app talks only to
/// this interface, so tests use a fake and never touch the platform.
abstract interface class NotificationGateway {
  /// Creates the channel and reads the device's time zone. Safe to call
  /// again; returns the time zone id so a change can be noticed.
  Future<String> initialize();

  Future<bool> permissionGranted();

  /// Asks for the notification permission (Android 13+). True if granted.
  Future<bool> requestPermission();

  /// Whether exact alarms are allowed (Android 12+ special access).
  Future<bool> canScheduleExact();

  /// Opens the system screen where exact alarms can be allowed.
  Future<void> requestExactPermission();

  /// Cancels every pending reminder and schedules [planned] instead.
  /// Notifications already on screen are left alone.
  Future<void> replaceAll(List<PlannedNotification> planned);

  /// Shows a notification straight away (the "send a test" button).
  Future<void> showNow(String title, String body);
}

/// The real gateway, using flutter_local_notifications.
class LocalNotificationsGateway implements NotificationGateway {
  LocalNotificationsGateway({
    required this.channelName,
    required this.channelDescription,
    FlutterLocalNotificationsPlugin? plugin,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const channelId = 'reminders';
  static const _icon = 'ic_stat_tithi';
  static const _testId = 9999;

  final String channelName;
  final String channelDescription;
  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;
  bool _timeZonesLoaded = false;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  AndroidNotificationDetails get _details => AndroidNotificationDetails(
    channelId,
    channelName,
    channelDescription: channelDescription,
    importance: Importance.high,
    priority: Priority.high,
    icon: _icon,
    color: TithiTokens.notificationAccent,
    category: AndroidNotificationCategory.reminder,
    // Content is hidden on a secure lock screen unless the user allows it
    // in system settings. Discreet mode also makes the text neutral.
    visibility: NotificationVisibility.private,
  );

  @override
  Future<String> initialize() async {
    if (!_initialized) {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings(_icon),
        ),
      );
      _initialized = true;
    }
    if (!_timeZonesLoaded) {
      tz_data.initializeTimeZones();
      _timeZonesLoaded = true;
    }
    var id = 'UTC';
    try {
      id = (await FlutterTimezone.getLocalTimezone()).identifier;
      tz.setLocalLocation(tz.getLocation(id));
    } on Object catch (e) {
      // An id the database does not know: fall back to UTC offsets, so
      // reminders may be off by the zone offset rather than missing.
      debugPrint('Tithi: unknown time zone ($e); using UTC');
      id = 'UTC';
      tz.setLocalLocation(tz.UTC);
    }
    return id;
  }

  @override
  Future<bool> permissionGranted() async =>
      await _android?.areNotificationsEnabled() ?? false;

  @override
  Future<bool> requestPermission() async =>
      await _android?.requestNotificationsPermission() ?? false;

  @override
  Future<bool> canScheduleExact() async =>
      await _android?.canScheduleExactNotifications() ?? false;

  @override
  Future<void> requestExactPermission() async {
    await _android?.requestExactAlarmsPermission();
  }

  @override
  Future<void> replaceAll(List<PlannedNotification> planned) async {
    await _plugin.cancelAllPendingNotifications();
    if (planned.isEmpty) return;
    // Exact timing only matters for doses, and only if the user allowed
    // it; everything else is fine a few minutes late.
    final exact = await canScheduleExact();
    final details = NotificationDetails(android: _details);
    for (final n in planned) {
      final at = n.at;
      await _plugin.zonedSchedule(
        id: n.id,
        scheduledDate: tz.TZDateTime(
          tz.local,
          at.year,
          at.month,
          at.day,
          at.hour,
          at.minute,
        ),
        notificationDetails: details,
        androidScheduleMode: exact && n.type == ReminderType.medication
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
        title: n.title,
        body: n.body,
      );
    }
  }

  @override
  Future<void> showNow(String title, String body) => _plugin.show(
    id: _testId,
    title: title,
    body: body,
    notificationDetails: NotificationDetails(android: _details),
  );
}
