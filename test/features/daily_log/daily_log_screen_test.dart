import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/time/clock.dart';
import 'package:tithi/features/cycle_engine/data/drift_cycle_repository.dart';
import 'package:tithi/features/daily_log/data/drift_day_log_repository.dart';
import 'package:tithi/features/daily_log/data/drift_pain_repository.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/daily_log/domain/pain.dart';
import 'package:tithi/features/tracking/data/drift_symptom_repository.dart';
import 'package:tithi/features/tracking/domain/symptom.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  final day = testToday.addDays(-1);

  setUp(() => db = newTestDatabase());
  tearDown(() => closeTestDatabase(db));

  Future<void> openLog(WidgetTester tester) async {
    await seed(tester, db);
    await pumpTithi(tester, db);
    goTo(tester, '/log/${day.toIso()}');
    await tester.pumpAndSettle();
  }

  Future<DayLog?> savedLog(WidgetTester tester) => tester.runAsync<DayLog?>(
    () => DriftDayLogRepository(db, FixedClock(testNow)).getDay(day),
  );

  Future<void> tapVisible(WidgetTester tester, String key) async {
    await scrollTo(tester, find.byKey(Key(key)));
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the date as the title', (tester) async {
    await openLog(tester);
    expect(find.text('Monday, December 14'), findsOneWidget);
  });

  testWidgets('flow saves immediately and becomes a period', (tester) async {
    await openLog(tester);
    await tapVisible(tester, 'flow_heavy');
    expect((await savedLog(tester))!.flow, FlowLevel.heavy);
    final cycles = (await tester.runAsync(
      () => DriftCycleRepository(db).getAll(),
    ))!;
    expect(cycles.single.startDate, day);

    await tapVisible(tester, 'flow_none');
    expect((await savedLog(tester))!.flow, FlowLevel.none);
    expect(
      await tester.runAsync(() => DriftCycleRepository(db).getAll()),
      isEmpty,
    );
  });

  testWidgets('mood and energy save; tapping again clears', (tester) async {
    await openLog(tester);
    await tapVisible(tester, 'mood_4');
    await tapVisible(tester, 'energy_2');
    var log = (await savedLog(tester))!;
    expect(log.mood, 4);
    expect(log.energy, 2);

    await tapVisible(tester, 'mood_4');
    log = (await savedLog(tester))!;
    expect(log.mood, isNull);
    expect(log.energy, 2);
  });

  testWidgets('a symptom cycles mild → moderate → severe → off', (
    tester,
  ) async {
    await openLog(tester);
    Future<SymptomSeverity?> severity() async {
      final logs = (await tester.runAsync(
        () => DriftSymptomRepository(db).getRange(day, day),
      ))!;
      final types = (await tester.runAsync(
        () => DriftSymptomRepository(db).getTypes(),
      ))!;
      final cramps = types.firstWhere((t) => t.code == 'cramps');
      return logs
          .where((l) => l.symptomTypeId == cramps.id)
          .map((l) => l.severity)
          .firstOrNull;
    }

    final expected = [
      SymptomSeverity.mild,
      SymptomSeverity.moderate,
      SymptomSeverity.severe,
      null,
    ];
    for (final s in expected) {
      await tapVisible(tester, 'symptom_cramps');
      expect(await severity(), s);
    }
  });

  testWidgets('notes save after a short pause', (tester) async {
    await openLog(tester);
    await scrollTo(tester, find.byKey(const Key('notes')));
    await tester.enterText(find.byKey(const Key('notes')), '  tired  ');
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect((await savedLog(tester))!.notes, 'tired');
  });

  testWidgets('Done returns to where the log was opened from', (tester) async {
    await seed(tester, db);
    await pumpTithi(tester, db);
    await tester.tap(find.byKey(const Key('navCalendar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('day_${day.toIso()}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('dayActionLog')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('logDone')));
    await tester.pumpAndSettle();
    expect(currentLocation(tester), '/calendar');
  });

  testWidgets('pain map: pick an area, set intensity, see the count', (
    tester,
  ) async {
    await openLog(tester);
    await tapVisible(tester, 'openPainMap');
    expect(find.text('Where does it hurt?'), findsOneWidget);
    expect(find.text('Tap an area of the body.'), findsOneWidget);

    await scrollTo(tester, find.byKey(const Key('region_lowerAbdomenCenter')));
    await tester.tap(find.byKey(const Key('region_lowerAbdomenCenter')));
    await tester.pumpAndSettle();
    final slider = find.byKey(const Key('painSlider'));
    expect(slider, findsOneWidget);
    // Tap at about 70% of the track.
    final box = tester.getRect(slider);
    await tester.tapAt(Offset(box.left + box.width * 0.7, box.center.dy));
    await tester.pumpAndSettle();

    final pain = (await tester.runAsync(
      () => DriftPainRepository(db).getRange(day, day),
    ))!;
    expect(pain.single.region, BodyRegion.lowerAbdomenCenter);
    expect(pain.single.intensity, inInclusiveRange(6, 8));

    // Switching to the back shows back regions only.
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('region_lowerBack')), findsOneWidget);
    expect(find.byKey(const Key('region_lowerAbdomenCenter')), findsNothing);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('1 area marked'), findsOneWidget);
  });

  testWidgets('tapping the body diagram selects a region', (tester) async {
    await openLog(tester);
    await tapVisible(tester, 'openPainMap');
    final diagram = tester.getRect(find.byKey(const Key('bodyDiagram')));
    // The head sits at the top centre of the figure.
    await tester.tapAt(
      Offset(diagram.center.dx, diagram.top + diagram.height * 0.07),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('painSlider')), findsOneWidget);
    expect(find.textContaining('Head'), findsWidgets);
  });
}
