import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/time/clock.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/daily_log/data/drift_pain_repository.dart';
import 'package:tithi/features/daily_log/domain/pain.dart';
import 'package:tithi/features/tracking/data/drift_product_repository.dart';
import 'package:tithi/features/tracking/data/drift_symptom_repository.dart';
import 'package:tithi/features/tracking/domain/product.dart';
import 'package:tithi/features/tracking/domain/symptom.dart';

import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late DriftProductRepository repo;
  final day = LocalDate(2026, 12, 15);

  setUp(() {
    db = newTestDatabase();
    repo = DriftProductRepository(db);
  });
  tearDown(() => closeTestDatabase(db));

  test('ProductLog rejects counts outside 1..50', () {
    expect(
      () => ProductLog(date: day, product: PeriodProduct.pad, count: 0),
      throwsArgumentError,
    );
    expect(
      () => ProductLog(date: day, product: PeriodProduct.pad, count: 51),
      throwsArgumentError,
    );
  });

  test('setCount inserts, updates in place, and 0 removes', () async {
    await repo.setCount(day, PeriodProduct.cup, 1);
    await repo.setCount(day, PeriodProduct.cup, 3);
    await repo.setCount(day, PeriodProduct.pad, 2);
    expect(await repo.watchDay(day).first, [
      ProductLog(date: day, product: PeriodProduct.cup, count: 3),
      ProductLog(date: day, product: PeriodProduct.pad, count: 2),
    ]);
    await repo.setCount(day, PeriodProduct.pad, 0);
    expect((await repo.watchDay(day).first).map((p) => p.product), [
      PeriodProduct.cup,
    ]);
  });

  test('setCount rejects negative and too-large counts', () async {
    await expectLater(
      repo.setCount(day, PeriodProduct.pad, -1),
      throwsArgumentError,
    );
    await expectLater(
      repo.setCount(day, PeriodProduct.pad, 51),
      throwsArgumentError,
    );
  });

  test('getRange and watchRange cover the inclusive range only', () async {
    await repo.setCount(day.addDays(-1), PeriodProduct.pad, 1);
    await repo.setCount(day, PeriodProduct.pad, 2);
    await repo.setCount(day.addDays(1), PeriodProduct.pad, 3);
    await repo.setCount(day.addDays(2), PeriodProduct.pad, 4);
    final got = await repo.getRange(day, day.addDays(1));
    expect(got.map((p) => p.count), [2, 3]);
    expect(
      (await repo.watchRange(day, day.addDays(1)).first).map((p) => p.count),
      [2, 3],
    );
  });

  test('watchRange updates when a product is logged', () async {
    final stream = repo.watchRange(day, day);
    final seen = <int>[];
    final sub = stream.listen((l) => seen.add(l.length));
    await pumpEventQueue();
    await repo.setCount(day, PeriodProduct.liner, 1);
    await pumpEventQueue();
    await sub.cancel();
    expect(seen, [0, 1]);
  });

  test('symptom and pain watchRange follow the same range rules', () async {
    final symptoms = DriftSymptomRepository(db);
    final pain = DriftPainRepository(db);
    final type = (await symptoms.getTypes()).first;
    for (final d in [day.addDays(-1), day, day.addDays(1)]) {
      await symptoms.logSymptom(
        SymptomLog(
          date: d,
          symptomTypeId: type.id,
          severity: SymptomSeverity.mild,
        ),
      );
      await pain.setPain(d, BodyRegion.head, 2);
    }
    expect(await symptoms.watchRange(day, day.addDays(5)).first, hasLength(2));
    expect(await pain.watchRange(day.addDays(-5), day).first, hasLength(2));
  });

  group('change time for the reminder', () {
    late _Clock clock;
    late DriftProductRepository timed;

    setUp(() {
      clock = _Clock(DateTime(2026, 12, 15, 8));
      timed = DriftProductRepository(db, clock: clock);
    });

    test('nothing logged: no change time', () async {
      expect(await timed.watchLastChange().first, isNull);
    });

    test('adding a product today records the time', () async {
      await timed.setCount(day, PeriodProduct.pad, 1);
      expect(await timed.watchLastChange().first, DateTime(2026, 12, 15, 8));

      clock.moment = DateTime(2026, 12, 15, 13, 30);
      await timed.setCount(day, PeriodProduct.pad, 2);
      expect(
        await timed.watchLastChange().first,
        DateTime(2026, 12, 15, 13, 30),
      );
    });

    test('lowering a count does not restart the timer', () async {
      await timed.setCount(day, PeriodProduct.tampon, 3);
      clock.moment = DateTime(2026, 12, 15, 12);
      await timed.setCount(day, PeriodProduct.tampon, 2);
      expect(await timed.watchLastChange().first, DateTime(2026, 12, 15, 8));
    });

    test('logging a past day never starts the timer', () async {
      await timed.setCount(day.addDays(-1), PeriodProduct.pad, 4);
      expect(await timed.watchLastChange().first, isNull);
    });

    test('the latest change across products wins', () async {
      await timed.setCount(day, PeriodProduct.pad, 1);
      clock.moment = DateTime(2026, 12, 15, 9);
      await timed.setCount(day, PeriodProduct.cup, 1);
      expect(await timed.watchLastChange().first, DateTime(2026, 12, 15, 9));
    });
  });
}

class _Clock implements Clock {
  _Clock(this.moment);

  DateTime moment;

  @override
  DateTime now() => moment;
}
