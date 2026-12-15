import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/medications/data/drift_medication_repository.dart';
import 'package:tithi/features/medications/domain/medication.dart';
import 'package:tithi/features/medications/domain/medication_schedule.dart';

import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late DriftMedicationRepository repo;
  final start = LocalDate(2026, 12, 1);
  const nine = TimeOfDayValue(9, 0);

  setUp(() {
    db = newTestDatabase();
    repo = DriftMedicationRepository(db);
  });
  tearDown(() => closeTestDatabase(db));

  Medication pill() => Medication(
    name: 'Pill',
    kind: MedicationKind.pill,
    schedule: CyclicSchedule(activeDays: 21, breakDays: 7, time: nine),
    startDate: start,
  );

  test('add and getById round-trip, including the schedule', () async {
    final saved = await repo.add(pill());
    expect(saved.id, isNotNull);
    expect(await repo.getById(saved.id!), saved);
  });

  test('add trims the name and validates it', () async {
    final saved = await repo.add(pill().copyWith(name: '  Iron  '));
    expect(saved.name, 'Iron');
    expect(() => repo.add(pill().copyWith(name: ' ')), throwsArgumentError);
    expect(
      () => repo.add(pill().copyWith(endDate: start.addDays(-1))),
      throwsArgumentError,
    );
  });

  test('getAll can filter active medications', () async {
    await repo.add(pill());
    await repo.add(
      Medication(
        name: 'Vitamin D',
        kind: MedicationKind.supplement,
        schedule: const DailySchedule(time: nine),
        startDate: start,
        active: false,
      ),
    );
    expect(await repo.getAll(), hasLength(2));
    expect((await repo.getAll(activeOnly: true)).map((m) => m.name), ['Pill']);
    expect(await repo.watchAll(activeOnly: true).first, hasLength(1));
  });

  test('update and missing-id errors', () async {
    final saved = await repo.add(pill());
    await repo.update(saved.copyWith(active: false, notes: 'paused'));
    final loaded = await repo.getById(saved.id!);
    expect(loaded!.active, isFalse);
    expect(loaded.notes, 'paused');
    expect(() => repo.update(pill()), throwsStateError);
    expect(() => repo.update(pill().copyWith(id: 77)), throwsStateError);
  });

  test('logDose upserts per medication, day and dose', () async {
    final med = await repo.add(pill());
    final day = start.addDays(2);
    await repo.logDose(
      MedicationLog(
        medicationId: med.id!,
        date: day,
        status: DoseStatus.skipped,
      ),
    );
    final takenAt = DateTime(2026, 12, 3, 9, 5);
    await repo.logDose(
      MedicationLog(
        medicationId: med.id!,
        date: day,
        status: DoseStatus.taken,
        takenAt: takenAt,
      ),
    );
    final doses = await repo.getDoses(med.id!, start, start.addDays(30));
    expect(doses, hasLength(1));
    expect(doses.single.status, DoseStatus.taken);
    expect(doses.single.takenAt, takenAt);
  });

  test('removeDose and watchDosesOn', () async {
    final med = await repo.add(pill());
    await repo.logDose(
      MedicationLog(
        medicationId: med.id!,
        date: start,
        status: DoseStatus.taken,
      ),
    );
    expect(await repo.watchDosesOn(start).first, hasLength(1));
    await repo.removeDose(med.id!, start);
    expect(await repo.watchDosesOn(start).first, isEmpty);
  });

  test('deleting a medication deletes its doses', () async {
    final med = await repo.add(pill());
    await repo.logDose(
      MedicationLog(
        medicationId: med.id!,
        date: start,
        status: DoseStatus.taken,
      ),
    );
    await repo.delete(med.id!);
    expect(await repo.getAll(), isEmpty);
    final remaining = await db.select(db.medicationLogs).get();
    expect(remaining, isEmpty);
  });

  test('isDueOn respects active flag and end date', () {
    final med = Medication(
      name: 'Daily',
      kind: MedicationKind.supplement,
      schedule: const DailySchedule(time: nine),
      startDate: start,
      endDate: start.addDays(5),
    );
    expect(med.isDueOn(start.addDays(5)), isTrue);
    expect(med.isDueOn(start.addDays(6)), isFalse);
    expect(med.copyWith(active: false).isDueOn(start), isFalse);
    expect(med.isBirthControl, isFalse);
    expect(pill().isBirthControl, isTrue);
  });
}
