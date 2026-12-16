import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/core/widgets/screen_title.dart';
import 'package:tithi/features/daily_log/domain/pain.dart';
import 'package:tithi/features/daily_log/presentation/body_diagram.dart';

/// Tap the body to say where it hurts, then set how much (1–10). The chips
/// under the diagram do the same, for screen-reader users and small screens.
class PainMapScreen extends ConsumerStatefulWidget {
  const PainMapScreen({required this.date, super.key});

  final LocalDate date;

  @override
  ConsumerState<PainMapScreen> createState() => _PainMapScreenState();
}

class _PainMapScreenState extends ConsumerState<PainMapScreen> {
  BodySide _side = BodySide.front;
  BodyRegion? _selected;

  Future<void> _set(BodyRegion region, int value) =>
      ref.read(painRepositoryProvider).setPain(widget.date, region, value);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final logs = ref.watch(painForDayProvider(widget.date)).value ?? const [];
    final intensities = {for (final p in logs) p.region: p.intensity};
    final selected = _selected;
    final current = selected == null ? 0 : (intensities[selected] ?? 0);

    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.painMapTitle)),
      // The side switch and intensity control stay pinned above the
      // scrolling diagram, so the slider is on screen the moment an area is
      // chosen, even on small phones.
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: SegmentedButton<BodySide>(
              segments: [
                ButtonSegment(
                  value: BodySide.front,
                  label: Text(l10n.painFront),
                ),
                ButtonSegment(value: BodySide.back, label: Text(l10n.painBack)),
              ],
              selected: {_side},
              onSelectionChanged: (s) => setState(() {
                _side = s.first;
                _selected = null;
              }),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 88),
              child: Center(
                child: selected == null
                    ? Text(l10n.painSelectRegion, textAlign: TextAlign.center)
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${l10n.region(selected)} – '
                            '${l10n.painIntensity(current)}',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Slider(
                            key: const Key('painSlider'),
                            value: current.toDouble(),
                            max: 10,
                            divisions: 10,
                            label: '$current',
                            semanticFormatterCallback: (v) =>
                                l10n.painIntensity(v.round()),
                            onChanged: (v) => _set(selected, v.round()),
                          ),
                        ],
                      ),
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                ExcludeSemantics(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 220),
                      child: BodyDiagram(
                        key: const Key('bodyDiagram'),
                        side: _side,
                        intensities: intensities,
                        selected: selected,
                        onRegionTap: (r) => setState(() => _selected = r),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final r in BodyShapes.regionsFor(_side))
                      ChoiceChip(
                        key: Key('region_${r.name}'),
                        label: Text(
                          intensities[r] == null
                              ? l10n.region(r)
                              : '${l10n.region(r)} · ${intensities[r]}',
                        ),
                        tooltip: l10n.painRegionSemantics(
                          l10n.region(r),
                          intensities[r] == null
                              ? l10n.painNotMarked
                              : l10n.painMarked(intensities[r]!),
                        ),
                        selected: r == selected,
                        onSelected: (_) => setState(() => _selected = r),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
