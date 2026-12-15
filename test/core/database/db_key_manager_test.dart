import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tithi/core/database/db_key_manager.dart';

class _MockStorage extends Mock implements FlutterSecureStorage {}

void main() {
  late _MockStorage storage;
  final stored = <String, String>{};

  setUp(() {
    stored.clear();
    storage = _MockStorage();
    when(() => storage.read(key: any(named: 'key')))
        .thenAnswer((i) async => stored[i.namedArguments[#key]]);
    when(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((i) async {
      stored[i.namedArguments[#key] as String] =
          i.namedArguments[#value] as String;
    });
    when(() => storage.delete(key: any(named: 'key')))
        .thenAnswer((i) async => stored.remove(i.namedArguments[#key]));
  });

  test('creates a 256-bit hex key and stores it', () async {
    final manager = DbKeyManager(storage);
    final key = await manager.getOrCreateKey();
    expect(key, hasLength(64));
    expect(DbKeyManager.isValidKey(key), isTrue);
    expect(stored[DbKeyManager.storageKey], key);
  });

  test('returns the same key on later calls', () async {
    final manager = DbKeyManager(storage);
    final first = await manager.getOrCreateKey();
    final second = await manager.getOrCreateKey();
    expect(second, first);
    verify(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).called(1);
  });

  test('two managers generate different keys', () async {
    final a = await DbKeyManager(storage).getOrCreateKey();
    stored.clear();
    final b = await DbKeyManager(storage).getOrCreateKey();
    expect(a, isNot(b));
  });

  test('uses the injected random source', () async {
    final key = await DbKeyManager(storage, random: Random(1)).getOrCreateKey();
    stored.clear();
    final again = await DbKeyManager(
      storage,
      random: Random(1),
    ).getOrCreateKey();
    expect(again, key);
  });

  test('replaces a corrupted stored key', () async {
    stored[DbKeyManager.storageKey] = 'not-a-key';
    final manager = DbKeyManager(storage);
    expect(await manager.hasKey(), isFalse);
    final key = await manager.getOrCreateKey();
    expect(DbKeyManager.isValidKey(key), isTrue);
  });

  test('deleteKey removes the key', () async {
    final manager = DbKeyManager(storage);
    await manager.getOrCreateKey();
    expect(await manager.hasKey(), isTrue);
    await manager.deleteKey();
    expect(await manager.hasKey(), isFalse);
  });

  test('isValidKey rejects wrong length and characters', () {
    expect(DbKeyManager.isValidKey('ab' * 31), isFalse);
    expect(DbKeyManager.isValidKey('AB' * 32), isFalse);
    expect(DbKeyManager.isValidKey('zz' * 32), isFalse);
    expect(DbKeyManager.isValidKey('0f' * 32), isTrue);
  });
}
