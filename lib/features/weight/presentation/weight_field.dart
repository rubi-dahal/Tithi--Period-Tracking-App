import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/app/router.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/daily_log/presentation/log_sections.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';
import 'package:tithi/features/weight/domain/weight.dart';

/// What the user has typed: nothing, a weight in range, or something else.
sealed class WeightInput {
  const WeightInput();

  /// Parses [text] typed in [unit]. A comma is read as a decimal point.
  factory WeightInput.parse(String text, WeightUnit unit) {
    final trimmed = text.trim().replaceAll(',', '.');
    if (trimmed.isEmpty) return const WeightEmpty();
    final value = double.tryParse(trimmed);
    if (value == null) return const WeightInvalid();
    final kg = (WeightUnits.toKg(value, unit) * 1000).round() / 1000;
    if (kg < AppSettings.minWeightKg || kg > AppSettings.maxWeightKg) {
      return const WeightInvalid();
    }
    return WeightValid(kg);
  }
}

class WeightEmpty extends WeightInput {
  const WeightEmpty();
}

class WeightInvalid extends WeightInput {
  const WeightInvalid();
}

class WeightValid extends WeightInput {
  const WeightValid(this.kg);
  final double kg;
}

/// A weight typed in the user's unit; reports every change as a
/// [WeightInput]. Stored values are always kg.
class WeightField extends StatefulWidget {
  const WeightField({
    required this.kg,
    required this.unit,
    required this.onChanged,
    this.fieldKey = const Key('weightField'),
    this.label,
    this.helper,
    this.autofocus = false,
    this.onSubmitted,
    super.key,
  });

  final double? kg;
  final WeightUnit unit;
  final ValueChanged<WeightInput> onChanged;
  final Key fieldKey;
  final String? label;
  final String? helper;
  final bool autofocus;
  final VoidCallback? onSubmitted;

  /// The text a stored weight is shown as in the field: plain digits, one
  /// decimal, whatever the language, so it can be edited and typed back.
  static String editText(double kg, WeightUnit unit) =>
      WeightUnits.rounded(kg, unit).toStringAsFixed(1);

  @override
  State<WeightField> createState() => _WeightFieldState();
}

class _WeightFieldState extends State<WeightField> {
  late final _controller = TextEditingController(
    text: widget.kg == null
        ? ''
        : WeightField.editText(widget.kg!, widget.unit),
  );
  bool _invalid = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    final input = WeightInput.parse(text, widget.unit);
    setState(() => _invalid = input is WeightInvalid);
    widget.onChanged(input);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String bound(double kg) => WeightField.editText(kg, widget.unit);
    return TextField(
      key: widget.fieldKey,
      controller: _controller,
      autofocus: widget.autofocus,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
        LengthLimitingTextInputFormatter(7),
      ],
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => widget.onSubmitted?.call(),
      decoration: InputDecoration(
        labelText: widget.label,
        suffixText: l10n.weightUnit(widget.unit),
        helperText: widget.helper,
        helperMaxLines: 3,
        errorText: _invalid
            ? l10n.weightInvalid(
                bound(AppSettings.minWeightKg),
                bound(AppSettings.maxWeightKg),
              )
            : null,
        errorMaxLines: 2,
        border: const OutlineInputBorder(),
      ),
      onChanged: _onChanged,
    );
  }
}

/// The daily log's weight field. Hidden unless weight tracking is on. A
/// weight in range is saved as it is typed; clearing the field removes the
/// day's weight.
class WeightLogSection extends ConsumerStatefulWidget {
  const WeightLogSection({required this.date, super.key});

  final LocalDate date;

  @override
  ConsumerState<WeightLogSection> createState() => _WeightLogSectionState();
}

class _WeightLogSectionState extends ConsumerState<WeightLogSection> {
  /// The day's weight when the screen opened; set once, after loading.
  double? _initial;
  bool _loaded = false;
  Future<void> _saving = Future.value();

  void _onChanged(WeightInput input) {
    final repo = ref.read(weightRepositoryProvider);
    final Future<void> Function()? write = switch (input) {
      WeightValid(:final kg) => () => repo.save(
        WeightEntry(date: widget.date, kg: kg),
      ),
      WeightEmpty() => () => repo.deleteDay(widget.date),
      WeightInvalid() => null,
    };
    if (write == null) return;
    // Chained so the last thing typed is the last thing saved.
    _saving = _saving.then((_) => write()).onError<Object>((error, stack) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(context.l10n.logSaveFailed)));
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider).value;
    if (settings == null || !settings.weightEnabled) {
      return const SizedBox.shrink();
    }
    final weights = ref.watch(weightsProvider);
    if (!_loaded && weights is AsyncData<List<WeightEntry>>) {
      _loaded = true;
      for (final e in weights.value) {
        if (e.date == widget.date) _initial = e.kg;
      }
    }
    if (!_loaded) return const SizedBox.shrink();
    final l10n = context.l10n;
    return LogSection(
      title: l10n.logWeightTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WeightField(
            fieldKey: const Key('logWeight'),
            kg: _initial,
            unit: settings.weightUnit,
            helper: l10n.logWeightHint,
            onChanged: _onChanged,
          ),
          TextButton.icon(
            key: const Key('logOpenWeight'),
            onPressed: () => unawaited(context.push(Routes.weight)),
            icon: const Icon(Icons.show_chart),
            label: Text(l10n.settingsWeightOpen),
          ),
        ],
      ),
    );
  }
}
