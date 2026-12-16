import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/late_period.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/home/domain/next_action.dart';
import 'package:tithi/features/medications/domain/medication.dart';
import 'package:tithi/features/medications/domain/medication_schedule.dart';

void main() {
  final today = LocalDate(2026, 12, 15);
  const late = LateCheck(daysLate: 3, showInfo: false);

  CycleSnapshot snap({
    EngineStatus status = EngineStatus.active,
    CyclePhase? phase = CyclePhase.follicular,
  }) => CycleSnapshot(
    status: status,
    today: today,
    estimatedPeriodLength: 5,
    currentCycle: status == EngineStatus.noData
        ? null
        : Cycle(startDate: today.addDays(-9)),
    cycleDay: status == EngineStatus.noData ? null : 10,
    phase: phase,
  );

  Medication med(int id, {bool active = true, LocalDate? start}) => Medication(
    id: id,
    name: 'Iron $id',
    kind: MedicationKind.supplement,
    schedule: const DailySchedule(time: TimeOfDayValue(8, 0)),
    startDate: start ?? today.addDays(-5),
    active: active,
  );

  NextAction pick({
    CycleSnapshot? snapshot,
    LateCheck? lateCheck,
    bool logged = false,
    List<Medication> meds = const [],
    Set<int> marked = const {},
  }) => NextActions.pick(
    snapshot: snapshot ?? snap(),
    late: lateCheck,
    loggedToday: logged,
    medications: meds,
    markedToday: marked,
    today: today,
  );

  test('0. a new user with nothing logged is invited to add a period', () {
    expect(
      pick(
        snapshot: snap(status: EngineStatus.noData, phase: null),
        lateCheck: late,
        meds: [med(1)],
      ),
      const StartTracking(),
    );
  });

  test('1. a late period comes before everything else', () {
    expect(pick(lateCheck: late, meds: [med(1)]), const ConfirmLate(late));
    expect(
      pick(lateCheck: late, logged: true, meds: [med(1)]),
      const ConfirmLate(late),
    );
  });

  test('2. then logging today, if nothing is logged', () {
    expect(pick(meds: [med(1)]), const LogToday());
  });

  test('3. then a medication due and not marked (lowest id first)', () {
    expect(pick(logged: true, meds: [med(3), med(2)]), TakeMedication(med(2)));
    expect(
      pick(logged: true, meds: [med(3), med(2)], marked: {2}),
      TakeMedication(med(3)),
    );
  });

  test('a stopped medication, or one not started yet, is not due', () {
    expect(
      pick(
        logged: true,
        meds: [
          med(1, active: false),
          med(2, start: today.addDays(3)),
        ],
      ),
      const PhaseTip(CyclePhase.follicular),
    );
  });

  test('4. then the phase tip', () {
    expect(
      pick(logged: true, meds: [med(1)], marked: {1}),
      const PhaseTip(CyclePhase.follicular),
    );
  });

  test('nothing else applies (e.g. pregnancy): offer to edit today', () {
    expect(
      pick(
        snapshot: snap(status: EngineStatus.paused, phase: null),
        logged: true,
      ),
      const LogToday(logged: true),
    );
    expect(
      pick(snapshot: snap(status: EngineStatus.paused, phase: null)),
      const LogToday(),
    );
  });
}
