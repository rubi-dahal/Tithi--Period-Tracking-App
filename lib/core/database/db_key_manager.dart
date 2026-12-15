import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Creates, stores and deletes the database encryption key.
///
/// The key is 32 random bytes from a cryptographically secure generator,
/// kept in flutter_secure_storage, which on Android encrypts it with a key
/// held in the Android Keystore. The key never leaves the device and is
/// never logged.
class DbKeyManager {
  DbKeyManager(this._storage, {Random? random})
    : _random = random ?? Random.secure();

  static const String storageKey = 'tithi.db_key.v1';
  static const int keyLengthBytes = 32;

  final FlutterSecureStorage _storage;
  final Random _random;

  /// Returns the existing key, or creates and stores a new one.
  ///
  /// The key is 64 lowercase hex characters (256 bits).
  Future<String> getOrCreateKey() async {
    final existing = await _storage.read(key: storageKey);
    if (existing != null && isValidKey(existing)) return existing;
    final key = _generate();
    await _storage.write(key: storageKey, value: key);
    return key;
  }

  /// Whether a key exists already (used to detect a lost key at startup).
  Future<bool> hasKey() async {
    final existing = await _storage.read(key: storageKey);
    return existing != null && isValidKey(existing);
  }

  Future<void> deleteKey() => _storage.delete(key: storageKey);

  static bool isValidKey(String key) =>
      key.length == keyLengthBytes * 2 && _hex.hasMatch(key);

  static final RegExp _hex = RegExp(r'^[0-9a-f]+$');

  String _generate() {
    final buffer = StringBuffer();
    for (var i = 0; i < keyLengthBytes; i++) {
      buffer.write(_random.nextInt(256).toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }
}
