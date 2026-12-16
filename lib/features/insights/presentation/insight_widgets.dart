import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';

/// A card with a title, content and a footer: the confidence and how much
/// data it rests on, or how much more is needed.
class InsightCard extends StatelessWidget {
  const InsightCard({
    super.key,
    required this.cardKey,
    required this.title,
    required this.children,
    this.footer,
  });

  final Key cardKey;
  final String title;
  final List<Widget> children;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      key: cardKey,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: text.titleMedium),
            ),
            const SizedBox(height: 8),
            ...children,
            if (footer != null) ...[const SizedBox(height: 12), footer!],
          ],
        ),
      ),
    );
  }
}

class ConfidenceFooter extends StatelessWidget {
  const ConfidenceFooter({
    required this.confidence,
    required this.basedOn,
    super.key,
  });

  final Confidence confidence;
  final String basedOn;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 4,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Chip(
        avatar: const Icon(Icons.insights_outlined, size: 18),
        label: Text(context.l10n.confidence(confidence)),
      ),
      Text(basedOn, style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}

class NeedsMoreRow extends StatelessWidget {
  const NeedsMoreRow(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Icon(Icons.hourglass_empty, size: 20),
      const SizedBox(width: 8),
      Expanded(child: Text(message)),
    ],
  );
}
