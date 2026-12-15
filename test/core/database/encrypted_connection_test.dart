import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';
import 'package:tithi/core/database/db_key_manager.dart';
import 'package:tithi/core/database/encrypted_connection.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/data/drift_cycle_repository.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';

import '../../helpers/fake_secure_storage.dart';

/// These tests use the real SQLCipher library (selected in pubspec.yaml via
/// `hooks: user_defines: sqlite3: source: sqlcipher`) and a real file.
void main() {
  late Directory dir;
  late FakeSecureStorage storage;
  late DbKeyManager keys;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('tithi_enc_test');
    storage = FakeSecureStorage();
    keys = DbKeyManager(storage);
  });

  tearDown(() async {
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  File dbFile() => File(p.join(dir.path, databaseFileName));

  Future<void> writeSampleData() async {
    final db = await openTithiDatabase(directory: dir, keyManager: keys);
    await DriftCycleRepository(db)
        .add(Cycle(startDate: LocalDate(2026, 12, 1), note: 'SECRET-NOTE-123'));
    await db.close();
  }

  test('the linked SQLite library is SQLCipher', () {
    final db = sqlite3.openInMemory();
    addTearDown(db.close);
    final version = db.select('PRAGMA cipher_version');
    expect(version.first.values.first, isA<String>());
  });

  test('the file on disk is not readable as plain SQLite', () async {
    await writeSampleData();
    final bytes = dbFile().readAsBytesSync();
    expect(bytes.length, greaterThan(1024));
    // Every plain SQLite file starts with this 16-byte header.
    final header = ascii.decode(bytes.sublist(0, 15), allowInvalid: true);
    expect(header, isNot('SQLite format 3'));
    // The note text must not appear anywhere in the file.
    final asText = latin1.decode(bytes);
    expect(asText.contains('SECRET-NOTE-123'), isFalse);
  });

  test('opening without the key fails', () async {
    await writeSampleData();
    final raw = sqlite3.open(dbFile().path);
    addTearDown(raw.close);
    expect(
      () => raw.select('SELECT count(*) FROM sqlite_master'),
      throwsA(isA<SqliteException>()),
    );
  });

  test('opening with the wrong key fails', () async {
    await writeSampleData();
    final raw = sqlite3.open(dbFile().path);
    addTearDown(raw.close);
    expect(
      () => applyEncryptionKey(raw, 'ab' * 32),
      throwsA(isA<SqliteException>()),
    );
  });

  test('reopening with the stored key reads the data back', () async {
    await writeSampleData();
    final db = await openTithiDatabase(directory: dir, keyManager: keys);
    addTearDown(db.close);
    final cycles = await DriftCycleRepository(db).getAll();
    expect(cycles.single.note, 'SECRET-NOTE-123');
  });

  test(
    'a database whose key is gone reports DatabaseKeyLostException',
    () async {
      await writeSampleData();
      await keys.deleteKey();
      expect(
        () => openTithiDatabase(directory: dir, keyManager: keys),
        throwsA(isA<DatabaseKeyLostException>()),
      );
    },
  );

  test('deleteDatabaseFiles removes the database and side files', () async {
    await writeSampleData();
    File('${dbFile().path}-wal').writeAsStringSync('x');
    await deleteDatabaseFiles(dir);
    expect(dbFile().existsSync(), isFalse);
    expect(File('${dbFile().path}-wal').existsSync(), isFalse);
  });

  test('rejects a malformed key before it reaches SQL', () {
    final raw = sqlite3.openInMemory();
    addTearDown(raw.close);
    expect(
      () => applyEncryptionKey(raw, "x'; DROP TABLE cycles; --"),
      throwsArgumentError,
    );
  });
}
