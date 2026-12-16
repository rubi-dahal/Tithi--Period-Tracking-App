import 'dart:math' as math;

import 'package:meta/meta.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/conditions/domain/mode_rules.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/daily_log/domain/pain.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';
import 'package:tithi/features/tracking/domain/product.dart';
import 'package:tithi/features/tracking/domain/symptom.dart';

enum NoticeKind {
  longPeriod,
  veryHeavyDays,
  manyProducts,
  severePain,
  cyclesShort,
  cyclesLong,
  cyclesVary,
  noPeriod,
  menopauseMilestone,
  bleedingInPregnancy,
  bleedingAfterMenopause,
  ttcCheckIn,
}

/// A gentle note on Today. [value] is the number the text needs (days,
/// products...). Every note is shown with "This is not a diagnosis."
@immutable
class ModeNotice {
  const ModeNotice(this.kind, [this.value]);

  final NoticeKind kind;
  final int? value;

  @override
  bool operator ==(Object other) =>
      other is ModeNotice && other.kind == kind && other.value == value;

  @override
  int get hashCode => Object.hash(kind, value);

  @override
  String toString() => 'ModeNotice(${kind.name}, $value)';
}

/// Everything the advisor looks at. Logs only need to cover the last
/// [ModeAdvisor.lookbackDays] days.
@immutable
class AdvisorInput {
  const AdvisorInput({
    required this.today,
    required this.rules,
    required this.cycles,
    this.lifeStage = LifeStage.track,
    this.stageStartedOn,
    this.dayLogs = const [],
    this.symptomLogs = const [],
    this.symptomTypes = const [],
    this.painLogs = const [],
    this.productLogs = const [],
  });

  final LocalDate today;
  final ModeRules rules;
  final List<Cycle> cycles;
  final LifeStage lifeStage;
  final LocalDate? stageStartedOn;
  final List<DayLog> dayLogs;
  final List<SymptomLog> symptomLogs;
  final List<SymptomType> symptomTypes;
  final List<PainLog> painLogs;
  final List<ProductLog> productLogs;
}

/// Rule-based notes about the latest period and cycle, using the limits in
/// [ModeRules]. Pure and deterministic. It only looks at recent data, so an
/// old heavy period does not keep showing a note.
abstract final class ModeAdvisor {
  /// How far back logs need to go.
  static const int lookbackDays = 120;

  /// A period is "recent" (worth a note) if it started this many days ago
  /// or less.
  static const int recentPeriodDays = 45;

  /// Bleeding in pregnancy or after menopause is noted for this many days
  /// after it was logged.
  static const int bleedingNoticeDays = 14;

  /// Built-in symptom codes that count as pain for the severe-pain note.
  static const Set<String> painCodes = {
    'cramps',
    'pelvic_pain',
    'back_pain',
    'painful_sex',
    'painful_bowel_movements',
  };

  /// A pain map entry this strong counts as severe pain.
  static const int severePainMapIntensity = 8;

  /// How many recent cycles the variation note looks at.
  static const int variationCycles = 6;

