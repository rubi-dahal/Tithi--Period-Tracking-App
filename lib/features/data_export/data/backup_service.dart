import 'dart:typed_data';

import 'package:tithi/core/time/clock.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/data_export/data/database_dump.dart';
import 'package:tithi/features/data_export/domain/backup_codec.dart';

/// A backup file that decrypted and checked out, waiting for the user to
/// confirm the restore.
class OpenedBackup {
  const OpenedBackup(this.payload, this.summary);

  final Uint8List payload;
  final BackupSummary summary;
}

/// Makes encrypted backup files of the whole database and restores them.
class BackupService {
  BackupService({required this.dump, required this.codec, required this.clock});

  final DatabaseDump dump;
  final BackupCodec codec;
  final Clock clock;

  static const String mimeType = 'application/octet-stream';

  /// The suggested file name, e.g. `tithi-backup-2026-12-16.tithibackup`.
  static String fileName(LocalDate day) =>
      'tithi-backup-$day.${BackupCodec.fileExtension}';

  /// Every table, encrypted with [password].
  Future<Uint8List> create(String password) async =>
      codec.seal(await dump.export(createdAt: clock.now()), password);

  /// Decrypts and checks [file] without changing any data. Throws
  /// [BackupException].
  Future<OpenedBackup> open(Uint8List file, String password) async {
    final payload = await codec.open(file, password);
    return OpenedBackup(payload, dump.preview(payload));
  }

  /// Replaces all data with [backup]. All or nothing.
  Future<BackupSummary> restore(OpenedBackup backup) =>
      dump.restore(backup.payload);
}
