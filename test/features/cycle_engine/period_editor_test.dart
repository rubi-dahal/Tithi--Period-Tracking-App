import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/database/database_providers.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/time/clock.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/cycle_engine_providers.dart';
import 'package:tithi/features/cycle_engine/data/drift_cycle_repository.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/period_editor.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/daily_log/data/drift_day_log_repository.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/ml/ml_providers.dart';

import '../../helpers/test_database.dart';

final today = LocalDate(2026, 12, 15);

Cycle period(int id, LocalDate start, [int? days]) => Cycle(
  id: id,
  startDate: start,
  periodEndDate: days == null ? null : start.addDays(days - 1),
);

PeriodValid valid(PeriodCheck c) {
  expect(c, isA<PeriodValid>());
  return c as PeriodValid;
}

PeriodProblem problem(PeriodCheck c) {
  expect(c, isA<PeriodInvalid>());
  return (c as PeriodInvalid).problem;
}

void main() {
  group('checking a period', () {
    test('a past period with an end is fine; length counts both ends', () {
      final c = PeriodEditor.check(
        PeriodDraft(start: LocalDate(2025, 3, 2), end: LocalDate(2025, 3, 6)),
        existing: const [],
        today: today,
      );
      expect(valid(c).warnings, isEmpty);
      expect(valid(c).overlaps, isEmpty);
    });

    test('end before start is refused', () {
      expect(
        problem(
          PeriodEditor.check(
            PeriodDraft(start: today.addDays(-3), end: today.addDays(-5)),
            existing: const [],
            today: today,
          ),
        ),
        PeriodProblem.endBeforeStart,
      );
    });

    test('no future dates, but an ongoing period may start today', () {
      expect(
        problem(
          PeriodEditor.check(
            PeriodDraft(start: today.addDays(1)),
            existing: const [],
            today: today,
          ),
        ),
        PeriodProblem.startInFuture,
      );
      expect(
        problem(
          PeriodEditor.check(
            PeriodDraft(start: today.addDays(-2), end: today.addDays(2)),
            existing: const [],
            today: today,
          ),
        ),
        PeriodProblem.endInFuture,
      );
      valid(
        PeriodEditor.check(
          PeriodDraft(start: today),
          existing: const [],
          today: today,
        ),
      );
    });

    test('only the latest period can still be going', () {
      final later = period(1, today.addDays(-20), 5);
      expect(
        problem(
          PeriodEditor.check(
            PeriodDraft(start: today.addDays(-50)),
            existing: [later],
            today: today,
          ),
        ),
        PeriodProblem.ongoingNotLatest,
      );
      valid(
        PeriodEditor.check(
          PeriodDraft(start: today.addDays(-3)),
          existing: [later],
          today: today,
        ),
      );
    });

    test('more than 10 days gets a gentle warning, never a refusal', () {
      final ten = PeriodEditor.check(
        PeriodDraft(start: today.addDays(-30), end: today.addDays(-21)),
        existing: const [],
        today: today,
      );
      expect(valid(ten).warnings, isEmpty);
      final eleven = PeriodEditor.check(
        PeriodDraft(start: today.addDays(-30), end: today.addDays(-20)),
        existing: const [],
        today: today,
      );
      expect(valid(eleven).warnings, {PeriodWarning.longPeriod});
      // Still going for 12 days counts too.
      final ongoing = PeriodEditor.check(
        PeriodDraft(start: today.addDays(-11)),
        existing: const [],
        today: today,
      );
      expect(valid(ongoing).warnings, {PeriodWarning.longPeriod});
    });

    test('overlaps are found, touching neighbours are not', () {
      final a = period(1, today.addDays(-40), 5); // -40..-36
      final b = period(2, today.addDays(-12), 5); // -12..-8
      final c = PeriodEditor.check(
        PeriodDraft(start: today.addDays(-37), end: today.addDays(-33)),
        existing: [a, b],
        today: today,
      );
      expect(valid(c).overlaps, [a]);
      final next = PeriodEditor.check(
        PeriodDraft(start: today.addDays(-35), end: today.addDays(-33)),
        existing: [a, b],
        today: today,
      );
      expect(valid(next).overlaps, isEmpty);
    });

    test('the same start day is an overlap (to merge, not a crash)', () {
      final a = period(1, today.addDays(-40), 5);
      final c = PeriodEditor.check(
        PeriodDraft(start: today.addDays(-40), end: today.addDays(-38)),
        existing: [a],
        today: today,
      );
      expect(valid(c).overlaps, [a]);
    });

    test('an ongoing latest period covers up to today', () {
      final ongoing = period(1, today.addDays(-3));
      final c = PeriodEditor.check(
        PeriodDraft(start: today.addDays(-1), end: today),
        existing: [ongoing],
        today: today,
      );
      expect(valid(c).overlaps, [ongoing]);
    });

    test('editing a period does not overlap itself', () {
      final a = period(1, today.addDays(-40), 5);
      final c = PeriodEditor.check(
        PeriodDraft(
          start: today.addDays(-41),
          end: today.addDays(-35),
          editing: a,
        ),
        existing: [a],
        today: today,
      );
      expect(valid(c).overlaps, isEmpty);
    });
  });

  group('the save plan', () {
    test('merging takes the earliest start and the latest end', () {
      final a = period(1, today.addDays(-40), 5); // -40..-36
      final b = period(2, today.addDays(-35), 3); // -35..-33
      final draft = PeriodDraft(
        start: today.addDays(-37),
        end: today.addDays(-34),
      );
      final check = valid(
        PeriodEditor.check(draft, existing: [a, b], today: today),
      );
      expect(check.overlaps, [a, b]);
      final plan = PeriodEditor.plan(
        draft,
        check,
        existing: [a, b],
        bleedingDays: const {},
        today: today,
      );
      expect(plan.period.id, isNull);
      expect(plan.period.startDate, today.addDays(-40));
      expect(plan.period.periodEndDate, today.addDays(-33));
      expect(plan.mergedIds, [1, 2]);
    });

    test('merging into the ongoing period keeps it going', () {
      final ongoing = period(1, today.addDays(-3));
      final draft = PeriodDraft(start: today.addDays(-5), end: today);
      final check = valid(
        PeriodEditor.check(draft, existing: [ongoing], today: today),
      );
      final plan = PeriodEditor.plan(
        draft,
        check,
        existing: [ongoing],
        bleedingDays: const {},
        today: today,
      );
      expect(plan.period.startDate, today.addDays(-5));
      expect(plan.period.periodEndDate, isNull);
    });

    test('editing keeps the id, note and exclusion; shrinking finds the '
        'bleeding days left outside', () {
      final a = Cycle(
        id: 7,
        startDate: today.addDays(-40),
        periodEndDate: today.addDays(-34),
        excludeFromStats: true,
        note: 'travel',
      );
      final draft = PeriodDraft(
        start: today.addDays(-39),
        end: today.addDays(-36),
        editing: a,
      );
      final check = valid(
        PeriodEditor.check(draft, existing: [a], today: today),
      );
      final plan = PeriodEditor.plan(
        draft,
        check,
        existing: [a],
        bleedingDays: {for (var i = 40; i >= 34; i--) today.addDays(-i)},
        today: today,
      );
      expect(plan.period.id, 7);
      expect(plan.period.excludeFromStats, isTrue);
      expect(plan.period.note, 'travel');
      expect(plan.mergedIds, isEmpty);
      expect(plan.orphanedFlowDays, [
        today.addDays(-40),
        today.addDays(-35),
        today.addDays(-34),
      ]);
    });
  });

  group('finding periods from a tapped day', () {
    final a = period(1, today.addDays(-40), 5);
    final ongoing = period(2, today.addDays(-2));

    test('the period on a day', () {
      expect(
        PeriodEditor.periodOn(
          today.addDays(-38),
          existing: [a, ongoing],
          today: today,
        ),
        a,
      );
      expect(
        PeriodEditor.periodOn(today, existing: [a, ongoing], today: today),
        ongoing,
      );
      expect(
        PeriodEditor.periodOn(
          today.addDays(-30),
          existing: [a, ongoing],
          today: today,
        ),
        isNull,
      );
    });

    test('the period a day could end', () {
      expect(PeriodEditor.periodEndingOn(today.addDays(-33), existing: [a]), a);
      // Inside it already, or too long after its start: none.
      expect(
        PeriodEditor.periodEndingOn(today.addDays(-37), existing: [a]),
        isNull,
      );
      expect(
        PeriodEditor.periodEndingOn(today.addDays(-25), existing: [a]),
        isNull,
      );
    });
  });

  group('saving through the database', () {
    late AppDatabase db;
    late PeriodService service;
    late DriftCycleRepository cycles;
    late DriftDayLogRepository logs;

    setUp(() {
      db = newTestDatabase();
      cycles = DriftCycleRepository(db);
      logs = DriftDayLogRepository(db, FixedClock(DateTime(2026, 12, 15, 10)));
      service = PeriodService(
        cycles: cycles,
        dayLogs: logs,
        transaction: <T>(action) => db.transaction(action),
      );
    });
    tearDown(() => closeTestDatabase(db));

    Future<Cycle> add(PeriodDraft d) async {
      final existing = await cycles.getAll();
      final check = valid(
        PeriodEditor.check(d, existing: existing, today: today),
      );
      return service.save(
        PeriodEditor.plan(
          d,
          check,
          existing: existing,
          bleedingDays: await service.bleedingDays(today.addDays(-800), today),
          today: today,
        ),
      );
    }

    test('backfilling 12 months of periods, oldest last', () async {
      for (var i = 0; i < 13; i++) {
        final start = today.addDays(-10 - 28 * i);
        await add(PeriodDraft(start: start, end: start.addDays(4)));
      }
      final all = await cycles.getAll();
      expect(all, hasLength(13));
      expect(all.first.startDate, today.addDays(-10 - 28 * 12));
      expect(all.last.startDate, today.addDays(-10));
    });

    test('a merge happens in one step', () async {
      await add(
        PeriodDraft(start: today.addDays(-40), end: today.addDays(-36)),
      );
      await add(
        PeriodDraft(start: today.addDays(-34), end: today.addDays(-33)),
      );
      final merged = await add(
        PeriodDraft(start: today.addDays(-37), end: today.addDays(-34)),
      );
      final all = await cycles.getAll();
      expect(all, hasLength(1));
      expect(all.single.id, merged.id);
      expect(all.single.startDate, today.addDays(-40));
      expect(all.single.periodEndDate, today.addDays(-33));
    });

    test('deleting a period, with and without clearing its flow', () async {
      final day = today.addDays(-20);
      await logs.save(DayLog(date: day, flow: FlowLevel.heavy, mood: 2));
      await logs.save(DayLog(date: day.addDays(1), flow: FlowLevel.medium));
      final p = await add(PeriodDraft(start: day, end: day.addDays(3)));
      final flowDays = PeriodEditor.flowDaysOf(
        p,
        existing: await cycles.getAll(),
        bleedingDays: await service.bleedingDays(day, today),
        today: today,
      );
      expect(flowDays, [day, day.addDays(1)]);

      await service.delete(p, clearFlowOn: flowDays);
      expect(await cycles.getAll(), isEmpty);
      // The flow is gone; the mood logged that day stays.
      final first = await logs.getDay(day);
      expect(first!.flow, isNull);
      expect(first.mood, 2);
      expect(await logs.getDay(day.addDays(1)), isNull);

      final q = await add(PeriodDraft(start: day, end: day.addDays(3)));
      await logs.save(DayLog(date: day, flow: FlowLevel.light));
      await service.delete(q);
      expect((await logs.getDay(day))!.flow, FlowLevel.light);
    });
  });

  group('predictions recompute after every change', () {
    late AppDatabase db;
    late ProviderContainer container;
    late DriftCycleRepository cycles;

    setUp(() {
      db = newTestDatabase();
      cycles = DriftCycleRepository(db);
      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(
            FixedClock(DateTime(2026, 12, 15, 10)),
          ),
          cycleModelProvider.overrideWith((ref) async => null),
        ],
      );
      container.listen(cycleSnapshotProvider, (_, _) {});
    });
    tearDown(() async {
      container.dispose();
      await closeTestDatabase(db);
    });

    /// The snapshot once the app has seen [count] periods.
    Future<CycleSnapshot> snapshot(int count) async {
      for (var i = 0; i < 200; i++) {
        final seen = container.read(cyclesProvider).value;
        final s = container.read(cycleSnapshotProvider);
        if (seen?.length == count && s is AsyncData<CycleSnapshot>) {
          return s.value;
        }
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      fail('the snapshot never caught up with $count periods');
    }

    List<int> lengths(CycleSnapshot s) => [
      for (final x in s.samples)
        if (x.excludedBecause == null) x.lengthDays,
    ];

    Future<void> save(PeriodDraft d) async {
      final service = container.read(periodServiceProvider);
      final existing = await cycles.getAll();
      final check = valid(
        PeriodEditor.check(d, existing: existing, today: today),
      );
      await service.save(
        PeriodEditor.plan(
          d,
          check,
          existing: existing,
          bleedingDays: const {},
          today: today,
        ),
      );
    }

    test('backfill, edit, delete and an ongoing period', () async {
      LocalDate start(int i) => today.addDays(-10 - 28 * i);

      // Three regular cycles.
      for (var i = 3; i >= 0; i--) {
        await save(PeriodDraft(start: start(i), end: start(i).addDays(4)));
      }
      var s = await snapshot(4);
      expect(lengths(s), [28, 28, 28]);
      expect(s.nextPeriod!.expected, start(0).addDays(28));
      expect(s.cycleDay, 11);
      final before = s.nextPeriod!.confidence;

      // Backfill 8 more months, in the past.
      for (var i = 4; i <= 11; i++) {
        await save(PeriodDraft(start: start(i), end: start(i).addDays(4)));
      }
      s = await snapshot(12);
      expect(lengths(s), List.filled(11, 28));
      expect(s.nextPeriod!.expected, start(0).addDays(28));
      expect(
        s.nextPeriod!.confidence.index,
        greaterThanOrEqualTo(before.index),
      );

      // Edit: the latest period really started 3 days earlier.
      final latest = (await cycles.getAll()).last;
      await save(
        PeriodDraft(
          start: start(0).addDays(-3),
          end: start(0).addDays(1),
          editing: latest,
        ),
      );
      for (var i = 0; i < 200; i++) {
        s = container.read(cycleSnapshotProvider).value!;
        if (s.cycleDay == 14) break;
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      expect(s.cycleDay, 14);
      expect(lengths(s).last, 25);
      expect(s.nextPeriod!.expected, isNot(start(0).addDays(28)));

      // Delete the latest: the one before is now 38 days ago, so late.
      await cycles.delete(latest.id!);
      s = await snapshot(11);
      expect(lengths(s), List.filled(10, 28));
      expect(s.currentCycle!.startDate, start(1));
      expect(s.status, EngineStatus.late);
      expect(s.daysLate, 10);

      // An ongoing period that started yesterday.
      await save(PeriodDraft(start: today.addDays(-1)));
      s = await snapshot(12);
      expect(s.currentCycle!.periodEndDate, isNull);
      expect(s.cycleDay, 2);
      expect(s.phase, CyclePhase.menstrual);
      expect(lengths(s).last, 37);
    });
  });
}
