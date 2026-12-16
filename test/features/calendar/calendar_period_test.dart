import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/time/clock.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/core/widgets/tithi_switch_tile.dart';
import 'package:tithi/features/cycle_engine/data/drift_cycle_repository.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/daily_log/data/drift_day_log_repository.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/test_database.dart';

/// Adding, editing and deleting whole periods from the calendar, in any
/// month.
void main() {
  late AppDatabase db;

  setUp(() => db = newTestDatabase());
  tearDown(() => closeTestDatabase(db));

  Future<void> openCalendar(
    WidgetTester tester, {
    FakeHomeWidgetGateway? w,
  }) async {
    await pumpTithi(tester, db, widgets: w);
    await tester.tap(find.byKey(const Key('navCalendar')));
    await tester.pumpAndSettle();
  }

  Finder day(LocalDate d) => find.byKey(Key('day_${d.toIso()}'));

  bool isPeriod(WidgetTester tester, LocalDate d) {
    final label = tester.getSemantics(day(d)).label;
    return label.contains(', period');
  }

  Future<List<Cycle>> periods(WidgetTester tester) async =>
      (await tester.runAsync(() => DriftCycleRepository(db).getAll()))!;

  Future<void> tapDay(WidgetTester tester, LocalDate d, String action) async {
    await tester.tap(day(d));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(action)));
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) async {
    await tester.ensureVisible(find.byKey(const Key('periodSave')));
    await tester.tap(find.byKey(const Key('periodSave')));
    await tester.pumpAndSettle();
  }

  testWidgets('add a period in a past month, see it, edit it, delete it', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await seed(tester, db);
    await openCalendar(tester);
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byKey(const Key('prevMonth')));
      await tester.pumpAndSettle();
    }
    expect(find.text('October 2026'), findsOneWidget);

    // Add: tap the 12th, "Period started this day".
    final start = LocalDate(2026, 10, 12);
    await tapDay(tester, start, 'dayActionStart');
    expect(find.text('Add period'), findsWidgets);
    expect(find.text('Monday, October 12, 2026'), findsOneWidget);
    expect(find.text('5 days'), findsOneWidget);
    await save(tester);
    expect(find.text('Period saved. Predictions updated.'), findsOneWidget);
    var saved = (await periods(tester)).single;
    expect(saved.startDate, start);
    expect(saved.periodEndDate, LocalDate(2026, 10, 16));
    expect(isPeriod(tester, start), isTrue);
    expect(isPeriod(tester, LocalDate(2026, 10, 16)), isTrue);
    expect(isPeriod(tester, LocalDate(2026, 10, 17)), isFalse);

    // Edit: it actually ended on the 18th.
    await tapDay(tester, LocalDate(2026, 10, 18), 'dayActionEnd');
    expect(find.text('Edit period'), findsOneWidget);
    expect(find.text('7 days'), findsOneWidget);
    await save(tester);
    saved = (await periods(tester)).single;
    expect(saved.periodEndDate, LocalDate(2026, 10, 18));
    expect(isPeriod(tester, LocalDate(2026, 10, 18)), isTrue);

    // Delete it from a day inside.
    await tapDay(tester, LocalDate(2026, 10, 14), 'dayActionEditPeriod');
    await tester.ensureVisible(find.byKey(const Key('periodDelete')));
    await tester.tap(find.byKey(const Key('periodDelete')));
    await tester.pumpAndSettle();
    expect(find.text('Delete this period?'), findsOneWidget);
    expect(find.byKey(const Key('periodDeleteClearFlow')), findsNothing);
    await tester.tap(find.byKey(const Key('periodDeleteConfirm')));
    await tester.pumpAndSettle();
    expect(find.text('Period deleted. Predictions updated.'), findsOneWidget);
    expect(await periods(tester), isEmpty);
    expect(isPeriod(tester, LocalDate(2026, 10, 14)), isFalse);
    semantics.dispose();
  });

  testWidgets('Add period over the ongoing one offers a merge', (tester) async {
    await seed(tester, db);
    await tester.runAsync(
      () =>
          DriftCycleRepository(db).add(Cycle(startDate: testToday.addDays(-2))),
    );
    await openCalendar(tester);
    await tester.tap(find.byKey(const Key('addPeriod')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('periodOverlapNote')), findsOneWidget);
    await save(tester);
    expect(find.text('Merge periods?'), findsOneWidget);
    expect(find.textContaining('Dec 13, 2026, still going'), findsOneWidget);
    await tester.tap(find.byKey(const Key('periodMergeConfirm')));
    await tester.pumpAndSettle();
    final all = await periods(tester);
    expect(all, hasLength(1));
    expect(all.single.startDate, testToday.addDays(-2));
    expect(all.single.periodEndDate, isNull);
  });

  testWidgets('cancelling a merge saves nothing', (tester) async {
    await seed(tester, db);
    await tester.runAsync(
      () =>
          DriftCycleRepository(db).add(Cycle(startDate: testToday.addDays(-2))),
    );
    await openCalendar(tester);
    await tester.tap(find.byKey(const Key('addPeriod')));
    await tester.pumpAndSettle();
    await save(tester);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(await periods(tester), hasLength(1));
    expect((await periods(tester)).single.startDate, testToday.addDays(-2));
  });

  testWidgets('only the latest can be still going; a long period is saved '
      'with a gentle note', (tester) async {
    await seed(tester, db, periodStarts: regularStarts()); // last: Dec 5-9
    await openCalendar(tester);
    await tester.tap(find.byKey(const Key('prevMonth')));
    await tester.pumpAndSettle();
    await tapDay(tester, LocalDate(2026, 11, 20), 'dayActionStart');
    await tester.tap(find.byKey(const Key('periodOngoing')));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Only your most recent period can still be going. '
        'Please add an end date.',
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('periodSave')))
          .onPressed,
      isNull,
    );
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('nextMonth')));
    await tester.pumpAndSettle();

    // Bleeding lasted until today: 11 days.
    await tapDay(tester, testToday, 'dayActionEnd');
    expect(find.text('11 days'), findsOneWidget);
    expect(find.byKey(const Key('periodLongWarning')), findsOneWidget);
    await save(tester);
    final last = (await periods(tester)).last;
    expect(last.startDate, LocalDate(2026, 12, 5));
    expect(last.periodEndDate, testToday);
  });

  testWidgets('flow logged on removed days is cleared only when the user '
      'agrees', (tester) async {
    final start = LocalDate(2026, 12, 1);
    await seed(tester, db);
    await tester.runAsync(() async {
      final logs = DriftDayLogRepository(db, FixedClock(testNow));
      for (var i = 0; i < 5; i++) {
        await logs.save(DayLog(date: start.addDays(i), flow: FlowLevel.medium));
      }
      await DriftCycleRepository(db)
          .add(Cycle(startDate: start, periodEndDate: start.addDays(4)));
    });
    await openCalendar(tester);
    Future<FlowLevel?> flowOn(LocalDate d) async => (await tester.runAsync(
      () => DriftDayLogRepository(db, FixedClock(testNow)).getDay(d),
    ))?.flow;

    // Shrink to 1-3 December: asked about the 4th and 5th; keep them.
    await tapDay(tester, start.addDays(1), 'dayActionEditPeriod');
    await tester.tap(find.byKey(const Key('periodEnd')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('3'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await save(tester);
    expect(find.text('Clear flow outside the new dates?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('periodOrphanKeep')));
    await tester.pumpAndSettle();
    expect((await periods(tester)).single.periodEndDate, start.addDays(2));
    expect(await flowOn(start.addDays(4)), FlowLevel.medium);

    // Delete it, clearing the flow (the default).
    await tapDay(tester, start, 'dayActionEditPeriod');
    await tester.ensureVisible(find.byKey(const Key('periodDelete')));
    await tester.tap(find.byKey(const Key('periodDelete')));
    await tester.pumpAndSettle();
    expect(
      find.text('Also clear the flow logged on those 3 days'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('periodDeleteConfirm')));
    await tester.pumpAndSettle();
    expect(await periods(tester), isEmpty);
    expect(await flowOn(start), isNull);
    // The days outside the period were kept, as chosen above.
    expect(await flowOn(start.addDays(4)), FlowLevel.medium);
  });

  testWidgets('jump to any month and year, and back to this month', (
    tester,
  ) async {
    await seed(tester, db);
    await openCalendar(tester);
    await tester.tap(find.byKey(const Key('chooseMonth')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2024'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('December 2024'), findsOneWidget);
    await tester.tap(find.byKey(const Key('thisMonth')));
    await tester.pumpAndSettle();
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.byKey(const Key('thisMonth')), findsNothing);
  });

  testWidgets('a period started today updates Today and the widget', (
    tester,
  ) async {
    final widgets = FakeHomeWidgetGateway(placed: true);
    await seed(tester, db, periodStarts: regularStarts());
    await openCalendar(tester, w: widgets);
    await tapDay(tester, testToday, 'dayActionStart');
    // It would reach past today, so it starts as still going.
    expect(
      tester
          .widget<TithiSwitchTile>(find.byKey(const Key('periodOngoing')))
          .value,
      isTrue,
    );
    await save(tester);
    await tester.tap(find.byKey(const Key('navToday')));
    await tester.pumpAndSettle();
    expect(find.text('Day 1'), findsOneWidget);
    expect(find.text('Menstrual phase'), findsOneWidget);
    expect(widgets.stored, contains('Cycle day 1'));
  });

  testWidgets('the day menu and the period editor meet the accessibility '
      'guidelines', (tester) async {
    final semantics = tester.ensureSemantics();
    await seed(tester, db, periodStarts: regularStarts());
    await openCalendar(tester);
    Future<void> check() async {
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    }

    await check();
    await tester.tap(day(LocalDate(2026, 12, 7)));
    await tester.pumpAndSettle();
    await check();
    await tester.tap(find.byKey(const Key('dayActionEditPeriod')));
    await tester.pumpAndSettle();
    await check();
    semantics.dispose();
  });
}
