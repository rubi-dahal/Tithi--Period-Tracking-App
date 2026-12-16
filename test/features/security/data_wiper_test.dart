import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:tithi/core/app_environment.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/database/db_key_manager.dart';
import 'package:tithi/core/database/encrypted_connection.dart'
    show databaseFileName;
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/reminders/domain/reminder.dart';
import 'package:tithi/features/reminders/domain/reminder_planner.dart';
import 'package:tithi/features/security/data/data_wiper.dart';
import 'package:tithi/features/security/data/lock_store.dart';
import 'package:tithi/features/security/data/secret_store.dart';

import '../../helpers/fake_platform.dart';
import '../../helpers/rich_history.dart';

/// Every file under [dir], as paths relative to it.
List<String> filesIn(Directory dir) => [
  for (final e in dir.listSync(recursive: true))
    if (e is File) p.relative(e.path, from: dir.path),
];

void main() {
  late Directory data;
  late Directory cache;
  late MemorySecretStore secrets;
  late AppDatabase db;
  late FakeNotificationGateway notifications;
  late FakeHomeWidgetGateway widgets;
  late FakePrivacyPlatform privacy;

  setUp(() async {
    data = Directory.systemTemp.createTempSync('tithi_wipe_data');
    cache = Directory.systemTemp.createTempSync('tithi_wipe_cache');
    secrets = MemorySecretStore();

    // A real database file with a real history, as on the phone (the
    // encryption itself is checked on the device).
    db = AppDatabase(NativeDatabase(File(p.join(data.path, databaseFileName))));
    await seedRichHistory(db, today: LocalDate(2026, 12, 16), cycles: 4);
    File(p.join(data.path, 'other.bin')).writeAsBytesSync([1, 2, 3]);

    // Copies left by the share sheet and the file picker.
    File(p.join(cache.path, 'share_plus', 'tithi-report.pdf'))
      ..createSync(recursive: true)
      ..writeAsStringSync('%PDF');
    File(p.join(cache.path, 'file_picker', 'backup.tithibackup'))
      ..createSync(recursive: true)
      ..writeAsStringSync('TITHIBAK');

    await secrets.write(DbKeyManager.storageKey, 'a' * 64);
    await secrets.write(LockStore.pinKey, '{"hash":"x"}');
    await secrets.write(LockStore.failuresKey, '2');

    notifications = FakeNotificationGateway();
    await notifications.replaceAll([
      PlannedNotification(
        id: 1,
        type: ReminderType.period,
        title: 't',
        body: 'b',
        at: DateTime(2026, 12, 20, 9),
      ),
    ]);
    widgets = FakeHomeWidgetGateway(placed: true)..stored = '{"day":3}';
    privacy = FakePrivacyPlatform();
  });

  tearDown(() {
    for (final d in [data, cache]) {
      if (d.existsSync()) d.deleteSync(recursive: true);
    }
  });

  DataWiper wiper() => DataWiper(
    db: db,
    environment: AppEnvironment(
      dataDirectory: data,
      cacheDirectory: () async => cache,
      secrets: secrets,
      restart: () async {},
    ),
    notifications: notifications,
    widgets: widgets,
    privacy: privacy,
  );

  test(
    'removes the database, keys, cached files, reminders and widget',
    () async {
      expect(filesIn(data), contains(databaseFileName));
      expect(filesIn(cache), hasLength(2));

      final failed = await wiper().wipe();

      expect(failed, isEmpty);
      expect(filesIn(data), isEmpty, reason: 'database and other files');
      expect(data.listSync(), isEmpty);
      expect(cache.listSync(), isEmpty, reason: 'shared and picked copies');
      expect(secrets.values, isEmpty, reason: 'database key and PIN');
      expect(notifications.scheduled, isEmpty);
      expect(widgets.stored, isNull);
      expect(widgets.clears, 1);
      expect(privacy.discreetIcon, isFalse);
      expect(privacy.hideInRecents, isTrue);
    },
  );

  test('a failing step does not stop the others', () async {
    notifications.failWith = StateError('plugin gone');
    final failed = await wiper().wipe();
    expect(failed, ['reminders']);
    expect(data.listSync(), isEmpty);
    expect(cache.listSync(), isEmpty);
    expect(secrets.values, isEmpty);
  });

  test('missing folders are fine', () async {
    cache.deleteSync(recursive: true);
    expect(await wiper().wipe(), isEmpty);
  });
}
