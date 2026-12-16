import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/features/data_export/domain/backup_codec.dart';
import 'package:tithi/features/security/data/lock_store.dart';
import 'package:tithi/features/security/data/secret_store.dart';
import 'package:tithi/features/security/domain/pin_policy.dart';

import '../../helpers/fake_platform.dart';

void main() {
  late MemorySecretStore secrets;
  late MutableClock clock;
  late LockStore store;

  setUp(() {
    secrets = MemorySecretStore();
    clock = MutableClock(DateTime(2026, 12, 16, 9));
    store = LockStore(
      secrets,
      clock: clock,
      kdf: const KdfParams(memoryKiB: 64, iterations: 1, parallelism: 1),
      isolate: false,
    );
  });

  group('PinPolicy', () {
    test('4 to 8 digits only', () {
      for (final ok in ['1234', '00000000', '908172']) {
        expect(PinPolicy.isValid(ok), isTrue, reason: ok);
      }
      for (final bad in ['123', '123456789', '12a4', '', '12 34', '١٢٣٤']) {
        expect(PinPolicy.isValid(bad), isFalse, reason: bad);
      }
    });

    test('waits grow after 4 free tries, up to 15 minutes', () {
      expect(
        [for (var f = 1; f <= 11; f++) PinPolicy.waitAfter(f).inSeconds],
        [0, 0, 0, 0, 30, 60, 120, 240, 480, 900, 900],
      );
      expect(PinPolicy.waitAfter(50), PinPolicy.maxWait);
    });
  });

  test('the PIN is stored only as a salted hash', () async {
    expect(await store.hasPin(), isFalse);
    await store.setPin('482916');
    expect(await store.hasPin(), isTrue);
    final stored = secrets.values[LockStore.pinKey]!;
    expect(stored, isNot(contains('482916')));
    expect(stored, contains('"salt"'));
    expect(() => store.setPin('12'), throwsArgumentError);
  });

  test('the same PIN gets a different hash each time', () async {
    await store.setPin('1234');
    final first = secrets.values[LockStore.pinKey];
    await store.setPin('1234');
    expect(secrets.values[LockStore.pinKey], isNot(first));
  });

  test('right and wrong PINs', () async {
    await store.setPin('1234');
    expect(await store.check('1234'), isA<PinCorrect>());
    final wrong = await store.check('4321');
    expect(wrong, isA<PinWrong>());
    expect((wrong as PinWrong).failures, 1);
    expect(wrong.blockedUntil, isNull);
    // A right PIN resets the count.
    expect(await store.check('1234'), isA<PinCorrect>());
    expect(((await store.check('0000')) as PinWrong).failures, 1);
  });

  test('too many wrong tries block checking, even of the right PIN', () async {
    await store.setPin('1234');
    for (var i = 1; i <= 4; i++) {
      final r = await store.check('9999') as PinWrong;
      expect(r.blockedUntil, isNull, reason: 'try $i');
    }
    final fifth = await store.check('9999') as PinWrong;
    expect(fifth.blockedUntil, clock.now().add(const Duration(seconds: 30)));

    final blocked = await store.check('1234');
    expect(blocked, isA<PinBlocked>());
    expect(await store.blockedUntil(), fifth.blockedUntil);

    clock.advance(const Duration(seconds: 31));
    expect(await store.blockedUntil(), isNull);
    // The next wrong try waits longer.
    final sixth = await store.check('9999') as PinWrong;
    expect(sixth.blockedUntil, clock.now().add(const Duration(minutes: 1)));
    clock.advance(const Duration(minutes: 2));
    expect(await store.check('1234'), isA<PinCorrect>());
    expect(secrets.values.containsKey(LockStore.failuresKey), isFalse);
  });

  test('the block survives a restart of the app', () async {
    await store.setPin('1234');
    for (var i = 0; i < 5; i++) {
      await store.check('0000');
    }
    final again = LockStore(
      secrets,
      clock: clock,
      kdf: const KdfParams(memoryKiB: 64, iterations: 1, parallelism: 1),
      isolate: false,
    );
    expect(await again.check('1234'), isA<PinBlocked>());
  });

  test('clearing removes the PIN and the counters', () async {
    await store.setPin('1234');
    await store.check('0000');
    await store.clear();
    expect(secrets.values, isEmpty);
    expect(await store.check('1234'), isA<PinWrong>());
  });

  test('the real Argon2id setting works on a background isolate', () async {
    final real = LockStore(secrets, clock: clock);
    await real.setPin('2468');
    expect(await real.check('2468'), isA<PinCorrect>());
    expect(await real.check('2469'), isA<PinWrong>());
  });

  test('MemorySecretStore', () async {
    await secrets.write('a', '1');
    expect(await secrets.read('a'), '1');
    await secrets.delete('a');
    expect(await secrets.read('a'), isNull);
    await secrets.write('b', '2');
    await secrets.deleteAll();
    expect(secrets.values, isEmpty);
  });
}
