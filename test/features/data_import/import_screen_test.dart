import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/features/cycle_engine/data/drift_cycle_repository.dart';
import 'package:tithi/features/data_export/data/file_gateway.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = newTestDatabase());
  tearDown(() => closeTestDatabase(db));

  PickedFile csv(String name, String content) =>
      PickedFile(name, Uint8List.fromList(utf8.encode(content)));

  Future<FakeFileGateway> openImport(
    WidgetTester tester, {
    PickedFile? file,
  }) async {
    final files = FakeFileGateway()..toOpen = file;
    await seed(tester, db);
    await pumpTithi(tester, db, files: files);
    goTo(tester, '/settings/import');
    await tester.pumpAndSettle();
    return files;
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(key)));
    await settleReal(tester);
  }

  Future<int> cycleCount(WidgetTester tester) async =>
      (await tester.runAsync(() => DriftCycleRepository(db).getAll()))!.length;

  testWidgets('settings opens the import screen', (tester) async {
    await seed(tester, db);
    await pumpTithi(tester, db);
    goTo(tester, '/settings');
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const Key('openImport')), 200);
    await tester.tap(find.byKey(const Key('openImport')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('importPick')), findsOneWidget);
    expect(find.textContaining('never uploaded'), findsOneWidget);
  });

  testWidgets("Tithi's own export: preset, preview, import, then undo", (
    tester,
  ) async {
    await openImport(
      tester,
      file: csv(
        'tithi-export.csv',
        'date,cycle_day,period,period_start,flow,mood_1to5,notes\n'
            '2026-10-04,1,yes,yes,heavy,,\n'
            '2026-10-05,2,yes,no,medium,,\n'
            '2026-11-01,1,yes,yes,medium,3,"tired, ok"\n'
            '2026-11-02,2,yes,no,light,,\n'
            '2026-11-03,3,yes,no,light,,\n',
      ),
    );
    await tapKey(tester, 'importPick');
    expect(find.byKey(const Key('importPreset')), findsOneWidget);
    expect(find.text('tithi-export.csv: 5 rows'), findsOneWidget);
    // Unambiguous ISO dates: no question, and a live sample of the reading.
    expect(find.byKey(const Key('importDateAsk')), findsNothing);
    expect(find.byKey(const Key('importSample_2026-10-04')), findsOneWidget);

    await tapKey(tester, 'importPreview');
    expect(find.text('2 new periods'), findsOneWidget);
    expect(find.text('Flow for 5 days'), findsOneWidget);
    expect(find.byKey(const Key('importSkipped')), findsNothing);
    expect(await cycleCount(tester), 0, reason: 'nothing saved before confirm');

    await tapKey(tester, 'importConfirm');
    expect(
      find.text('Imported 2 periods. Your predictions are updated.'),
      findsOneWidget,
    );
    expect(await cycleCount(tester), 2);

    await tapKey(tester, 'importUndo');
    expect(find.byKey(const Key('importUndoDialog')), findsOneWidget);
    await tapKey(tester, 'importUndoConfirm');
    expect(find.text('The last import was undone.'), findsOneWidget);
    expect(await cycleCount(tester), 0);
    expect(find.byKey(const Key('importPick')), findsOneWidget);
    expect(find.byKey(const Key('importLast')), findsNothing);
  });

  testWidgets('after an import, Today shows the new history at once', (
    tester,
  ) async {
    await openImport(
      tester,
      file: csv(
        'periods.csv',
        'start,end\n'
            '2026-08-27,2026-08-31\n'
            '2026-09-24,2026-09-28\n'
            '2026-10-22,2026-10-26\n'
            '2026-11-19,2026-11-23\n',
      ),
    );
    await tapKey(tester, 'importPick');
    await tapKey(tester, 'importPreview');
    await tapKey(tester, 'importConfirm');
    await tapKey(tester, 'importFinish');
    goTo(tester, '/today');
    await settleReal(tester);
    // The last start was 26 days ago: cycle day 27, with a prediction.
    expect(find.text('Day 27'), findsOneWidget);
    expect(find.byKey(const Key('todayNew')), findsNothing);
    expect(find.byKey(const Key('nextPeriodCard')), findsOneWidget);
  });

  testWidgets('the last import can be undone from the start screen', (
    tester,
  ) async {
    await openImport(
      tester,
      file: csv('periods.csv', 'start,end\n2026-11-01,2026-11-05\n'),
    );
    await tapKey(tester, 'importPick');
    await tapKey(tester, 'importPreview');
    await tapKey(tester, 'importConfirm');
    await tapKey(tester, 'importFinish');
    goTo(tester, '/settings/import');
    await settleReal(tester);
    expect(find.byKey(const Key('importLast')), findsOneWidget);
    await tapKey(tester, 'importUndo');
    await tapKey(tester, 'importUndoConfirm');
    expect(await cycleCount(tester), 0);
  });

  testWidgets('ambiguous dates need a choice, with a live sample', (
    tester,
  ) async {
    await openImport(
      tester,
      file: csv(
        'other-app.csv',
        'Start date,End date\n03/04/2026,07/04/2026\n02/05/2026,06/05/2026\n',
      ),
    );
    await tapKey(tester, 'importPick');
    expect(find.byKey(const Key('importDateAsk')), findsOneWidget);
    expect(find.byKey(const Key('importSample_03/04/2026')), findsNothing);
    FilledButton preview() =>
        tester.widget<FilledButton>(find.byKey(const Key('importPreview')));
    expect(preview().onPressed, isNull, reason: 'no guessing');

    await tapKey(tester, 'importDayFirst');
    final sample = find.byKey(const Key('importSample_03/04/2026'));
    expect(tester.widget<Text>(sample).data, contains('April 3'));
    expect(preview().onPressed, isNotNull);

    await tapKey(tester, 'importMonthFirst');
    expect(tester.widget<Text>(sample).data, contains('March 4'));

    await tapKey(tester, 'importDayFirst');
    await tapKey(tester, 'importPreview');
    expect(find.text('2 new periods'), findsOneWidget);
  });

  testWidgets('rows that cannot be used are listed with their line', (
    tester,
  ) async {
    await openImport(
      tester,
      file: csv(
        'periods.csv',
        'start,end\n2026-11-01,2026-11-05\nsoon,\n2026-10-08,2026-10-02\n',
      ),
    );
    await tapKey(tester, 'importPick');
    await tapKey(tester, 'importPreview');
    expect(find.text('1 new period'), findsOneWidget);
    expect(find.text('2 rows skipped'), findsOneWidget);
    expect(find.text('Line 3: date not recognised'), findsOneWidget);
    expect(find.text('Line 4: ends before it starts'), findsOneWidget);
  });

  group('a file that cannot be used shows a clear message', () {
    testWidgets('empty', (tester) async {
      await openImport(tester, file: csv('empty.csv', ''));
      await tapKey(tester, 'importPick');
      expect(find.text('This file is empty.'), findsOneWidget);
      expect(find.byKey(const Key('importPick')), findsOneWidget);
    });

    testWidgets('a header and no rows', (tester) async {
      await openImport(tester, file: csv('header.csv', 'start,end\n'));
      await tapKey(tester, 'importPick');
      expect(find.text('This file is empty.'), findsOneWidget);
    });

    testWidgets('not text', (tester) async {
      await openImport(
        tester,
        file: PickedFile('photo.csv', Uint8List.fromList([0x89, 0x50, 0, 1])),
      );
      await tapKey(tester, 'importPick');
      expect(
        find.text("This file couldn't be read as a CSV file."),
        findsOneWidget,
      );
    });

    testWidgets('too large', (tester) async {
      await openImport(
        tester,
        file: PickedFile('big.csv', Uint8List(5 * 1024 * 1024 + 1)),
      );
      await tapKey(tester, 'importPick');
      expect(find.textContaining('This file is too large.'), findsOneWidget);
    });
  });

  test('importing needs no storage permission', () {
    final manifests = [
      'android/app/src/main/AndroidManifest.xml',
      'android/app/src/debug/AndroidManifest.xml',
      'android/app/src/profile/AndroidManifest.xml',
    ].map(File.new).where((f) => f.existsSync());
    expect(manifests, isNotEmpty);
    for (final f in manifests) {
      final xml = f.readAsStringSync();
      for (final permission in [
        'READ_EXTERNAL_STORAGE',
        'WRITE_EXTERNAL_STORAGE',
        'MANAGE_EXTERNAL_STORAGE',
        'READ_MEDIA_',
      ]) {
        expect(xml, isNot(contains(permission)), reason: f.path);
      }
    }
  });
}
