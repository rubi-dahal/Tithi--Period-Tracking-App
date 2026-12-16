import 'dart:convert';
import 'dart:typed_data';

import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/data_export/domain/export_data.dart';

/// One row per day with anything logged, for spreadsheets.
///
/// Column names and values are stable English codes (`cramps`, `heavy`,
/// `lowerBack`), so the file reads the same whatever the app language and
/// can be re-imported by other tools. Custom symptoms use the user's own
/// name. Numbers use a dot as the decimal mark.
class CsvExporter {
  const CsvExporter._();

  static const List<String> columns = [
    'date',
    'cycle_day',
    'period',
    'period_start',
    'flow',
    'mood_1to5',
    'energy_1to5',
    'stress_1to5',
    'libido_1to5',
    'sleep_hours',
    'sleep_quality_1to5',
    'discharge',
    'bbt_celsius',
    'ovulation_test',
    'symptoms_severity_1to3',
    'pain_1to10',
    'products',
    'medications',
    'notes',
    'period_note',
  ];

  static const String mimeType = 'text/csv';

  /// e.g. `tithi-export-2026-12-16.csv`.
  static String fileName(LocalDate day) => 'tithi-export-$day.csv';

  /// The file's bytes: UTF-8 with a byte-order mark, so spreadsheet apps
  /// show non-English notes correctly.
  static Uint8List encode(ExportData data) =>
      Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode(build(data))]);

  static String build(ExportData data) {
    final days = <LocalDate>{};
    void add(LocalDate d) {
      if (d.isWithin(data.from, data.to)) days.add(d);
    }

    final logs = {for (final l in data.dayLogs) l.date: l};
    final symptoms = <LocalDate, List<String>>{};
    for (final s in data.symptomLogs) {
      final type = data.typeOf(s.symptomTypeId);
      if (type == null) continue;
      add(s.date);
      (symptoms[s.date] ??= []).add(
        '${type.label ?? type.code}:${s.severity.value}',
      );
    }
    final pain = <LocalDate, List<String>>{};
    for (final p in data.painLogs) {
      add(p.date);
      (pain[p.date] ??= []).add('${p.region.name}:${p.intensity}');
    }
    final products = <LocalDate, List<String>>{};
    for (final p in data.productLogs) {
      add(p.date);
      (products[p.date] ??= []).add('${p.product.name}:${p.count}');
    }
    final medNames = {for (final m in data.medications) m.id: m.name};
    final doses = <LocalDate, List<String>>{};
    for (final d in data.doses) {
      final name = medNames[d.medicationId];
      if (name == null) continue;
      add(d.date);
      (doses[d.date] ??= []).add('$name:${d.status.name}');
    }
    final periodDays = <LocalDate>{};
    final starts = <LocalDate, String?>{};
    for (final c in data.cycles) {
      final range = data.periodOf(c);
      for (var d = range.start; !d.isAfter(range.end); d = d.addDays(1)) {
        periodDays.add(d);
        add(d);
      }
      starts[c.startDate] = c.note;
    }
    logs.keys.forEach(add);

    final out = StringBuffer()..write(_row(columns));
    for (final date in days.toList()..sort()) {
      final log = logs[date];
      out.write(
        _row([
          date.toIso(),
          '${data.cycleDay(date) ?? ''}',
          periodDays.contains(date) ? 'yes' : '',
          starts.containsKey(date) ? 'yes' : '',
          log?.flow?.name ?? '',
          '${log?.mood ?? ''}',
          '${log?.energy ?? ''}',
          '${log?.stress ?? ''}',
          '${log?.libido ?? ''}',
          _number(log?.sleepHours),
          '${log?.sleepQuality ?? ''}',
          log?.discharge?.name ?? '',
          _number(log?.bbtCelsius),
          log?.ovulationTest?.name ?? '',
          (symptoms[date] ?? const []).join('; '),
          (pain[date] ?? const []).join('; '),
          (products[date] ?? const []).join('; '),
          (doses[date] ?? const []).join('; '),
          log?.notes ?? '',
          starts[date] ?? '',
        ]),
      );
    }
    return out.toString();
  }

  static String _number(double? v) {
    if (v == null) return '';
    final s = v.toStringAsFixed(2);
    return s.contains('.') ? s.replaceFirst(RegExp(r'\.?0+$'), '') : s;
  }

  static String _row(List<String> fields) =>
      '${fields.map(escape).join(',')}\r\n';

  /// RFC 4180 quoting, plus a leading apostrophe on text that a spreadsheet
  /// would otherwise run as a formula (OWASP "CSV injection").
  static String escape(String field) {
    var v = field;
    if (v.isNotEmpty && '=+-@\t\r'.contains(v[0])) v = "'$v";
    if (v.contains(RegExp('[",\r\n]'))) {
      v = '"${v.replaceAll('"', '""')}"';
    }
    return v;
  }
}
