import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';
import 'package:tithi/features/tracking/domain/product.dart';
import 'package:tithi/features/tracking/domain/symptom.dart';

/// Changes the day's log; the screen saves it.
typedef LogUpdate = void Function(DayLog Function(DayLog) change);

/// Section title used across the daily log.
class LogSection extends StatelessWidget {
  const LogSection({required this.title, required this.child, super.key});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        const SizedBox(height: 8),
        child,
      ],
    ),
  );
}

/// Big single-choice chips; tapping the selected chip clears it.
class ChoiceWrap<T> extends StatelessWidget {
  const ChoiceWrap({
    required this.keyPrefix,
    required this.values,
    required this.selected,
    required this.label,
    required this.onSelected,
    super.key,
  });

  final String keyPrefix;
  final List<T> values;
  final T? selected;
  final String Function(T) label;
  final ValueChanged<T?> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final v in values)
        ChoiceChip(
          key: Key('${keyPrefix}_${v is Enum ? v.name : v}'),
          label: Text(label(v)),
          selected: v == selected,
          onSelected: (on) => onSelected(on ? v : null),
          materialTapTargetSize: MaterialTapTargetSize.padded,
        ),
    ],
  );
}

/// Symptoms grouped by category. A tap cycles mild → moderate → severe →
/// off; "Add your own" creates a custom symptom.
class SymptomSection extends ConsumerWidget {
  const SymptomSection({required this.date, required this.onTap, super.key});

  final LocalDate date;
  final Future<void> Function(SymptomType, SymptomLog?) onTap;

  static String _dots(SymptomSeverity? s) => switch (s) {
    SymptomSeverity.mild => ' ·',
    SymptomSeverity.moderate => ' ··',
    SymptomSeverity.severe => ' ···',
    null => '',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final types = ref.watch(symptomTypesProvider).value ?? const [];
    final logs = ref.watch(symptomLogsForDayProvider(date)).value ?? const [];
    final byType = {for (final l in logs) l.symptomTypeId: l};
    final groups = <SymptomCategory, List<SymptomType>>{
      for (final c in SymptomCategory.values) c: [],
    };
    for (final t in types) {
      // Custom symptoms all go in "Your own", whatever group was picked,
      // so they are easy to find.
      groups[t.isCustom ? SymptomCategory.other : t.category]!.add(t);
    }

    return LogSection(
      title: l10n.logSymptomsTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.symptomHint, style: text.bodySmall),
          for (final MapEntry(key: category, value: list) in groups.entries)
            if (list.isNotEmpty || category == SymptomCategory.other) ...[
              const SizedBox(height: 12),
              Text(l10n.symptomCategory(category), style: text.labelLarge),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final t in list)
                    () {
                      final log = byType[t.id];
                      final name = l10n.symptom(t);
                      return FilterChip(
                        key: Key('symptom_${t.code}'),
                        label: Text('$name${_dots(log?.severity)}'),
                        tooltip: l10n.symptomChipSemantics(
                          name,
                          log == null
                              ? l10n.symptomNotLogged
                              : l10n.severity(log.severity),
                        ),
                        selected: log != null,
                        onSelected: (_) => onTap(t, log),
                      );
                    }(),
                  if (category == SymptomCategory.other)
                    ActionChip(
                      key: const Key('addSymptom'),
                      avatar: const Icon(Icons.add, size: 18),
                      label: Text(l10n.symptomAdd),
                      onPressed: () => _addCustom(context, ref),
                    ),
                ],
              ),
            ],
        ],
      ),
    );
  }

  Future<void> _addCustom(BuildContext context, WidgetRef ref) async {
    final repo = ref.read(symptomRepositoryProvider);
    final result = await showDialog<(String, SymptomCategory)>(
      context: context,
      builder: (_) => const _AddSymptomDialog(),
    );
    if (result == null) return;
    final type = await repo.addCustomType(result.$1, result.$2);
    // Adding it means it is happening today: log it as mild.
    await onTap(type, null);
  }
}

class _AddSymptomDialog extends StatefulWidget {
  const _AddSymptomDialog();

  @override
  State<_AddSymptomDialog> createState() => _AddSymptomDialogState();
}

