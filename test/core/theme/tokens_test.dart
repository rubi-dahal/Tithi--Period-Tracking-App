import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/theme/tithi_theme.dart';
import 'package:tithi/core/theme/tithi_tokens.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

/// WCAG 2.x contrast ratio between two opaque colours.
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  for (final choice in ThemeChoice.values) {
    for (final brightness in Brightness.values) {
      final label = '${choice.name}, ${brightness.name}';
      final s = TithiTokens.scheme(choice, brightness);
      final phases = TithiTokens.phaseStyle(choice, brightness);

      void atLeast(double ratio, String what, Color fg, Color bg) {
        final c = contrast(fg, bg);
        expect(
          c,
          greaterThanOrEqualTo(ratio),
          reason: '$label: $what is ${c.toStringAsFixed(2)}:1',
        );
      }

      group(label, () {
        test('text on its own fill reaches 4.5:1', () {
          atLeast(4.5, 'onPrimary/primary', s.onPrimary, s.primary);
          atLeast(
            4.5,
            'onPrimaryContainer/primaryContainer',
            s.onPrimaryContainer,
            s.primaryContainer,
          );
          atLeast(4.5, 'onSecondary/secondary', s.onSecondary, s.secondary);
          atLeast(
            4.5,
            'onSecondaryContainer/secondaryContainer',
            s.onSecondaryContainer,
            s.secondaryContainer,
          );
          atLeast(4.5, 'onTertiary/tertiary', s.onTertiary, s.tertiary);
          atLeast(
            4.5,
            'onTertiaryContainer/tertiaryContainer',
            s.onTertiaryContainer,
            s.tertiaryContainer,
          );
          atLeast(4.5, 'onError/error', s.onError, s.error);
          atLeast(
            4.5,
            'onErrorContainer/errorContainer',
            s.onErrorContainer,
            s.errorContainer,
          );
          atLeast(
            4.5,
            'onInverseSurface/inverseSurface',
            s.onInverseSurface,
            s.inverseSurface,
          );
          atLeast(
            4.5,
            'onPrimaryFixed/primaryFixed',
            s.onPrimaryFixed,
            s.primaryFixed,
          );
          atLeast(4.5, 'onPeriod/period', phases.onPeriod, phases.period);
        });

        test('body and secondary text reach 4.5:1 on every surface', () {
          final surfaces = {
            'surface': s.surface,
            'surfaceContainerLowest': s.surfaceContainerLowest,
            'surfaceContainerLow': s.surfaceContainerLow,
            'surfaceContainer': s.surfaceContainer,
            'surfaceContainerHigh': s.surfaceContainerHigh,
            'surfaceContainerHighest': s.surfaceContainerHighest,
          };
          for (final MapEntry(key: name, value: bg) in surfaces.entries) {
            atLeast(4.5, 'onSurface on $name', s.onSurface, bg);
            atLeast(4.5, 'onSurfaceVariant on $name', s.onSurfaceVariant, bg);
          }
          // Text buttons, links and error text sit on the page and on cards.
          for (final bg in [
            s.surface,
            s.surfaceContainerLowest,
            s.surfaceContainerLow,
            s.surfaceContainer,
          ]) {
            atLeast(4.5, 'primary text', s.primary, bg);
            atLeast(4.5, 'error text', s.error, bg);
          }
        });

        test('borders and calendar markers reach 3:1', () {
          for (final bg in [s.surface, s.surfaceContainerLowest]) {
            atLeast(3, 'outline', s.outline, bg);
            atLeast(3, 'period disc', phases.period, bg);
            atLeast(3, 'marker', phases.marker, bg);
          }
          atLeast(
            3,
            'fertile ring on its fill',
            phases.marker,
            phases.fertileFill,
          );
        });

        test('the theme is monochrome: one hue, no stock colours', () {
          final theme = brightness == Brightness.light
              ? TithiTheme.light(choice)
              : TithiTheme.dark(choice);
          expect(theme.colorScheme, s);
          expect(theme.extension<PhaseStyle>(), isNotNull);
          final hue = HSLColor.fromColor(s.primary).hue;
          for (final c in [s.secondary, s.tertiary, s.error]) {
            final d = (HSLColor.fromColor(c).hue - hue).abs();
            expect(
              d < 25 || d > 335,
              isTrue,
              reason:
                  '$label: ${c.toARGB32().toRadixString(16)} '
                  'strays from the palette hue',
            );
          }
        });
      });
    }
  }

  test('the phase name on Today is readable in every variant', () {
    for (final choice in ThemeChoice.values) {
      for (final b in Brightness.values) {
        final style = TithiTokens.phaseStyle(choice, b);
        final surface = TithiTokens.scheme(choice, b).surface;
        for (final phase in CyclePhase.values) {
          expect(
            contrast(style.toneOf(phase), surface),
            greaterThanOrEqualTo(4.5),
            reason: '${choice.name} ${b.name} ${phase.name}',
          );
        }
      }
    }
  });

  test('the three palettes really differ', () {
    final primaries = ThemeChoice.values
        .map((c) => TithiTokens.scheme(c, Brightness.light).primary)
        .toSet();
    expect(primaries.length, 3);
  });

  test('the default palette is dusty rose', () {
    expect(const AppSettings().theme, ThemeChoice.dustyRose);
  });
}