  static List<ModeNotice> evaluate(AdvisorInput input) {
    final rules = input.rules;
    final today = input.today;
    final cycles = [...input.cycles.where((c) => !c.startDate.isAfter(today))]
      ..sort((a, b) => a.startDate.compareTo(b.startDate));
    final latest = cycles.isEmpty ? null : cycles.last;
    final notices = <ModeNotice>[];

    // Bleeding that should always be checked.
    if (rules.anyBleedingIsNotable) {
      final since = _max(
        today.addDays(-bleedingNoticeDays + 1),
        input.stageStartedOn,
      );
      final bled = input.dayLogs.any(
        (l) =>
            !l.date.isBefore(since) &&
            !l.date.isAfter(today) &&
            l.flow != null &&
            l.flow != FlowLevel.none,
      );
      if (bled) {
        notices.add(
          ModeNotice(
            input.lifeStage == LifeStage.pregnancy
                ? NoticeKind.bleedingInPregnancy
                : NoticeKind.bleedingAfterMenopause,
          ),
        );
      }
    }

    if (latest != null) {
      final recent = latest.startDate.daysUntil(today) < recentPeriodDays;

      // Long period: bleeding days from the period itself.
      final longLimit = rules.longPeriodDays;
      if (recent && longLimit != null) {
        final days = _periodDays(latest, input.dayLogs, today);
        if (days > longLimit) {
          notices.add(ModeNotice(NoticeKind.longPeriod, days));
        }
      }

      // Very heavy days in the latest period.
      final heavyLimit = rules.heavyDaysPerPeriod;
      if (recent && heavyLimit != null) {
        final end = _periodEnd(latest, input.dayLogs, today);
        final heavy = input.dayLogs
            .where(
              (l) =>
                  l.flow == FlowLevel.veryHeavy &&
                  l.date.isWithin(latest.startDate, end),
            )
            .length;
        if (heavy >= heavyLimit) {
          notices.add(ModeNotice(NoticeKind.veryHeavyDays, heavy));
        }
      }

      // Severe pain in the current cycle.
      final painDays = _severePainDays(input, from: latest.startDate);
      if (painDays >= rules.severePainDaysPerCycle) {
        notices.add(ModeNotice(NoticeKind.severePain, painDays));
      }

      // Long gaps without a period.
      final since = latest.startDate.daysUntil(today);
      final milestone = rules.menopauseMilestoneDays;
      final noPeriod = rules.noPeriodDays;
      if (milestone != null && since >= milestone) {
        notices.add(ModeNotice(NoticeKind.menopauseMilestone, since));
      } else if (noPeriod != null && since >= noPeriod) {
        notices.add(ModeNotice(NoticeKind.noPeriod, since));
      }
    }

    // Many products in one day, recently.
    final perDay = <LocalDate, int>{};
    for (final p in input.productLogs) {
      if (p.date.daysUntil(today) < recentPeriodDays &&
          !p.date.isAfter(today)) {
        perDay[p.date] = (perDay[p.date] ?? 0) + p.count;
      }
    }
    final most = perDay.values.fold(0, (a, b) => a > b ? a : b);
    if (most >= rules.productsPerDay) {
      notices.add(ModeNotice(NoticeKind.manyProducts, most));
    }

    // Cycle lengths outside the usual range in 2 of the last 3 cycles.
    if (rules.predictsPeriods && cycles.length >= 4) {
      final lengths = [
        for (var i = cycles.length - 3; i < cycles.length; i++)
          cycles[i - 1].startDate.daysUntil(cycles[i].startDate),
      ];
      final short = lengths.where((l) => l < rules.typicalCycleMin).length;
      final long = lengths.where((l) => l > rules.typicalCycleMax).length;
      if (short >= 2) {
        notices.add(ModeNotice(NoticeKind.cyclesShort, rules.typicalCycleMin));
      } else if (long >= 2) {
        notices.add(ModeNotice(NoticeKind.cyclesLong, rules.typicalCycleMax));
      } else if (_variation(cycles) case final v?
          when rules.cycleVariationDays != null &&
              v >= rules.cycleVariationDays!) {
        notices.add(ModeNotice(NoticeKind.cyclesVary, v));
      }
    }

    // Trying to conceive for a long time.
    final ttc = rules.ttcCheckInDays;
    final started = input.stageStartedOn;
    if (ttc != null &&
        input.lifeStage == LifeStage.tryingToConceive &&
        started != null &&
        started.daysUntil(today) >= ttc) {
      notices.add(
        ModeNotice(NoticeKind.ttcCheckIn, started.daysUntil(today) ~/ 30),
      );
    }

    return notices;
  }

  /// Longest minus shortest of the last [variationCycles] measured cycles,
  /// leaving out the one furthest from the median (a single unusual cycle
  /// is common and not worth a note), or null with fewer than 4. Cycles
  /// the user excluded, and gaps that are implausibly short or over 90
  /// days, are left out: those are covered by other notes.
  static int? _variation(List<Cycle> sorted) {
    final lengths = <int>[
      for (var i = 0; i < sorted.length - 1; i++)
        if (!sorted[i].excludeFromStats)
          sorted[i].startDate.daysUntil(sorted[i + 1].startDate),
    ].where((l) => l >= 10 && l <= 90).toList();
    if (lengths.length < 4) return null;
    final recent = lengths.length <= variationCycles
        ? lengths
        : lengths.sublist(lengths.length - variationCycles);
    final ordered = [...recent]..sort();
    final median = ordered[ordered.length ~/ 2];
    final outlier = recent.reduce(
      (a, b) => (b - median).abs() > (a - median).abs() ? b : a,
    );
    final kept = [...recent]..remove(outlier);
    return kept.reduce(math.max) - kept.reduce(math.min);
  }

  /// Bleeding days in [period]: its recorded span, or the logged bleeding
  /// days if it is still open.
  static int _periodDays(Cycle period, List<DayLog> logs, LocalDate today) {
    final end = _periodEnd(period, logs, today);
    return period.startDate.daysUntil(end) + 1;
  }

  static LocalDate _periodEnd(
    Cycle period,
    List<DayLog> logs,
    LocalDate today,
  ) {
    final end = period.periodEndDate;
    if (end != null) return end;
    final bleeding =
        logs
            .where(
              (l) =>
                  l.isBleeding &&
                  !l.date.isBefore(period.startDate) &&
                  !l.date.isAfter(today),
            )
            .map((l) => l.date)
            .toList()
          ..sort();
    return bleeding.isEmpty ? period.startDate : bleeding.last;
  }

  static int _severePainDays(AdvisorInput input, {required LocalDate from}) {
    final painIds = {
      for (final t in input.symptomTypes)
        if (painCodes.contains(t.code)) t.id,
    };
    final days = <LocalDate>{
      for (final s in input.symptomLogs)
        if (painIds.contains(s.symptomTypeId) &&
            s.severity == SymptomSeverity.severe &&
            !s.date.isBefore(from) &&
            !s.date.isAfter(input.today))
          s.date,
      for (final p in input.painLogs)
        if (p.intensity >= severePainMapIntensity &&
            !p.date.isBefore(from) &&
            !p.date.isAfter(input.today))
          p.date,
    };
    return days.length;
  }

  static LocalDate _max(LocalDate a, LocalDate? b) =>
      b == null || a.isAfter(b) ? a : b;
}
