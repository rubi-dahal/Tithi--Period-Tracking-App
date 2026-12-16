import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/data_export/domain/csv_exporter.dart';
import 'package:tithi/features/data_export/domain/export_data.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';
import 'package:tithi/features/tracking/domain/symptom.dart';

import '../../helpers/rich_history.dart';
import '../../helpers/test_database.dart';
import 'export_data_helpers.dart';

final today = LocalDate(2026, 12, 16);

/// A small RFC 4180 reader, to check the file parses back.
List<List<String>> parseCsv(String text) {
  final rows = <List<String>>[];
  var row = <String>[];
  final field = StringBuffer();
  var quoted = false;
  for (var i = 0; i < text.length; i++) {
    final c = text[i];
    if (quoted) {
      if (c == '"') {
        if (i + 1 < text.length && text[i + 1] == '"') {
          field.write('"');
          i++;
        } else {
          quoted = false;
        }
      } else {
        field.write(c);
      }
    } else if (c == '"') {
      quoted = true;
    } else if (c == ',') {
      row.add(field.toString());
      field.clear();
    } else if (c == '\r' && i + 1 < text.length && text[i + 1] == '\n') {
      row.add(field.toString());
      field.clear();
      rows.add(row);
      row = <String>[];
      i++;
    } else {
      field.write(c);
    }
  }
  return rows;
}

ExportData dataWith({
  List<Cycle> cycles = const [],
  List<DayLog> logs = const [],
  LocalDate? from,
}) => ExportData(
  from: from ?? LocalDate(2026, 1, 1),
  to: today,
  settings: const AppSettings(),
  cycles: cycles,
  dayLogs: logs,
  symptomLogs: const [],
  symptomTypes: const [],
  painLogs: const [],
  productLogs: const [],
  medications: const [],
  doses: const [],
);

