import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/features/medications/data/drift_medication_repository.dart';
import 'package:tithi/features/medications/domain/medication.dart';
import 'package:tithi/features/medications/domain/medication_schedule.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = newTestDatabase());
  tearDown(() => closeTestDatabase(db));

  Future<void> openMeds(WidgetTester tester) async {
    await seed(tester, db);
    await pumpTithi(tester, db);
    await tester.tap(find.byKey(const Key('navSettings')));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('openMedications')));
    await tester.tap(find.byKey(const Key('openMedications')));
    await tester.pumpAndSettle();
  }

  Future<List<Medication>> saved(WidgetTester tester) async =>
      (await tester.runAsync(() => DriftMedicationRepository(db).getAll()))!;

  Future<void> addMedication(
    WidgetTester tester,
    String name, {
    String schedule = 'daily',
    String kind = 'pill',
  }) async {
    await tester.tap(find.byKey(const Key('addMedication')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('medicationName')), name);
    await tester.tap(find.byKey(Key('kind_$kind')));
    await tester.tap(find.byKey(Key('schedule_$schedule')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('saveMedication')));
    await tester.pumpAndSettle();
  }

  testWidgets('empty state explains what to add', (tester) async {
    await openMeds(tester);
    expect(find.text('Medications and birth control'), findsOneWidget);
    expect(find.textContaining('Nothing added yet'), findsOneWidget);
  });

  testWidgets('a name is required', (tester) async {
    await openMeds(tester);
    await tester.tap(find.byKey(const Key('addMedication')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('saveMedication')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a name'), findsOneWidget);
    expect(await saved(tester), isEmpty);
  });

  testWidgets('add a daily pill, mark it taken, then undo', (tester) async {
    await openMeds(tester);
    await addMedication(tester, 'Iron');
    final med = (await saved(tester)).single;
    expect(med.name, 'Iron');
    expect(med.kind, MedicationKind.pill);
    expect(med.schedule, isA<DailySchedule>());
    expect(med.startDate, testToday);
    expect(find.text('Pill · Every day'), findsOneWidget);

    await tester.tap(find.byKey(Key('dose_${med.id}_taken')));
    await tester.pumpAndSettle();
    var doses = (await tester.runAsync(
      () =>
          DriftMedicationRepository(db).getDoses(med.id!, testToday, testToday),
    ))!;
    expect(doses.single.status, DoseStatus.taken);
    expect(doses.single.takenAt, testNow);
    expect(find.bySemanticsLabel('Iron: Taken'), findsOneWidget);

    await tester.tap(find.byKey(Key('dose_${med.id}_taken')));
    await tester.pumpAndSettle();
    doses = (await tester.runAsync(
      () =>
          DriftMedicationRepository(db).getDoses(med.id!, testToday, testToday),
    ))!;
    expect(doses, isEmpty);
  });

  testWidgets('a skipped dose is recorded as skipped', (tester) async {
    await openMeds(tester);
    await addMedication(tester, 'Pill');
    final med = (await saved(tester)).single;
    await tester.tap(find.byKey(Key('dose_${med.id}_skipped')));
    await tester.pumpAndSettle();
    final doses = (await tester.runAsync(
      () =>
          DriftMedicationRepository(db).getDoses(med.id!, testToday, testToday),
    ))!;
    expect(doses.single.status, DoseStatus.skipped);
    expect(doses.single.takenAt, isNull);
  });

  testWidgets('a 21/7 pack and an as-needed medication', (tester) async {
    await openMeds(tester);
    await addMedication(tester, 'Combined pill', schedule: 'cyclic');
    await addMedication(
      tester,
      'Ibuprofen',
      schedule: 'asNeeded',
      kind: 'other',
    );
    final meds = await saved(tester);
    final pill = meds.firstWhere((m) => m.name == 'Combined pill');
    final pain = meds.firstWhere((m) => m.name == 'Ibuprofen');
    expect(
      pill.schedule,
      isA<CyclicSchedule>()
          .having((s) => s.activeDays, 'on', 21)
          .having((s) => s.breakDays, 'off', 7),
    );
    expect(pain.schedule, isA<AsNeededSchedule>());
    // As-needed: can be marked taken, never "skipped".
    expect(find.byKey(Key('dose_${pain.id}_taken')), findsOneWidget);
    expect(find.byKey(Key('dose_${pain.id}_skipped')), findsNothing);
  });

  testWidgets('every N days uses the chosen interval', (tester) async {
    await openMeds(tester);
    await tester.tap(find.byKey(const Key('addMedication')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('medicationName')), 'Shot');
    await tester.tap(find.byKey(const Key('kind_injection')));
    await tester.tap(find.byKey(const Key('schedule_everyNDays')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Increase Every how many days'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('saveMedication')));
    await tester.pumpAndSettle();
    final med = (await saved(tester)).single;
    expect(
      med.schedule,
      isA<EveryNDaysSchedule>().having((s) => s.intervalDays, 'days', 8),
    );
  });

  testWidgets('edit renames; stop tracking keeps the history', (tester) async {
    await openMeds(tester);
    await addMedication(tester, 'Vitamin D', kind: 'supplement');
    var med = (await saved(tester)).single;
    await tester.tap(find.byKey(Key('dose_${med.id}_taken')));
    await tester.pumpAndSettle();

    await scrollTo(tester, find.byKey(Key('medication_${med.id}')));
    await tester.tap(find.byKey(Key('medication_${med.id}')));
    await tester.pumpAndSettle();
    expect(find.text('Edit medication'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('medicationName')), 'Vit D3');
    await tester.tap(find.byKey(const Key('saveMedication')));
    await tester.pumpAndSettle();
    med = (await saved(tester)).single;
    expect(med.name, 'Vit D3');

    await scrollTo(tester, find.byKey(Key('medication_${med.id}')));
    await tester.tap(find.byKey(Key('medication_${med.id}')));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('stopMedication')));
    await tester.tap(find.byKey(const Key('stopMedication')));
    await tester.pumpAndSettle();
    med = (await saved(tester)).single;
    expect(med.active, isFalse);
    expect(med.endDate, testToday);
    expect(find.text('Stopped'), findsOneWidget);
    expect(find.text('Nothing due today.'), findsOneWidget);
    final doses = (await tester.runAsync(
      () =>
          DriftMedicationRepository(db).getDoses(med.id!, testToday, testToday),
    ))!;
    expect(doses, hasLength(1), reason: 'history is kept');
  });
}
