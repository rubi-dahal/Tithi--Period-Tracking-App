import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/time/clock.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/data/drift_cycle_repository.dart';
import 'package:tithi/features/daily_log/data/drift_day_log_repository.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/medications/data/drift_medication_repository.dart';
import 'package:tithi/features/medications/domain/medication.dart';
import 'package:tithi/features/medications/domain/medication_schedule.dart';
import 'package:tithi/features/settings/data/drift_settings_repository.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = newTestDatabase());
  tearDown(() => closeTestDatabase(db));

  /// Four regular cycles; the last began 40 days ago, so it is ~12 days late.
  List<LocalDate> lateStarts() => [
    for (var i = 3; i >= 0; i--) testToday.addDays(-40 - 28 * i),
  ];

  Future<void> updateSettings(
    WidgetTester tester,
    AppSettings Function(AppSettings) change,
  ) => tester.runAsync(() async {
    final repo = DriftSettingsRepository(db);
    await repo.save(change(await repo.get()));
  });

  Future<AppSettings> readSettings(WidgetTester tester) async =>
      (await tester.runAsync(() => DriftSettingsRepository(db).get()))!;

  /// Every visible text inside the Today card.
  List<String> cardTexts(WidgetTester tester) => [
    for (final t in tester.widgetList<Text>(
      find.descendant(
        of: find.byKey(const Key('todayCard')),
        matching: find.byType(Text),
      ),
    ))
      t.data ?? t.textSpan?.toPlainText() ?? '',
  ];

  Future<void> logSomethingToday(WidgetTester tester) => tester.runAsync(
    () => DriftDayLogRepository(
      db,
      FixedClock(testNow),
    ).save(DayLog(date: testToday, notes: 'ok')),
  );

  group('a new user', () {
    testWidgets('is invited to add a period, which opens the calendar', (
      tester,
    ) async {
      await seed(tester, db);
      await pumpTithi(tester, db);
      expect(find.byKey(const Key('todayNew')), findsOneWidget);
      expect(find.byKey(const Key('todayDay')), findsNothing);
      await tester.tap(find.byKey(const Key('todayAddPeriod')));
      await tester.pumpAndSettle();
      expect(currentLocation(tester), '/calendar');
    });

    testWidgets('in discreet mode, sees no cycle words', (tester) async {
      await seed(tester, db);
      await updateSettings(tester, (s) => s.copyWith(discreetMode: true));
      await pumpTithi(tester, db);
      expect(find.text('Add a date'), findsOneWidget);
      for (final t in cardTexts(tester)) {
        expect(t.toLowerCase(), isNot(contains('period')), reason: t);
      }
    });
  });

  group('the cycle day and phase', () {
    testWidgets('show with the moon', (tester) async {
      await seed(tester, db, periodStarts: regularStarts());
      await pumpTithi(tester, db);
      expect(find.byKey(const Key('moon')), findsOneWidget);
      expect(find.text('Day 11'), findsOneWidget);
      expect(find.text('Follicular phase'), findsOneWidget);
    });

    testWidgets('use neutral words in discreet mode', (tester) async {
      await seed(tester, db, periodStarts: regularStarts());
      await updateSettings(tester, (s) => s.copyWith(discreetMode: true));
      await pumpTithi(tester, db);
      expect(find.text('Day 11'), findsOneWidget);
      expect(find.text('Follicular phase'), findsNothing);
      for (final t in cardTexts(tester)) {
        expect(
          t.toLowerCase(),
          isNot(anyOf(contains('period'), contains('phase'))),
          reason: t,
        );
      }
    });

    testWidgets('render in dark mode', (tester) async {
      await seed(tester, db, periodStarts: regularStarts());
      await updateSettings(
        tester,
        (s) => s.copyWith(themeMode: AppThemeMode.dark),
      );
      await pumpTithi(tester, db);
      final context = tester.element(find.byKey(const Key('todayCard')));
      expect(Theme.of(context).brightness, Brightness.dark);
      expect(find.text('Day 11'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('the next step', () {
    testWidgets('logged today: a tip, with a link to edit the log', (
      tester,
    ) async {
      await seed(tester, db, periodStarts: regularStarts());
      await logSomethingToday(tester);
      await pumpTithi(tester, db);
      expect(find.byKey(const Key('todayTip')), findsOneWidget);
      expect(find.text("Edit today's log"), findsOneWidget);
    });

    testWidgets('a medication due: mark it taken, then the tip', (
      tester,
    ) async {
      await seed(tester, db, periodStarts: regularStarts());
      await logSomethingToday(tester);
      final med = await tester.runAsync(
        () => DriftMedicationRepository(db).add(
          Medication(
            name: 'Iron',
            kind: MedicationKind.supplement,
            schedule: const DailySchedule(time: TimeOfDayValue(8, 0)),
            startDate: testToday.addDays(-3),
          ),
        ),
      );
      await pumpTithi(tester, db);
      expect(find.text('Iron is due today'), findsOneWidget);

      await tester.tap(find.byKey(const Key('todayMedTaken')));
      await settleReal(tester);
      expect(find.text('Marked as taken.'), findsOneWidget);
      final doses = await tester.runAsync(
        () =>
            DriftMedicationRepository(db)
                .getDoses(med!.id!, testToday, testToday),
      );
      expect(doses, hasLength(1));
      expect(doses!.single.status, DoseStatus.taken);
      expect(find.byKey(const Key('todayMedication')), findsNothing);
      expect(find.byKey(const Key('todayTip')), findsOneWidget);
    });

    testWidgets('discreet mode hides the medication name', (tester) async {
      await seed(tester, db, periodStarts: regularStarts());
      await logSomethingToday(tester);
      await updateSettings(tester, (s) => s.copyWith(discreetMode: true));
      await tester.runAsync(
        () => DriftMedicationRepository(db).add(
          Medication(
            name: 'Iron',
            kind: MedicationKind.supplement,
            schedule: const DailySchedule(time: TimeOfDayValue(8, 0)),
            startDate: testToday.addDays(-3),
          ),
        ),
      );
      await pumpTithi(tester, db);
      expect(find.text('Something to take today'), findsOneWidget);
      expect(find.textContaining('Iron'), findsNothing);
    });
  });

  group('a late period', () {
    testWidgets('asks calmly, with the info card', (tester) async {
      await seed(tester, db, periodStarts: lateStarts());
      await pumpTithi(tester, db);
      expect(find.text('Is your period here?'), findsOneWidget);
      expect(find.byKey(const Key('lateYesToday')), findsOneWidget);
      expect(find.byKey(const Key('lateYesEarlier')), findsOneWidget);
      await tester.scrollUntilVisible(find.byKey(const Key('lateInfo')), 200);
      expect(find.textContaining('This is not a diagnosis.'), findsOneWidget);
      for (final t in cardTexts(tester)) {
        expect(
          t.toLowerCase(),
          isNot(anyOf(contains('missed'), contains('overdue'))),
          reason: t,
        );
      }
    });

    testWidgets('"Yes, it started today" saves a period starting today', (
      tester,
    ) async {
      await seed(tester, db, periodStarts: lateStarts());
      await pumpTithi(tester, db);
      await tester.tap(find.byKey(const Key('lateYesToday')));
      await settleReal(tester);
      expect(find.text('Saved. Your predictions are updated.'), findsOneWidget);
      final cycles = await tester.runAsync(
        () => DriftCycleRepository(db).getAll(),
      );
      expect(cycles!.map((c) => c.startDate), contains(testToday));
      expect(find.byKey(const Key('lateCard')), findsNothing);
      expect(find.text('Day 1'), findsOneWidget);
    });

    testWidgets('"It started earlier" opens the period editor', (tester) async {
      await seed(tester, db, periodStarts: lateStarts());
      await pumpTithi(tester, db);
      await tester.tap(find.byKey(const Key('lateYesEarlier')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('periodStart')), findsOneWidget);
    });

    testWidgets('"Not yet" asks again in two days', (tester) async {
      await seed(tester, db, periodStarts: lateStarts());
      await pumpTithi(tester, db);
      await tester.ensureVisible(find.byKey(const Key('lateNotYet')));
      await tester.tap(find.byKey(const Key('lateNotYet')));
      await settleReal(tester);
      expect(
        find.text('Okay. Tithi will ask again in 2 days.'),
        findsOneWidget,
      );
      expect(
        (await readSettings(tester)).lateSnoozedUntil,
        testToday.addDays(2),
      );
      expect(find.byKey(const Key('lateCard')), findsNothing);
      expect(find.byKey(const Key('todayLog')), findsOneWidget);
    });

    testWidgets('"Remind me tomorrow" asks again tomorrow', (tester) async {
      await seed(tester, db, periodStarts: lateStarts());
      await pumpTithi(tester, db);
      await tester.ensureVisible(find.byKey(const Key('lateTomorrow')));
      await tester.tap(find.byKey(const Key('lateTomorrow')));
      await settleReal(tester);
      expect(find.text('Okay. Tithi will ask again tomorrow.'), findsOneWidget);
      expect(
        (await readSettings(tester)).lateSnoozedUntil,
        testToday.addDays(1),
      );
      expect(find.byKey(const Key('lateCard')), findsNothing);
    });

    testWidgets('discreet mode folds the info until asked', (tester) async {
      await seed(tester, db, periodStarts: lateStarts());
      await updateSettings(tester, (s) => s.copyWith(discreetMode: true));
      await pumpTithi(tester, db);
      expect(find.text('Has it started?'), findsOneWidget);
      expect(find.byKey(const Key('lateInfo')), findsNothing);
      for (final t in cardTexts(tester)) {
        expect(
          t.toLowerCase(),
          isNot(anyOf(contains('period'), contains('pregnan'))),
          reason: t,
        );
      }
      await tester.ensureVisible(find.byKey(const Key('lateInfoShow')));
      await tester.tap(find.byKey(const Key('lateInfoShow')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('lateInfo')), findsOneWidget);
    });

    testWidgets('"Ask Tithi about this" opens the answer', (tester) async {
      await seed(tester, db, periodStarts: lateStarts());
      await updateSettings(tester, (s) => s.copyWith(aiAssistantEnabled: true));
      await pumpTithi(tester, db);
      await tester.scrollUntilVisible(
        find.byKey(const Key('lateInfoAsk')),
        200,
      );
      await tester.ensureVisible(find.byKey(const Key('lateInfoAsk')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('lateInfoAsk')));
      await settleReal(tester);
      expect(currentLocation(tester), '/insights/ask');
      // The question was asked once on arrival, and answered.
      expect(find.byKey(const Key('answer_0')), findsOneWidget);
      expect(find.byKey(const Key('answer_1')), findsNothing);
    });
  });
  group('every mode', () {
    // Each case: no late question where it does not apply, and the card's
    // next step is to log today.
    for (final (name, stage, conditions, stageStart) in [
      ('pregnancy', LifeStage.pregnancy, <ConditionMode>{}, -30),
      ('postpartum', LifeStage.postpartum, <ConditionMode>{}, -22),
      (
        'trying to conceive',
        LifeStage.tryingToConceive,
        <ConditionMode>{},
        null,
      ),
      ('perimenopause', LifeStage.perimenopause, <ConditionMode>{}, null),
      ('menopause', LifeStage.menopause, <ConditionMode>{}, null),
      ('menopause condition', LifeStage.track, {ConditionMode.menopause}, null),
      ('PCOS', LifeStage.track, {ConditionMode.pcos}, null),
      ('endometriosis', LifeStage.track, {ConditionMode.endometriosis}, null),
      ('fibroids', LifeStage.track, {ConditionMode.fibroids}, null),
    ]) {
      testWidgets(name, (tester) async {
        await seed(
          tester,
          db,
          stage: stage,
          conditions: conditions,
          stageStartedOn: stageStart == null
              ? null
              : testToday.addDays(stageStart),
          // ~12 days past the expected date in a plain tracking mode.
          periodStarts: lateStarts(),
        );
        await pumpTithi(tester, db);
        expect(find.byKey(const Key('todayCard')), findsOneWidget);
        final asks = find.byKey(const Key('lateCard')).evaluate().isNotEmpty;
        final expectAsk = switch (name) {
          // Paused or not predicting; or a longer grace before "late"
          // (PCOS 14 days, perimenopause 21).
          'pregnancy' ||
          'postpartum' ||
          'menopause' ||
          'menopause condition' ||
          'PCOS' ||
          'perimenopause' => false,
          _ => true,
        };
        expect(asks, expectAsk);
        if (!expectAsk) {
          expect(find.byKey(const Key('todayLog')), findsOneWidget);
        }
        expect(tester.takeException(), isNull);
      });
    }
  });
}
