import 'package:meta/meta.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/period_editor.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/data_import/domain/csv_reader.dart';
import 'package:tithi/features/data_import/domain/date_formats.dart';

/// How the file is laid out.
enum ImportLayout {
  /// One row per period: a start date and (optionally) an end date.
  periods,

  /// One row per day: a date, and a flow and/or a "period" yes/no column.
  /// Consecutive period days become one period. Tithi's own export.
  days,
}

/// Which column holds what (indexes into [CsvTable.header]).
@immutable
class ColumnMapping {
  const ColumnMapping({
    required this.layout,
    required this.date,
    this.end,
    this.flow,
    this.periodMarker,
  });

  final ImportLayout layout;

  /// The start date ([ImportLayout.periods]) or the day ([ImportLayout.days]).
  final int date;

  /// End date, [ImportLayout.periods] only.
  final int? end;

  /// Flow level, [ImportLayout.days] only.
  final int? flow;

  /// "yes" on period days, [ImportLayout.days] only.
  final int? periodMarker;

  /// A days layout needs a flow or a period column to find period days.
  bool get complete =>
      layout == ImportLayout.periods || flow != null || periodMarker != null;

  /// The columns read as dates.
  List<int> get dateColumns => [date, if (layout == ImportLayout.periods) ?end];

  @override
  bool operator ==(Object other) =>
      other is ColumnMapping &&
      other.layout == layout &&
      other.date == date &&
      other.end == end &&
      other.flow == flow &&
      other.periodMarker == periodMarker;

  @override
  int get hashCode => Object.hash(layout, date, end, flow, periodMarker);
}

/// Why a row (or a period made from rows) was not imported.
enum SkipReason {
  /// The date cell is empty.
  noDate,

  /// The date isn't a real date in the chosen format.
  badDate,

  /// The end is before the start.
  endBeforeStart,

  /// After today.
  future,

  /// The same period appears twice in the file.
  duplicateInFile,

  /// Shares days with an earlier row of the file.
  overlapsInFile,

  /// Tithi already has this period.
  alreadyInTithi,

  /// Shares days with a period already in Tithi: never overwritten.
  overlapsTithi,
}

@immutable
class SkippedRow {
  const SkippedRow(this.line, this.reason);

  /// 1-based line in the file.
  final int line;
  final SkipReason reason;

  @override
  bool operator ==(Object other) =>
      other is SkippedRow && other.line == line && other.reason == reason;

  @override
  int get hashCode => Object.hash(line, reason);

  @override
  String toString() => 'SkippedRow($line, ${reason.name})';
}

/// Everything an import will do, shown to the user before anything is
/// saved. Nothing already in Tithi is ever changed.
@immutable
class ImportPlan {
  const ImportPlan({
    required this.periods,
    required this.flows,
    required this.skipped,
    this.flowDaysKept = 0,
    this.unknownFlow = 0,
    this.estimatedEnd,
  });

  /// New periods, oldest first.
  final List<Cycle> periods;

  /// Flow for days with nothing logged yet.
  final Map<LocalDate, FlowLevel> flows;

  final List<SkippedRow> skipped;

  /// Days whose flow was not imported because something is already logged
  /// there (the user's own entry is kept).
  final int flowDaysKept;

  /// Rows whose flow value wasn't recognised (the row itself was used).
  final int unknownFlow;

  /// The newest period had no end date and began too long ago to still be
  /// going: it was given the user's typical length, starting here. Shown
  /// in the preview.
  final LocalDate? estimatedEnd;

  bool get isEmpty => periods.isEmpty && flows.isEmpty;
}

/// Turns a table and a mapping into an [ImportPlan]. Pure, so every rule is
/// unit-tested: dates, duplicates, overlaps, malformed rows.
abstract final class ImportPlanner {
  /// Words that mean "this is a period day" in a yes/no column.
  static const _yes = {'yes', 'y', 'true', '1', 'x', 'period', 'bleeding'};

  static FlowLevel? flowOf(String value) {
    final v = value.trim().toLowerCase().replaceAll(RegExp(r'[\s_-]'), '');
    return switch (v) {
      'none' || 'no' || '0' => FlowLevel.none,
      'spotting' || 'spot' => FlowLevel.spotting,
      'light' || 'low' || '1' => FlowLevel.light,
      'medium' || 'moderate' || 'normal' || '2' => FlowLevel.medium,
      'heavy' || 'high' || '3' => FlowLevel.heavy,
      'veryheavy' || 'superheavy' || '4' => FlowLevel.veryHeavy,
      _ => null,
    };
  }

