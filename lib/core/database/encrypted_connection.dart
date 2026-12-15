import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/database/db_key_manager.dart';

const String databaseFileName = 'tithi.db';

/// The SQLite library loaded is not SQLCipher, so the database would not be
/// encrypted. Tithi refuses to open rather than store data in plain text.
class EncryptionUnavailableException implements Exception {
  const EncryptionUnavailableException();

  @override
  String toString() =>
      'SQLCipher is not available; refusing to open the '
      'database unencrypted.';
}

/// The database file exists but its key is gone (for example, app data was
/// restored to a new phone without the Keystore). The data cannot be read.
class DatabaseKeyLostException implements Exception {
  const DatabaseKeyLostException();

  @override
  String toString() => 'The database exists but its encryption key is missing.';
}

/// Unlocks [db] with [hexKey] and proves the key works.
///
/// Throws [EncryptionUnavailableException] if the loaded library is not
/// SQLCipher, and a [SqliteException] ("file is not a database") if the key
/// does not match the file.
void applyEncryptionKey(Database db, String hexKey) {
  if (!DbKeyManager.isValidKey(hexKey)) {
    // Also guarantees the key is safe to place in the PRAGMA below.
    throw ArgumentError('Invalid database key format');
  }
  final version = db.select('PRAGMA cipher_version');
  if (version.isEmpty || version.first.values.first == null) {
    throw const EncryptionUnavailableException();
  }
  // A raw 256-bit key ("x'...'") skips SQLCipher's password KDF: the key is
  // already random, so stretching it would only slow down app start.
  db
    ..execute("PRAGMA key = \"x'$hexKey'\"")
    // Reading the schema fails here if the key is wrong.
    ..select('SELECT count(*) FROM sqlite_master');
}

/// An executor for the encrypted database file, running on a background
/// isolate so database work never blocks the UI.
QueryExecutor openEncryptedExecutor(File file, String hexKey) =>
    NativeDatabase.createInBackground(
      file,
      setup: (db) => applyEncryptionKey(db, hexKey),
    );

/// Opens (creating if needed) the encrypted database in [directory].
///
/// Throws [DatabaseKeyLostException] if the file exists but the key is gone,
/// and rethrows any error that prevents the database from opening.
Future<AppDatabase> openTithiDatabase({
  required Directory directory,
  required DbKeyManager keyManager,
}) async {
  final file = File(p.join(directory.path, databaseFileName));
  if (file.existsSync() && !await keyManager.hasKey()) {
    throw const DatabaseKeyLostException();
  }
  final key = await keyManager.getOrCreateKey();
  final db = AppDatabase(openEncryptedExecutor(file, key));
  try {
    // Opening is lazy; run a query now so errors surface at startup.
    await db.customSelect('SELECT 1').get();
  } on Object {
    await db.close();
    rethrow;
  }
  return db;
}

/// Deletes the database file and its SQLite side files (WAL, journal).
/// Used by "start fresh" and, later, by delete-all-data.
Future<void> deleteDatabaseFiles(Directory directory) async {
  for (final suffix in ['', '-wal', '-shm', '-journal']) {
    final file = File(p.join(directory.path, '$databaseFileName$suffix'));
    if (file.existsSync()) await file.delete();
  }
}
