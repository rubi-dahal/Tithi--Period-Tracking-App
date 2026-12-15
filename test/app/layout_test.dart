import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/database/app_database.dart';

import '../helpers/app_harness.dart';
import '../helpers/test_database.dart';

/// Every screen must lay out without overflow on a small phone (360 dp
/// wide) at normal and at 200% text size. Overflows are reported by Flutter
/// as errors, which fail the test.
void main() {
  late AppDatabase db;

  setUp(() => db = newTestDatabase());
  tearDown(() => closeTestDatabase(db));

  /// Scrolls every visible list to its end, so all children are laid out.
  Future<void> scrollThrough(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      final lists = find
          .byType(Scrollable)
          .hitTestable()
          .evaluate()
          .where(
            (e) => (e.widget as Scrollable).axisDirection == AxisDirection.down,
          )
          .toList();
      if (lists.isEmpty) return;
      await tester.drag(
        find.byElementPredicate((e) => e == lists.first),
        const Offset(0, -600),
      );
      await tester.pumpAndSettle();
    }
  }

  for (final scale in [1.0, 2.0]) {
    group('360 dp wide, text ×$scale', () {
      Future<void> setUpScreen(WidgetTester tester) async {
        usePhoneScreen(tester, logicalSize: const Size(360, 640));
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      }

      testWidgets('onboarding, all four pages', (tester) async {
        await setUpScreen(tester);
        await pumpTithi(tester, db);
        await scrollThrough(tester);
        await tester.ensureVisible(find.byKey(const Key('onboardingStart')));
        await tester.tap(find.byKey(const Key('onboardingStart')));
        await tester.pumpAndSettle();
        for (var page = 1; page < 4; page++) {
          await scrollThrough(tester);
          if (page < 3) {
            await tester.tap(find.byKey(const Key('onboardingNext')));
            await tester.pumpAndSettle();
          }
        }
        expect(find.byKey(const Key('onboardingFinish')), findsOneWidget);
      });

      testWidgets('Today with predictions', (tester) async {
        await setUpScreen(tester);
        await seed(tester, db, periodStarts: regularStarts());
        await pumpTithi(tester, db);
        await scrollThrough(tester);
        expect(find.byKey(const Key('tipsCard')), findsOneWidget);
      });

      testWidgets('Today, late', (tester) async {
        await setUpScreen(tester);
        await seed(
          tester,
          db,
          periodStarts: [
            for (var i = 3; i >= 0; i--) testToday.addDays(-40 - 28 * i),
          ],
        );
        await pumpTithi(tester, db);
        await scrollThrough(tester);
      });

      testWidgets('calendar', (tester) async {
        await setUpScreen(tester);
        await seed(tester, db, periodStarts: regularStarts());
        await pumpTithi(tester, db);
        await tester.tap(find.byKey(const Key('navCalendar')));
        await tester.pumpAndSettle();
        await scrollThrough(tester);
      });

      testWidgets('daily log and pain map', (tester) async {
        await setUpScreen(tester);
        await seed(tester, db);
        await pumpTithi(tester, db);
        goTo(tester, '/log/${testToday.toIso()}');
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('flow_heavy')));
        await tester.pumpAndSettle();
        await scrollThrough(tester);

        goTo(tester, '/log/${testToday.toIso()}/pain');
        await tester.pumpAndSettle();
        await scrollTo(tester, find.byKey(const Key('region_pelvis')));
        await tester.tap(find.byKey(const Key('region_pelvis')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('painSlider')), findsOneWidget);
        await scrollThrough(tester);
      });

      testWidgets('settings', (tester) async {
        await setUpScreen(tester);
        await seed(tester, db);
        await pumpTithi(tester, db);
        await tester.tap(find.byKey(const Key('navSettings')));
        await tester.pumpAndSettle();
        await scrollThrough(tester);
        expect(find.text('Medical disclaimer'), findsOneWidget);
      });
    });
  }
}
