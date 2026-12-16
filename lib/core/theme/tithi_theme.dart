import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/motion/motion.dart';
import 'package:tithi/core/theme/tithi_tokens.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

/// Material 3 themes built only from [TithiTokens]: three monochrome
/// palettes (Dusty Rose, Plum, Lavender), each light and dark. Soft and
/// elegant: Fraunces for headings, rounded Nunito for text, rounded cards
/// and sheets (24–28 dp), low soft shadows and generous spacing.
abstract final class TithiTheme {
  static ThemeData of(ThemeChoice choice, Brightness brightness) => _build(
    TithiTokens.scheme(choice, brightness),
    TithiTokens.phaseStyle(choice, brightness),
  );

  /// The default palette, light.
  static ThemeData light([ThemeChoice choice = ThemeChoice.dustyRose]) =>
      of(choice, Brightness.light);

  /// The default palette, dark.
  static ThemeData dark([ThemeChoice choice = ThemeChoice.dustyRose]) =>
      of(choice, Brightness.dark);

  /// Nunito for UI text, Fraunces for display and headlines. Both are
  /// variable fonts, so each style also sets the matching 'wght' axis.
  static TextTheme _textTheme(TextTheme base, Color onSurface) {
    TextStyle style(TextStyle? s, String family, {FontWeight? weight}) {
      final w = weight ?? s?.fontWeight ?? FontWeight.w400;
      return (s ?? const TextStyle()).copyWith(
        fontFamily: family,
        fontFamilyFallback: TithiTokens.fallbackFonts,
        fontWeight: w,
        fontVariations: [FontVariation.weight(w.value.toDouble())],
        color: onSurface,
      );
    }

    const display = TithiTokens.displayFont;
    const body = TithiTokens.bodyFont;
    return TextTheme(
      displayLarge: style(base.displayLarge, display),
      displayMedium: style(base.displayMedium, display),
      displaySmall: style(base.displaySmall, display),
      headlineLarge: style(base.headlineLarge, display),
      headlineMedium: style(base.headlineMedium, display),
      headlineSmall: style(base.headlineSmall, display),
      titleLarge: style(base.titleLarge, display),
      titleMedium: style(base.titleMedium, body, weight: FontWeight.w700),
      titleSmall: style(base.titleSmall, body, weight: FontWeight.w700),
      bodyLarge: style(base.bodyLarge, body),
      bodyMedium: style(base.bodyMedium, body),
      bodySmall: style(base.bodySmall, body),
      labelLarge: style(base.labelLarge, body, weight: FontWeight.w700),
      labelMedium: style(base.labelMedium, body, weight: FontWeight.w600),
      labelSmall: style(base.labelSmall, body, weight: FontWeight.w600),
    );
  }

  static ThemeData _build(ColorScheme scheme, PhaseStyle phases) {
    final base = ThemeData(useMaterial3: true, brightness: scheme.brightness);
    final light = scheme.brightness == Brightness.light;
    final textTheme = _textTheme(base.textTheme, scheme.onSurface);
    final cardColor = light
        ? scheme.surfaceContainerLowest
        : scheme.surfaceContainerLow;
    final shadow = scheme.shadow.withValues(alpha: TithiTokens.shadowAlpha);
    RoundedRectangleBorder rounded(double r) =>
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(r));
    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(TithiTokens.radiusField),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: TithiTokens.bodyFont,
      fontFamilyFallback: TithiTokens.fallbackFonts,
      textTheme: textTheme,
      scaffoldBackgroundColor: scheme.surface,
      extensions: [phases],
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: scheme.surface,
        scrolledUnderElevation: 0,
        titleTextStyle: textTheme.titleLarge,
      ),
      // Hints, helpers and errors wrap instead of being cut short, so long
      // translations and large text stay readable.
      inputDecorationTheme: InputDecorationTheme(
        helperMaxLines: 3,
        hintMaxLines: 3,
        errorMaxLines: 3,
        border: fieldBorder,
        enabledBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: scheme.outline),
        ),
        focusedBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        surfaceTintColor: cardColor,
        elevation: TithiTokens.elevationCard,
        shadowColor: shadow,
        margin: const EdgeInsets.symmetric(vertical: TithiTokens.space2 - 2),
        shape: rounded(TithiTokens.radiusCard),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: scheme.surfaceContainerLow,
        shape: rounded(TithiTokens.radiusSheet),
        titleTextStyle: textTheme.headlineSmall,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: scheme.surfaceContainerLow,
        elevation: TithiTokens.elevationSheet,
        shadowColor: shadow,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(TithiTokens.radiusSheet),
          ),
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: scheme.surfaceContainerLow,
        shape: rounded(TithiTokens.radiusSheet),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: rounded(TithiTokens.radiusButton),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, TithiTokens.minTouchTarget),
          shape: rounded(TithiTokens.radiusButton),
          side: BorderSide(color: scheme.outline),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, TithiTokens.minTouchTarget),
          shape: rounded(TithiTokens.radiusButton),
          textStyle: textTheme.labelLarge,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          minimumSize: const Size(48, TithiTokens.minTouchTarget),
          shape: rounded(TithiTokens.radiusButton),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: rounded(TithiTokens.radiusSmall),
        side: BorderSide(color: scheme.outlineVariant),
        labelStyle: textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w600,
          fontVariations: const [FontVariation.weight(600)],
        ),
      ),
      listTileTheme: ListTileThemeData(
        shape: rounded(TithiTokens.radiusCard),
        iconColor: scheme.onSurfaceVariant,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: scheme.surfaceContainerLow,
        indicatorColor: scheme.primaryContainer,
        elevation: 0,
        labelTextStyle: WidgetStatePropertyAll(textTheme.labelMedium),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: rounded(TithiTokens.radiusField),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(TithiTokens.radiusSmall),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {TargetPlatform.android: MotionAwarePageTransitionsBuilder()},
      ),
    );
  }
}
