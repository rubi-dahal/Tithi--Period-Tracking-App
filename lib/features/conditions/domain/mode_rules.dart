import 'dart:math' as math;

import 'package:meta/meta.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

/// The limits Tithi uses to decide when something is worth a gentle note.
/// They change with the user's life stage and condition modes, so a 50-day
/// cycle is "worth mentioning" for most people but expected with PCOS.
///
/// These are tracking thresholds, not medical criteria: every note they
/// produce says it is not a diagnosis.
@immutable
class ModeRules {
  const ModeRules({
    this.predictsPeriods = true,
    this.lateGraceDays = 0,
    this.typicalCycleMin = 21,
    this.typicalCycleMax = 35,
    this.longPeriodDays = 7,
    this.heavyDaysPerPeriod = 2,
    this.productsPerDay = 10,
    this.severePainDaysPerCycle = 3,
    this.noPeriodDays = 90,
    this.menopauseMilestoneDays,
    this.anyBleedingIsNotable = false,
    this.ttcCheckInDays,
    this.cycleVariationDays = 10,
  });

  /// Combines the life stage and every condition mode. When several apply,
  /// each limit takes the most careful value: the earliest note for
  /// symptoms, the most patience before calling a period late.
  factory ModeRules.forSettings(
    LifeStage stage,
    Set<ConditionMode> conditions,
  ) {
    var rules = _forStage(stage);
    for (final c in conditions) {
      rules = rules._combine(_forCondition(c));
    }
    return rules;
  }

  /// Whether next-period predictions are shown at all.
  final bool predictsPeriods;

  /// Days past the predicted range before the period counts as late.
  final int lateGraceDays;

  /// Cycles shorter or longer than this, in 2 of the last 3, get a note.
  final int typicalCycleMin;
  final int typicalCycleMax;

  /// Bleeding on more days than this in one period gets a note; null means
  /// no such note.
  final int? longPeriodDays;

  /// Very heavy days in one period that get a note; null means no such
  /// note.
  final int? heavyDaysPerPeriod;

  /// Products used in one day that get a note (soaking through quickly).
  final int productsPerDay;

  /// Days with severe pain in one cycle that get a note.
  final int severePainDaysPerCycle;

  /// Days since the last period start that get a "no period" note; null
  /// means no such note (e.g. pregnancy).
  final int? noPeriodDays;

  /// Days without a period after which a "this may be menopause" note is
  /// shown (perimenopause); null means never.
  final int? menopauseMilestoneDays;

  /// Any bleeding is worth checking with a professional (pregnancy,
  /// menopause).
  final bool anyBleedingIsNotable;

  /// Days of trying to conceive after which a check-in note is shown.
  final int? ttcCheckInDays;

  /// Difference in days between the longest and shortest of the recent
  /// cycles that gets a note; null means no such note (variation is
  /// expected, e.g. PCOS or perimenopause).
  final int? cycleVariationDays;

  /// The defaults for someone tracking with no condition modes.
  static const standard = ModeRules();

  static ModeRules _forStage(LifeStage stage) => switch (stage) {
    LifeStage.track => standard,
    // Twelve months of trying is the usual point to talk to a doctor
    // (six if 35 or over, which the app does not ask).
    LifeStage.tryingToConceive => const ModeRules(ttcCheckInDays: 365),
    LifeStage.pregnancy => const ModeRules(
      predictsPeriods: false,
      noPeriodDays: null,
      anyBleedingIsNotable: true,
    ),
    // Bleeding after birth (lochia) is expected for weeks, and periods
    // return at very different times, so there are no notes about period
    // length or gaps. Soaking through products quickly still gets one.
    LifeStage.postpartum => const ModeRules(
      predictsPeriods: false,
      noPeriodDays: null,
      longPeriodDays: null,
      heavyDaysPerPeriod: null,
    ),
    LifeStage.perimenopause => _perimenopause,
    LifeStage.menopause => _menopause,
  };

