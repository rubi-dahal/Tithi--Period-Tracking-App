import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/database/app_database.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = newTestDatabase());
  tearDown(() => closeTestDatabase(db));

  Future<void> openCalendar(WidgetTester tester) async {
    await pumpTithi(tester, db);
    await tester.tap(find.byKey(const Key('navCalendar')));
    await tester.pumpAndSettle();
  }

  String title(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('monthTitle'))).data!;

  testWidgets('opens on the current month and pages both ways', (tester) async {
    await seed(tester, db);
    await openCalendar(tester);
    expect(title(tester), 'December 2026');
    await tester.tap(find.byKey(const Key('nextMonth')));
    await tester.pumpAndSettle();
    expect(title(tester), 'January 2027');
    await tester.tap(find.byKey(const Key('prevMonth')));
    await tester.tap(find.byKey(const Key('prevMonth')));
    await tester.pumpAndSettle();
    expect(title(tester), 'November 2026');
  });

  testWidgets('month arrows have screen-reader names', (tester) async {
    await seed(tester, db);
    await openCalendar(tester);
    expect(find.byTooltip('Previous month'), findsOneWidget);
    expect(find.byTooltip('Next month'), findsOneWidget);
  });

  testWidgets('logged, predicted and fertile days are described', (
    tester,
  ) async {
    await seed(tester, db, periodStarts: regularStarts());
    await openCalendar(tester);
    // Last period: 5-9 December.
    expect(
      find.bySemanticsLabel('Saturday, December 5, period'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(RegExp('December 2[0-3], fertile window estimate')),
      findsWidgets,
    );
    // Next period expected 2 January (range 1-3 Jan, drawn to 6 Jan).
    await tester.tap(find.byKey(const Key('nextMonth')));
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel('Saturday, January 2, predicted period'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(RegExp(r'January 1[0-9]$')),
      findsWidgets,
      reason: 'later days are plain',
    );
  });

  testWidgets('tapping a past day opens its log', (tester) async {
    await seed(tester, db);
    await openCalendar(tester);
    await tester.tap(find.byKey(const Key('day_2026-12-03')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('dayActionLog')));
    await tester.pumpAndSettle();
    expect(currentLocation(tester), '/log/2026-12-03');
    expect(find.text('Thursday, December 3'), findsOneWidget);
  });

  testWidgets('future days cannot be opened for logging', (tester) async {
    await seed(tester, db);
    await openCalendar(tester);
    await tester.tap(find.byKey(const Key('day_2026-12-20')));
    await tester.pumpAndSettle();
    expect(currentLocation(tester), '/calendar');
  });
}
