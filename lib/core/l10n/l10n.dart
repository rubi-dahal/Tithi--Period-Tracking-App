import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/daily_log/domain/pain.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';
import 'package:tithi/features/tracking/domain/symptom.dart';
import 'package:tithi/l10n/gen/app_localizations.dart';

export 'package:tithi/l10n/gen/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  String get _locale => Localizations.localeOf(this).toLanguageTag();

  /// "Dec 15"
  String shortDate(LocalDate d) =>
      DateFormat.MMMd(_locale).format(d.toDateTimeUtc());

  /// "Monday, December 15"
  String longDate(LocalDate d) =>
      DateFormat.MMMMEEEEd(_locale).format(d.toDateTimeUtc());

  /// "December 2026"
  String monthYear(LocalDate d) =>
      DateFormat.yMMMM(_locale).format(d.toDateTimeUtc());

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
      _ => t.label ?? t.code,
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
}
