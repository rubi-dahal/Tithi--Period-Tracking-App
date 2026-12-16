import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/time/clock.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/daily_log/data/drift_day_log_repository.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/tracking/data/drift_symptom_repository.dart';
import 'package:tithi/features/tracking/domain/symptom.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = newTestDatabase());
  tearDown(() => closeTestDatabase(db));

  Future<void> openInsights(WidgetTester tester) async {
    await pumpTithi(tester, db);
    await tester.tap(find.byKey(const Key('navInsights')));
    await tester.pumpAndSettle();
  }

  /// Six regular 28-day cycles (5 finished), the last starting 10 days ago.
  List<LocalDate> sixCycles() => [
    for (var i = 5; i >= 0; i--) testToday.addDays(-10 - 28 * i),
  ];

  testWidgets('with no history, every card says how much data it needs', (
    tester,
  ) async {
    await seed(tester, db);
    await openInsights(tester);
    expect(currentLocation(tester), '/insights');
    const needsCycles =
        'Needs 3 finished cycles; you have 0 so far. Keep logging '
        'your periods.';
    for (final card in ['insightCycles', 'insightSymptoms', 'insightLeads']) {
      await scrollTo(tester, find.byKey(Key(card)));
      expect(
        find.descendant(
          of: find.byKey(Key(card)),
          matching: find.text(needsCycles),
        ),
        findsOneWidget,
        reason: card,
      );
    }
    await scrollTo(tester, find.byKey(const Key('insightUnusual')));
    expect(
      find.descendant(
        of: find.byKey(const Key('insightUnusual')),
        matching: find.textContaining('Needs 6 finished cycles'),
      ),
      findsOneWidget,
    );
    await scrollTo(tester, find.byKey(const Key('insightMood')));
    expect(
      find.descendant(
        of: find.byKey(const Key('insightMood')),
        matching: find.textContaining('Needs 12 logged days'),
      ),
      findsOneWidget,
    );
    // No confidence is shown for a pattern that was not computed.
    await scrollTo(tester, find.byKey(const Key('insightCycles')));
    expect(find.byKey(const Key('insightCycles')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('insightCycles')),
        matching: find.byType(Chip),
      ),
      findsNothing,
    );
  });

  testWidgets('cycle statistics with confidence and how much data', (
    tester,
  ) async {
    await seed(tester, db, periodStarts: sixCycles());
    await openInsights(tester);
    final card = find.byKey(const Key('insightCycles'));
    Finder inCard(String text) =>
        find.descendant(of: card, matching: find.text(text));
    expect(inCard('Average cycle: 28 days'), findsOneWidget);
    expect(inCard('Shortest 28 days, longest 28 days'), findsOneWidget);
    expect(inCard('Average period: 5 days'), findsOneWidget);
    expect(
      inCard('Your cycle lengths have been fairly steady.'),
      findsOneWidget,
    );
    expect(inCard('Medium confidence'), findsOneWidget);
    expect(inCard('Based on 5 cycles'), findsOneWidget);
  });

  testWidgets('irregular cycles: the spread, a doctor note and "not a '
      'diagnosis"', (tester) async {
    final starts = [testToday.addDays(-130)];
    for (final l in [24, 36, 25, 35]) {
      starts.add(starts.last.addDays(l));
    }
    await seed(tester, db, periodStarts: starts);
    await openInsights(tester);
    final card = find.byKey(const Key('insightCycles'));
    expect(
      find.descendant(of: card, matching: find.byKey(const Key('cyclesVary'))),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: card,
        matching: find.textContaining('vary by 12 days'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: card,
        matching: find.text('This is not a diagnosis.'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('symptom timing and mood by phase from the user\'s own logs', (
    tester,
  ) async {
    final starts = sixCycles();
    await seed(tester, db, periodStarts: starts);
    await tester.runAsync(() async {
      final symptoms = DriftSymptomRepository(db);
      final headache = (await symptoms.getTypes()).firstWhere(
        (t) => t.code == 'headache',
      );
      final logs = DriftDayLogRepository(db, FixedClock(testNow));
      for (final s in starts.take(5)) {
        // Headaches on days 24-25 (luteal); mood low then, good mid-cycle.
        for (final d in [23, 24]) {
          await symptoms.logSymptom(
            SymptomLog(
              date: s.addDays(d),
              symptomTypeId: headache.id,
              severity: SymptomSeverity.moderate,
            ),
          );
        }
        for (final d in [7, 8, 9]) {
          await logs.save(DayLog(date: s.addDays(d), mood: 4, energy: 4));
        }
        for (final d in [22, 23, 24]) {
          await logs.save(DayLog(date: s.addDays(d), mood: 2, energy: 3));
        }
      }
    });
    await openInsights(tester);

    await scrollTo(tester, find.byKey(const Key('timing_headache')));
    expect(
      find.text('Headache: mostly in the Luteal phase (5 of 5 cycles)'),
      findsOneWidget,
    );
    await scrollTo(tester, find.byKey(const Key('insightMood')));
    final mood = find.byKey(const Key('insightMood'));
    expect(
      find.descendant(
        of: mood,
        matching: find.text(
          'Usually lowest in the Luteal phase and highest in the '
          'Follicular phase.',
        ),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: mood, matching: find.text('Based on 30 logged days')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: mood,
        matching: find.text('Follicular phase: 4.0 out of 5'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the screen always ends with how it works and the disclaimer', (
    tester,
  ) async {
    await seed(tester, db, periodStarts: sixCycles());
    await openInsights(tester);
    await scrollTo(tester, find.textContaining('How this works'));
    expect(find.text('This is not a diagnosis.'), findsWidgets);
  });
}
