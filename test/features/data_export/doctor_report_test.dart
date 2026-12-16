import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/data/drift_cycle_repository.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/cycle_engine/domain/stats.dart';
import 'package:tithi/features/data_export/data/pdf_report_renderer.dart';
import 'package:tithi/features/data_export/domain/doctor_report.dart';
import 'package:tithi/features/data_export/domain/export_data.dart';
import 'package:tithi/features/insights/domain/pattern_detector.dart';
import 'package:tithi/features/medications/domain/medication.dart';

import '../../helpers/rich_history.dart';
import '../../helpers/test_database.dart';
import 'export_data_helpers.dart';

final today = LocalDate(2026, 12, 16);
final en = lookupAppLocalizations(const Locale('en'));

Future<(ExportData, DoctorReport)> reportFor(
  AppDatabase db, {
  int days = 400,
  bool notes = false,
  bool weight = false,
}) async {
  final data = await loaderFor(db, today).load(today.addDays(-days), today);
  final report = DoctorReport.build(
    data,
    snapshot: snapshotFor(data),
    preparedOn: today,
    includeNotes: notes,
    includeWeight: weight,
  );
  return (data, report);
}

/// The words drawn in an uncompressed PDF that uses the built-in font, in
/// drawing order, joined by spaces. The pdf package draws one word per
/// `[(word)]TJ`.
String pdfText(List<int> pdf) => [
  for (final m in RegExp(
    r'\[\(((?:\\.|[^\\)])*)\)\]TJ',
  ).allMatches(latin1.decode(pdf)))
    m.group(1)!.replaceAllMapped(RegExp(r'\\(.)'), (e) => e.group(1)!),
].join(' ');

/// Pages in an uncompressed PDF.
int pageCount(List<int> pdf) =>
    RegExp(r'/Type\s*/Page\b(?!s)').allMatches(latin1.decode(pdf)).length;

final dates = DateFormatShort();

class DateFormatShort {
  /// The report's date style, e.g. "Dec 16, 2026".
  String call(LocalDate d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[d.month - 1]} ${d.day}, ${d.year}';
  }
}

