import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:tithi/core/database/app_database.dart';

/// A fresh, empty in-memory database (unencrypted; encryption is verified
/// on a device, see docs/PHASE_1_REPORT.md).
AppDatabase newTestDatabase() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
}

/// Closes [db] after a test. When a widget test fails midway, a write can
/// be left waiting in the test's fake-async zone and close() would wait for
/// it forever, hiding every later test behind a hang. The in-memory
/// database is thrown away either way, so give up after a moment.
Future<void> closeTestDatabase(AppDatabase db) =>
    db.close().timeout(const Duration(seconds: 2), onTimeout: () {});
