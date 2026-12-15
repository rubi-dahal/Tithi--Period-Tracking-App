import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/app/startup_error_app.dart';

void main() {
  Future<int Function()> pump(
    WidgetTester tester, {
    required bool keyLost,
  }) async {
    var resets = 0;
    await tester.pumpWidget(
      StartupErrorApp(keyLost: keyLost, onStartFresh: () async => resets++),
    );
    return () => resets;
  }

  testWidgets('explains a lost key without technical details', (tester) async {
    await pump(tester, keyLost: true);
    expect(find.text('Tithi could not open your data'), findsOneWidget);
    expect(find.textContaining('no longer available'), findsOneWidget);
    expect(find.textContaining('Exception'), findsNothing);
  });

  testWidgets('shows a retry hint for other errors', (tester) async {
    await pump(tester, keyLost: false);
    expect(find.textContaining('closing and reopening'), findsOneWidget);
  });

  testWidgets('cancelling the confirmation deletes nothing', (tester) async {
    final resets = await pump(tester, keyLost: true);
    await tester.tap(find.byKey(const Key('startFresh')));
    await tester.pumpAndSettle();
    expect(find.text('Start fresh?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(resets(), 0);
  });

  testWidgets('confirming runs the reset once', (tester) async {
    final resets = await pump(tester, keyLost: true);
    await tester.tap(find.byKey(const Key('startFresh')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmStartFresh')));
    await tester.pumpAndSettle();
    expect(resets(), 1);
  });
}
