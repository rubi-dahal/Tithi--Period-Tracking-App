import 'dart:convert';
import 'dart:isolate';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:tithi/core/time/clock.dart';
import 'package:tithi/features/data_export/domain/backup_codec.dart'
    show KdfParams;
import 'package:tithi/features/security/data/secret_store.dart';
import 'package:tithi/features/security/domain/pin_policy.dart';

/// The result of checking a PIN.
sealed class PinCheck {
  const PinCheck();
}

final class PinCorrect extends PinCheck {
  const PinCorrect();
}

/// Wrong PIN. [blockedUntil] is set once too many wrong tries were made.
final class PinWrong extends PinCheck {
  const PinWrong({required this.failures, this.blockedUntil});

  final int failures;
  final DateTime? blockedUntil;
}

/// Too many wrong tries: no PIN is checked until [until].
final class PinBlocked extends PinCheck {
  const PinBlocked(this.until);

  final DateTime until;
}

/// Stores the app-lock PIN as an Argon2id hash, never the PIN itself, and
/// counts wrong tries so guessing gets slower and slower. Everything lives
/// in the Keystore-backed [SecretStore], not in the database.
class LockStore {
  LockStore(
    this._store, {
    required this._clock,
    this.kdf = defaultKdf,
    this.isolate = true,
    Random? random,
  }) : _random = random ?? Random.secure();

  static const String pinKey = 'tithi.lock.pin.v1';
  static const String failuresKey = 'tithi.lock.failures.v1';
  static const String blockedKey = 'tithi.lock.blocked_until.v1';

  /// Lighter than the backup setting: checked on every unlock, and the
  /// hash is itself kept encrypted by the Keystore.
  static const defaultKdf = KdfParams(
    memoryKiB: 8192,
    iterations: 2,
    parallelism: 1,
  );

  final SecretStore _store;
  final Clock _clock;
  final KdfParams kdf;

  /// Hashes on a background isolate; tests that pump widgets turn it off.
  final bool isolate;
  final Random _random;

  Future<bool> hasPin() async => await _store.read(pinKey) != null;

  /// Saves a new PIN (already checked with [PinPolicy.isValid]) and resets
  /// the wrong-try counter.
  Future<void> setPin(String pin) async {
    if (!PinPolicy.isValid(pin)) throw ArgumentError('Invalid PIN');
    final salt = List.generate(16, (_) => _random.nextInt(256));
    final hash = await _hash(pin, salt, kdf);
    await _store.write(
      pinKey,
      jsonEncode({
        ...kdf.toJson(),
        'salt': base64.encode(salt),
        'hash': base64.encode(hash),
      }),
    );
    await _resetAttempts();
  }

  /// Removes the PIN and the counters (turning the lock off).
  Future<void> clear() async {
    await _store.delete(pinKey);
    await _resetAttempts();
  }

  /// While blocked, the time until another try is allowed.
  Future<DateTime?> blockedUntil() async {
    final raw = await _store.read(blockedKey);
    final until = raw == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(int.parse(raw));
    return until != null && until.isAfter(_clock.now()) ? until : null;
  }

  Future<PinCheck> check(String pin) async {
    final blocked = await blockedUntil();
    if (blocked != null) return PinBlocked(blocked);
    final stored = await _store.read(pinKey);
    if (stored == null) return const PinWrong(failures: 0);
    final json = jsonDecode(stored) as Map<String, Object?>;
    final expected = base64.decode(json['hash']! as String);
    final actual = await _hash(
      pin,
      base64.decode(json['salt']! as String),
      KdfParams.fromJson(json),
    );
    if (_equal(actual, expected)) {
      await _resetAttempts();
      return const PinCorrect();
    }
    final failures = int.parse(await _store.read(failuresKey) ?? '0') + 1;
    await _store.write(failuresKey, '$failures');
    final wait = PinPolicy.waitAfter(failures);
    DateTime? until;
    if (wait > Duration.zero) {
      until = _clock.now().add(wait);
      await _store.write(blockedKey, '${until.millisecondsSinceEpoch}');
    }
    return PinWrong(failures: failures, blockedUntil: until);
  }

  Future<void> _resetAttempts() async {
    await _store.delete(failuresKey);
    await _store.delete(blockedKey);
  }

  Future<List<int>> _hash(String pin, List<int> salt, KdfParams params) {
    final secret = utf8.encode(pin);
    Future<List<int>> run() async {
      final key = await Argon2id(
        parallelism: params.parallelism,
        memory: params.memoryKiB,
        iterations: params.iterations,
        hashLength: 32,
      ).deriveKey(secretKey: SecretKey(secret), nonce: salt);
      return key.extractBytes();
    }

    return isolate ? Isolate.run(run) : run();
  }

  /// Compares in constant time.
  static bool _equal(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}
