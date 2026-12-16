import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/theme/tithi_colors.dart';

/// Material 3 themes for the default "Dusk" palette, with the bundled
/// Fraunces (display) and Inter (body) fonts. The other selectable themes
/// (Sage Night, High Contrast) arrive with the settings work in Phase 9.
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

  static const String bodyFont = 'Inter';
  static const String displayFont = 'Fraunces';
  static const List<String> fallbackFonts = ['NotoSansDevanagari'];

  /// Inter for UI text, Fraunces for display and headlines. Both are
  /// variable fonts, so each style also sets the matching 'wght' axis.
  static TextTheme _textTheme(TextTheme base, Color onSurface) {
    TextStyle style(TextStyle? s, String family) {
      final weight = (s?.fontWeight ?? FontWeight.w400).value.toDouble();
      return (s ?? const TextStyle()).copyWith(
        fontFamily: family,
        fontFamilyFallback: fallbackFonts,
        fontVariations: [FontVariation.weight(weight)],
        color: onSurface,
      );
    }

    return TextTheme(
      displayLarge: style(base.displayLarge, displayFont),
      displayMedium: style(base.displayMedium, displayFont),
      displaySmall: style(base.displaySmall, displayFont),
      headlineLarge: style(base.headlineLarge, displayFont),
      headlineMedium: style(base.headlineMedium, displayFont),
      headlineSmall: style(base.headlineSmall, displayFont),
      titleLarge: style(base.titleLarge, displayFont),
      titleMedium: style(base.titleMedium, bodyFont),
      titleSmall: style(base.titleSmall, bodyFont),
      bodyLarge: style(base.bodyLarge, bodyFont),
      bodyMedium: style(base.bodyMedium, bodyFont),
      bodySmall: style(base.bodySmall, bodyFont),
      labelLarge: style(base.labelLarge, bodyFont),
      labelMedium: style(base.labelMedium, bodyFont),
      labelSmall: style(base.labelSmall, bodyFont),
    );
  }

  static ThemeData _build(ColorScheme scheme, PhaseColors phases) {
    final base = ThemeData(useMaterial3: true, brightness: scheme.brightness);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: bodyFont,
      fontFamilyFallback: fallbackFonts,
      textTheme: _textTheme(base.textTheme, scheme.onSurface),
      scaffoldBackgroundColor: scheme.surface,
      extensions: [phases],
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      // Hints, helpers and errors wrap instead of being cut short, so long
      // translations and large text stay readable.
      inputDecorationTheme: const InputDecorationTheme(
        helperMaxLines: 3,
        hintMaxLines: 3,
        errorMaxLines: 3,
      ),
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
