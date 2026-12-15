import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:tithi/app/app.dart';
import 'package:tithi/app/startup_error_app.dart';
import 'package:tithi/core/database/database_providers.dart';
import 'package:tithi/core/database/db_key_manager.dart';
import 'package:tithi/core/database/encrypted_connection.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await startApp();
}

/// Opens the encrypted database, then starts the app. If the database
/// cannot be opened, shows a recovery screen instead of crashing.
Future<void> startApp() async {
  final keyManager = DbKeyManager(const FlutterSecureStorage());
  // Application support (not documents): private to the app, never shown
  // to the user or to other apps.
  final directory = await getApplicationSupportDirectory();
  try {
    final db = await openTithiDatabase(
      directory: directory,
      keyManager: keyManager,
    );
    runApp(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const TithiApp(),
      ),
    );
  } on Object catch (error) {
    runApp(
      StartupErrorApp(
        keyLost: error is DatabaseKeyLostException,
        onStartFresh: () async {
          await deleteDatabaseFiles(directory);
          await keyManager.deleteKey();
          await startApp();
        },
      ),
    );
  }
}
