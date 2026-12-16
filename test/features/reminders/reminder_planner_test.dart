import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/cycle_engine.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/medications/domain/medication.dart';
import 'package:tithi/features/medications/domain/medication_schedule.dart';
import 'package:tithi/features/reminders/domain/reminder.dart';
import 'package:tithi/features/reminders/domain/reminder_planner.dart';
import 'package:tithi/features/reminders/reminder_providers.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

void main() {
  final now = DateTime(2026, 12, 15, 10);
  final today = LocalDate(2026, 12, 15);
  final copy = L10nReminderCopy(lookupAppLocalizations(const Locale('en')));

  /// Four 28-day cycles, the last starting 10 days ago.
  CycleSnapshot snapshot({
    LifeStage stage = LifeStage.track,
    int lastStartAgo = 10,
  }) {
    final last = today.addDays(-lastStartAgo);
    return const CycleEngine().analyze(
      EngineInput(
        today: today,
        lifeStage: stage,
        cycles: [
          for (var i = 3; i >= 0; i--)
            Cycle(
              startDate: last.addDays(-28 * i),
              periodEndDate: last.addDays(-28 * i + 4),
            ),
        ],
      ),
    );
  }

  List<ReminderSetting> on(List<ReminderSetting> enabled) => [
    for (final type in ReminderType.values)
      enabled.firstWhere(
        (s) => s.type == type,
        orElse: () => ReminderSetting.defaults(type),
      ),
  ];

  ReminderSetting enabled(ReminderType type) =>
      ReminderSetting.defaults(type).copyWith(enabled: true);

  Medication pill({
    int id = 1,
    String name = 'Pill',
    MedicationSchedule schedule = const DailySchedule(
      time: TimeOfDayValue(21, 0),
    ),
    LocalDate? start,
    LocalDate? end,
    bool active = true,
  }) => Medication(
    id: id,
    name: name,
    kind: MedicationKind.pill,
    schedule: schedule,
    startDate: start ?? today.addDays(-30),
    endDate: end,
    active: active,
  );

  List<PlannedNotification> plan({
    List<ReminderSetting> settings = const [],
    bool discreet = false,
    CycleSnapshot? snap,
    List<Medication> meds = const [],
    List<MedicationLog> doses = const [],
    DateTime? lastProductChange,
    DateTime? at,
    LocalDate? lateAskFrom,
  }) => ReminderPlanner.plan(
    ReminderPlanInput(
      now: at ?? now,
      settings: on(settings),
      discreet: discreet,
      snapshot: snap ?? snapshot(),
      medications: meds,
      dosesToday: doses,
      lastProductChange: lastProductChange,
      lateAskFrom: lateAskFrom,
    ),
    copy,
  );

  test('every reminder is off by default, so nothing is planned', () {
    expect(
      plan(
        meds: [pill()],
        lastProductChange: now.subtract(const Duration(hours: 1)),
      ),
      isEmpty,
    );
    for (final type in ReminderType.values) {
      expect(ReminderSetting.defaults(type).enabled, isFalse);
    }
  });

  group('period', () {
    test('comes the chosen days before the predicted range, at the time', () {
      final s = snapshot();
      final start = s.nextPeriod!.range.start;
      final result = plan(settings: [enabled(ReminderType.period)]);
      final day = start.addDays(-2);
      expect(result, [
        PlannedNotification(
          id: ReminderPlanner.periodId,
          type: ReminderType.period,
          at: DateTime(day.year, day.month, day.day, 9),
          title: 'Period coming up',
          body: 'Your period may start in about 2 days.',
        ),
      ]);
    });

    test('lead days and time are respected; on the day reads "today"', () {
      final start = snapshot().nextPeriod!.range.start;
      final result = plan(
        settings: [
          enabled(ReminderType.period)
              .copyWith(leadDays: 0, time: const TimeOfDayValue(7, 30)),
        ],
      );
      expect(
        result.single.at,
        DateTime(start.year, start.month, start.day, 7, 30),
      );
      expect(result.single.body, 'Your period may start today.');
    });

    test('a reminder time that has already passed is skipped', () {
      final start = snapshot().nextPeriod!.range.start;
      final day = start.addDays(-2);
      expect(
        plan(
          settings: [enabled(ReminderType.period)],
          at: DateTime(day.year, day.month, day.day, 9, 1),
        ),
        isEmpty,
      );
    });

    test('nothing while not predicting (pregnancy, menopause, late)', () {
      for (final stage in [
        LifeStage.pregnancy,
        LifeStage.postpartum,
        LifeStage.menopause,
      ]) {
        expect(
          plan(
            settings: [
              enabled(ReminderType.period),
              enabled(ReminderType.fertileWindow),
            ],
            snap: snapshot(stage: stage),
          ),
          isEmpty,
          reason: stage.name,
        );
      }
      final late = const CycleEngine().analyze(
        EngineInput(
          today: today,
          cycles: [Cycle(startDate: today.addDays(-50))],
        ),
      );
      expect(late.status, EngineStatus.late);
      expect(
        plan(settings: [enabled(ReminderType.period)], snap: late),
        isEmpty,
      );
    });
  });

  test("fertile window: next cycle's, once this one has begun", () {
    final s = snapshot();
    expect(s.fertileWindow!.window.start.isAfter(today), isFalse);
    final result = plan(settings: [enabled(ReminderType.fertileWindow)]);
    final day = s.fertileWindow!.window.start.addDays(
      s.nextPeriod!.predictedCycleLength - 1,
    );
    expect(result.single.at, DateTime(day.year, day.month, day.day, 9));
  });

  test('fertile window: before it starts, with the contraception note', () {
    final s = snapshot(lastStartAgo: 2);
    final start = s.fertileWindow!.window.start;
    final result = plan(
      settings: [enabled(ReminderType.fertileWindow)],
      snap: s,
    );
    final day = start.addDays(-1);
    expect(result.single.at, DateTime(day.year, day.month, day.day, 9));
    expect(result.single.id, ReminderPlanner.fertileId);
    expect(result.single.title, 'Fertile window');
    expect(
      result.single.body,
      'Your estimated fertile window starts tomorrow. It is an estimate, '
      'not a method of contraception.',
    );
  });

  group('medications', () {
    final meds = enabled(ReminderType.medication);

    test('a daily pill: every day at its time for the next 30 days', () {
      final result = plan(settings: [meds], meds: [pill()]);
      // Today 21:00 (after now, 10:00) through today + 30.
      expect(result, hasLength(ReminderPlanner.horizonDays + 1));
      expect(result.first.at, DateTime(2026, 12, 15, 21));
      expect(result.last.at, DateTime(2027, 1, 14, 21));
      expect(result.first.title, 'Time for Pill');
      expect(result.first.body, 'Open Tithi to mark it taken.');
      expect(result.map((n) => n.id).toSet(), hasLength(result.length));
      expect(result.first.id, ReminderPlanner.firstMedicationId);
    });

    test('a dose already marked today is not reminded again', () {
      final result = plan(
        settings: [meds],
        meds: [pill()],
        doses: [
          MedicationLog(medicationId: 1, date: today, status: DoseStatus.taken),
        ],
      );
      expect(result.first.at, DateTime(2026, 12, 16, 21));
      expect(result, hasLength(ReminderPlanner.horizonDays));
    });

    test('today\'s dose time already passed: starts tomorrow', () {
      final result = plan(
        settings: [meds],
        meds: [pill(schedule: const DailySchedule(time: TimeOfDayValue(8, 0)))],
      );
      expect(result.first.at, DateTime(2026, 12, 16, 8));
    });

    test('a 21/7 pack skips the break week', () {
      // Pack started 18 days ago: days 19-21 are active, then 7 off.
      final result = plan(
        settings: [meds],
        meds: [
          pill(
            schedule: CyclicSchedule(
              activeDays: 21,
              breakDays: 7,
              time: const TimeOfDayValue(21, 0),
            ),
            start: today.addDays(-18),
          ),
        ],
      );
      final days = result
          .map((n) => LocalDate.fromDateTime(n.at).epochDay - today.epochDay)
          .toList();
      expect(days.take(3), [0, 1, 2]);
      expect(days[3], 10, reason: 'break days 3-9 have no reminder');
    });

    test('as-needed, stopped and inactive medications get none', () {
      expect(
        plan(
          settings: [meds],
          meds: [
            pill(id: 1, schedule: const AsNeededSchedule()),
            pill(id: 2, active: false),
            pill(id: 3, end: today.addDays(-1)),
          ],
        ),
        isEmpty,
      );
    });

    test('a medication that ends soon stops at its end date', () {
      final result = plan(
        settings: [meds],
        meds: [pill(end: today.addDays(2))],
      );
      expect(result, hasLength(3));
    });

    test('ids stay unique across several medications, sorted by time', () {
      final result = plan(
        settings: [meds],
        meds: [
          pill(id: 1, name: 'A'),
          pill(
            id: 2,
            name: 'B',
            schedule: const DailySchedule(time: TimeOfDayValue(12, 0)),
          ),
        ],
      );
      expect(result.map((n) => n.id).toSet(), hasLength(result.length));
      expect(result.first.title, 'Time for B');
      for (var i = 1; i < result.length; i++) {
        expect(result[i].at.isBefore(result[i - 1].at), isFalse);
      }
    });

    test('never more than the safe maximum, keeping the soonest', () {
      final result = plan(
        settings: [meds],
        meds: [for (var i = 1; i <= 20; i++) pill(id: i, name: 'M$i')],
      );
      expect(result, hasLength(ReminderPlanner.maxScheduled));
      expect(result.last.at.isBefore(DateTime(2027, 1, 14)), isTrue);
    });
  });

  group('product change', () {
    final product = enabled(ReminderType.productChange);

    test('the chosen hours after the last product was added', () {
      final result = plan(
        settings: [product],
        lastProductChange: now.subtract(const Duration(hours: 1)),
      );
      expect(result.single.at, now.add(const Duration(hours: 5)));
      expect(result.single.id, ReminderPlanner.productId);
      expect(result.single.title, 'Time to check your period product');
      expect(result.single.body, contains('about 6 hours'));
    });

    test('a shorter interval', () {
      final result = plan(
        settings: [product.copyWith(intervalHours: 4)],
        lastProductChange: now,
      );
      expect(result.single.at, now.add(const Duration(hours: 4)));
    });

    test('already past, or nothing logged: none', () {
      expect(
        plan(
          settings: [product],
          lastProductChange: now.subtract(const Duration(hours: 7)),
        ),
        isEmpty,
      );
      expect(plan(settings: [product]), isEmpty);
    });
  });

  test('discreet mode: the same neutral words for every reminder', () {
    final result = plan(
      discreet: true,
      settings: [for (final t in ReminderType.values) enabled(t)],
      meds: [pill(name: 'Birth control')],
      lastProductChange: now,
      lateAskFrom: today,
    );
    expect(result.map((n) => n.type).toSet(), ReminderType.values.toSet());
    for (final n in result) {
      expect(n.title, 'Tithi');
      expect(n.body, 'You have a reminder.');
    }
    final all = result.map((n) => '${n.title} ${n.body}').join(' ');
    for (final word in [
      'period',
      'Period',
      'fertile',
      'Birth',
      'pill',
      'late',
    ]) {
      expect(all, isNot(contains(word)));
    }
  });

  test('every type together, sorted by time', () {
    final result = plan(
      settings: [for (final t in ReminderType.values) enabled(t)],
      meds: [pill()],
      lastProductChange: now,
      lateAskFrom: today,
    );
    expect(result.map((n) => n.type).toSet(), ReminderType.values.toSet());
    for (var i = 1; i < result.length; i++) {
      expect(result[i].at.isBefore(result[i - 1].at), isFalse);
    }
  });

  test('settings validate their ranges', () {
    expect(
      () => enabled(ReminderType.period).copyWith(leadDays: 8).validate(),
      throwsArgumentError,
    );
    expect(
      () =>
          enabled(ReminderType.productChange)
              .copyWith(intervalHours: 9)
              .validate(),
      throwsArgumentError,
    );
    expect(
      () =>
          enabled(ReminderType.productChange)
              .copyWith(intervalHours: 1)
              .validate(),
      throwsArgumentError,
    );
  });

  group('is your period here', () {
    final late = enabled(ReminderType.latePeriod);

    List<PlannedNotification> lateOnes(List<PlannedNotification> all) => [
      for (final n in all)
        if (n.type == ReminderType.latePeriod) n,
    ];

    test('off by default, at 19:00 when turned on', () {
      expect(
        ReminderSetting.defaults(ReminderType.latePeriod).enabled,
        isFalse,
      );
      expect(lateOnes(plan(lateAskFrom: today.addDays(-1))), isEmpty);
      expect(late.time, const TimeOfDayValue(19, 0));
    });

    test('exactly one, on the first day it applies', () {
      final ask = today.addDays(3);
      final out = lateOnes(plan(settings: [late], lateAskFrom: ask));
      expect(out, hasLength(1));
      expect(out.single.at, DateTime(ask.year, ask.month, ask.day, 19));
      expect(out.single.id, ReminderPlanner.lateId);
      expect(out.single.title, 'Is your period here?');
    });

    test('already due: today at its time, or tomorrow once it has passed', () {
      final morning = DateTime(today.year, today.month, today.day, 8);
      final evening = DateTime(today.year, today.month, today.day, 20);
      expect(
        lateOnes(
          plan(settings: [late], lateAskFrom: today.addDays(-4), at: morning),
        ).single.at,
        DateTime(today.year, today.month, today.day, 19),
      );
      final tomorrow = today.addDays(1);
      expect(
        lateOnes(
          plan(settings: [late], lateAskFrom: today.addDays(-4), at: evening),
        ).single.at,
        DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 19),
      );
    });

    test('never more than one a day, whatever the plan is rebuilt for', () {
      for (var h = 0; h < 24; h++) {
        final at = DateTime(today.year, today.month, today.day, h, 30);
        final out = lateOnes(
          plan(settings: [late], lateAskFrom: today.addDays(-2), at: at),
        );
        expect(out, hasLength(1), reason: 'at $h:30');
        expect(out.single.at.isAfter(at), isTrue);
      }
    });

    test('nothing when it does not apply (lateAskFrom null)', () {
      expect(lateOnes(plan(settings: [late])), isEmpty);
    });

    test('discreet mode: neutral words; never the name', () {
      final out = lateOnes(
        plan(settings: [late], lateAskFrom: today, discreet: true),
      ).single;
      expect(out.title, copy.discreetTitle);
      expect(out.body, copy.discreetBody);
      expect(
        '${copy.lateTitle} ${copy.lateBody}'.toLowerCase(),
        isNot(contains('asha')),
      );
    });
  });
}
