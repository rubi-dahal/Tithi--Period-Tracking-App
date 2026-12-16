import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/late_period.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/medications/domain/medication.dart';
import 'package:tithi/features/medications/domain/medication_schedule.dart';

/// The predicted range is 13–17 March 2026, expected on the 15th.
final start = LocalDate(2026, 2, 15);
final rangeStart = LocalDate(2026, 3, 13);
final expected = LocalDate(2026, 3, 15);
final rangeEnd = LocalDate(2026, 3, 17);

PeriodPrediction prediction({
  Confidence confidence = Confidence.high,
  bool irregular = false,
}) => PeriodPrediction(
  range: DateRange(rangeStart, rangeEnd),
  expected: expected,
  confidence: confidence,
  predictedCycleLength: 28,
  basis: PredictionBasis(
    cyclesUsed: 6,
    usedTypicalLength: false,
    irregular: irregular,
  ),
);

/// A snapshot on [today], late once today is after the range plus [grace],
/// as the engine reports it.
CycleSnapshot snapshotOn(
  LocalDate today, {
  Confidence confidence = Confidence.high,
  bool irregular = false,
  int grace = 0,
  EngineStatus? status,
}) {
  final late = today.isAfter(rangeEnd.addDays(grace));
  return CycleSnapshot(
    status: status ?? (late ? EngineStatus.late : EngineStatus.active),
    today: today,
    estimatedPeriodLength: 5,
    currentCycle: Cycle(startDate: start),
    cycleDay: start.daysUntil(today) + 1,
    daysLate: late ? expected.daysUntil(today) : null,
    nextPeriod: prediction(confidence: confidence, irregular: irregular),
  );
}

LateCheck? check(
  LocalDate today, {
  Confidence confidence = Confidence.high,
  bool irregular = false,
  int grace = 0,
  LocalDate? snoozedUntil,
  bool hormonal = false,
  EngineStatus? status,
}) => LatePeriod.check(
  snapshotOn(
    today,
    confidence: confidence,
    irregular: irregular,
    grace: grace,
    status: status,
  ),
  graceDays: grace,
  snoozedUntil: snoozedUntil,
  hormonal: hormonal,
);

Medication med(MedicationKind kind, {bool active = true}) => Medication(
  id: 1,
  name: 'x',
  kind: kind,
  schedule: const DailySchedule(time: TimeOfDayValue(8, 0)),
  startDate: start,
  active: active,
);

void main() {
  group('when to ask', () {
    test('on time (inside the range or its last day): nothing', () {
      expect(check(rangeStart), isNull);
      expect(check(expected), isNull);
      expect(check(rangeEnd), isNull);
    });

    test('1 day late at high confidence: asked, no info card yet', () {
      expect(
        check(rangeEnd.addDays(1)),
        const LateCheck(daysLate: 3, showInfo: false),
      );
    });

    test('medium confidence waits 2 more days', () {
      for (var d = 1; d <= 2; d++) {
        expect(
          check(rangeEnd.addDays(d), confidence: Confidence.medium),
          isNull,
          reason: '+$d',
        );
      }
      expect(
        check(rangeEnd.addDays(3), confidence: Confidence.medium),
        isNotNull,
      );
    });

    test('low confidence and irregular cycles wait 4 more days', () {
      for (final (confidence, irregular) in [
        (Confidence.low, false),
        (Confidence.high, true),
      ]) {
        expect(
          check(
            rangeEnd.addDays(4),
            confidence: confidence,
            irregular: irregular,
          ),
          isNull,
        );
        expect(
          check(
            rangeEnd.addDays(5),
            confidence: confidence,
            irregular: irregular,
          ),
          isNotNull,
        );
      }
    });

    test("a condition mode's grace days come first (PCOS: 14)", () {
      expect(check(rangeEnd.addDays(14), grace: 14), isNull);
      expect(check(rangeEnd.addDays(15), grace: 14), isNotNull);
    });

    test('several days late: the info card joins at 7 days past expected', () {
      expect(check(expected.addDays(6))!.showInfo, isFalse);
      expect(
        check(expected.addDays(7)),
        const LateCheck(daysLate: 7, showInfo: true),
      );
    });

    test('unsure predictions show the info card at 10 days', () {
      expect(
        check(expected.addDays(9), confidence: Confidence.low)!.showInfo,
        isFalse,
      );
      expect(
        check(expected.addDays(10), confidence: Confidence.low)!.showInfo,
        isTrue,
      );
    });
  });

  group('never asked', () {
    test('pregnancy and postpartum (paused) or menopause (not predicting)', () {
      for (final status in [
        EngineStatus.paused,
        EngineStatus.notPredicting,
        EngineStatus.noData,
      ]) {
        expect(
          check(expected.addDays(20), status: status),
          isNull,
          reason: status.name,
        );
        expect(
          LatePeriod.firstAskDay(
            snapshotOn(expected.addDays(20), status: status),
            graceDays: 0,
          ),
          isNull,
        );
      }
    });

    test('no snapshot', () {
      expect(LatePeriod.check(null, graceDays: 0), isNull);
    });

    test('with a hormonal patch, ring or injection', () {
      for (final kind in LatePeriod.hormonalKinds) {
        expect(
          LatePeriod.onHormonalContraception([med(kind)]),
          isTrue,
          reason: kind.name,
        );
      }
      expect(check(expected.addDays(8), hormonal: true), isNull);
    });

    test('a pill, supplement or stopped medication does not count', () {
      expect(
        LatePeriod.onHormonalContraception([
          med(MedicationKind.pill),
          med(MedicationKind.supplement),
          med(MedicationKind.ring, active: false),
        ]),
        isFalse,
      );
    });
  });

  group('snooze', () {
    final firstDay = rangeEnd.addDays(1);

    test('"Not yet" waits 2 days, "Remind me tomorrow" 1 day', () {
      expect(LatePeriod.notYet(firstDay), firstDay.addDays(2));
      expect(LatePeriod.tomorrow(firstDay), firstDay.addDays(1));
    });

    test('quiet until the snooze day, then asked again', () {
      final until = LatePeriod.notYet(firstDay);
      expect(check(firstDay, snoozedUntil: until), isNull);
      expect(check(firstDay.addDays(1), snoozedUntil: until), isNull);
      expect(check(until, snoozedUntil: until), isNotNull);
    });

    test('an old snooze from an earlier cycle changes nothing', () {
      expect(check(firstDay, snoozedUntil: LocalDate(2025, 1, 1)), isNotNull);
    });

    test('firstAskDay is the later of the threshold and the snooze', () {
      final s = snapshotOn(expected);
      expect(LatePeriod.firstAskDay(s, graceDays: 0), firstDay);
      expect(
        LatePeriod.firstAskDay(
          s,
          graceDays: 0,
          snoozedUntil: firstDay.addDays(3),
        ),
        firstDay.addDays(3),
      );
      expect(
        LatePeriod.firstAskDay(
          snapshotOn(expected, confidence: Confidence.medium),
          graceDays: 0,
        ),
        firstDay.addDays(2),
      );
    });
  });
}
