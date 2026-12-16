import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/conditions/domain/mode_advisor.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/daily_log/domain/pain.dart';
import 'package:tithi/features/home/domain/greeting.dart';
import 'package:tithi/features/medications/domain/medication.dart';
import 'package:tithi/features/medications/domain/medication_schedule.dart';
import 'package:tithi/features/planner/domain/plan_event.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';
import 'package:tithi/features/tracking/domain/product.dart';
import 'package:tithi/features/tracking/domain/symptom.dart';
import 'package:tithi/features/weight/domain/weight.dart';
import 'package:tithi/l10n/gen/app_localizations.dart';

export 'package:tithi/l10n/gen/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  String get _locale => Localizations.localeOf(this).toLanguageTag();

  /// "Dec 15"
  String shortDate(LocalDate d) =>
      DateFormat.MMMd(_locale).format(d.toDateTimeUtc());

  /// "Wed, Dec 16"
  String weekdayDate(LocalDate d) =>
      DateFormat.MMMEd(_locale).format(d.toDateTimeUtc());

  /// "Monday, December 15"
  String longDate(LocalDate d) =>
      DateFormat.MMMMEEEEd(_locale).format(d.toDateTimeUtc());

  /// "Tuesday, December 15, 2026": used where the year matters.
  String fullDate(LocalDate d) =>
      DateFormat.yMMMMEEEEd(_locale).format(d.toDateTimeUtc());

  /// "Dec 15, 2026"
  String shortYearDate(LocalDate d) =>
      DateFormat.yMMMd(_locale).format(d.toDateTimeUtc());

  /// "December 2026"
  String monthYear(LocalDate d) =>
      DateFormat.yMMMM(_locale).format(d.toDateTimeUtc());

  /// "62.4 kg", in [unit], to one decimal.
  String weight(double kg, WeightUnit unit) =>
      '${NumberFormat('0.0', _locale).format(WeightUnits.fromKg(kg, unit))} '
      '${l10n.weightUnit(unit)}';

  /// "+0.4 kg", "−1.2 lb" or "0.0 kg": a change, signed.
  String weightChange(double kg, WeightUnit unit) {
    final value = WeightUnits.rounded(kg, unit);
    final number = NumberFormat('0.0', _locale).format(value.abs());
    final sign = value > 0 ? '+' : (value < 0 ? '\u2212' : '');
    return '$sign$number ${l10n.weightUnit(unit)}';
  }

  /// Narrow weekday names starting Monday: M T W T F S S.
  List<String> get weekdayInitials {
    final monday = LocalDate(2024, 1, 1); // a Monday
    return [
      for (var i = 0; i < 7; i++)
        DateFormat.E(_locale).format(monday.addDays(i).toDateTimeUtc()),
    ];
  }
}

/// User-facing names for domain values. Kept here so domain code never
/// contains display text.
extension Labels on AppLocalizations {
  /// "Good evening" or "Good evening, Asha". [name] is shown as typed.
  String greeting(DayPart part, String? name) {
    final hello = switch (part) {
      DayPart.morning => greetingMorning,
      DayPart.afternoon => greetingAfternoon,
      DayPart.evening => greetingEvening,
      DayPart.night => greetingNight,
    };
    return name == null ? hello : greetingWithName(hello, name);
  }

  String palette(ThemeChoice p) => switch (p) {
    ThemeChoice.dustyRose => paletteDustyRose,
    ThemeChoice.plum => palettePlum,
    ThemeChoice.lavender => paletteLavender,
  };

  String weightUnit(WeightUnit u) => switch (u) {
    WeightUnit.kg => unitKg,
    WeightUnit.lb => unitLb,
  };

  String phase(CyclePhase p) => switch (p) {
    CyclePhase.menstrual => phaseMenstrual,
    CyclePhase.follicular => phaseFollicular,
    CyclePhase.ovulatory => phaseOvulatory,
    CyclePhase.luteal => phaseLuteal,
  };

  String confidence(Confidence c) => switch (c) {
    Confidence.low => confidenceLow,
    Confidence.medium => confidenceMedium,
    Confidence.high => confidenceHigh,
  };

  String flow(FlowLevel f) => switch (f) {
    FlowLevel.none => flowNone,
    FlowLevel.spotting => flowSpotting,
    FlowLevel.light => flowLight,
    FlowLevel.medium => flowMedium,
    FlowLevel.heavy => flowHeavy,
    FlowLevel.veryHeavy => flowVeryHeavy,
  };

  String lifeStage(LifeStage s) => switch (s) {
    LifeStage.track => lifeStageTrack,
    LifeStage.tryingToConceive => lifeStageTryingToConceive,
    LifeStage.pregnancy => lifeStagePregnancy,
    LifeStage.postpartum => lifeStagePostpartum,
    LifeStage.perimenopause => lifeStagePerimenopause,
    LifeStage.menopause => lifeStageMenopause,
  };

