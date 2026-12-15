import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:tithi/core/database/encrypted_connection.dart';
import 'package:tithi/main.dart' as app;

/// Runs on a real phone or emulator:
///   flutter test integration_test/app_launch_test.dart
/// It starts the real app (real Keystore key, real SQLCipher database file).
/// It works on a fresh install (goes through onboarding) and on a phone that
/// already has data (starts on Today).
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('launch, onboard, log today in 3 taps, see it in the '
      'calendar; the database file is encrypted', (tester) async {
    await app.main();
    await tester.pumpAndSettle();

    final skip = find.byKey(const Key('onboardingSkipAll'));
    if (skip.evaluate().isNotEmpty) {
      expect(find.text('Welcome to Tithi'), findsOneWidget);
      await tester.ensureVisible(skip);
      await tester.tap(skip);
      await tester.pumpAndSettle();
    }

    // Today → Log today → Medium → Done.
    expect(find.byKey(const Key('logToday')), findsOneWidget);
    await tester.tap(find.byKey(const Key('logToday')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('flow_medium')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('logDone')));
    await tester.pumpAndSettle();

    expect(find.text("Edit today's log"), findsOneWidget);
    expect(find.byKey(const Key('moon')), findsOneWidget);

    await tester.tap(find.byKey(const Key('navCalendar')));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp('today, period')), findsOneWidget);

    final dir = await getApplicationSupportDirectory();
    final file = File(p.join(dir.path, databaseFileName));
    expect(file.existsSync(), isTrue);
    final header = String.fromCharCodes(file.readAsBytesSync().take(15));
    expect(header, isNot('SQLite format 3'));
  });
}