void main() {
  group('with a rich history', () {
    late AppDatabase db;
    late ExportData data;
    late List<List<String>> rows;

    setUpAll(() async {
      db = newTestDatabase();
      await seedRichHistory(db, today: today, cycles: 6);
      data = await loaderFor(db, today).load(today.addDays(-400), today);
      rows = parseCsv(CsvExporter.build(data));
    });
    tearDownAll(() => closeTestDatabase(db));

    test('the header is the stable column list', () {
      expect(rows.first, CsvExporter.columns);
    });

    test('every row has every column and dates are in order', () {
      final dates = <String>[];
      for (final r in rows.skip(1)) {
        expect(r, hasLength(CsvExporter.columns.length));
        dates.add(r[0]);
      }
      expect(dates, [...dates]..sort());
      expect(dates.toSet(), hasLength(dates.length));
    });

    Map<String, String> rowFor(LocalDate d) {
      final r = rows.firstWhere((r) => r[0] == d.toIso());
      return Map.fromIterables(CsvExporter.columns, r);
    }

    test('logged days carry their values', () {
      for (final log in data.dayLogs) {
        final r = rowFor(log.date);
        expect(r['mood_1to5'], '${log.mood ?? ''}');
        expect(r['flow'], log.flow?.name ?? '');
        expect(r['notes'], log.notes ?? '');
        if (log.bbtCelsius != null) {
          expect(
            double.parse(r['bbt_celsius']!),
            closeTo(log.bbtCelsius!, 1e-9),
          );
        }
        if (log.sleepHours != null) {
          expect(double.parse(r['sleep_hours']!), log.sleepHours);
        }
      }
    });

    test('periods, cycle days and notes on period starts', () {
      for (final c in data.cyclesInRange) {
        final r = rowFor(c.startDate);
        expect(r['period_start'], 'yes');
        expect(r['period'], 'yes');
        expect(r['cycle_day'], '1');
        expect(r['period_note'], c.note ?? '');
        final end = data.periodOf(c).end;
        expect(rowFor(end)['period'], 'yes');
        expect(rowFor(end)['cycle_day'], '${c.startDate.daysUntil(end) + 1}');
      }
    });

    test('symptoms, pain, products and doses are listed per day', () {
      final custom = data.symptomTypes.firstWhere((t) => t.isCustom);
      final day = data.symptomLogs
          .firstWhere((s) => s.symptomTypeId == custom.id)
          .date;
      expect(
        rowFor(day)['symptoms_severity_1to3'],
        contains('Jaw ache, "left":1'),
      );
      final pain = data.painLogs.first;
      expect(
        rowFor(pain.date)['pain_1to10'],
        contains('lowerAbdomenCenter:${pain.intensity}'),
      );
      final product = data.productLogs.first;
      expect(rowFor(product.date)['products'], 'pad:${product.count}');
      final dose = data.doses.first;
      expect(rowFor(dose.date)['medications'], 'Iron + C:${dose.status.name}');
    });

    test('the encoded file starts with a UTF-8 byte-order mark', () {
      final bytes = CsvExporter.encode(data);
      expect(bytes.sublist(0, 3), [0xEF, 0xBB, 0xBF]);
      expect(utf8.decode(bytes.sublist(3)), CsvExporter.build(data));
    });
  });

  test('escape quotes, commas, line breaks and formula starts', () {
    expect(CsvExporter.escape('plain'), 'plain');
    expect(CsvExporter.escape('a, b'), '"a, b"');
    expect(CsvExporter.escape('say "hi"'), '"say ""hi"""');
    expect(CsvExporter.escape('line\nbreak'), '"line\nbreak"');
    expect(CsvExporter.escape('=HYPERLINK("x")'), '"\'=HYPERLINK(""x"")"');
    expect(CsvExporter.escape('+1'), "'+1");
    expect(CsvExporter.escape('-2'), "'-2");
    expect(CsvExporter.escape('@SUM'), "'@SUM");
    expect(CsvExporter.escape(''), '');
  });

  test('notes that look like formulas are made harmless', () {
    final csv = CsvExporter.build(
      dataWith(
        logs: [DayLog(date: today, mood: 3, notes: '=1+2')],
      ),
    );
    expect(parseCsv(csv)[1][18], "'=1+2");
  });

  test('only days inside the range are written', () {
    final csv = CsvExporter.build(
      dataWith(
        from: today.addDays(-3),
        cycles: [
          Cycle(
            startDate: today.addDays(-40),
            periodEndDate: today.addDays(-36),
          ),
        ],
        logs: [
          DayLog(date: today.addDays(-10), mood: 2),
          DayLog(date: today.addDays(-1), mood: 4, sleepHours: 7),
        ],
      ),
    );
    final rows = parseCsv(csv);
    expect(rows, hasLength(2));
    expect(rows[1][0], today.addDays(-1).toIso());
    expect(rows[1][1], '40');
    expect(rows[1][9], '7');
  });

  test('a period still going on runs to the last day with bleeding', () {
    final start = today.addDays(-3);
    final data = dataWith(
      cycles: [Cycle(startDate: start)],
      logs: [
        DayLog(date: start, flow: FlowLevel.heavy),
        DayLog(date: start.addDays(1), flow: FlowLevel.medium),
        DayLog(date: start.addDays(2), flow: FlowLevel.none),
      ],
    );
    final range = data.periodOf(data.cycles.single);
    expect(range.end, start.addDays(1));
    final rows = parseCsv(CsvExporter.build(data));
    expect([for (final r in rows.skip(1)) r[2]], ['yes', 'yes', '']);
    expect(data.cycleLength(data.cycles.single), isNull);
    expect(data.cycleDay(start.addDays(-1)), isNull);
  });

  test('nothing logged gives only the header', () {
    expect(parseCsv(CsvExporter.build(dataWith())), [CsvExporter.columns]);
    expect(CsvExporter.fileName(today), 'tithi-export-2026-12-16.csv');
  });

  test('a symptom whose type is missing is skipped', () {
    final data = ExportData(
      from: today,
      to: today,
      settings: const AppSettings(),
      cycles: const [],
      dayLogs: const [],
      symptomLogs: [
        SymptomLog(
          date: today,
          symptomTypeId: 99,
          severity: SymptomSeverity.mild,
        ),
      ],
      symptomTypes: const [],
      painLogs: const [],
      productLogs: const [],
      medications: const [],
      doses: const [],
    );
    expect(parseCsv(CsvExporter.build(data)), hasLength(1));
  });
}
