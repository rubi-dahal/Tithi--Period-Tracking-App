import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/main.dart' as app;

/// Frame timings while using the main screens. Run in profile mode on the
/// phone (debug-mode timings are meaningless):
///   flutter drive --profile --driver=test_driver/integration_test.dart \
///     --target=integration_test/performance_test.dart
/// Results are written to build/home_and_calendar.json; the Phase 3 goal
/// is 90th-percentile frame build and raster times under 16 ms (60 fps).
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('scroll Today, page the calendar, open a log', (tester) async {
    await app.main();
    await tester.pumpAndSettle();

    final skip = find.byKey(const Key('onboardingSkipAll'));
    if (skip.evaluate().isNotEmpty) {
      await tester.ensureVisible(skip);
      await tester.tap(skip);
      await tester.pumpAndSettle();
    }

    await binding.watchPerformance(() async {
      final today = find.byType(Scrollable).first;
      for (var i = 0; i < 3; i++) {
        await tester.fling(today, const Offset(0, -500), 1500);
        await tester.pumpAndSettle();
        await tester.fling(today, const Offset(0, 500), 1500);
        await tester.pumpAndSettle();
      }

      await tester.tap(find.byKey(const Key('navCalendar')));
      await tester.pumpAndSettle();
      for (var i = 0; i < 6; i++) {
        await tester.tap(find.byKey(const Key('prevMonth')));
        await tester.pumpAndSettle();
      }
      for (var i = 0; i < 6; i++) {
        await tester.tap(find.byKey(const Key('nextMonth')));
        await tester.pumpAndSettle();
      }

      await tester.tap(find.byKey(const Key('navToday')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('logToday')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('logDone')));
      await tester.pumpAndSettle();
    }, reportKey: 'home_and_calendar');
  });
}
