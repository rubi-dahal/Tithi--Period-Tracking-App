import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/theme/tithi_tokens.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

/// The three palettes side by side, each previewed with its own tones in
/// the current brightness. The chosen one has a check mark and a thicker
/// border, so it never relies on colour alone.
class PalettePicker extends StatelessWidget {
  const PalettePicker({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final ThemeChoice selected;
  final ValueChanged<ThemeChoice> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    return Wrap(
      spacing: TithiTokens.space2,
      runSpacing: TithiTokens.space2,
      children: [
        for (final choice in ThemeChoice.values)
          _Swatch(
            key: Key('palette_${choice.name}'),
            label: l10n.palette(choice),
            scheme: TithiTokens.scheme(choice, brightness),
            selected: choice == selected,
            onTap: () => onSelected(choice),
          ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.label,
    required this.scheme,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final ColorScheme scheme;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final current = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(TithiTokens.radiusField);
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: current.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? current.primary : current.outlineVariant,
            width: selected ? 2.5 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: 96,
              minHeight: TithiTokens.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.all(TithiTokens.space3),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final c in [
                        scheme.primary,
                        scheme.primaryContainer,
                        scheme.surfaceContainerHigh,
                      ])
                        Container(
                          width: 20,
                          height: 20,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color: c,
                            shape: BoxShape.circle,
                            border: Border.all(color: current.outlineVariant),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: TithiTokens.space2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (selected) ...[
                        Icon(
                          Icons.check_circle,
                          size: 18,
                          color: current.primary,
                        ),
                        const SizedBox(width: 4),
                      ],
                      Flexible(child: Text(label, style: text.labelLarge)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
