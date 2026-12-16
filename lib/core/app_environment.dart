import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tithi/features/security/data/secret_store.dart';

/// Where the app keeps its files and secrets, and how to start it again
/// from scratch. Set up by `main.dart`; tests provide their own.
class AppEnvironment {
  const AppEnvironment({
    required this.dataDirectory,
    required this.cacheDirectory,
    required this.secrets,
    required this.restart,
  });

  /// The private folder holding the encrypted database.
  final Directory dataDirectory;

  /// The app's cache folder (shared and picked files are copied there).
  final Future<Directory> Function() cacheDirectory;

  /// Keystore-backed secrets: the database key, the PIN hash.
  final SecretStore secrets;

  /// Opens a fresh database and shows onboarding (after delete-all).
  final Future<void> Function() restart;
}

final appEnvironmentProvider = Provider<AppEnvironment>(
  (ref) => throw UnimplementedError('appEnvironmentProvider is set in main'),
);

final secretStoreProvider = Provider<SecretStore>(
  (ref) => ref.watch(appEnvironmentProvider).secrets,
);
