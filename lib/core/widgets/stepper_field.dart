import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/l10n/l10n.dart';

/// A big −/+ control for a whole number of days.
class DayStepper extends StatelessWidget {
  const DayStepper({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    super.key,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: text.titleMedium),
        const SizedBox(height: 8),
        Row(
          children: [
            IconButton.filledTonal(
              tooltip: l10n.decreaseLabel(label),
              onPressed: value > min ? () => onChanged(value - 1) : null,
              icon: const Icon(Icons.remove),
            ),
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  l10n.daysCount(value),
                  textAlign: TextAlign.center,
                  style: text.headlineSmall,
                ),
              ),
            ),
            IconButton.filledTonal(
              tooltip: l10n.increaseLabel(label),
              onPressed: value < max ? () => onChanged(value + 1) : null,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
      ],
    );
  }
}
