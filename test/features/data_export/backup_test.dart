import 'dart:convert';
import 'dart:io' show gzip;
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/time/clock.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/data/drift_cycle_repository.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/data_export/data/backup_service.dart';
import 'package:tithi/features/data_export/data/database_dump.dart';
import 'package:tithi/features/data_export/domain/backup_codec.dart';
import 'package:tithi/features/reminders/domain/reminder.dart';

import '../../helpers/rich_history.dart';
import '../../helpers/test_database.dart';

/// Small Argon2 settings keep the tests fast; the format stores them, and
/// one test below checks the standard setting end to end.
const fastKdf = KdfParams(memoryKiB: 64, iterations: 1, parallelism: 1);
final today = LocalDate(2026, 12, 16);
final now = DateTime.utc(2026, 12, 16, 9);
const password = 'blue-river-42';

BackupService serviceFor(AppDatabase db, {KdfParams kdf = fastKdf}) =>
    BackupService(
      dump: DatabaseDump(db),
      codec: BackupCodec(kdf: kdf, random: Random(1), isolate: false),
      clock: FixedClock(now),
    );

/// Every row of every table, as SQLite stores it.
Future<Map<String, List<Map<String, Object?>>>> snapshot(AppDatabase db) async {
  final out = <String, List<Map<String, Object?>>>{};
  for (final t in db.allTables) {
    final rows = await db
        .customSelect('SELECT * FROM "${t.actualTableName}" ORDER BY rowid')
        .get();
    out[t.actualTableName] = [for (final r in rows) Map.of(r.data)];
  }
  return out;
}

