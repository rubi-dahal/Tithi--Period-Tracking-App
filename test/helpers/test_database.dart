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