class _AddSymptomDialogState extends State<_AddSymptomDialog> {
  final _name = TextEditingController();
  SymptomCategory _category = SymptomCategory.other;
  bool _showError = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _showError = true);
      return;
    }
    Navigator.of(context).pop((name, _category));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.symptomAddTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              key: const Key('symptomName'),
              controller: _name,
              autofocus: true,
              maxLength: 40,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.symptomAddName,
                errorText: _showError ? l10n.symptomAddNameRequired : null,
              ),
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 8),
            Text(l10n.symptomAddGroup),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final c in SymptomCategory.values)
                  ChoiceChip(
                    label: Text(l10n.symptomCategory(c)),
                    selected: c == _category,
                    onSelected: (_) => setState(() => _category = c),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          key: const Key('symptomSave'),
          onPressed: _submit,
          child: Text(l10n.actionSave),
        ),
      ],
    );
  }
}

/// Period products used today. Tap adds one; × clears.
class ProductsSection extends ConsumerWidget {
  const ProductsSection({required this.date, super.key});

  final LocalDate date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final logs = ref.watch(productsForDayProvider(date)).value ?? const [];
    final counts = {for (final l in logs) l.product: l.count};
    final repo = ref.read(productRepositoryProvider);
    return LogSection(
      title: l10n.logProductsTitle,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final p in PeriodProduct.values)
            () {
              final count = counts[p] ?? 0;
              final name = l10n.product(p);
              return InputChip(
                key: Key('product_${p.name}'),
                label: Text(count == 0 ? name : '$name · $count'),
                selected: count > 0,
                showCheckmark: false,
                avatar: count == 0 ? const Icon(Icons.add, size: 18) : null,
                onPressed: count >= ProductLog.maxCount
                    ? null
                    : () => repo.setCount(date, p, count + 1),
                onDeleted: count == 0 ? null : () => repo.setCount(date, p, 0),
              );
            }(),
        ],
      ),
    );
  }
}

/// Sleep, stress, sex drive, discharge, ovulation test and temperature,
/// folded away so the quick path stays short.
class MoreDetailsSection extends StatelessWidget {
  const MoreDetailsSection({
    required this.log,
    required this.onUpdate,
    required this.unit,
    super.key,
  });

  final DayLog log;
  final LogUpdate onUpdate;
  final TemperatureUnit unit;

  bool get _hasAny =>
      log.sleepHours != null ||
      log.sleepQuality != null ||
      log.stress != null ||
      log.libido != null ||
      log.discharge != null ||
      log.ovulationTest != null ||
      log.bbtCelsius != null;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const levels = [1, 2, 3, 4, 5];
    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        key: const Key('moreDetails'),
        initiallyExpanded: _hasAny,
        title: Text(l10n.logMoreTitle),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LogSection(
            title: l10n.logSleepTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _HoursStepper(
                  value: log.sleepHours,
                  onChanged: (v) => onUpdate((d) => d.copyWith(sleepHours: v)),
                ),
                const SizedBox(height: 8),
                Text(l10n.logSleepQuality),
                const SizedBox(height: 4),
                ChoiceWrap<int>(
                  keyPrefix: 'sleepQuality',
                  values: levels,
                  selected: log.sleepQuality,
                  label: l10n.sleepQuality,
                  onSelected: (v) =>
                      onUpdate((d) => d.copyWith(sleepQuality: v)),
                ),
              ],
            ),
          ),
          LogSection(
            title: l10n.logStressTitle,
            child: ChoiceWrap<int>(
              keyPrefix: 'stress',
              values: levels,
              selected: log.stress,
              label: l10n.level,
              onSelected: (v) => onUpdate((d) => d.copyWith(stress: v)),
            ),
          ),
          LogSection(
            title: l10n.logLibidoTitle,
            child: ChoiceWrap<int>(
              keyPrefix: 'libido',
              values: levels,
              selected: log.libido,
              label: l10n.level,
              onSelected: (v) => onUpdate((d) => d.copyWith(libido: v)),
            ),
          ),
          LogSection(
            title: l10n.logDischargeTitle,
            child: ChoiceWrap<DischargeType>(
              keyPrefix: 'discharge',
              values: DischargeType.values,
              selected: log.discharge,
              label: l10n.discharge,
              onSelected: (v) => onUpdate((d) => d.copyWith(discharge: v)),
            ),
          ),
          LogSection(
            title: l10n.logOvulationTestTitle,
            child: ChoiceWrap<OvulationTestResult>(
              keyPrefix: 'ovulation',
              values: OvulationTestResult.values,
              selected: log.ovulationTest,
              label: l10n.ovulationTest,
              onSelected: (v) => onUpdate((d) => d.copyWith(ovulationTest: v)),
            ),
          ),
          LogSection(
            title: l10n.logBbtTitle,
            child: BbtField(
              celsius: log.bbtCelsius,
              unit: unit,
              onChanged: (c) => onUpdate((d) => d.copyWith(bbtCelsius: c)),
            ),
          ),
        ],
      ),
    );
  }
}

