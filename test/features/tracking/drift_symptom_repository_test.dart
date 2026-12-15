import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/tracking/data/drift_symptom_repository.dart';
import 'package:tithi/features/tracking/domain/symptom.dart';
import 'package:tithi/features/tracking/domain/symptom_repository.dart';

import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late DriftSymptomRepository repo;
  final day = LocalDate(2026, 12, 15);

  setUp(() {
    db = newTestDatabase();
    repo = DriftSymptomRepository(db);
  });
  tearDown(() => closeTestDatabase(db));

  Future<int> idOf(String code) async =>
      (await repo.getTypes()).firstWhere((t) => t.code == code).id;

  test('built-in symptoms are seeded in order', () async {
    final types = await repo.getTypes();
    expect(types.map((t) => t.code), builtInSymptoms.map((s) => s.$1));
    expect(types.every((t) => !t.isCustom && t.label == null), isTrue);
  });

  test('adds a custom symptom with a stable code', () async {
    final custom = await repo.addCustomType(
      '  Jaw pain ',
      SymptomCategory.pain,
    );
    expect(custom.label, 'Jaw pain');
    expect(custom.isCustom, isTrue);
    expect(custom.code, 'custom_${custom.id}');
    final types = await repo.getTypes();
    expect(types.last, custom);
  });

  test('rejects duplicate and invalid custom names', () async {
    await repo.addCustomType('Jaw pain', SymptomCategory.pain);
    expect(
      () => repo.addCustomType('jaw PAIN', SymptomCategory.pain),
      throwsA(isA<DuplicateSymptomException>()),
    );
    expect(
      () => repo.addCustomType('   ', SymptomCategory.other),
      throwsArgumentError,
    );
    expect(
      () => repo.addCustomType('x' * 51, SymptomCategory.other),
      throwsArgumentError,
    );
  });

  test('archive hides a symptom but keeps its logs', () async {
    final cramps = await idOf('cramps');
    await repo.logSymptom(
      SymptomLog(
        date: day,
        symptomTypeId: cramps,
        severity: SymptomSeverity.severe,
      ),
    );
    await repo.archiveType(cramps);
    expect((await repo.getTypes()).any((t) => t.id == cramps), isFalse);
    expect(
      (await repo.getTypes(includeArchived: true))
          .firstWhere((t) => t.id == cramps)
          .isArchived,
      isTrue,
    );
    expect(await repo.getRange(day, day), hasLength(1));
    await repo.restoreType(cramps);
    expect((await repo.getTypes()).any((t) => t.id == cramps), isTrue);
  });

  test('re-adding an archived custom symptom restores it', () async {
    final custom = await repo.addCustomType('Jaw pain', SymptomCategory.pain);
    await repo.archiveType(custom.id);
    final again = await repo.addCustomType('jaw pain', SymptomCategory.pain);
    expect(again.id, custom.id);
    expect(again.isArchived, isFalse);
  });

  test('archiving a missing symptom fails', () async {
    expect(() => repo.archiveType(9999), throwsStateError);
  });

  test('logging twice updates severity instead of duplicating', () async {
    final headache = await idOf('headache');
    await repo.logSymptom(
      SymptomLog(
        date: day,
        symptomTypeId: headache,
        severity: SymptomSeverity.mild,
      ),
    );
    await repo.logSymptom(
      SymptomLog(
        date: day,
        symptomTypeId: headache,
        severity: SymptomSeverity.moderate,
      ),
    );
    final logs = await repo.getRange(day, day);
    expect(logs, hasLength(1));
    expect(logs.single.severity, SymptomSeverity.moderate);
  });

  test('removeSymptom and watchDay', () async {
    final acne = await idOf('acne');
    final counts = <int>[];
    final sub = repo.watchDay(day).listen((l) => counts.add(l.length));
    await pumpEventQueue();
    await repo.logSymptom(
      SymptomLog(
        date: day,
        symptomTypeId: acne,
        severity: SymptomSeverity.mild,
      ),
    );
    await pumpEventQueue();
    await repo.removeSymptom(day, acne);
    await pumpEventQueue();
    await sub.cancel();
    expect(counts, [0, 1, 0]);
  });

  test(
    'a symptom with logs cannot be hard-deleted (history is kept)',
    () async {
      final nausea = await idOf('nausea');
      await repo.logSymptom(
        SymptomLog(
          date: day,
          symptomTypeId: nausea,
          severity: SymptomSeverity.mild,
        ),
      );
      await expectLater(
        db.customStatement('DELETE FROM symptom_types WHERE id = $nausea'),
        throwsA(anything),
      );
    },
  );

  test('watchTypes emits the visible types', () async {
    final types = await repo.watchTypes().first;
    expect(types, hasLength(builtInSymptoms.length));
  });

  test('SymptomSeverity.fromValue', () {
    expect(SymptomSeverity.fromValue(2), SymptomSeverity.moderate);
    expect(() => SymptomSeverity.fromValue(4), throwsArgumentError);
  });
}
