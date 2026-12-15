import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mocktail/mocktail.dart';

/// In-memory stand-in for the Keystore-backed secure storage.
class FakeSecureStorage extends Mock implements FlutterSecureStorage {
  FakeSecureStorage() {
    when(() => read(key: any(named: 'key')))
        .thenAnswer((i) async => values[i.namedArguments[#key]]);
    when(
      () => write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((i) async {
      final value = i.namedArguments[#value] as String?;
      final key = i.namedArguments[#key] as String;
      if (value == null) {
        values.remove(key);
      } else {
        values[key] = value;
      }
    });
    when(() => delete(key: any(named: 'key')))
        .thenAnswer((i) async => values.remove(i.namedArguments[#key]));
  }

  final Map<String, String> values = {};
}
