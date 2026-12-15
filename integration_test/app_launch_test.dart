import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:tithi/core/database/encrypted_connection.dart';
import 'package:tithi/main.dart' as app;

/// Runs on a real phone or emulator:
///   flutter test integration_test
/// It starts the real app (real Keystore key, real SQLCipher database file).
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app launches, logs a period, and the file is encrypted', (
    tester,
  ) async {
    await app.main();
    await tester.pumpAndSettle();

    expect(find.text('Tithi'), findsWidgets);
    final button = find.byKey(const Key('logPeriodToday'));
    expect(button, findsOneWidget);

    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('cycleSummary')), findsOneWidget);

    final dir = await getApplicationSupportDirectory();
    final file = File(p.join(dir.path, databaseFileName));
    expect(file.existsSync(), isTrue);
    final header = String.fromCharCodes(file.readAsBytesSync().take(15));
    expect(header, isNot('SQLite format 3'));
  });
}
