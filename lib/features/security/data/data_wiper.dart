import 'dart:io';

import 'package:tithi/core/app_environment.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/features/home_widget/data/home_widget_gateway.dart';
import 'package:tithi/features/reminders/data/notification_gateway.dart';
import 'package:tithi/features/security/data/device_security.dart';

/// Deletes everything Tithi has stored on the phone:
///
/// 1. scheduled reminders and the home-screen widget's data;
/// 2. the launcher icon and recent-apps setting, back to the defaults;
/// 3. the encrypted database (closed first) and every other file in the
///    app's private data folder;
/// 4. every Keystore-backed secret: the database key and the PIN hash;
/// 5. the cache folder, where the share sheet and file picker keep copies.
///
/// Tithi keeps no backups of its own: backup files the user saved elsewhere
/// are theirs to delete. Each step runs even if an earlier one fails, and
/// failures are returned (as step names, never data) so they can be shown.
class DataWiper {
  const DataWiper({
    required this.db,
    required this.environment,
    required this.notifications,
    required this.widgets,
    required this.privacy,
  });

  final AppDatabase db;
  final AppEnvironment environment;
  final NotificationGateway notifications;
  final HomeWidgetGateway widgets;
  final PrivacyPlatform privacy;

  Future<List<String>> wipe() async {
    final failed = <String>[];
    Future<void> step(String name, Future<void> Function() action) async {
      try {
        await action();
      } on Object {
        failed.add(name);
      }
    }

    await step('reminders', () => notifications.replaceAll(const []));
    await step('widget', widgets.clear);
    await step('icon', () => privacy.setDiscreetIcon(false));
    await step('recents', () => privacy.setHideInRecents(true));
    await step('database', () async {
      // db.close() first waits for every open query stream to finish, and a
      // paused one (a screen kept in the background) never does. Close the
      // SQLite connection itself: the app restarts on a new one right after.
      await db.executor.close();
      await _emptyFolder(environment.dataDirectory);
    });
    await step('secrets', environment.secrets.deleteAll);
    await step(
      'cache',
      () async => _emptyFolder(await environment.cacheDirectory()),
    );
    return failed;
  }

  static Future<void> _emptyFolder(Directory dir) async {
    if (!dir.existsSync()) return;
    for (final entry in dir.listSync()) {
      await entry.delete(recursive: true);
    }
  }
}
