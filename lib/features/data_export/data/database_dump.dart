import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/features/data_export/domain/backup_codec.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

/// Reads every table of the database into a plain JSON document, and writes
/// one back.
///
/// Rows are copied column by column as SQLite stores them (ids included), so
/// a restore gives back exactly the same data, not a re-entered version of
/// it.
class DatabaseDump {
  DatabaseDump(this.db);

  final AppDatabase db;

  static const String formatName = 'tithi-backup';

  /// Tables in creation order: parents before the tables that reference
  /// them.
  List<TableInfo<Table, Object?>> get _tables => db.allTables.toList();

  /// Every row of every table, as JSON bytes (UTF-8).
  Future<Uint8List> export({required DateTime createdAt}) async {
    final tables = <String, Object>{};
    await db.transaction(() async {
      for (final table in _tables) {
        final columns = [for (final c in table.$columns) c.name];
        final rows = await db
            .customSelect(
              'SELECT ${columns.map(_quote).join(', ')} '
              'FROM ${_quote(table.actualTableName)} ORDER BY rowid',
            )
            .get();
        tables[table.actualTableName] = {
          'columns': columns,
          'rows': [
            for (final row in rows) [for (final c in columns) row.data[c]],
          ],
        };
      }
    });
    return Uint8List.fromList(
      utf8.encode(
        jsonEncode({
          'format': formatName,
          'schemaVersion': db.schemaVersion,
          'createdAt': createdAt.toUtc().toIso8601String(),
          'tables': tables,
        }),
      ),
    );
  }

  /// Checks [bytes] fully, then replaces all data with it in one
  /// transaction. On any problem the database is left exactly as it was and
  /// a [BackupException] is thrown.
  Future<BackupSummary> restore(Uint8List bytes) async {
    final parsed = _parse(bytes);
    try {
      await db.transaction(() async {
        // Install-local: once the Ask Tithi suggestions were shown on this
        // phone, restoring an older backup must not bring them back. Read
        // as raw SQL, so a damaged settings row cannot stop a restore.
        final tipsRow = await db
            .customSelect(
              'SELECT ask_tithi_suggestions_seen AS seen FROM settings '
              'WHERE id = 1',
            )
            .getSingleOrNull();
        final tipsSeen = tipsRow?.read<bool>('seen') ?? false;
        for (final table in _tables.reversed) {
          await db.customStatement(
            'DELETE FROM ${_quote(table.actualTableName)}',
          );
        }
        await db.batch((b) {
          for (final table in _tables) {
            final data = parsed.tables[table.actualTableName];
            if (data == null) continue;
            final sql =
                'INSERT INTO ${_quote(table.actualTableName)} '
                '(${data.columns.map(_quote).join(', ')}) '
                'VALUES (${List.filled(data.columns.length, '?').join(', ')})';
            for (final row in data.rows) {
              b.customStatement(sql, row);
            }
          }
        });
        // A backup from an older version may lack newer tables or rows:
        // add the defaults (this changes nothing for a current backup).
        await db.seedDefaults();
        // Backups made before schema v8 use the old palette names.
        await db.customStatement(
          'UPDATE settings SET theme = ? WHERE id = 1 AND theme NOT IN '
          '(${List.filled(ThemeChoice.values.length, '?').join(', ')})',
          [
            ThemeChoice.dustyRose.name,
            for (final t in ThemeChoice.values) t.name,
          ],
        );
        if (tipsSeen) {
          await db.customStatement(
            'UPDATE settings SET ask_tithi_suggestions_seen = 1 WHERE id = 1',
          );
        }
      });
    } on Object catch (e) {
      throw BackupException(
        BackupError.restoreFailed,
        e.runtimeType.toString(),
      );
    }
    db.notifyUpdates({for (final t in _tables) TableUpdate.onTable(t)});
    return parsed.summary;
  }

  /// Reads the counts shown before the user confirms a restore, without
  /// changing anything.
  BackupSummary preview(Uint8List bytes) => _parse(bytes).summary;

  _Parsed _parse(Uint8List bytes) {
    final Object? json;
    try {
      json = jsonDecode(utf8.decode(bytes));
    } on Object {
      throw const BackupException(BackupError.damaged, 'payload json');
    }
    if (json is! Map<String, Object?> || json['format'] != formatName) {
      throw const BackupException(BackupError.damaged, 'payload format');
    }
    final version = json['schemaVersion'];
    if (version is! int || version < 1) {
      throw const BackupException(BackupError.damaged, 'schema version');
    }
    if (version > db.schemaVersion) {
      throw const BackupException(BackupError.newerApp);
    }
    final createdAt = DateTime.tryParse('${json['createdAt']}');
    final rawTables = json['tables'];
    if (createdAt == null || rawTables is! Map<String, Object?>) {
      throw const BackupException(BackupError.damaged, 'payload fields');
    }
    final known = {for (final t in _tables) t.actualTableName: t};
    final tables = <String, _TableData>{};
    for (final MapEntry(:key, :value) in rawTables.entries) {
      final table = known[key];
      if (table == null || value is! Map<String, Object?>) {
        throw BackupException(BackupError.damaged, 'table $key');
      }
      final columns = value['columns'];
      final rows = value['rows'];
      final allowed = {for (final c in table.$columns) c.name};
      if (columns is! List ||
          columns.isEmpty ||
          rows is! List ||
          columns.any((c) => c is! String || !allowed.contains(c)) ||
          columns.toSet().length != columns.length) {
        throw BackupException(BackupError.damaged, 'columns of $key');
      }
      final checked = <List<Object?>>[];
      for (final row in rows) {
        if (row is! List ||
            row.length != columns.length ||
            row.any((v) => v != null && v is! num && v is! String)) {
          throw BackupException(BackupError.damaged, 'row of $key');
        }
        checked.add(row);
      }
      tables[key] = _TableData(columns.cast<String>(), checked);
    }
    int count(String table) => tables[table]?.rows.length ?? 0;
    return _Parsed(
      tables,
      BackupSummary(
        createdAt: createdAt,
        schemaVersion: version,
        periods: count(db.cycles.actualTableName),
        loggedDays: count(db.dayLogs.actualTableName),
        symptomEntries: count(db.symptomLogs.actualTableName),
      ),
    );
  }

  static String _quote(String name) => '"${name.replaceAll('"', '""')}"';
}

/// What a backup holds, shown before a restore.
class BackupSummary {
  const BackupSummary({
    required this.createdAt,
    required this.schemaVersion,
    required this.periods,
    required this.loggedDays,
    required this.symptomEntries,
  });

  final DateTime createdAt;
  final int schemaVersion;
  final int periods;
  final int loggedDays;
  final int symptomEntries;
}

class _TableData {
  const _TableData(this.columns, this.rows);

  final List<String> columns;
  final List<List<Object?>> rows;
}

class _Parsed {
  const _Parsed(this.tables, this.summary);

  final Map<String, _TableData> tables;
  final BackupSummary summary;
}
