import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/app/app.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/database/database_providers.dart';
import 'package:tithi/core/time/clock.dart';

import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = newTestDatabase());
  tearDown(() => db.close());

  Widget app() => ProviderScope(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      clockProvider.overrideWithValue(FixedClock(DateTime(2026, 12, 15, 10))),
    ],
    child: const TithiApp(),
  );

  testWidgets('shows the empty state and the privacy note', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.text('Tithi'), findsOneWidget);
    expect(find.text('No periods logged yet.'), findsOneWidget);
    expect(find.textContaining('encrypted'), findsOneWidget);
  });

  testWidgets('logging a period start updates the summary', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('logPeriodToday')));
    await tester.pumpAndSettle();

    expect(find.text('1 period logged'), findsOneWidget);
    expect(find.text('Latest start: 2026-12-15'), findsOneWidget);
    expect(find.text('Period start saved'), findsOneWidget);
  });

  testWidgets('logging twice on the same day is refused politely', (
    tester,
  ) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('logPeriodToday')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('logPeriodToday')));
    await tester.pumpAndSettle();
    expect(find.text('Already logged for today'), findsOneWidget);
    expect(find.text('1 period logged'), findsOneWidget);
  });

  testWidgets('renders in dark mode', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    final context = tester.element(find.text('No periods logged yet.'));
    expect(Theme.of(context).brightness, Brightness.dark);
  });
}
