import 'dart:math' as math;
import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart' show Color;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/theme/tithi_tokens.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/data_export/domain/doctor_report.dart';
import 'package:tithi/features/insights/domain/pattern_detector.dart';
import 'package:tithi/features/insights/domain/pms_analyzer.dart';
import 'package:tithi/features/ml/presentation/ml_cards.dart' show anomalyText;
import 'package:tithi/features/weight/domain/weight.dart';

/// The fonts embedded in the PDF. Without them the built-in Helvetica is
/// used, which only covers Western European text (tests use it because its
/// text stays readable in the raw file).
class ReportFonts {
  const ReportFonts({
    required this.base,
    required this.bold,
    this.fallback = const [],
  });

  final pw.Font base;
  final pw.Font bold;

  /// For characters the base font lacks, e.g. Devanagari in notes.
  final List<pw.Font> fallback;
}

/// Draws a [DoctorReport] as an A4 PDF. Long histories flow onto as many
/// pages as needed; table headers repeat on every page.
class PdfReportRenderer {
  PdfReportRenderer({required this.l10n, this.fonts, this.compress = true})
    : _date = DateFormat.yMMMd(l10n.localeName),
      _decimal = NumberFormat('0.#', l10n.localeName);

  final AppLocalizations l10n;
  final ReportFonts? fonts;

  /// Off in tests, so the text can be found in the file.
  final bool compress;

  final DateFormat _date;
  final NumberFormat _decimal;

  static const String mimeType = 'application/pdf';
  static final _accent = _pdf(TithiTokens.reportAccent);
  static final _onAccent = _pdf(TithiTokens.reportOnAccent);
  static final _shade = _pdf(TithiTokens.reportShade);
  static final _muted = _pdf(TithiTokens.reportMuted);

  static PdfColor _pdf(Color c) => PdfColor.fromInt(c.toARGB32());
  static const _maxNoteLength = 600;

  /// e.g. `tithi-report-2026-12-16.pdf`.
  static String fileName(LocalDate day) => 'tithi-report-$day.pdf';