void main() {
  setUpAll(() => initializeDateFormatting('en'));

  group('the report figures', () {
    late AppDatabase db;
    late ExportData data;
    late DoctorReport report;

    setUpAll(() async {
      db = newTestDatabase();
      await seedRichHistory(db, today: today, cycles: 10);
      (data, report) = await reportFor(db, notes: true);
    });
    tearDownAll(() => closeTestDatabase(db));

    test('one row per period started in the range', () {
      expect(report.cycles, hasLength(data.cyclesInRange.length));
      expect(report.cycles.last.cycleDays, isNull);
      expect(
        [for (final c in report.cycles) c.start],
        [for (final c in data.cyclesInRange) c.startDate],
      );
    });

    test('the cycle the user excluded is flagged and left out', () {
      final excluded = report.cycles.where((c) => c.excludedBecause != null);
      expect(excluded, isNotEmpty);
      expect(excluded.first.excludedBecause, ExclusionReason.userExcluded);
      final used = [
        for (final c in report.cycles)
          if (c.cycleDays != null && c.excludedBecause == null) c.cycleDays!,
      ];
      expect(report.cyclesUsed, used.length);
      expect(report.medianCycle, Stats.median(used));
      expect(report.shortestCycle, used.reduce((a, b) => a < b ? a : b));
      expect(report.longestCycle, used.reduce((a, b) => a > b ? a : b));
    });

    test('symptoms are counted, most logged first', () {
      final cramps = report.symptoms.first;
      expect(cramps.type.code, 'cramps');
      expect(
        cramps.days,
        data.symptomLogs.where((s) => s.symptomTypeId == cramps.type.id).length,
      );
      expect(cramps.meanSeverity, inInclusiveRange(1, 3));
      // Logged on the last 3 days of every cycle and the first 3 of each.
      expect(cramps.premenstrualShare, closeTo(0.5, 0.15));
      final custom = report.symptoms.firstWhere((s) => s.type.isCustom);
      expect(custom.premenstrualShare, 1);
    });

    test('pain, bleeding and medications are summed up', () {
      expect(report.pain.single.days, data.painLogs.length);
      expect(report.pain.single.highest, lessThanOrEqualTo(8));
      expect(report.heavyDaysPerPeriod, isNotNull);
      expect(report.mostProductsInADay, inInclusiveRange(2, 4));
      final med = report.medications.single;
      expect(med.taken + med.skipped + med.late, data.doses.length);
      expect(med.medication.kind, MedicationKind.supplement);
    });

    test('notes are only included when asked for', () async {
      expect(report.notes, isNotEmpty);
      expect(report.notes.first.text, 'Tired, skipped gym; "rough" day');
      expect(
        report.cycles.map((c) => c.note),
        contains('Ill with flu; stopped the pill'),
      );
      final (_, without) = await reportFor(db);
      expect(without.notes, isEmpty);
      expect(without.cycles.every((c) => c.note == null), isTrue);
    });

    test(
      'weights are only included when asked for, and only the range',
      () async {
        expect(data.weights, isNotEmpty);
        expect(report.includeWeight, isFalse);
        expect(report.weights, isEmpty);
        final (_, withWeight) = await reportFor(db, weight: true);
        expect(withWeight.includeWeight, isTrue);
        expect(withWeight.weights, hasLength(41));
        final (_, shortRange) = await reportFor(db, days: 30, weight: true);
        expect(shortRange.weights, hasLength(11));
        expect(
          shortRange.weights.every(
            (w) => w.date.isWithin(today.addDays(-30), today),
          ),
          isTrue,
        );
      },
    );

    test('the PMS check and unusual changes run on the range', () {
      expect(report.pms.cyclesAnalyzed, greaterThanOrEqualTo(0));
      expect(report.anomalies, isA<InsightResult<Object?>>());
    });
  });

  test('an empty history has no data', () async {
    final db = newTestDatabase();
    addTearDown(() => closeTestDatabase(db));
    await db.seedDefaults();
    final (_, report) = await reportFor(db);
    expect(report.hasAnyData, isFalse);
    expect(report.medianCycle, isNull);
    expect(report.heavyDaysPerPeriod, isNull);
    expect(report.mostProductsInADay, isNull);
    // Still renders, with "nothing logged" lines instead of tables.
    final pdf = await PdfReportRenderer(
      l10n: en,
      compress: false,
    ).render(report);
    final text = pdfText(pdf);
    expect(text, contains(en.pdfNoCycles));
    expect(text, contains(en.pdfNoSymptoms));
    expect(text, contains(en.pdfNoMedications));
  });

  group('PDF', () {
    test('the weight section appears only when included', () async {
      final db = newTestDatabase();
      addTearDown(() => closeTestDatabase(db));
      await seedRichHistory(db, today: today, cycles: 6);
      final (_, without) = await reportFor(db, days: 30);
      final plain = pdfText(
        await PdfReportRenderer(l10n: en, compress: false).render(without),
      );
      expect(plain, isNot(contains(en.pdfColWeight)));
      final (_, withWeight) = await reportFor(db, days: 30, weight: true);
      final text = pdfText(
        await PdfReportRenderer(l10n: en, compress: false).render(withWeight),
      );
      expect(text, contains(en.pdfColWeight));
      // In the user's unit (pounds in the seeded history).
      expect(text, contains(' lb'));
      expect(text, contains(dates(withWeight.weights.last.date)));
      expect(text, isNot(contains('BMI')));
    });

    test('a 12-year history renders on many pages with every cycle', () async {
      final db = newTestDatabase();
      addTearDown(() => closeTestDatabase(db));
      await seedRichHistory(db, today: today, cycles: 150);
      final (data, report) = await reportFor(db, days: 365 * 13, notes: true);
      expect(report.cycles, hasLength(151));
      final watch = Stopwatch()..start();
      final pdf = await PdfReportRenderer(
        l10n: en,
        compress: false,
      ).render(report, patientName: 'Asha K.');
      watch.stop();
      expect(latin1.decode(pdf.sublist(0, 5)), '%PDF-');
      final text = pdfText(pdf);
      final pages = pageCount(pdf);
      expect(pages, greaterThan(5));
      // Every period start is in the table, and the footer counts pages.
      for (final c in data.cyclesInRange) {
        expect(text, contains(dates(c.startDate)), reason: '${c.startDate}');
      }
      expect(text, contains(en.pdfFooter(pages, pages)));
      expect(text, contains(en.pdfName('Asha K.')));
      // The cycle table header repeats on the pages it continues onto.
      expect(
        RegExp(RegExp.escape(en.pdfColStart)).allMatches(text).length,
        greaterThan(1),
      );
      expect(watch.elapsed, lessThan(const Duration(seconds: 20)));
    }, timeout: const Timeout(Duration(minutes: 3)));

    test('renders with the app fonts, Devanagari notes included', () async {
      final db = newTestDatabase();
      addTearDown(() => closeTestDatabase(db));
      await seedRichHistory(db, today: today, cycles: 8);
      await DriftCycleRepository(db)
          .add(Cycle(startDate: today.addDays(-300), note: 'पेट दुख्यो, थकान'));
      final (_, report) = await reportFor(db, notes: true);
      pw.Font font(String file) => pw.Font.ttf(
        File('assets/fonts/$file').readAsBytesSync().buffer.asByteData(),
      );
      final fonts = ReportFonts(
        base: font('Inter-Variable.ttf'),
        bold: font('Inter-Variable.ttf'),
        fallback: [font('NotoSansDevanagari-Variable.ttf')],
      );
      final pdf = await PdfReportRenderer(
        l10n: en,
        fonts: fonts,
      ).render(report);
      expect(latin1.decode(pdf.sublist(0, 5)), '%PDF-');
      expect(pdf.length, greaterThan(20000));
    });

    test('a very long note is shortened to fit a page', () async {
      final db = newTestDatabase();
      addTearDown(() => closeTestDatabase(db));
      await db.seedDefaults();
      await DriftCycleRepository(db).add(
        Cycle(
          startDate: today.addDays(-20),
          periodEndDate: today.addDays(-16),
          note: List.filled(400, 'word').join(' '),
        ),
      );
      final (_, report) = await reportFor(db, notes: true);
      final pdf = await PdfReportRenderer(
        l10n: en,
        compress: false,
      ).render(report);
      expect(pageCount(pdf), lessThanOrEqualTo(3));
      expect(PdfReportRenderer.fileName(today), 'tithi-report-2026-12-16.pdf');
    });
  });

  test('report ranges', () {
    expect(ReportRange.months3.days, 90);
    expect(ReportRange.all.days, isNull);
  });
}
