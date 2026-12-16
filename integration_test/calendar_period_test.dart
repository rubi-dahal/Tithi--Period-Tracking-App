import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/main.dart' as app;

/// Runs on a real phone or emulator:
///   flutter test integration_test/calendar_period_test.dart
/// Adds a period in a month three years ago (well away from real data), sees
/// it on the calendar, edits it, and deletes it again, leaving nothing
/// behind.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('add a period in a past month, edit it, delete it', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await app.main();
    await tester.pumpAndSettle();

    final skip = find.byKey(const Key('onboardingSkipAll'));
    if (skip.evaluate().isNotEmpty) {
      await tester.ensureVisible(skip);
      await tester.tap(skip);
      await tester.pumpAndSettle();
    }

    await tester.tap(find.byKey(const Key('navCalendar')));
    await tester.pumpAndSettle();

    // Jump to March, three years ago.
    final year = DateTime.now().year - 3;
    await tester.tap(find.byKey(const Key('chooseMonth')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('$year'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 12; i++) {
      final title = tester
          .widget<Text>(find.byKey(const Key('monthTitle')))
          .data!;
      if (title.startsWith('March')) break;
      await tester.tap(find.byKey(const Key('prevMonth')));
      await tester.pumpAndSettle();
    }
    expect(find.text('March $year'), findsOneWidget);

    String iso(int day) => '$year-03-${day.toString().padLeft(2, '0')}';
    Finder cell(int day) => find.byKey(Key('day_${iso(day)}'));
    bool isPeriod(int day) =>
        tester.getSemantics(cell(day)).label.contains(', period');

    Future<void> tapDay(int day, String action) async {
      await tester.tap(cell(day));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key(action)));
      await tester.pumpAndSettle();
    }

    Future<void> save() async {
      await tester.ensureVisible(find.byKey(const Key('periodSave')));
      await tester.tap(find.byKey(const Key('periodSave')));
      await tester.pumpAndSettle();
    }

    expect(isPeriod(10), isFalse, reason: 'start from a free month');

    // Add 10 March (5 days, the usual length).
    await tapDay(10, 'dayActionStart');
    await save();
    expect(isPeriod(10), isTrue);
    expect(isPeriod(14), isTrue);
    expect(isPeriod(15), isFalse);

    // Edit: it ended on the 16th.
    await tapDay(16, 'dayActionEnd');
    await save();
    expect(isPeriod(16), isTrue);

    // Delete it.
    await tapDay(12, 'dayActionEditPeriod');
    await tester.ensureVisible(find.byKey(const Key('periodDelete')));
    await tester.tap(find.byKey(const Key('periodDelete')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('periodDeleteConfirm')));
    await tester.pumpAndSettle();
    for (final d in [10, 12, 16]) {
      expect(isPeriod(d), isFalse);
    }
    semantics.dispose();
  });
}
