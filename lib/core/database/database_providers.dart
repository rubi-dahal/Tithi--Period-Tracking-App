import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/database/db_key_manager.dart';

final secureStorageProvider = Provider<FlutterSecureStorage>(
  (ref) => const FlutterSecureStorage(),
);

final dbKeyManagerProvider = Provider<DbKeyManager>(
  (ref) => DbKeyManager(ref.watch(secureStorageProvider)),
);

/// The open database. `bootstrap()` opens the encrypted database before the
/// app starts and overrides this provider with it; tests override it with
/// an in-memory database.
final appDatabaseProvider = Provider<AppDatabase>(
  (ref) => throw StateError(
    'appDatabaseProvider was read before bootstrap() opened the database',
  ),
);
