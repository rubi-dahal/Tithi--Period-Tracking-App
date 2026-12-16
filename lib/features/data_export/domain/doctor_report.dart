import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/cycle_engine.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/cycle_engine/domain/stats.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/daily_log/domain/pain.dart';
import 'package:tithi/features/data_export/domain/export_data.dart';
import 'package:tithi/features/insights/domain/pattern_detector.dart';
import 'package:tithi/features/insights/domain/pms_analyzer.dart';
import 'package:tithi/features/medications/domain/medication.dart';
import 'package:tithi/features/ml/domain/anomaly_detector.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';
import 'package:tithi/features/tracking/domain/symptom.dart';
import 'package:tithi/features/weight/domain/weight.dart';

/// How much history the report covers.
enum ReportRange {
  months3(90),
  months6(182),
  year(365),
  all(null);

  const ReportRange(this.days);

  /// Null for everything logged.
  final int? days;
}

/// One row of the cycle history table.
class ReportCycleRow {
  const ReportCycleRow({
    required this.start,
    required this.periodDays,
    required this.cycleDays,
    required this.excludedBecause,
    required this.note,
  });

  final LocalDate start;
  final int periodDays;

  /// Null for the cycle still going on.
  final int? cycleDays;
  final ExclusionReason? excludedBecause;

  /// The user's own note, only when notes are included.
  final String? note;

  bool get isShort =>
      cycleDays != null && cycleDays! < CycleEngine.shortCycleDays;
  bool get isLong =>
      cycleDays != null && cycleDays! > CycleEngine.longCycleDays;
}

class ReportSymptomRow {
  const ReportSymptomRow({
    required this.type,
    required this.days,
    required this.meanSeverity,
    required this.premenstrualShare,
  });

  final SymptomType type;
  final int days;

  /// 1 (mild) to 3 (severe).
  final double meanSeverity;

  /// Share of the logged days that fell in the 7 days before a period
  /// (0 to 1), or null when no period followed any of them.
  final double? premenstrualShare;
}

class ReportPainRow {
  const ReportPainRow({
    required this.region,
    required this.days,
    required this.highest,
    required this.mean,
  });

  final BodyRegion region;
  final int days;
  final int highest;
  final double mean;
}

class ReportMedicationRow {
  const ReportMedicationRow({
    required this.medication,
    required this.taken,
    required this.skipped,
    required this.late,
  });

  final Medication medication;
  final int taken;
  final int skipped;
  final int late;
}

class ReportNote {
  const ReportNote(this.date, this.text);

  final LocalDate date;
  final String text;
}

/// Everything the doctor report shows, worked out from the logs. Holds no
/// display text, so it can be tested on its own and drawn in any language.
class DoctorReport {
  const DoctorReport({
    required this.from,
    required this.to,
    required this.preparedOn,
    required this.settings,
    required this.cycles,
    required this.cyclesUsed,
    required this.medianCycle,
    required this.shortestCycle,
    required this.longestCycle,
    required this.cycleStdDev,
    required this.medianPeriod,
    required this.irregularity,
    required this.nextPeriod,
    required this.symptoms,
    required this.pain,
    required this.loggedDays,
    required this.heavyDaysPerPeriod,
    required this.mostProductsInADay,
    required this.pms,
    required this.anomalies,
    required this.medications,
    required this.notes,
    required this.includeNotes,
    this.weights = const [],
    this.includeWeight = false,
  });

  /// The 7 days before a period start count as "before a period".
  static const int premenstrualDays = 7;

  final LocalDate from;
  final LocalDate to;
  final LocalDate preparedOn;
  final AppSettings settings;

  /// Cycles that start in the range, oldest first.
  final List<ReportCycleRow> cycles;

  /// Finished cycles in the range used for the averages.
  final int cyclesUsed;
  final double? medianCycle;
  final int? shortestCycle;
  final int? longestCycle;
  final double? cycleStdDev;
  final double? medianPeriod;
  final IrregularityReport irregularity;
  final PeriodPrediction? nextPeriod;

  /// Most-logged first.
  final List<ReportSymptomRow> symptoms;

  /// Most days first.
  final List<ReportPainRow> pain;

  /// Days with a day log in the range.
  final int loggedDays;

  /// Mean heavy or very heavy days per period with flow logged, or null.
  final double? heavyDaysPerPeriod;

  /// The most period products used in one day, or null when none logged.
  final int? mostProductsInADay;
  final PmsReport pms;
  final InsightResult<List<Anomaly>> anomalies;
  final List<ReportMedicationRow> medications;

  /// Day notes, oldest first; empty unless included.
  final List<ReportNote> notes;
  final bool includeNotes;

  /// Weights in the range, oldest first; empty unless included.
  final List<WeightEntry> weights;
  final bool includeWeight;

  bool get hasAnyData => cycles.isNotEmpty || loggedDays > 0;

