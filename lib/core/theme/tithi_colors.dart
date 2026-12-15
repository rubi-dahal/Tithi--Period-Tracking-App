import 'package:material_ui/material_ui.dart';

/// The "Dusk" palette. Every text/background pair used here was checked to
/// meet WCAG AA (4.5:1 or more); see docs/PHASE_0_PLAN.md.
abstract final class TithiColors {
  // Light
  static const cream = Color(0xFFFBF6EE);
  static const duskIndigo = Color(0xFF2E2A5C);
  static const lavender = Color(0xFFDED7F5);
  static const rose = Color(0xFFA3475F);
  static const ink = Color(0xFF1F1B3A);
  static const inkSoft = Color(0xFF5A5470);

  // Dark
  static const night = Color(0xFF14132B);
  static const nightSurface = Color(0xFF1E1C3B);
  static const lavenderLight = Color(0xFFC9BFF5);
  static const roseLight = Color(0xFFEFA3B5);
  static const creamText = Color(0xFFF3EDE2);
  static const creamTextSoft = Color(0xFFB9B3CC);
}

/// Colors of the four cycle phases (each paired with a moon phase).
@immutable
class PhaseColors extends ThemeExtension<PhaseColors> {
  const PhaseColors({
    required this.menstrual,
    required this.follicular,
    required this.ovulatory,
    required this.luteal,
  });

  static const light = PhaseColors(
    menstrual: Color(0xFFA3475F),
    follicular: Color(0xFF5B4FB0),
    ovulatory: Color(0xFF8A6414),
    luteal: Color(0xFF3F5A82),
  );

  static const dark = PhaseColors(
    menstrual: Color(0xFFEFA3B5),
    follicular: Color(0xFFB3A8F0),
    ovulatory: Color(0xFFE8C27A),
    luteal: Color(0xFF9FB6DB),
  );

  final Color menstrual;
  final Color follicular;
  final Color ovulatory;
  final Color luteal;

  @override
  PhaseColors copyWith({
    Color? menstrual,
    Color? follicular,
    Color? ovulatory,
    Color? luteal,
  }) => PhaseColors(
    menstrual: menstrual ?? this.menstrual,
    follicular: follicular ?? this.follicular,
    ovulatory: ovulatory ?? this.ovulatory,
    luteal: luteal ?? this.luteal,
  );

  @override
  PhaseColors lerp(PhaseColors? other, double t) {
    if (other == null) return this;
    return PhaseColors(
      menstrual: Color.lerp(menstrual, other.menstrual, t)!,
      follicular: Color.lerp(follicular, other.follicular, t)!,
      ovulatory: Color.lerp(ovulatory, other.ovulatory, t)!,
      luteal: Color.lerp(luteal, other.luteal, t)!,
    );
  }
}