  static ModeRules _forCondition(ConditionMode c) => switch (c) {
    // Long and irregular cycles are expected; long gaps still matter.
    ConditionMode.pcos => const ModeRules(
      lateGraceDays: 14,
      typicalCycleMax: 60,
      cycleVariationDays: null,
    ),
    // Pain is the main signal, so it is flagged sooner.
    ConditionMode.endometriosis => const ModeRules(severePainDaysPerCycle: 2),
    // Heavy and long bleeding are the main signals.
    ConditionMode.fibroids => const ModeRules(
      heavyDaysPerPeriod: 1,
      productsPerDay: 8,
    ),
    ConditionMode.perimenopause => _perimenopause,
    ConditionMode.menopause => _menopause,
  };

  static const _perimenopause = ModeRules(
    lateGraceDays: 21,
    typicalCycleMin: 18,
    typicalCycleMax: 60,
    noPeriodDays: null,
    menopauseMilestoneDays: 365,
    cycleVariationDays: null,
  );

  static const _menopause = ModeRules(
    predictsPeriods: false,
    noPeriodDays: null,
    anyBleedingIsNotable: true,
  );

  ModeRules _combine(ModeRules o) => ModeRules(
    predictsPeriods: predictsPeriods && o.predictsPeriods,
    lateGraceDays: math.max(lateGraceDays, o.lateGraceDays),
    typicalCycleMin: math.min(typicalCycleMin, o.typicalCycleMin),
    typicalCycleMax: math.max(typicalCycleMax, o.typicalCycleMax),
    longPeriodDays: _minOrNull(longPeriodDays, o.longPeriodDays),
    heavyDaysPerPeriod: _minOrNull(heavyDaysPerPeriod, o.heavyDaysPerPeriod),
    productsPerDay: math.min(productsPerDay, o.productsPerDay),
    severePainDaysPerCycle: math.min(
      severePainDaysPerCycle,
      o.severePainDaysPerCycle,
    ),
    noPeriodDays: _minOrNull(noPeriodDays, o.noPeriodDays),
    menopauseMilestoneDays: menopauseMilestoneDays ?? o.menopauseMilestoneDays,
    anyBleedingIsNotable: anyBleedingIsNotable || o.anyBleedingIsNotable,
    ttcCheckInDays: ttcCheckInDays ?? o.ttcCheckInDays,
    cycleVariationDays: _minOrNull(cycleVariationDays, o.cycleVariationDays),
  );

  /// A null limit means "no note", and switching a note off wins: e.g. in
  /// pregnancy there is never a "no period" note, whatever the conditions,
  /// and postpartum bleeding is never called a long period.
  static int? _minOrNull(int? a, int? b) =>
      a == null || b == null ? null : math.min(a, b);

  @override
  bool operator ==(Object other) =>
      other is ModeRules &&
      other.predictsPeriods == predictsPeriods &&
      other.lateGraceDays == lateGraceDays &&
      other.typicalCycleMin == typicalCycleMin &&
      other.typicalCycleMax == typicalCycleMax &&
      other.longPeriodDays == longPeriodDays &&
      other.heavyDaysPerPeriod == heavyDaysPerPeriod &&
      other.productsPerDay == productsPerDay &&
      other.severePainDaysPerCycle == severePainDaysPerCycle &&
      other.noPeriodDays == noPeriodDays &&
      other.menopauseMilestoneDays == menopauseMilestoneDays &&
      other.anyBleedingIsNotable == anyBleedingIsNotable &&
      other.ttcCheckInDays == ttcCheckInDays &&
      other.cycleVariationDays == cycleVariationDays;

  @override
  int get hashCode => Object.hash(
    predictsPeriods,
    lateGraceDays,
    typicalCycleMin,
    typicalCycleMax,
    longPeriodDays,
    heavyDaysPerPeriod,
    productsPerDay,
    severePainDaysPerCycle,
    noPeriodDays,
    menopauseMilestoneDays,
    anyBleedingIsNotable,
    ttcCheckInDays,
    cycleVariationDays,
  );
}