  /// Works out the report for [data]. [snapshot] is today's cycle picture,
  /// for the samples (with the engine's exclusions) and the next period.
  static DoctorReport build(
    ExportData data, {
    required CycleSnapshot snapshot,
    required LocalDate preparedOn,
    required bool includeNotes,
    bool includeWeight = false,
  }) {
    final excluded = {
      for (final s in snapshot.samples) s.start: s.excludedBecause,
    };
    final rows = [
      for (final c in data.cyclesInRange)
        ReportCycleRow(
          start: c.startDate,
          periodDays: data.periodOf(c).lengthInDays,
          cycleDays: data.cycleLength(c),
          excludedBecause:
              excluded[c.startDate] ??
              (c.excludeFromStats ? ExclusionReason.userExcluded : null),
          note: includeNotes ? c.note : null,
        ),
    ];
    final used = [
      for (final r in rows)
        if (r.cycleDays != null && r.excludedBecause == null) r.cycleDays!,
    ];
    final periods = [
      for (final c in data.cyclesInRange)
        if (c.periodEndDate != null) c.periodLength!,
    ];

    final inRangeSamples = [
      for (final s in snapshot.samples)
        if (s.start.isWithin(data.from, data.to)) s,
    ];

    return DoctorReport(
      from: data.from,
      to: data.to,
      preparedOn: preparedOn,
      settings: data.settings,
      cycles: rows,
      cyclesUsed: used.length,
      medianCycle: used.isEmpty ? null : Stats.median(used),
      shortestCycle: used.isEmpty ? null : used.reduce(_min),
      longestCycle: used.isEmpty ? null : used.reduce(_max),
      cycleStdDev: Stats.sampleStdDev(used),
      medianPeriod: periods.isEmpty ? null : Stats.median(periods),
      irregularity: snapshot.irregularity,
      nextPeriod: snapshot.nextPeriod,
      symptoms: _symptoms(data),
      pain: _pain(data.painLogs),
      loggedDays: data.dayLogs.length,
      heavyDaysPerPeriod: _heavyDays(data),
      mostProductsInADay: _mostProducts(data),
      pms: PmsAnalyzer.analyze(
        cycles: data.cycles,
        dayLogs: data.dayLogs,
        symptomLogs: data.symptomLogs,
        symptomTypes: data.symptomTypes,
      ),
      anomalies: AnomalyDetector.detect(
        samples: inRangeSamples,
        cycles: data.cycles,
        dayLogs: data.dayLogs,
      ),
      medications: _medications(data),
      notes: includeNotes ? _notes(data) : const [],
      includeNotes: includeNotes,
      weights: includeWeight ? data.weights : const [],
      includeWeight: includeWeight,
    );
  }

  static List<ReportSymptomRow> _symptoms(ExportData data) {
    final starts = [for (final c in data.cycles) c.startDate];
    final byType = <int, List<SymptomLog>>{};
    for (final s in data.symptomLogs) {
      (byType[s.symptomTypeId] ??= []).add(s);
    }
    final rows = <ReportSymptomRow>[];
    for (final MapEntry(key: id, value: logs) in byType.entries) {
      final type = data.typeOf(id);
      if (type == null) continue;
      var followed = 0;
      var before = 0;
      for (final log in logs) {
        final next = starts.where((s) => s.isAfter(log.date)).firstOrNull;
        if (next == null) continue;
        followed++;
        if (log.date.daysUntil(next) <= premenstrualDays) before++;
      }
      rows.add(
        ReportSymptomRow(
          type: type,
          days: logs.length,
          meanSeverity: Stats.mean([for (final l in logs) l.severity.value]),
          premenstrualShare: followed == 0 ? null : before / followed,
        ),
      );
    }
    return rows..sort((a, b) {
      final byDays = b.days.compareTo(a.days);
      return byDays != 0
          ? byDays
          : a.type.sortOrder.compareTo(b.type.sortOrder);
    });
  }

  static List<ReportPainRow> _pain(List<PainLog> logs) {
    final byRegion = <BodyRegion, List<int>>{};
    for (final p in logs) {
      (byRegion[p.region] ??= []).add(p.intensity);
    }
    return [
      for (final MapEntry(key: region, value: values) in byRegion.entries)
        ReportPainRow(
          region: region,
          days: values.length,
          highest: values.reduce(_max),
          mean: Stats.mean(values),
        ),
    ]..sort((a, b) {
      final byDays = b.days.compareTo(a.days);
      return byDays != 0 ? byDays : a.region.index.compareTo(b.region.index);
    });
  }

  static double? _heavyDays(ExportData data) {
    final logs = {for (final l in data.dayLogs) l.date: l};
    final counts = <int>[];
    for (final c in data.cyclesInRange) {
      final range = data.periodOf(c);
      var logged = false;
      var heavy = 0;
      for (var d = range.start; !d.isAfter(range.end); d = d.addDays(1)) {
        final flow = logs[d]?.flow;
        if (flow == null) continue;
        logged = true;
        if (flow == FlowLevel.heavy || flow == FlowLevel.veryHeavy) heavy++;
      }
      if (logged) counts.add(heavy);
    }
    return counts.isEmpty ? null : Stats.mean(counts);
  }

  static int? _mostProducts(ExportData data) {
    final perDay = <LocalDate, int>{};
    for (final p in data.productLogs) {
      perDay[p.date] = (perDay[p.date] ?? 0) + p.count;
    }
    return perDay.isEmpty ? null : perDay.values.reduce(_max);
  }

  static List<ReportMedicationRow> _medications(ExportData data) {
    final rows = <ReportMedicationRow>[];
    for (final m in data.medications) {
      final doses = data.doses.where((d) => d.medicationId == m.id).toList();
      final takenNow = m.active && !m.startDate.isAfter(data.to);
      if (doses.isEmpty && !takenNow) continue;
      int count(DoseStatus s) => doses.where((d) => d.status == s).length;
      rows.add(
        ReportMedicationRow(
          medication: m,
          taken: count(DoseStatus.taken),
          skipped: count(DoseStatus.skipped),
          late: count(DoseStatus.late),
        ),
      );
    }
    return rows;
  }

  /// Day notes; period notes are shown in the cycle table instead.
  static List<ReportNote> _notes(ExportData data) => [
    for (final l in data.dayLogs)
      if (l.notes != null && l.notes!.trim().isNotEmpty)
        ReportNote(l.date, l.notes!.trim()),
  ];

  static int _min(int a, int b) => a < b ? a : b;
  static int _max(int a, int b) => a > b ? a : b;
}