  String mood(int value) =>
      [mood1, mood2, mood3, mood4, mood5][value.clamp(1, 5) - 1];

  String energy(int value) =>
      [energy1, energy2, energy3, energy4, energy5][value.clamp(1, 5) - 1];

  /// Built-in symptoms are translated by code; custom ones show their label.
  String symptom(SymptomType t) {
    if (t.isCustom) return t.label ?? t.code;
    return switch (t.code) {
      'cramps' => symptom_cramps,
      'headache' => symptom_headache,
      'back_pain' => symptom_back_pain,
      'breast_tenderness' => symptom_breast_tenderness,
      'joint_pain' => symptom_joint_pain,
      'bloating' => symptom_bloating,
      'nausea' => symptom_nausea,
      'constipation' => symptom_constipation,
      'diarrhea' => symptom_diarrhea,
      'cravings' => symptom_cravings,
      'acne' => symptom_acne,
      'oily_skin' => symptom_oily_skin,
      'dry_skin' => symptom_dry_skin,
      'fatigue' => symptom_fatigue,
      'dizziness' => symptom_dizziness,
      'hot_flashes' => symptom_hot_flashes,
      'night_sweats' => symptom_night_sweats,
      'insomnia' => symptom_insomnia,
      'irritability' => symptom_irritability,
      'anxiety' => symptom_anxiety,
      'low_mood' => symptom_low_mood,
      'mood_swings' => symptom_mood_swings,
      'overwhelmed' => symptom_overwhelmed,
      'poor_concentration' => symptom_poor_concentration,
      'pelvic_pain' => symptom_pelvic_pain,
      'painful_sex' => symptom_painful_sex,
      'painful_bowel_movements' => symptom_painful_bowel_movements,
      'clots' => symptom_clots,
      'vaginal_dryness' => symptom_vaginal_dryness,
      'excess_hair_growth' => symptom_excess_hair_growth,
      'hair_thinning' => symptom_hair_thinning,
      _ => t.label ?? t.code,
    };
  }

  String symptomCategory(SymptomCategory c) => switch (c) {
    SymptomCategory.pain => categoryPain,
    SymptomCategory.digestion => categoryDigestion,
    SymptomCategory.skin => categorySkin,
    SymptomCategory.body => categoryBody,
    SymptomCategory.mood => categoryMood,
    SymptomCategory.other => categoryOther,
  };

  String severity(SymptomSeverity s) => switch (s) {
    SymptomSeverity.mild => symptomSeverityMild,
    SymptomSeverity.moderate => symptomSeverityModerate,
    SymptomSeverity.severe => symptomSeveritySevere,
  };

  /// 1 (very low) to 5 (very high), for stress and sex drive.
  String level(int value) =>
      [level1, level2, level3, level4, level5][value.clamp(1, 5) - 1];

  String sleepQuality(int value) => [
    sleepQuality1,
    sleepQuality2,
    sleepQuality3,
    sleepQuality4,
    sleepQuality5,
  ][value.clamp(1, 5) - 1];

  String discharge(DischargeType d) => switch (d) {
    DischargeType.none => dischargeNone,
    DischargeType.dry => dischargeDry,
    DischargeType.sticky => dischargeSticky,
    DischargeType.creamy => dischargeCreamy,
    DischargeType.watery => dischargeWatery,
    DischargeType.eggWhite => dischargeEggWhite,
    DischargeType.unusual => dischargeUnusual,
  };

  String ovulationTest(OvulationTestResult r) => switch (r) {
    OvulationTestResult.negative => ovulationNegative,
    OvulationTestResult.positive => ovulationPositive,
    OvulationTestResult.peak => ovulationPeak,
  };

  String product(PeriodProduct p) => switch (p) {
    PeriodProduct.pad => productPad,
    PeriodProduct.tampon => productTampon,
    PeriodProduct.cup => productCup,
    PeriodProduct.disc => productDisc,
    PeriodProduct.periodUnderwear => productPeriodUnderwear,
    PeriodProduct.liner => productLiner,
  };

  String condition(ConditionMode c) => switch (c) {
    ConditionMode.pcos => conditionPcos,
    ConditionMode.endometriosis => conditionEndometriosis,
    ConditionMode.fibroids => conditionFibroids,
    ConditionMode.perimenopause => conditionPerimenopause,
    ConditionMode.menopause => conditionMenopause,
  };

  String medicationKind(MedicationKind k) => switch (k) {
    MedicationKind.pill => medKindPill,
    MedicationKind.patch => medKindPatch,
    MedicationKind.ring => medKindRing,
    MedicationKind.injection => medKindInjection,
    MedicationKind.supplement => medKindSupplement,
    MedicationKind.other => medKindOther,
  };