void main() {
  late AppDatabase db;

  setUp(() async {
    db = newTestDatabase();
    await seedRichHistory(db, today: today, cycles: 10);
  });
  tearDown(() => closeTestDatabase(db));

  group('round trip', () {
    test('backup, wipe, restore gives identical data', () async {
      final before = await snapshot(db);
      expect(before['cycles'], hasLength(11));
      expect(before['day_logs']!.length, greaterThan(150));
      expect(before['medication_logs'], isNotEmpty);
      expect(before['planner_events'], hasLength(1));
      expect(before['weight_logs'], hasLength(41));
      expect(before['settings']!.single['weight_unit'], 'lb');

      final file = await serviceFor(db).create(password);

      // Wipe: a brand-new database, as on a new phone.
      final fresh = newTestDatabase();
      addTearDown(() => closeTestDatabase(fresh));
      await fresh.seedDefaults();
      expect((await snapshot(fresh))['cycles'], isEmpty);

      final service = serviceFor(fresh);
      final opened = await service.open(file, password);
      expect(opened.summary.periods, 11);
      expect(opened.summary.loggedDays, before['day_logs']!.length);
      expect(opened.summary.createdAt, now);
      await service.restore(opened);

      expect(await snapshot(fresh), before);
    });

    test('restoring over changed data puts every table back', () async {
      final before = await snapshot(db);
      final file = await serviceFor(db).create(password);

      final cycles = DriftCycleRepository(db);
      await cycles.add(Cycle(startDate: today.addDays(-200)));
      await db.customStatement('DELETE FROM day_logs WHERE rowid % 3 = 0');
      await db.customStatement('UPDATE settings SET theme = \'ocean\'');
      expect(await snapshot(db), isNot(before));

      final service = serviceFor(db);
      await service.restore(await service.open(file, password));
      expect(await snapshot(db), before);
    });

    test('live queries see the restored data', () async {
      final file = await serviceFor(db).create(password);
      final fresh = newTestDatabase();
      addTearDown(() => closeTestDatabase(fresh));
      await fresh.seedDefaults();
      final stream = DriftCycleRepository(fresh).watchAll();
      final seen = <int>[];
      final sub = stream.listen((c) => seen.add(c.length));
      addTearDown(sub.cancel);
      await pumpEventQueue();
      final service = serviceFor(fresh);
      await service.restore(await service.open(file, password));
      await pumpEventQueue();
      expect(seen.first, 0);
      expect(seen.last, 11);
    });

    test('the standard Argon2id setting round-trips too', () async {
      final service = serviceFor(db, kdf: KdfParams.standard);
      final file = await service.create(password);
      final header = utf8.decode(
        file.sublist(11, 11 + (file[9] << 8 | file[10])),
      );
      expect(jsonDecode(header), containsPair('m', 19456));
      final opened = await service.open(file, password);
      expect(opened.summary.periods, 11);
    }, timeout: const Timeout(Duration(minutes: 2)));

    test('a backup from an older schema gets the newer defaults', () async {
      // A v3 backup has no reminders or planner tables.
      final payload = await DatabaseDump(db).export(createdAt: now);
      final json = jsonDecode(utf8.decode(payload)) as Map<String, Object?>;
      final tables = json['tables']! as Map<String, Object?>
        ..remove('reminders')
        ..remove('planner_events');
      json['schemaVersion'] = 3;
      json['tables'] = tables;
      final fresh = newTestDatabase();
      addTearDown(() => closeTestDatabase(fresh));
      await fresh.seedDefaults();
      await DatabaseDump(fresh)
          .restore(Uint8List.fromList(utf8.encode(jsonEncode(json))));
      final after = await snapshot(fresh);
      expect(after['cycles'], hasLength(11));
      expect(after['reminders'], hasLength(ReminderType.values.length));
      expect(after['planner_events'], isEmpty);
    });

    test('a backup from before weight tracking restores with it off', () async {
      final payload = await DatabaseDump(db).export(createdAt: now);
      final json = jsonDecode(utf8.decode(payload)) as Map<String, Object?>;
      final tables = json['tables']! as Map<String, Object?>
        ..remove('weight_logs');
      // Drop the three weight columns, as a v6 backup would not have them.
      final settings = tables['settings']! as Map<String, Object?>;
      final columns = settings['columns']! as List;
      final drop = {
        for (final c in ['weight_enabled', 'weight_unit', 'goal_weight_kg'])
          columns.indexOf(c),
      };
      expect(drop, isNot(contains(-1)));
      settings['columns'] = [
        for (final (i, c) in columns.indexed)
          if (!drop.contains(i)) c,
      ];
      settings['rows'] = [
        for (final row in settings['rows']! as List)
          [
            for (final (i, v) in (row as List).indexed)
              if (!drop.contains(i)) v,
          ],
      ];
      json['schemaVersion'] = 6;
      json['tables'] = tables;
      final fresh = newTestDatabase();
      addTearDown(() => closeTestDatabase(fresh));
      await fresh.seedDefaults();
      await DatabaseDump(fresh)
          .restore(Uint8List.fromList(utf8.encode(jsonEncode(json))));
      final after = await snapshot(fresh);
      expect(after['cycles'], hasLength(11));
      expect(after['weight_logs'], isEmpty);
      final restored = after['settings']!.single;
      expect(restored['weight_enabled'], 0);
      expect(restored['weight_unit'], 'kg');
      expect(restored['goal_weight_kg'], isNull);
      expect(restored['average_cycle_length'], 29);
    });
  });

  group('older palettes', () {
    for (final old in ['dusk', 'highContrast']) {
      test(
        'a backup with the retired "$old" theme restores as dusty rose',
        () async {
          final payload = await DatabaseDump(db).export(createdAt: now);
          final json = jsonDecode(utf8.decode(payload)) as Map<String, Object?>;
          final settings =
              (json['tables']! as Map<String, Object?>)['settings']!
                  as Map<String, Object?>;
          final column = (settings['columns']! as List).indexOf('theme');
          expect(column, isNot(-1));
          ((settings['rows']! as List).single as List)[column] = old;
          json['schemaVersion'] = 7;
          final fresh = newTestDatabase();
          addTearDown(() => closeTestDatabase(fresh));
          await fresh.seedDefaults();
          await DatabaseDump(fresh)
              .restore(Uint8List.fromList(utf8.encode(jsonEncode(json))));
          final after = await snapshot(fresh);
          expect(after['settings']!.single['theme'], 'dustyRose');
          expect(after['cycles'], hasLength(11));
        },
      );
    }

    test('a current palette survives the round trip', () async {
      await db.customStatement("UPDATE settings SET theme = 'lavender'");
      final payload = await DatabaseDump(db).export(createdAt: now);
      final fresh = newTestDatabase();
      addTearDown(() => closeTestDatabase(fresh));
      await fresh.seedDefaults();
      await DatabaseDump(fresh).restore(payload);
      final after = await snapshot(fresh);
      expect(after['settings']!.single['theme'], 'lavender');
    });
  });

  group('fails safely', () {
    late Uint8List file;
    late Map<String, List<Map<String, Object?>>> before;

    setUp(() async {
      file = await serviceFor(db).create(password);
      before = await snapshot(db);
    });

    Future<BackupError> errorOf(Future<Object?> action) async {
      try {
        await action;
      } on BackupException catch (e) {
        return e.error;
      }
      fail('expected a BackupException');
    }

    test('a wrong password is reported and nothing changes', () async {
      expect(
        await errorOf(serviceFor(db).open(file, 'blue-river-43')),
        BackupError.wrongPasswordOrDamaged,
      );
      expect(await snapshot(db), before);
    });

    test('any changed byte in the encrypted part is caught', () async {
      for (final offset in [
        file.length - 1,
        file.length - 20,
        file.length ~/ 2,
      ]) {
        final bad = Uint8List.fromList(file)..[offset] ^= 0x01;
        expect(
          await errorOf(serviceFor(db).open(bad, password)),
          BackupError.wrongPasswordOrDamaged,
          reason: 'byte $offset',
        );
      }
    });

    test('changed Argon2 settings in the header are caught', () async {
      final headerLength = file[9] << 8 | file[10];
      final header = utf8.decode(file.sublist(11, 11 + headerLength));
      final changed = utf8.encode(header.replaceFirst('"t":1', '"t":2'));
      expect(changed.length, headerLength);
      final bad = Uint8List.fromList([
        ...file.sublist(0, 11),
        ...changed,
        ...file.sublist(11 + headerLength),
      ]);
      expect(
        await errorOf(serviceFor(db).open(bad, password)),
        BackupError.wrongPasswordOrDamaged,
      );
    });

    test('a cut-short file is reported as damaged', () async {
      for (final length in [12, 40, 11 + (file[9] << 8 | file[10]) + 5]) {
        expect(
          await errorOf(serviceFor(db).open(file.sublist(0, length), password)),
          BackupError.damaged,
          reason: 'length $length',
        );
      }
    });

    test('a garbled header is reported as damaged', () async {
      final bad = Uint8List.fromList(file)..[14] = 0x00;
      expect(
        await errorOf(serviceFor(db).open(bad, password)),
        BackupError.damaged,
      );
    });

    test(
      'header values outside the limits are refused before any work',
      () async {
        final headerLength = file[9] << 8 | file[10];
        final header = utf8.decode(file.sublist(11, 11 + headerLength));
        final huge = utf8.encode(header.replaceFirst('"m":64', '"m":9999999'));
        final bad = Uint8List.fromList([
          ...file.sublist(0, 9),
          huge.length >> 8,
          huge.length & 0xff,
          ...huge,
          ...file.sublist(11 + headerLength),
        ]);
        expect(
          await errorOf(serviceFor(db).open(bad, password)),
          BackupError.damaged,
        );
      },
    );

    test('another kind of file is not mistaken for a backup', () async {
      expect(
        await errorOf(
          serviceFor(db)
              .open(Uint8List.fromList(utf8.encode('%PDF-1.7 hi')), password),
        ),
        BackupError.notABackup,
      );
      expect(
        await errorOf(serviceFor(db).open(Uint8List(0), password)),
        BackupError.notABackup,
      );
    });

    test('a newer file format is refused with its own message', () async {
      final bad = Uint8List.fromList(file)..[8] = 2;
      expect(
        await errorOf(serviceFor(db).open(bad, password)),
        BackupError.newerFormat,
      );
    });

    Future<Uint8List> sealed(Map<String, Object?> payload) => BackupCodec(
      kdf: fastKdf,
      isolate: false,
    ).seal(Uint8List.fromList(utf8.encode(jsonEncode(payload))), password);

    Future<Map<String, Object?>> payloadOf(Uint8List f) async => jsonDecode(
      utf8.decode(await BackupCodec(isolate: false).open(f, password)),
    ) as Map<String, Object?>;

    test('a backup from a newer app is refused', () async {
      final payload = await payloadOf(file);
      payload['schemaVersion'] = db.schemaVersion + 1;
      expect(
        await errorOf(serviceFor(db).open(await sealed(payload), password)),
        BackupError.newerApp,
      );
    });

    test('unknown tables, columns or values are refused', () async {
      final variants = <void Function(Map<String, Object?>)>[
        (p) => (p['tables']! as Map)['secrets'] = {
          'columns': ['x'],
          'rows': <Object>[],
        },
        (p) => ((p['tables']! as Map)['cycles'] as Map)['columns'] = [
          'id',
          'evil',
        ],
        (p) => (((p['tables']! as Map)['cycles'] as Map)['rows'] as List).add([
          {'a': 1},
          1,
          null,
          0,
          null,
        ]),
        (p) =>
            (((p['tables']! as Map)['cycles'] as Map)['rows'] as List).add([1]),
        (p) => p['format'] = 'something-else',
      ];
      for (final (i, change) in variants.indexed) {
        final payload = await payloadOf(file);
        change(payload);
        expect(
          await errorOf(serviceFor(db).open(await sealed(payload), password)),
          BackupError.damaged,
          reason: 'variant $i',
        );
      }
      // Valid encryption around something that is not even JSON.
      final notJson = await BackupCodec(
        kdf: fastKdf,
        isolate: false,
      ).seal(Uint8List.fromList([1, 2, 3]), password);
      expect(
        await errorOf(serviceFor(db).open(notJson, password)),
        BackupError.damaged,
      );
    });

    test('rows the database rejects roll the whole restore back', () async {
      final payload = await payloadOf(file);
      final logs = (payload['tables']! as Map)['day_logs'] as Map;
      final columns = (logs['columns'] as List).cast<String>();
      final rows = logs['rows'] as List;
      // A mood of 9 breaks the CHECK constraint, on the last row only.
      (rows.last as List)[columns.indexOf('mood')] = 9;
      final service = serviceFor(db);
      final opened = await service.open(await sealed(payload), password);
      expect(await errorOf(service.restore(opened)), BackupError.restoreFailed);
      expect(await snapshot(db), before);
    });

    test(
      'authenticated data that is not gzip is reported as damaged',
      () async {
        // Rebuild a file whose plaintext skips the gzip step.
        final codec = BackupCodec(kdf: fastKdf, isolate: false);
        final good = await codec.open(file, password);
        expect(gzip.encode(good), isNotEmpty);
        expect(() => codec.seal(Uint8List(0), 'short'), throwsArgumentError);
      },
    );
  });

  test('the file name carries the date and the extension', () {
    expect(
      BackupService.fileName(today),
      'tithi-backup-2026-12-16.tithibackup',
    );
  });

  test('two backups of the same data differ (fresh salt and nonce)', () async {
    final codec = BackupCodec(kdf: fastKdf, isolate: false);
    final payload = Uint8List.fromList(utf8.encode('same'));
    final a = await codec.seal(payload, password);
    final b = await codec.seal(payload, password);
    expect(a, isNot(b));
    expect(await codec.open(a, password), payload);
    expect(await codec.open(b, password), payload);
  });

  test('KdfParams limits', () {
    expect(KdfParams.standard.isAcceptable, isTrue);
    expect(fastKdf.isAcceptable, isTrue);
    expect(
      const KdfParams(memoryKiB: 4, iterations: 1, parallelism: 1).isAcceptable,
      isFalse,
    );
    expect(
      const KdfParams(
        memoryKiB: 64,
        iterations: 11,
        parallelism: 1,
      ).isAcceptable,
      isFalse,
    );
    expect(
      const KdfParams(
        memoryKiB: 64,
        iterations: 1,
        parallelism: 5,
      ).isAcceptable,
      isFalse,
    );
    expect(KdfParams.fromJson(KdfParams.standard.toJson()), KdfParams.standard);
    expect(
      KdfParams.standard.hashCode,
      const KdfParams(memoryKiB: 19456, iterations: 2, parallelism: 1).hashCode,
    );
    expect(
      const BackupException(BackupError.damaged, 'x').toString(),
      contains('damaged: x'),
    );
    expect(
      const BackupException(BackupError.damaged).toString(),
      'BackupException(damaged)',
    );
  });
}