  static ImportPlan plan(
    CsvTable table,
    ColumnMapping mapping,
    DateLayout layout, {
    required List<Cycle> existing,
    required Set<LocalDate> loggedDays,
    required LocalDate today,
    required int typicalPeriodLength,
  }) {
    final skipped = <SkippedRow>[];
    final candidates = <({Cycle period, int line})>[];
    final flows = <LocalDate, FlowLevel>{};
    var unknownFlow = 0;

    // A column outside the row reads as empty, never as an error.
    String cell(List<String> row, int? column) =>
        column == null || column < 0 || column >= row.length ? '' : row[column];

    LocalDate? read(String cell, int line) {
      if (cell.trim().isEmpty) {
        skipped.add(SkippedRow(line, SkipReason.noDate));
        return null;
      }
      final d = DateFormats.parse(cell, layout);
      if (d == null) skipped.add(SkippedRow(line, SkipReason.badDate));
      return d;
    }

    switch (mapping.layout) {
      case ImportLayout.periods:
        for (final (i, row) in table.rows.indexed) {
          final line = table.lineNumbers[i];
          final start = read(cell(row, mapping.date), line);
          if (start == null) continue;
          LocalDate? end;
          final endCell = cell(row, mapping.end);
          if (endCell.trim().isNotEmpty) {
            end = DateFormats.parse(endCell, layout);
            if (end == null) {
              skipped.add(SkippedRow(line, SkipReason.badDate));
              continue;
            }
          }
          if (end != null && end.isBefore(start)) {
            skipped.add(SkippedRow(line, SkipReason.endBeforeStart));
            continue;
          }
          if (start.isAfter(today) || (end != null && end.isAfter(today))) {
            skipped.add(SkippedRow(line, SkipReason.future));
            continue;
          }
          candidates.add((
            period: Cycle(startDate: start, periodEndDate: end),
            line: line,
          ));
        }
      case ImportLayout.days:
        final days = <LocalDate, int>{};
        for (final (i, row) in table.rows.indexed) {
          final line = table.lineNumbers[i];
          final date = read(cell(row, mapping.date), line);
          if (date == null) continue;
          if (date.isAfter(today)) {
            skipped.add(SkippedRow(line, SkipReason.future));
            continue;
          }
          FlowLevel? flow;
          final flowCell = cell(row, mapping.flow);
          if (flowCell.trim().isNotEmpty) {
            flow = flowOf(flowCell);
            if (flow == null) unknownFlow++;
          }
          final marked = _yes.contains(
            cell(row, mapping.periodMarker).trim().toLowerCase(),
          );
          final bleeding =
              flow != null &&
              flow != FlowLevel.none &&
              flow != FlowLevel.spotting;
          if (flow != null) flows[date] = flow;
          if (marked || bleeding) days.putIfAbsent(date, () => line);
        }
        final sorted = days.keys.toList()..sort();
        for (var i = 0; i < sorted.length;) {
          var j = i;
          while (j + 1 < sorted.length &&
              sorted[j].daysUntil(sorted[j + 1]) == 1) {
            j++;
          }
          candidates.add((
            period: Cycle(startDate: sorted[i], periodEndDate: sorted[j]),
            line: days[sorted[i]]!,
          ));
          i = j + 1;
        }
    }

    // Within the file: an exact repeat, or a row sharing days with an
    // earlier one, is skipped (oldest kept).
    candidates.sort((a, b) {
      final byStart = a.period.startDate.compareTo(b.period.startDate);
      return byStart != 0 ? byStart : a.line.compareTo(b.line);
    });
    final kept = <({Cycle period, int line})>[];
    for (final c in candidates) {
      final previous = kept.isEmpty ? null : kept.last;
      if (previous != null) {
        final p = previous.period;
        if (p.startDate == c.period.startDate &&
            p.periodEndDate == c.period.periodEndDate) {
          skipped.add(SkippedRow(c.line, SkipReason.duplicateInFile));
          continue;
        }
        final pEnd = p.periodEndDate ?? p.startDate;
        if (!c.period.startDate.isAfter(pEnd)) {
          skipped.add(SkippedRow(c.line, SkipReason.overlapsInFile));
          continue;
        }
      }
      kept.add(c);
    }

    // Against Tithi: never overwrite. The same start (and end, when both
    // know it) is a duplicate; any shared day is an overlap.
    final latestExisting = _latest(existing);
    final periods = <Cycle>[];
    for (final c in kept) {
      final period = c.period;
      final end = period.periodEndDate ?? period.startDate;
      SkipReason? reason;
      for (final e in existing) {
        final (s, eEnd) = PeriodEditor.span(
          e,
          today: today,
          isLatest: e == latestExisting,
        );
        final same =
            e.startDate == period.startDate &&
            (e.periodEndDate == null ||
                period.periodEndDate == null ||
                e.periodEndDate == period.periodEndDate);
        if (same) {
          reason = SkipReason.alreadyInTithi;
          break;
        }
        if (!period.startDate.isAfter(eEnd) && !end.isBefore(s)) {
          reason = SkipReason.overlapsTithi;
        }
      }
      if (reason != null) {
        skipped.add(SkippedRow(c.line, reason));
        continue;
      }
      periods.add(period);
    }

    // The newest period with no end date would count as still going. If it
    // began longer ago than any period lasts, give it the typical length
    // instead, and say so in the preview.
    LocalDate? estimatedEnd;
    if (periods.isNotEmpty) {
      final newest = periods.last;
      final newerExists =
          latestExisting != null &&
          !latestExisting.startDate.isBefore(newest.startDate);
      if (newest.periodEndDate == null &&
          !newerExists &&
          newest.startDate.daysUntil(today) >= PeriodEditor.longPeriodDays) {
        final end = newest.startDate.addDays(typicalPeriodLength - 1);
        periods[periods.length - 1] = Cycle(
          startDate: newest.startDate,
          periodEndDate: end,
        );
        estimatedEnd = newest.startDate;
      }
    }

    // Flow only for days with nothing logged; the user's entries win.
    var flowDaysKept = 0;
    final newFlows = <LocalDate, FlowLevel>{};
    for (final MapEntry(key: day, value: flow) in flows.entries) {
      if (loggedDays.contains(day)) {
        flowDaysKept++;
      } else {
        newFlows[day] = flow;
      }
    }

    skipped.sort((a, b) => a.line.compareTo(b.line));
    return ImportPlan(
      periods: periods,
      flows: newFlows,
      skipped: skipped,
      flowDaysKept: flowDaysKept,
      unknownFlow: unknownFlow,
      estimatedEnd: estimatedEnd,
    );
  }

