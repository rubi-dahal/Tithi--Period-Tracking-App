import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/planner/data/drift_planner_repository.dart';
import 'package:tithi/features/planner/domain/plan_event.dart';

import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late DriftPlannerRepository repo;
  final day = LocalDate(2026, 12, 15);

  setUp(() {
    db = newTestDatabase();
    repo = DriftPlannerRepository(db);
  });
  tearDown(() => closeTestDatabase(db));

  PlanEvent plan(String title, LocalDate date, {int? id}) => PlanEvent(
    id: id,
    date: date,
    title: title,
    category: PlanCategory.workout,
  );

  test('save inserts, then updates by id', () async {
    final id = await repo.save(plan('Run', day));
    final range = repo.watchRange(day, day);
    expect(await range.first, [plan('Run', day, id: id)]);

    await repo.save(
      plan('Long run', day.addDays(1), id: id).copyWith(notes: 'easy pace'),
    );
    expect(await repo.watchRange(day, day.addDays(1)).first, [
      PlanEvent(
        id: id,
        date: day.addDays(1),
        title: 'Long run',
        category: PlanCategory.workout,
        notes: 'easy pace',
      ),
    ]);
  });

  test('updating a plan that does not exist is an error', () async {
    await expectLater(repo.save(plan('Ghost', day, id: 99)), throwsStateError);
  });

  test('delete removes only that plan', () async {
    final a = await repo.save(plan('A', day));
    final b = await repo.save(plan('B', day));
    await repo.delete(a);
    expect((await repo.watchRange(day, day).first).map((e) => e.id), [b]);
  });

  test('watchRange is inclusive and sorted by date, then id', () async {
    await repo.save(plan('later', day.addDays(2)));
    await repo.save(plan('outside', day.addDays(3)));
    await repo.save(plan('first', day));
    await repo.save(plan('second', day));
    await repo.save(plan('before', day.addDays(-1)));
    expect(
      (await repo.watchRange(day, day.addDays(2)).first).map((e) => e.title),
      ['first', 'second', 'later'],
    );
  });

  test('titles are trimmed and checked; empty notes become null', () {
    expect(plan('  Yoga  ', day).title, 'Yoga');
    expect(
      PlanEvent(
        date: day,
        title: 'x',
        category: PlanCategory.other,
        notes: '   ',
      ).notes,
      isNull,
    );
    expect(() => plan('   ', day), throwsArgumentError);
    expect(() => plan('x' * 81, day), throwsArgumentError);
    expect(
      () => PlanEvent(
        date: day,
        title: 'x',
        category: PlanCategory.other,
        notes: 'n' * 501,
      ),
      throwsArgumentError,
    );
  });
}
