import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/daily_log/domain/period_sync.dart';

void main() {
  final d = LocalDate(2026, 12, 1);
  LocalDate day(int n) => d.addDays(n);

  Cycle period(int start, int end, {int id = 1}) =>
      Cycle(id: id, startDate: day(start), periodEndDate: day(end));

  PeriodChange bleed(int n, List<Cycle> cycles, {FlowLevel? flow}) =>
      PeriodSync.onFlowLogged(
        date: day(n),
        flow: flow ?? FlowLevel.medium,
        cycles: cycles,
        bleedingDays: const {},
      );

  PeriodChange clear(
    int n,
    List<Cycle> cycles, {
    Set<LocalDate> bleedingDays = const {},
  }) => PeriodSync.onFlowLogged(
    date: day(n),
    flow: FlowLevel.none,
    cycles: cycles,
    bleedingDays: bleedingDays,
  );

  group('isBleeding', () {
    test('light to very heavy count; none, spotting and null do not', () {
      expect(PeriodSync.isBleeding(null), isFalse);
      expect(PeriodSync.isBleeding(FlowLevel.none), isFalse);
      expect(PeriodSync.isBleeding(FlowLevel.spotting), isFalse);
      for (final f in [
        FlowLevel.light,
        FlowLevel.medium,
        FlowLevel.heavy,
        FlowLevel.veryHeavy,
      ]) {
        expect(PeriodSync.isBleeding(f), isTrue, reason: f.name);
      }
    });
  });

  group('logging bleeding', () {
    test('with no periods starts a new one', () {
      final change = bleed(0, []);
      expect(change, isA<StartPeriod>());
      expect((change as StartPeriod).date, day(0));
    });

    test('inside a known period changes nothing', () {
      expect(bleed(2, [period(0, 4)]), isA<NoPeriodChange>());
      expect(bleed(0, [period(0, 4)]), isA<NoPeriodChange>());
      expect(bleed(4, [period(0, 4)]), isA<NoPeriodChange>());
    });

    test('the day after the end extends the period', () {
      final change = bleed(5, [period(0, 4)]) as UpdatePeriod;
      expect(change.cycle.startDate, day(0));
      expect(change.cycle.periodEndDate, day(5));
      expect(change.cycle.id, 1);
    });

    test('a gap of up to 3 clean days still joins the period', () {
      final change = bleed(8, [period(0, 4)]) as UpdatePeriod;
      expect(change.cycle.periodEndDate, day(8));
    });

    test('a gap of 4 clean days starts a new period', () {
      expect(bleed(9, [period(0, 4)]), isA<StartPeriod>());
    });

    test('a period is never extended past 15 days from its start', () {
      // Day 15 is the 16th day of a period that started on day 0.
      expect(bleed(15, [period(0, 13)]), isA<StartPeriod>());
      final ok = bleed(14, [period(0, 13)]) as UpdatePeriod;
      expect(ok.cycle.periodEndDate, day(14));
    });

    test('an ongoing period (no end yet) is extended from its start', () {
      final ongoing = Cycle(id: 3, startDate: day(0));
      final change = bleed(1, [ongoing]) as UpdatePeriod;
      expect(change.cycle.periodEndDate, day(1));
    });

    test('a day just before the start moves the start earlier', () {
      final change = bleed(-2, [period(0, 4)]) as UpdatePeriod;
      expect(change.cycle.startDate, day(-2));
      expect(change.cycle.periodEndDate, day(4));
    });

    test('moving the start earlier keeps an open period open-ended '
        'as its first day', () {
      final ongoing = Cycle(id: 3, startDate: day(0));
      final change = bleed(-1, [ongoing]) as UpdatePeriod;
      expect(change.cycle.startDate, day(-1));
      expect(change.cycle.periodEndDate, day(0));
    });

    test('between two periods the earlier one is extended first', () {
      final cycles = [period(-30, -26, id: 1), period(-24, -20, id: 2)];
      final change = bleed(-25, cycles) as UpdatePeriod;
      expect(change.cycle.id, 1);
      expect(change.cycle.periodEndDate, day(-25));
    });

    test('when the earlier period is already 15 days long, the next one '
        'starts earlier instead', () {
      final cycles = [period(-17, -3, id: 1), period(0, 4, id: 2)];
      final change = bleed(-2, cycles) as UpdatePeriod;
      expect(change.cycle.id, 2);
      expect(change.cycle.startDate, day(-2));
    });

    test('far from every period starts a new one', () {
      expect(bleed(28, [period(0, 4)]), isA<StartPeriod>());
    });

    test('spotting is never a period', () {
      expect(
        PeriodSync.onFlowLogged(
          date: day(28),
          flow: FlowLevel.spotting,
          cycles: [period(0, 4)],
          bleedingDays: const {},
        ),
        isA<NoPeriodChange>(),
      );
    });

    test('order of the cycle list does not matter', () {
      final a = bleed(33, [period(28, 32, id: 2), period(0, 4)]);
      final b = bleed(33, [period(0, 4), period(28, 32, id: 2)]);
      expect((a as UpdatePeriod).cycle.id, 2);
      expect((b as UpdatePeriod).cycle.id, 2);
    });
  });

  group('clearing bleeding', () {
    test('on a one-day period removes it', () {
      final change = clear(0, [period(0, 0)]) as RemovePeriod;
      expect(change.cycle.id, 1);
    });

    test('on an ongoing one-day period removes it', () {
      final change = clear(0, [Cycle(id: 4, startDate: day(0))]);
      expect(change, isA<RemovePeriod>());
    });

    test('on the first day moves the start to the next bleeding day', () {
      final change = clear(
        0,
        [period(0, 4)],
        bleedingDays: {day(2), day(3), day(4)},
      ) as UpdatePeriod;
      expect(change.cycle.startDate, day(2));
      expect(change.cycle.periodEndDate, day(4));
    });

    test('on the first day with no later logs moves the start one day', () {
      final change = clear(0, [period(0, 4)]) as UpdatePeriod;
      expect(change.cycle.startDate, day(1));
    });

    test('bleeding days outside the period are ignored', () {
      final change = clear(
        0,
        [period(0, 4)],
        bleedingDays: {day(-5), day(20)},
      ) as UpdatePeriod;
      expect(change.cycle.startDate, day(1));
    });

    test('on the last day moves the end one day earlier', () {
      final change = clear(4, [period(0, 4)]) as UpdatePeriod;
      expect(change.cycle.startDate, day(0));
      expect(change.cycle.periodEndDate, day(3));
    });

    test('in the middle changes nothing', () {
      expect(clear(2, [period(0, 4)]), isA<NoPeriodChange>());
    });

    test('outside every period changes nothing', () {
      expect(clear(10, [period(0, 4)]), isA<NoPeriodChange>());
      expect(clear(10, []), isA<NoPeriodChange>());
    });
  });
}