  static Cycle? _latest(List<Cycle> cycles) {
    Cycle? latest;
    for (final c in cycles) {
      if (latest == null || c.startDate.isAfter(latest.startDate)) latest = c;
    }
    return latest;
  }
}

/// Column guesses from header names, only to pre-fill the mapping screen
/// (the user checks every choice), plus the one preset Tithi can verify:
/// its own CSV export.
abstract final class ColumnGuess {
  /// The header of Tithi's own export (see CsvExporter.columns).
  static bool isTithiExport(List<String> header) {
    final h = header.map((c) => c.toLowerCase()).toSet();
    return h.containsAll({'date', 'period', 'period_start', 'flow'});
  }

  static ColumnMapping? guess(List<String> header) {
    final h = [for (final c in header) c.toLowerCase().trim()];
    int? find(bool Function(String) test) {
      for (final (i, c) in h.indexed) {
        if (test(c)) return i;
      }
      return null;
    }

    if (isTithiExport(header)) {
      return ColumnMapping(
        layout: ImportLayout.days,
        date: h.indexOf('date'),
        flow: h.indexOf('flow'),
        periodMarker: h.indexOf('period'),
      );
    }
    final start = find((c) => c.contains('start'));
    if (start != null) {
      return ColumnMapping(
        layout: ImportLayout.periods,
        date: start,
        end: find((c) => c.contains('end') || c.contains('finish')),
      );
    }
    final date = find((c) => c.contains('date') || c == 'day');
    if (date != null) {
      final flow = find((c) => c.contains('flow') || c.contains('bleed'));
      final marker = find((c) => c == 'period' || c.contains('menstruat'));
      if (flow != null || marker != null) {
        return ColumnMapping(
          layout: ImportLayout.days,
          date: date,
          flow: flow,
          periodMarker: marker,
        );
      }
      return ColumnMapping(layout: ImportLayout.periods, date: date);
    }
    return null;
  }
}
