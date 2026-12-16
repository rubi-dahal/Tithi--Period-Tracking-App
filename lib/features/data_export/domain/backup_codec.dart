import 'dart:convert';
import 'dart:io' show gzip;
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:meta/meta.dart';

/// Why a backup could not be made or opened. Each has its own message, so the
/// user always knows what happened and that nothing was changed.
enum BackupError {
  /// The file does not start like a Tithi backup.
  notABackup,

  /// The file was made by a newer version of the backup format.
  newerFormat,

  /// The file was made by a newer version of Tithi (a newer database).
  newerApp,

  /// The file is cut short or its header cannot be read.
  damaged,

  /// Decryption failed: the password is wrong, or the encrypted part was
  /// changed. AES-GCM cannot tell these apart, and nor do we.
  wrongPasswordOrDamaged,

  /// The backup opened, but its contents could not be written; the existing
  /// data was left as it was.
  restoreFailed,
}

class BackupException implements Exception {
  const BackupException(this.error, [this.detail]);

  final BackupError error;

  /// For logs and tests only; never shown to the user and never contains
  /// health data.
  final String? detail;

  @override
  String toString() =>
      'BackupException(${error.name}${detail == null ? '' : ': $detail'})';
}

/// Argon2id settings. Stored in each file, so they can be raised later
/// without breaking older backups.
@immutable
class KdfParams {
  const KdfParams({
    required this.memoryKiB,
    required this.iterations,
    required this.parallelism,
  });

  /// OWASP's second recommended Argon2id setting (19 MiB, 2 passes, 1 lane):
  /// about a second on a mid-range phone, so a stolen file is slow to guess.
  static const standard = KdfParams(
    memoryKiB: 19456,
    iterations: 2,
    parallelism: 1,
  );

  /// Upper limits accepted when opening a file, so a crafted file cannot
  /// make the phone run out of memory or spin for minutes.
  static const maxMemoryKiB = 262144;
  static const maxIterations = 10;
  static const maxParallelism = 4;

  final int memoryKiB;
  final int iterations;
  final int parallelism;

  bool get isAcceptable =>
      parallelism >= 1 &&
      parallelism <= maxParallelism &&
      iterations >= 1 &&
      iterations <= maxIterations &&
      memoryKiB >= 8 * parallelism &&
      memoryKiB <= maxMemoryKiB;

  Map<String, Object> toJson() => {
    'm': memoryKiB,
    't': iterations,
    'p': parallelism,
  };

  static KdfParams fromJson(Map<String, Object?> json) => KdfParams(
    memoryKiB: json['m']! as int,
    iterations: json['t']! as int,
    parallelism: json['p']! as int,
  );

  @override
  bool operator ==(Object other) =>
      other is KdfParams &&
      other.memoryKiB == memoryKiB &&
      other.iterations == iterations &&
      other.parallelism == parallelism;

  @override
  int get hashCode => Object.hash(memoryKiB, iterations, parallelism);
}

/// Encrypts and decrypts backup files.
///
/// Layout, all of it covered by the AES-GCM tag:
///
///     "TITHIBAK"            8 bytes, the magic
///     format version        1 byte (1)
///     header length         2 bytes, big-endian
///     header                JSON: kdf, m, t, p, salt, cipher, nonce
///     ciphertext            AES-256-GCM of gzip(payload)
///     tag                   16 bytes
///
/// The key is Argon2id(password, salt). The magic, version and header are
/// the associated data, so changing the Argon2 settings or the nonce makes
/// decryption fail. Only vetted primitives from package:cryptography are
/// used; nothing here is home-made crypto.
class BackupCodec {
  BackupCodec({
    this.kdf = KdfParams.standard,
    Random? random,
    this.isolate = true,
  }) : _random = random ?? Random.secure();

  static final Uint8List magic = Uint8List.fromList(ascii.encode('TITHIBAK'));
  static const int formatVersion = 1;
  static const int minPasswordLength = 8;
  static const int saltLength = 16;
  static const int nonceLength = 12;
  static const int tagLength = 16;
  static const String fileExtension = 'tithibackup';

  /// Settings used for new files.
  final KdfParams kdf;

  /// Runs Argon2id on a background isolate so the screen stays smooth.
  /// Tests that pump widgets turn this off.
  final bool isolate;

  final Random _random;
  static final _aes = AesGcm.with256bits();

