import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/daily_log/data/drift_pain_repository.dart';
import 'package:tithi/features/daily_log/domain/pain.dart';

import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late DriftPainRepository repo;
  final day = LocalDate(2026, 12, 15);

  setUp(() {
    db = newTestDatabase();
    repo = DriftPainRepository(db);
  });
  tearDown(() => closeTestDatabase(db));

  test('PainLog rejects intensity outside 1..10', () {
    expect(
      () => PainLog(date: day, region: BodyRegion.head, intensity: 0),
      throwsArgumentError,
    );
    expect(
      () => PainLog(date: day, region: BodyRegion.head, intensity: 11),
      throwsArgumentError,
    );
    expect(
      PainLog(date: day, region: BodyRegion.head, intensity: 10).intensity,
      10,
    );
  });

  test('every region has a side; front and back both exist', () {
    expect(
      BodyRegion.values.where((r) => r.side == BodySide.front),
      isNotEmpty,
    );
    expect(BodyRegion.values.where((r) => r.side == BodySide.back), isNotEmpty);
  });

  test('setPain inserts, then updates the same region in place', () async {
    await repo.setPain(day, BodyRegion.lowerBack, 4);
    await repo.setPain(day, BodyRegion.lowerBack, 7);
    final logs = await repo.watchDay(day).first;
    expect(logs, [
      PainLog(date: day, region: BodyRegion.lowerBack, intensity: 7),
    ]);
  });

  test('intensity 0 removes the region', () async {
    await repo.setPain(day, BodyRegion.head, 3);
    await repo.setPain(day, BodyRegion.pelvis, 5);
    await repo.setPain(day, BodyRegion.head, 0);
    final logs = await repo.watchDay(day).first;
    expect(logs.map((l) => l.region), [BodyRegion.pelvis]);
  });

  test('setPain rejects intensity above 10', () async {
    await expectLater(
      repo.setPain(day, BodyRegion.head, 11),
      throwsArgumentError,
    );
  });

  test('getRange returns only days inside the range', () async {
    await repo.setPain(day.addDays(-1), BodyRegion.head, 2);
    await repo.setPain(day, BodyRegion.head, 3);
    await repo.setPain(day.addDays(2), BodyRegion.head, 4);
    final logs = await repo.getRange(day, day.addDays(1));
    expect(logs.map((l) => l.intensity), [3]);
  });

  test('clearDay removes only that day', () async {
    await repo.setPain(day, BodyRegion.head, 3);
    await repo.setPain(day, BodyRegion.legs, 2);
    await repo.setPain(day.addDays(1), BodyRegion.head, 6);
    await repo.clearDay(day);
    expect(await repo.watchDay(day).first, isEmpty);
    expect(await repo.watchDay(day.addDays(1)).first, hasLength(1));
  });
}
