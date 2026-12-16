import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';

/// A file the user picked to open.
class PickedFile {
  const PickedFile(this.name, this.bytes);

  final String name;
  final Uint8List bytes;
}

/// Saving, sharing and opening files through the system's own pickers and
/// share sheet. Tithi never gets storage permission: Android's Storage
/// Access Framework lets the user pick each file. Swapped for a fake in
/// tests.
abstract interface class FileGateway {
  /// Asks the user where to save [bytes]. False if they cancel.
  Future<bool> save({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
  });

  /// Opens the share sheet with [bytes] as a file.
  Future<void> shareFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
  });

  /// Opens the share sheet with plain text.
  Future<void> shareText(String text);

  /// Lets the user pick one file; null if they cancel. Throws
  /// [FileTooLargeException], before reading it, for a file over
  /// [maxBytes].
  Future<PickedFile?> pick({int maxBytes = SystemFileGateway.maxOpenBytes});
}

class SystemFileGateway implements FileGateway {
  const SystemFileGateway();

  /// Backups are a few hundred kilobytes; anything far bigger is not one,
  /// and reading it would only use up memory.
  static const int maxOpenBytes = 64 * 1024 * 1024;

  @override
  Future<bool> save({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
  }) async {
    final uri = await FilePicker.saveFile(
      fileName: fileName,
      bytes: bytes,
      mimeType: mimeType,
    );
    return uri != null;
  }

  @override
  Future<void> shareFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
  }) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, mimeType: mimeType, name: fileName)],
        fileNameOverrides: [fileName],
      ),
    );
  }

  @override
  Future<void> shareText(String text) async {
    await SharePlus.instance.share(ShareParams(text: text));
  }

  @override
  Future<PickedFile?> pick({int maxBytes = maxOpenBytes}) async {
    final file = await FilePicker.pickFile();
    if (file == null) return null;
    final length = await file.length();
    if (length != null && length > maxBytes) {
      throw const FileTooLargeException();
    }
    return PickedFile(file.name, await file.readAsBytes());
  }
}

class FileTooLargeException implements Exception {
  const FileTooLargeException();
}

/// Runs every call of [inner] through [whileAway], so the trip to the
/// system picker or share sheet does not set off the app lock's auto-lock.
class LockAwareFileGateway implements FileGateway {
  const LockAwareFileGateway(this.inner, this.whileAway);

  final FileGateway inner;
  final Future<T> Function<T>(Future<T> Function() action) whileAway;

  @override
  Future<bool> save({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
  }) => whileAway(
    () => inner.save(fileName: fileName, bytes: bytes, mimeType: mimeType),
  );

  @override
  Future<void> shareFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
  }) => whileAway(
    () => inner.shareFile(fileName: fileName, bytes: bytes, mimeType: mimeType),
  );

  @override
  Future<void> shareText(String text) => whileAway(() => inner.shareText(text));

  @override
  Future<PickedFile?> pick({int maxBytes = SystemFileGateway.maxOpenBytes}) =>
      whileAway(() => inner.pick(maxBytes: maxBytes));
}