/// Hours slept, in half hours, 0–24. Starts at 8 on the first tap.
class _HoursStepper extends StatelessWidget {
  const _HoursStepper({required this.value, required this.onChanged});

  final double? value;
  final ValueChanged<double?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final v = value;
    final shown = v == null
        ? '–'
        : l10n.logSleepHoursValue(
            v == v.roundToDouble() ? v.toInt().toString() : v.toString(),
          );
    return Row(
      children: [
        Expanded(child: Text(l10n.logSleepHours)),
        IconButton.filledTonal(
          key: const Key('sleepLess'),
          tooltip: l10n.decreaseLabel(l10n.logSleepHours),
          onPressed: v == null
              ? null
              : () => onChanged(v <= 0 ? null : (v - 0.5).clamp(0, 24)),
          icon: const Icon(Icons.remove),
        ),
        SizedBox(
          width: 72,
          child: Semantics(
            liveRegion: true,
            child: Text(
              shown,
              key: const Key('sleepHours'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        IconButton.filledTonal(
          key: const Key('sleepMore'),
          tooltip: l10n.increaseLabel(l10n.logSleepHours),
          onPressed: v != null && v >= 24
              ? null
              : () => onChanged(v == null ? 8 : (v + 0.5).clamp(0, 24)),
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}

/// Temperature in the user's unit; stored in °C. Saves only valid values.
class BbtField extends StatefulWidget {
  const BbtField({
    required this.celsius,
    required this.unit,
    required this.onChanged,
    super.key,
  });

  static const double minC = 34;
  static const double maxC = 43;

  final double? celsius;
  final TemperatureUnit unit;
  final ValueChanged<double?> onChanged;

  static double toUnit(double c, TemperatureUnit u) =>
      u == TemperatureUnit.celsius ? c : c * 9 / 5 + 32;

  static double toCelsius(double v, TemperatureUnit u) =>
      u == TemperatureUnit.celsius ? v : (v - 32) * 5 / 9;

  /// Rounded to 2 decimals so °F round trips do not drift.
  static double round2(double v) => (v * 100).roundToDouble() / 100;

  @override
  State<BbtField> createState() => _BbtFieldState();
}

class _BbtFieldState extends State<BbtField> {
  late final _controller = TextEditingController(
    text: widget.celsius == null
        ? ''
        : BbtField.round2(BbtField.toUnit(widget.celsius!, widget.unit))
              .toStringAsFixed(2),
  );
  bool _invalid = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    final trimmed = text.trim().replaceAll(',', '.');
    if (trimmed.isEmpty) {
      setState(() => _invalid = false);
      widget.onChanged(null);
      return;
    }
    final value = double.tryParse(trimmed);
    final c = value == null
        ? null
        : BbtField.round2(BbtField.toCelsius(value, widget.unit));
    final ok = c != null && c >= BbtField.minC && c <= BbtField.maxC;
    setState(() => _invalid = !ok);
    if (ok) widget.onChanged(c);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final unit = widget.unit == TemperatureUnit.celsius
        ? l10n.unitCelsius
        : l10n.unitFahrenheit;
    String bound(double c) =>
        BbtField.toUnit(c, widget.unit).toStringAsFixed(1);
    return TextField(
      key: const Key('bbt'),
      controller: _controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
      decoration: InputDecoration(
        suffixText: unit,
        helperText: l10n.logBbtHint,
        helperMaxLines: 4,
        errorText: _invalid
            ? l10n.logBbtInvalid(bound(BbtField.minC), bound(BbtField.maxC))
            : null,
        border: const OutlineInputBorder(),
      ),
      onChanged: _onChanged,
    );
  }
}