  String schedule(MedicationSchedule s) => switch (s) {
    DailySchedule() => scheduleDaily,
    CyclicSchedule(:final activeDays, :final breakDays) => scheduleCyclic(
      activeDays,
      breakDays,
    ),
    EveryNDaysSchedule(:final intervalDays) => scheduleEveryNDays(intervalDays),
    AsNeededSchedule() => scheduleAsNeeded,
  };

  /// The text of a Today note.
  String notice(ModeNotice n) {
    final v = n.value ?? 0;
    return switch (n.kind) {
      NoticeKind.longPeriod => noticeLongPeriod(v),
      NoticeKind.veryHeavyDays => noticeVeryHeavyDays(v),
      NoticeKind.manyProducts => noticeManyProducts(v),
      NoticeKind.severePain => noticeSeverePain(v),
      NoticeKind.cyclesShort => noticeCyclesShort(v),
      NoticeKind.cyclesLong => noticeCyclesLong(v),
      NoticeKind.cyclesVary => noticeCyclesVary(v),
      NoticeKind.noPeriod => noticeNoPeriod(v),
      NoticeKind.menopauseMilestone => noticeMenopauseMilestone(v),
      NoticeKind.bleedingInPregnancy => noticeBleedingInPregnancy,
      NoticeKind.bleedingAfterMenopause => noticeBleedingAfterMenopause,
      NoticeKind.ttcCheckIn => noticeTtcCheckIn(v),
    };
  }

  String region(BodyRegion r) => switch (r) {
    BodyRegion.head => region_head,
    BodyRegion.chest => region_chest,
    BodyRegion.upperAbdomen => region_upperAbdomen,
    BodyRegion.lowerAbdomenLeft => region_lowerAbdomenLeft,
    BodyRegion.lowerAbdomenCenter => region_lowerAbdomenCenter,
    BodyRegion.lowerAbdomenRight => region_lowerAbdomenRight,
    BodyRegion.pelvis => region_pelvis,
    BodyRegion.thighs => region_thighs,
    BodyRegion.upperBack => region_upperBack,
    BodyRegion.lowerBack => region_lowerBack,
    BodyRegion.buttocks => region_buttocks,
    BodyRegion.legs => region_legs,
  };

  /// Tips for a phase, in the order Move, Nourish, Focus, Social.
  List<(String category, String tip)> tips(CyclePhase p) => switch (p) {
    CyclePhase.menstrual => [
      (tipCategoryMove, tipMenstrualMove),
      (tipCategoryNourish, tipMenstrualNourish),
      (tipCategoryFocus, tipMenstrualFocus),
      (tipCategorySocial, tipMenstrualSocial),
    ],
    CyclePhase.follicular => [
      (tipCategoryMove, tipFollicularMove),
      (tipCategoryNourish, tipFollicularNourish),
      (tipCategoryFocus, tipFollicularFocus),
      (tipCategorySocial, tipFollicularSocial),
    ],
    CyclePhase.ovulatory => [
      (tipCategoryMove, tipOvulatoryMove),
      (tipCategoryNourish, tipOvulatoryNourish),
      (tipCategoryFocus, tipOvulatoryFocus),
      (tipCategorySocial, tipOvulatorySocial),
    ],
    CyclePhase.luteal => [
      (tipCategoryMove, tipLutealMove),
      (tipCategoryNourish, tipLutealNourish),
      (tipCategoryFocus, tipLutealFocus),
      (tipCategorySocial, tipLutealSocial),
    ],
  };

  String planCategory(PlanCategory c) => switch (c) {
    PlanCategory.workout => planCategoryWorkout,
    PlanCategory.work => planCategoryWork,
    PlanCategory.social => planCategorySocial,
    PlanCategory.selfCare => planCategorySelfCare,
    PlanCategory.travel => planCategoryTravel,
    PlanCategory.other => planCategoryOther,
  };

  /// Why the suggested days suit [c] (general guidance).
  String planWhy(PlanCategory c) => switch (c) {
    PlanCategory.workout => planWhyWorkout,
    PlanCategory.work => planWhyWork,
    PlanCategory.social => planWhySocial,
    PlanCategory.selfCare => planWhySelfCare,
    PlanCategory.travel => planWhyTravel,
    PlanCategory.other => '',
  };
}

/// Localizations outside the widget tree (notifications, the home-screen
/// widget): the chosen language, else the device's, else English.
AppLocalizations appLocalizationsFor(String? code) {
  final locale = code == null
      ? WidgetsBinding.instance.platformDispatcher.locale
      : Locale(code);
  return lookupAppLocalizations(
    AppLocalizations.delegate.isSupported(locale)
        ? Locale(locale.languageCode)
        : const Locale('en'),
  );
}