  /// Compresses and encrypts [payload] with [password].
  Future<Uint8List> seal(Uint8List payload, String password) async {
    if (password.length < minPasswordLength) {
      throw ArgumentError('Password shorter than $minPasswordLength');
    }
    final salt = _bytes(saltLength);
    final nonce = _bytes(nonceLength);
    final header = utf8.encode(
      jsonEncode({
        'kdf': 'argon2id',
        ...kdf.toJson(),
        'salt': base64.encode(salt),
        'cipher': 'aes-256-gcm',
        'nonce': base64.encode(nonce),
      }),
    );
    final prefix = BytesBuilder(copy: false)
      ..add(magic)
      ..addByte(formatVersion)
      ..add([header.length >> 8, header.length & 0xff])
      ..add(header);
    final aad = prefix.toBytes();
    final key = await _deriveKey(password, salt, kdf);
    final box = await _aes.encrypt(
      gzip.encode(payload),
      secretKey: SecretKey(key),
      nonce: nonce,
      aad: aad,
    );
    return (BytesBuilder(copy: false)
          ..add(aad)
          ..add(box.cipherText)
          ..add(box.mac.bytes))
        .toBytes();
  }

  /// Decrypts a file made by [seal]. Throws [BackupException].
  Future<Uint8List> open(Uint8List file, String password) async {
    if (file.length < magic.length ||
        !_equal(file.sublist(0, magic.length), magic)) {
      throw const BackupException(BackupError.notABackup);
    }
    const fixed = 8 + 1 + 2;
    if (file.length < fixed) {
      throw const BackupException(BackupError.damaged, 'short prefix');
    }
    final version = file[8];
    if (version > formatVersion) {
      throw const BackupException(BackupError.newerFormat);
    }
    if (version < 1) {
      throw const BackupException(BackupError.damaged, 'format version');
    }
    final headerLength = (file[9] << 8) | file[10];
    final bodyStart = fixed + headerLength;
    if (file.length < bodyStart + tagLength) {
      throw const BackupException(BackupError.damaged, 'truncated');
    }
    final ({KdfParams kdf, List<int> salt, List<int> nonce}) header;
    try {
      header = _parseHeader(file.sublist(fixed, bodyStart));
    } on BackupException {
      rethrow;
    } on Object {
      throw const BackupException(BackupError.damaged, 'header');
    }
    final key = await _deriveKey(password, header.salt, header.kdf);
    final List<int> compressed;
    try {
      compressed = await _aes.decrypt(
        SecretBox(
          file.sublist(bodyStart, file.length - tagLength),
          nonce: header.nonce,
          mac: Mac(file.sublist(file.length - tagLength)),
        ),
        secretKey: SecretKey(key),
        aad: file.sublist(0, bodyStart),
      );
    } on SecretBoxAuthenticationError {
      throw const BackupException(BackupError.wrongPasswordOrDamaged);
    }
    try {
      return Uint8List.fromList(gzip.decode(compressed));
    } on Object {
      // Authenticated but not gzip: only a buggy writer could do this.
      throw const BackupException(BackupError.damaged, 'gzip');
    }
  }

  static ({KdfParams kdf, List<int> salt, List<int> nonce}) _parseHeader(
    List<int> bytes,
  ) {
    final json = jsonDecode(utf8.decode(bytes)) as Map<String, Object?>;
    if (json['kdf'] != 'argon2id' || json['cipher'] != 'aes-256-gcm') {
      throw const BackupException(BackupError.newerFormat, 'algorithm');
    }
    final kdf = KdfParams.fromJson(json);
    final salt = base64.decode(json['salt']! as String);
    final nonce = base64.decode(json['nonce']! as String);
    if (!kdf.isAcceptable ||
        salt.length != saltLength ||
        nonce.length != nonceLength) {
      throw const BackupException(BackupError.damaged, 'header values');
    }
    return (kdf: kdf, salt: salt, nonce: nonce);
  }

  Future<List<int>> _deriveKey(
    String password,
    List<int> salt,
    KdfParams params,
  ) {
    final secret = utf8.encode(password);
    Future<List<int>> derive() => _argon2(secret, salt, params);
    return isolate ? Isolate.run(derive) : derive();
  }

  static Future<List<int>> _argon2(
    List<int> secret,
    List<int> salt,
    KdfParams params,
  ) async {
    final key = await Argon2id(
      parallelism: params.parallelism,
      memory: params.memoryKiB,
      iterations: params.iterations,
      hashLength: 32,
    ).deriveKey(secretKey: SecretKey(secret), nonce: salt);
    return key.extractBytes();
  }

  Uint8List _bytes(int n) =>
      Uint8List.fromList(List.generate(n, (_) => _random.nextInt(256)));

  static bool _equal(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