  Future<Uint8List> render(DoctorReport report, {String? patientName}) {
    final f = fonts;
    final doc = pw.Document(
      compress: compress,
      title: l10n.pdfTitle,
      creator: 'Tithi',
      theme: f == null
          ? pw.ThemeData.base()
          : pw.ThemeData.withFont(
              base: f.base,
              bold: f.bold,
              fontFallback: f.fallback,
            ),
    );
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(40, 40, 40, 36),
        footer: (context) => pw.Container(
          alignment: pw.Alignment.centerRight,
          margin: const pw.EdgeInsets.only(top: 8),
          child: pw.Text(
            l10n.pdfFooter(context.pageNumber, context.pagesCount),
            style: pw.TextStyle(fontSize: 8, color: _muted),
          ),
        ),
        build: (context) => [
          ..._header(report, patientName),
          ..._glance(report),
          ..._cycles(report),
          ..._bleeding(report),
          ..._symptoms(report),
          ..._pain(report),
          ..._pms(report),
          ..._unusual(report),
          ..._medications(report),
          if (report.includeWeight) ..._weight(report),
          if (report.includeNotes) ..._notes(report),
          pw.SizedBox(height: 16),
          pw.Text(
            l10n.pdfDisclaimer,
            style: pw.TextStyle(fontSize: 9, color: _muted),
          ),
        ],
      ),
    );
    return doc.save();
  }

  String _d(LocalDate d) => _date.format(d.toDateTimeUtc());

  String _n(num v) => _decimal.format(v);

  List<pw.Widget> _header(DoctorReport r, String? name) => [
    pw.Text(
      l10n.pdfTitle,
      style: pw.TextStyle(
        fontSize: 20,
        fontWeight: pw.FontWeight.bold,
        color: _accent,
      ),
    ),
    pw.SizedBox(height: 6),
    if (name != null && name.trim().isNotEmpty)
      pw.Text(
        l10n.pdfName(name.trim()),
        style: const pw.TextStyle(fontSize: 11),
      ),
    pw.Text(
      l10n.pdfCovers(_d(r.from), _d(r.to)),
      style: const pw.TextStyle(fontSize: 11),
    ),
    pw.Text(
      l10n.pdfPrepared(_d(r.preparedOn)),
      style: pw.TextStyle(fontSize: 9, color: _muted),
    ),
    pw.SizedBox(height: 4),
    pw.Text(l10n.pdfSource, style: pw.TextStyle(fontSize: 9, color: _muted)),
  ];

  pw.Widget _heading(String text) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 16, bottom: 6),
    child: pw.Text(
      text,
      style: pw.TextStyle(
        fontSize: 13,
        fontWeight: pw.FontWeight.bold,
        color: _accent,
      ),
    ),
  );

  pw.Widget _para(String text) =>
      pw.Text(text, style: const pw.TextStyle(fontSize: 10, lineSpacing: 2));

  pw.Widget _table({
    required List<String> headers,
    required List<List<String>> rows,
    Map<int, pw.TableColumnWidth>? widths,
    Set<int> numeric = const {},
  }) => pw.TableHelper.fromTextArray(
    headers: headers,
    data: rows,
    columnWidths: widths,
    headerStyle: pw.TextStyle(
      fontSize: 9,
      fontWeight: pw.FontWeight.bold,
      color: _onAccent,
    ),
    headerDecoration: pw.BoxDecoration(color: _accent),
    headerAlignment: pw.Alignment.centerLeft,
    cellStyle: const pw.TextStyle(fontSize: 9),
    cellAlignment: pw.Alignment.topLeft,
    cellAlignments: {for (final i in numeric) i: pw.Alignment.topRight},
    headerAlignments: {for (final i in numeric) i: pw.Alignment.centerRight},
    oddRowDecoration: pw.BoxDecoration(color: _shade),
    border: null,
    cellPadding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 3),
  );

  List<pw.Widget> _glance(DoctorReport r) {
    final irregular = r.irregularity;
    final variation = irregular.variationDays;
    final sd = r.cycleStdDev;
    final cycleValue = r.medianCycle == null
        ? l10n.pdfNotEnough
        : r.cyclesUsed == 1
        ? l10n.pdfCycleOne(r.shortestCycle!)
        : l10n.pdfCycleValue(
            _n(r.medianCycle!),
            r.shortestCycle!,
            r.longestCycle!,
            r.cyclesUsed,
          );
    final variationValue = variation == null
        ? l10n.pdfNotEnough
        : [
            irregular.irregular
                ? l10n.pdfIrregular(variation)
                : l10n.pdfRegular(variation),
            if (sd != null) l10n.pdfStdDev(_n(sd)),
          ].join('; ');
    final next = r.nextPeriod;
    final conditions = r.settings.conditionModes;
    final rows = [
      [l10n.pdfPeriodsStarted, '${r.cycles.length}'],
      [l10n.pdfLoggedDays, '${r.loggedDays}'],
      [l10n.pdfTypicalCycle, cycleValue],
      [l10n.pdfVariation, variationValue],
      [
        l10n.pdfTypicalPeriod,
        r.medianPeriod == null
            ? l10n.pdfNotEnough
            : l10n.pdfDays(_n(r.medianPeriod!)),
      ],
      if (next != null)
        [
          l10n.pdfNextPeriod,
          l10n.pdfDateRange(_d(next.range.start), _d(next.range.end)),
        ],
      [l10n.pdfMode, l10n.lifeStage(r.settings.lifeStage)],
      [
        l10n.pdfConditions,
        conditions.isEmpty
            ? l10n.pdfNone
            : [for (final c in conditions) l10n.condition(c)].join(', '),
      ],
    ];
    return [
      _heading(l10n.pdfGlance),
      pw.Table(
        columnWidths: const {
          0: pw.FlexColumnWidth(2),
          1: pw.FlexColumnWidth(3),
        },
        children: [
          for (final (i, row) in rows.indexed)
            pw.TableRow(
              decoration: i.isOdd ? pw.BoxDecoration(color: _shade) : null,
              children: [
                pw.Padding(
                  padding: const pw.EdgeInsets.all(4),
                  child: pw.Text(
                    row[0],
                    style: const pw.TextStyle(
                      fontSize: 9,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.Padding(
                  padding: const pw.EdgeInsets.all(4),
                  child: pw.Text(
                    row[1],
                    style: const pw.TextStyle(fontSize: 9),
                  ),
                ),
              ],
            ),
        ],
      ),
    ];
  }

  String _exclusion(ExclusionReason reason) => switch (reason) {
    ExclusionReason.userExcluded => l10n.pdfExUser,
    ExclusionReason.lifeStagePause => l10n.pdfExPause,
    ExclusionReason.likelyMissedLog => l10n.pdfExMissed,
    ExclusionReason.implausiblyShort => l10n.pdfExShort,
  };

  List<pw.Widget> _cycles(DoctorReport r) {
    if (r.cycles.isEmpty) {
      return [_heading(l10n.pdfCycles), _para(l10n.pdfNoCycles)];
    }
    return [
      _heading(l10n.pdfCycles),
      _table(
        headers: [
          l10n.pdfColStart,
          l10n.pdfColPeriod,
          l10n.pdfColCycle,
          l10n.pdfColNotes,
        ],
        widths: const {
          0: pw.FlexColumnWidth(2),
          1: pw.FlexColumnWidth(1.2),
          2: pw.FlexColumnWidth(1.2),
          3: pw.FlexColumnWidth(4),
        },
        numeric: const {1, 2},
        rows: [
          for (final c in r.cycles)
            [
              _d(c.start),
              '${c.periodDays}',
              c.cycleDays == null ? l10n.pdfCurrent : '${c.cycleDays}',
              [
                if (c.excludedBecause != null) _exclusion(c.excludedBecause!),
                if (c.isShort) l10n.pdfShort,
                if (c.isLong) l10n.pdfLong,
                if (c.note != null) _clip(c.note!),
              ].join('. '),
            ],
        ],
      ),
    ];
  }

  List<pw.Widget> _bleeding(DoctorReport r) {
    if (r.heavyDaysPerPeriod == null && r.mostProductsInADay == null) {
      return const [];
    }
    return [
      _heading(l10n.pdfBleeding),
      if (r.heavyDaysPerPeriod != null)
        _para('${l10n.pdfHeavyDays}: ${_n(r.heavyDaysPerPeriod!)}'),
      if (r.mostProductsInADay != null)
        _para('${l10n.pdfMostProducts}: ${r.mostProductsInADay}'),
    ];
  }

  List<pw.Widget> _symptoms(DoctorReport r) {
    if (r.symptoms.isEmpty) {
      return [_heading(l10n.pdfSymptoms), _para(l10n.pdfNoSymptoms)];
    }
    return [
      _heading(l10n.pdfSymptoms),
      _table(
        headers: [
          l10n.pdfColSymptom,
          l10n.pdfColDays,
          l10n.pdfColSeverity,
          l10n.pdfColBefore,
        ],
        widths: const {
          0: pw.FlexColumnWidth(3),
          1: pw.FlexColumnWidth(1),
          2: pw.FlexColumnWidth(2),
          3: pw.FlexColumnWidth(2),
        },
        numeric: const {1, 2, 3},
        rows: [
          for (final s in r.symptoms)
            [
              l10n.symptom(s.type),
              '${s.days}',
              _n(s.meanSeverity),
              s.premenstrualShare == null
                  ? '-'
                  : '${(s.premenstrualShare! * 100).round()}%',
            ],
        ],
      ),
    ];
  }

  List<pw.Widget> _pain(DoctorReport r) {
    if (r.pain.isEmpty) return [_heading(l10n.pdfPain), _para(l10n.pdfNoPain)];
    return [
      _heading(l10n.pdfPain),
      _table(
        headers: [
          l10n.pdfColArea,
          l10n.pdfColDays,
          l10n.pdfColHighest,
          l10n.pdfColAverage,
        ],
        numeric: const {1, 2, 3},
        rows: [
          for (final p in r.pain)
            [l10n.region(p.region), '${p.days}', '${p.highest}', _n(p.mean)],
        ],
      ),
    ];
  }

  List<pw.Widget> _pms(DoctorReport r) {
    final pms = r.pms;
    final summary = switch (pms.pattern) {
      PmsPattern.notEnoughData => l10n.pdfPmsNotEnough,
      PmsPattern.none => l10n.pdfPmsNone(
        pms.cyclesSymptomatic,
        pms.cyclesAnalyzed,
      ),
      PmsPattern.pms => l10n.pdfPmsFound(
        pms.cyclesSymptomatic,
        pms.cyclesAnalyzed,
      ),
      PmsPattern.pmddLike => l10n.pdfPmdd(
        pms.cyclesSymptomatic,
        pms.cyclesAnalyzed,
      ),
    };
    final names = <String>[];
    for (final code in pms.topSymptoms) {
      final match = r.symptoms.where((s) => s.type.code == code).firstOrNull;
      if (match != null) names.add(l10n.symptom(match.type));
    }
    return [
      _heading(l10n.pdfPms),
      _para(summary),
      if (pms.pattern != PmsPattern.notEnoughData && names.isNotEmpty)
        _para(l10n.pdfPmsTop(names.join(', '))),
    ];
  }

  List<pw.Widget> _unusual(DoctorReport r) {
    final lines = switch (r.anomalies) {
      NeedsMoreData(:final have, :final need) => [
        l10n.pdfUnusualNeedsMore(need, have),
      ],
      Ready(:final value) when value.isEmpty => [l10n.pdfUnusualNone],
      Ready(:final value) => [for (final a in value) anomalyText(l10n, a)],
    };
    return [_heading(l10n.pdfUnusual), for (final l in lines) _para(l)];
  }

  List<pw.Widget> _medications(DoctorReport r) {
    if (r.medications.isEmpty) {
      return [_heading(l10n.pdfMedications), _para(l10n.pdfNoMedications)];
    }
    return [
      _heading(l10n.pdfMedications),
      _table(
        headers: [
          l10n.pdfColName,
          l10n.pdfColType,
          l10n.pdfColTaken,
          l10n.pdfColSkipped,
          l10n.pdfColLate,
        ],
        widths: const {
          0: pw.FlexColumnWidth(3),
          1: pw.FlexColumnWidth(2),
          2: pw.FlexColumnWidth(1),
          3: pw.FlexColumnWidth(1),
          4: pw.FlexColumnWidth(1),
        },
        numeric: const {2, 3, 4},
        rows: [
          for (final m in r.medications)
            [
              m.medication.name,
              l10n.medicationKind(m.medication.kind),
              '${m.taken}',
              '${m.skipped}',
              '${m.late}',
            ],
        ],
      ),
    ];
  }

  List<pw.Widget> _weight(DoctorReport r) {
    final unit = r.settings.weightUnit;
    String w(double kg) =>
        '${WeightUnits.rounded(kg, unit).toStringAsFixed(1)} '
        '${l10n.weightUnit(unit)}';
    if (r.weights.isEmpty) {
      return [_heading(l10n.pdfWeight), _para(l10n.pdfWeightNone)];
    }
    final kgs = [for (final e in r.weights) e.kg];
    final change =
        WeightUnits.rounded(r.weights.last.kg, unit) -
        WeightUnits.rounded(r.weights.first.kg, unit);
    final sign = change > 0 ? '+' : (change < 0 ? '-' : '');
    return [
      _heading(l10n.pdfWeight),
      _para(
        l10n.pdfWeightSummary(
          r.weights.length,
          w(kgs.reduce(math.min)),
          w(kgs.reduce(math.max)),
        ),
      ),
      if (r.weights.length >= 2)
        _para(
          l10n.pdfWeightChange(
            '$sign${change.abs().toStringAsFixed(1)} ${l10n.weightUnit(unit)}',
          ),
        ),
      pw.SizedBox(height: 6),
      _table(
        headers: [l10n.pdfColDate, l10n.pdfColWeight],
        widths: const {0: pw.FlexColumnWidth(2), 1: pw.FlexColumnWidth(1)},
        numeric: const {1},
        rows: [
          for (final e in r.weights) [_d(e.date), w(e.kg)],
        ],
      ),
    ];
  }

  List<pw.Widget> _notes(DoctorReport r) {
    if (r.notes.isEmpty) return const [];
    return [
      _heading(l10n.pdfNotes),
      _table(
        headers: [l10n.pdfColDate, l10n.pdfColNote],
        widths: const {0: pw.FlexColumnWidth(1), 1: pw.FlexColumnWidth(4)},
        rows: [
          for (final n in r.notes) [_d(n.date), _clip(n.text)],
        ],
      ),
    ];
  }

  /// Very long notes are shortened so a single table row never needs more
  /// than a page.
  static String _clip(String text) => text.length <= _maxNoteLength
      ? text
      : '${text.substring(0, _maxNoteLength)}…';
}
