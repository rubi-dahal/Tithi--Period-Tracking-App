import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/theme/tithi_colors.dart';

/// Material 3 themes for the default "Dusk" palette. The bundled Fraunces
/// and Inter fonts and the other selectable themes arrive in Phase 3.
abstract final class TithiTheme {
  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: TithiColors.duskIndigo,
      onPrimary: TithiColors.cream,
      primaryContainer: TithiColors.lavender,
      onPrimaryContainer: TithiColors.ink,
      secondary: TithiColors.rose,
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFF4DDE3),
      onSecondaryContainer: TithiColors.ink,
      tertiary: Color(0xFF8A6414),
      onTertiary: Colors.white,
      error: Color(0xFFB3261E),
      onError: Colors.white,
      surface: TithiColors.cream,
      onSurface: TithiColors.ink,
      onSurfaceVariant: TithiColors.inkSoft,
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: Color(0xFFF7F1E7),
      surfaceContainer: Color(0xFFF2ECE2),
      surfaceContainerHigh: Color(0xFFECE6DC),
      surfaceContainerHighest: Color(0xFFE6E0D6),
      outline: Color(0xFF7A7490),
      outlineVariant: Color(0xFFCFC9DA),
    );
    return _build(scheme, PhaseColors.light);
  }

  static ThemeData dark() {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: TithiColors.lavenderLight,
      onPrimary: TithiColors.ink,
      primaryContainer: TithiColors.duskIndigo,
      onPrimaryContainer: TithiColors.creamText,
      secondary: TithiColors.roseLight,
      onSecondary: TithiColors.ink,
      secondaryContainer: Color(0xFF5C2737),
      onSecondaryContainer: TithiColors.creamText,
      tertiary: Color(0xFFE8C27A),
      onTertiary: TithiColors.ink,
      error: Color(0xFFF2B8B5),
      onError: Color(0xFF601410),
      surface: TithiColors.night,
      onSurface: TithiColors.creamText,
      onSurfaceVariant: TithiColors.creamTextSoft,
      surfaceContainerLowest: Color(0xFF0E0D20),
      surfaceContainerLow: Color(0xFF191834),
      surfaceContainer: TithiColors.nightSurface,
      surfaceContainerHigh: Color(0xFF262446),
      surfaceContainerHighest: Color(0xFF302E52),
      outline: Color(0xFF8F89A6),
      outlineVariant: Color(0xFF45425F),
    );
    return _build(scheme, PhaseColors.dark);
  }

  static ThemeData _build(ColorScheme scheme, PhaseColors phases) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      extensions: [phases],
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLowest,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}
