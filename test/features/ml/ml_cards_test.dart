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

  Finder inCard(String card, Finder matching) =>
      find.descendant(of: find.byKey(Key(card)), matching: matching);

  /// Nine steady 28-day cycles, then a 45-day one, then the current cycle
  /// (started 10 days ago).
  List<LocalDate> starts() {
    final current = testToday.addDays(-10);
    final out = [current, current.addDays(-45)];
    for (var i = 0; i < 9; i++) {
      out.add(out.last.addDays(-28));
    }
    return out.reversed.toList();
  }

  testWidgets('unusual cycle, symptom lead, links and forecast cards', (
    tester,
  ) async {
    final s = starts();
    await seed(tester, db, periodStarts: s);
    await tester.runAsync(() async {
      final symptoms = DriftSymptomRepository(db);
      final cramps = (await symptoms.getTypes()).firstWhere(
        (t) => t.code == 'cramps',
      );
      final logs = DriftDayLogRepository(db, FixedClock(testNow));
      // The last 5 finished cycles (all within the 400-day window).
      for (var c = s.length - 6; c < s.length - 1; c++) {
        final start = s[c];
        final next = s[c + 1];
        final length = start.daysUntil(next);
        for (var d = 0; d < length; d++) {
          final day = start.addDays(d);
          final toNext = day.daysUntil(next);
          final sleep = 5.0 + (d % 5);
          await logs.save(
            DayLog(
              date: day,
              // Mood low in the 5 days before the period, otherwise good.
              mood: toNext <= 5 ? 2 : 4,
              sleepHours: sleep,
              energy: (sleep - 4).round(),
            ),
          );
        }
        // Cramps start 2 days before each period.
        for (final k in [2, 1]) {
          await symptoms.logSymptom(
            SymptomLog(
              date: next.addDays(-k),
              symptomTypeId: cramps.id,
              severity: SymptomSeverity.moderate,
            ),
          );
        }
      }
    });
    await pumpTithi(tester, db);
    await tester.tap(find.byKey(const Key('navInsights')));
    await tester.pumpAndSettle();

    await scrollTo(tester, find.byKey(const Key('unusual_cycleLength')));
    expect(
      find.text('Your last cycle was 45 days. Yours are usually 28 days.'),
      findsOneWidget,
    );
    expect(
      inCard('insightUnusual', find.text('This is not a diagnosis.')),
      findsOneWidget,
    );
    expect(inCard('insightUnusual', find.byType(Chip)), findsOneWidget);

    await scrollTo(tester, find.byKey(const Key('lead_cramps')));
    expect(
      find.text(
        'Cramps tends to start about 2 days before your period (5 of 5 '
        'cycles).',
      ),
      findsOneWidget,
    );

    await scrollTo(tester, find.byKey(const Key('link_sleepEnergy')));
    expect(
      find.text('On days after more sleep, your energy tends to be higher.'),
      findsOneWidget,
    );
    expect(
      inCard(
        'insightLinks',
        find.text('A link is not proof that one causes the other.'),
      ),
      findsOneWidget,
    );

    // The next period is about 20 days away, past the 2-week horizon, so
    // only the good days of the follicular and luteal phases are ahead.
    await scrollTo(tester, find.byKey(const Key('forecast_mood')));
    expect(
      inCard(
        'insightForecast',
        find.textContaining('Mood: likely better than usual on'),
      ),
      findsOneWidget,
    );
    expect(
      inCard('insightForecast', find.textContaining('closer than just using')),
      findsOneWidget,
    );
    expect(
      inCard('insightForecast', find.textContaining('Energy: not enough')),
      findsOneWidget,
      reason: 'energy follows sleep, not the cycle, so no forecast',
    );
  });
}
