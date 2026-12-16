import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:tithi/app/router.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/data/drift_cycle_repository.dart';
import 'package:tithi/features/data_export/data/file_gateway.dart';
import 'package:tithi/features/data_export/domain/backup_codec.dart';
import 'package:tithi/features/data_export/domain/csv_exporter.dart';
import 'package:tithi/features/data_export/domain/doctor_report.dart';
import 'package:tithi/features/data_export/presentation/backup_screen.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/rich_history.dart';
import '../../helpers/test_database.dart';

final l10n = lookupAppLocalizations(const Locale('en'));

/// Lets work outside the fake-async zone (file reads, isolates) finish,
/// then settles the UI.
Future<void> settleReal(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
  }
}

Future<void> tapKey(WidgetTester tester, String key) async {
  await scrollTo(tester, find.byKey(Key(key)));
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

void main() {
  late AppDatabase db;

  setUp(() => db = newTestDatabase());
  tearDown(() => closeTestDatabase(db));

  Future<void> seedRich(WidgetTester tester, {int cycles = 6}) => tester
      .runAsync(() => seedRichHistory(db, today: testToday, cycles: cycles));

  testWidgets('Settings lists the four data tools and opens each', (
    tester,
  ) async {
    await seed(tester, db);
    await pumpTithi(tester, db);
    for (final (key, route) in [
      ('openReport', Routes.report),
      ('openCsv', Routes.csvExport),
      ('openBackup', Routes.backup),
      ('openPartner', Routes.partner),
    ]) {
      goTo(tester, Routes.settings);
      await tester.pumpAndSettle();
      await tapKey(tester, key);
      expect(currentLocation(tester), route);
    }
  });

  group('CSV', () {
    testWidgets('saves every logged day', (tester) async {
      await seedRich(tester);
      final files = FakeFileGateway();
      await pumpTithi(tester, db, files: files);
      goTo(tester, Routes.csvExport);
      await tester.pumpAndSettle();
      expect(find.text(l10n.csvWarning), findsOneWidget);
      await tapKey(tester, 'exportSave');
      await settleReal(tester);
      final saved = files.saved.single;
      expect(saved.name, CsvExporter.fileName(testToday));
      expect(saved.mimeType, 'text/csv');
      final text = utf8.decode(saved.bytes.sublist(3));
      expect(text, startsWith(CsvExporter.columns.join(',')));
      expect('\n'.allMatches(text).length, greaterThan(100));
      expect(find.text(l10n.exportSaved), findsOneWidget);
    });

    testWidgets('a short range can be shared', (tester) async {
      await seedRich(tester);
      final files = FakeFileGateway();
      await pumpTithi(tester, db, files: files);
      goTo(tester, Routes.csvExport);
      await tester.pumpAndSettle();
      await tapKey(tester, 'range_${ReportRange.months3.name}');
      await tapKey(tester, 'exportShare');
      await settleReal(tester);
      final text = utf8.decode(files.sharedFiles.single.bytes.sublist(3));
      final firstDay = text.split('\r\n')[1].split(',').first;
      expect(
        LocalDate.parse(firstDay).isBefore(testToday.addDays(-90)),
        isFalse,
      );
    });

    testWidgets('says so when nothing is logged', (tester) async {
      await seed(tester, db);
      final files = FakeFileGateway();
      await pumpTithi(tester, db, files: files);
      goTo(tester, Routes.csvExport);
      await tester.pumpAndSettle();
      await tapKey(tester, 'exportSave');
      await settleReal(tester);
      expect(files.saved, isEmpty);
      expect(find.text(l10n.exportNothing), findsOneWidget);
    });

    testWidgets('a failing save is reported and nothing breaks', (
      tester,
    ) async {
      await seedRich(tester, cycles: 3);
      final files = FakeFileGateway(fail: true);
      await pumpTithi(tester, db, files: files);
      goTo(tester, Routes.csvExport);
      await tester.pumpAndSettle();
      await tapKey(tester, 'exportSave');
      await settleReal(tester);
      expect(find.text(l10n.exportFailed), findsOneWidget);
    });
  });

  group('doctor report', () {
    testWidgets('makes a PDF with the name and options chosen', (tester) async {
      await seedRich(tester);
      final files = FakeFileGateway();
      await pumpTithi(tester, db, files: files);
      goTo(tester, Routes.report);
      await tester.pumpAndSettle();
      expect(find.text(l10n.reportLanguage), findsOneWidget);
      await tester.enterText(find.byKey(const Key('reportName')), 'Asha');
      await tapKey(tester, 'reportNotes');
      await tapKey(tester, 'range_${ReportRange.year.name}');
      await tapKey(tester, 'exportSave');
      await settleReal(tester);
      final saved = files.saved.single;
      expect(saved.name, 'tithi-report-2026-12-15.pdf');
      expect(saved.mimeType, 'application/pdf');
      expect(latin1.decode(saved.bytes.sublist(0, 5)), '%PDF-');
      // The app's own font is embedded (not the built-in Helvetica).
      expect(latin1.decode(saved.bytes), contains('/Inter'));
    });

    testWidgets('says so when nothing is logged', (tester) async {
      await seed(tester, db);
      final files = FakeFileGateway();
      await pumpTithi(tester, db, files: files);
      goTo(tester, Routes.report);
      await tester.pumpAndSettle();
      await tapKey(tester, 'exportShare');
      await settleReal(tester);
      expect(files.sharedFiles, isEmpty);
      expect(find.text(l10n.exportNothing), findsOneWidget);
    });
  });

  group('backup', () {
    Future<void> openBackup(WidgetTester tester, FakeFileGateway files) async {
      await pumpTithi(tester, db, files: files);
      goTo(tester, Routes.backup);
      await tester.pumpAndSettle();
    }

    Future<void> enterPasswords(WidgetTester tester, String a, String b) async {
      await tester.enterText(find.byKey(const Key('backupPassword')), a);
      await tester.enterText(find.byKey(const Key('backupConfirm')), b);
      await tester.pump();
    }

    testWidgets('checks the password before making a file', (tester) async {
      await seedRich(tester, cycles: 3);
      final files = FakeFileGateway();
      await openBackup(tester, files);
      expect(find.text(l10n.backupWarning), findsOneWidget);

      await enterPasswords(tester, 'short', 'short');
      await tapKey(tester, 'backupSave');
      expect(find.text(l10n.backupPasswordShort(8)), findsOneWidget);

      await enterPasswords(tester, 'long-enough-1', 'long-enough-2');
      await tapKey(tester, 'backupSave');
      expect(find.text(l10n.backupPasswordMismatch), findsOneWidget);
      expect(files.saved, isEmpty);
    });

    testWidgets('backup, change, restore round trip in the app', (
      tester,
    ) async {
      await seedRich(tester, cycles: 4);
      final files = FakeFileGateway();
      await openBackup(tester, files);

      await enterPasswords(tester, 'correct horse', 'correct horse');
      await tapKey(tester, 'backupSave');
      await settleReal(tester);
      final file = files.saved.single;
      expect(file.name, 'tithi-backup-2026-12-15.${BackupCodec.fileExtension}');
      expect(ascii.decode(file.bytes.sublist(0, 8)), 'TITHIBAK');
      expect(find.text(l10n.backupSaved), findsOneWidget);
      // Let the snack bar go, so it does not cover the restore buttons.
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      // The fields are cleared after a successful save.
      final field = tester.widget<TextField>(
        find.byKey(const Key('backupPassword')),
      );
      expect(field.controller!.text, isEmpty);

      // Lose some data.
      final before = await tester.runAsync(
        () => DriftCycleRepository(db).getAll(),
      );
      await tester.runAsync(
        () => DriftCycleRepository(db).delete(before!.first.id!),
      );

      // Pick the backup, try a wrong password, then the right one.
      files.toOpen = PickedFile(file.name, file.bytes);
      await tapKey(tester, 'restoreChoose');
      expect(find.text(l10n.restoreChosen(file.name)), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('restorePassword')),
        'wrong horse',
      );
      await tester.pump();
      await tapKey(tester, 'restoreOpen');
      await settleReal(tester);
      await scrollTo(tester, find.byKey(const Key('backupError')));
      expect(find.text(l10n.backupErrPassword), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('restorePassword')),
        'correct horse',
      );
      await tester.pump();
      await tapKey(tester, 'restoreOpen');
      await settleReal(tester);
      expect(find.byKey(const Key('restoreConfirm')), findsOneWidget);
      expect(
        find.textContaining('holds ${before!.length} periods'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('restoreReplace')));
      await settleReal(tester);
      expect(find.text(l10n.restoreDone), findsOneWidget);
      final after = await tester.runAsync(
        () => DriftCycleRepository(db).getAll(),
      );
      expect(after, before);
    });

    testWidgets('cancelling the confirmation changes nothing', (tester) async {
      await seedRich(tester, cycles: 3);
      final files = FakeFileGateway();
      await openBackup(tester, files);
      await enterPasswords(tester, 'correct horse', 'correct horse');
      await tapKey(tester, 'backupShare');
      await settleReal(tester);
      final file = files.sharedFiles.single;
      await tester.runAsync(() => DriftCycleRepository(db).delete(1));
      final before = await tester.runAsync(
        () => DriftCycleRepository(db).getAll(),
      );

      files.toOpen = PickedFile(file.name, file.bytes);
      await tapKey(tester, 'restoreChoose');
      await tester.enterText(
        find.byKey(const Key('restorePassword')),
        'correct horse',
      );
      await tester.pump();
      await tapKey(tester, 'restoreOpen');
      await settleReal(tester);
      await tester.tap(find.text(l10n.actionCancel));
      await settleReal(tester);
      final after = await tester.runAsync(
        () => DriftCycleRepository(db).getAll(),
      );
      expect(after, before);
      expect(find.text(l10n.restoreDone), findsNothing);
    });

    testWidgets('a file that is not a backup is refused clearly', (
      tester,
    ) async {
      await seed(tester, db);
      final files = FakeFileGateway()
        ..toOpen = PickedFile(
          'photo.jpg',
          Uint8List.fromList(utf8.encode('not a backup')),
        );
      await openBackup(tester, files);
      await tapKey(tester, 'restoreChoose');
      await tester.enterText(
        find.byKey(const Key('restorePassword')),
        'anything',
      );
      await tester.pump();
      await tapKey(tester, 'restoreOpen');
      await settleReal(tester);
      await scrollTo(tester, find.byKey(const Key('backupError')));
      expect(find.text(l10n.backupErrNotABackup), findsOneWidget);
    });

    testWidgets('a file that cannot be read is reported', (tester) async {
      await seed(tester, db);
      final files = FakeFileGateway(fail: true);
      await openBackup(tester, files);
      await tapKey(tester, 'restoreChoose');
      await scrollTo(tester, find.byKey(const Key('backupError')));
      expect(find.text(l10n.backupErrRead), findsOneWidget);
    });

    test('every error has its own message', () {
      final texts = {
        for (final e in BackupError.values) backupErrorText(l10n, e),
      };
      // "Newer format" and "newer app" share one message.
      expect(texts, hasLength(BackupError.values.length - 1));
      for (final t in texts) {
        expect(t, anyOf(contains('Nothing was changed'), contains('kept')));
      }
    });
  });

  group('partner share', () {
    testWidgets('shows the default picks as text and a QR code', (
      tester,
    ) async {
      await seed(tester, db, periodStarts: regularStarts());
      final files = FakeFileGateway();
      await pumpTithi(tester, db, files: files);
      goTo(tester, Routes.partner);
      await tester.pumpAndSettle();

      final preview = find.byKey(const Key('partnerPreview'));
      await scrollTo(tester, preview);
      String shown() => tester.widget<SelectableText>(preview).data!;
      expect(shown(), contains('Next period expected'));
      expect(shown(), contains('Cycle phase'));
      expect(shown(), isNot(contains('Fertile window')));
      final qr = tester.widget<QrImageView>(find.byKey(const Key('partnerQr')));
      expect(qr, isNotNull);

      await tapKey(tester, 'partner_fertileWindow');
      await scrollTo(tester, preview);
      expect(shown(), contains('Fertile window'));
      expect(shown(), contains('contraception'));

      await tapKey(tester, 'partnerSend');
      expect(files.sharedTexts.single, shown());
    });

    testWidgets('with nothing picked there is nothing to share', (
      tester,
    ) async {
      await seed(tester, db, periodStarts: regularStarts());
      await pumpTithi(tester, db);
      goTo(tester, Routes.partner);
      await tester.pumpAndSettle();
      await tapKey(tester, 'partner_nextPeriod');
      await tapKey(tester, 'partner_phase');
      await scrollTo(tester, find.byKey(const Key('partnerNothing')));
      expect(find.byKey(const Key('partnerQr')), findsNothing);
      expect(find.byKey(const Key('partnerSend')), findsNothing);
    });

    testWidgets('a failing share sheet is reported', (tester) async {
      await seed(tester, db, periodStarts: regularStarts());
      await pumpTithi(tester, db, files: FakeFileGateway(fail: true));
      goTo(tester, Routes.partner);
      await tester.pumpAndSettle();
      await tapKey(tester, 'partnerSend');
      expect(find.text(l10n.exportFailed), findsOneWidget);
    });
  });
}
