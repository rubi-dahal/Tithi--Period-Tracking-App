import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/daily_log/domain/daily_log_service.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/tracking/domain/symptom.dart';

/// Log a day in seconds. Every tap saves immediately (no Save button to
/// forget): Today → flow chip → Done is 3 taps.
class DailyLogScreen extends ConsumerStatefulWidget {
  const DailyLogScreen({required this.date, super.key});

  final LocalDate date;

  @override
  ConsumerState<DailyLogScreen> createState() => _DailyLogScreenState();
}

class _DailyLogScreenState extends ConsumerState<DailyLogScreen> {
  DayLog? _draft;
  final _notes = TextEditingController();
  Timer? _notesDebounce;
  Future<void> _saving = Future.value();

  /// Captured once: providers must not be read from dispose().
  late final DailyLogService _service = ref.read(dailyLogServiceProvider);

  @override
  void initState() {
    super.initState();
    _service; // initialise while ref is usable
  }

  @override
  void dispose() {
    _notesDebounce?.cancel();
    if (_draft != null && _draft!.notes != _cleanNotes) {
      _save(_draft!.copyWith(notes: _cleanNotes));
    }
    _notes.dispose();
    super.dispose();
  }

  String? get _cleanNotes {
    final t = _notes.text.trim();
    return t.isEmpty ? null : t;
  }

  /// Saves are chained so they are applied in the order they were made. A
  /// failed save is reported and does not block the ones after it.
  void _save(DayLog log) {
    _saving = _saving.then((_) => _service.saveDay(log)).onError<Object>((
      error,
      stack,
    ) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(context.l10n.logSaveFailed)));
    });
  }

  void _update(DayLog Function(DayLog) change) {
    final next = change(_draft ?? DayLog(date: widget.date));
    setState(() => _draft = next);
    _save(next);
  }

  Future<void> _cycleSymptom(SymptomType type, SymptomLog? current) async {
    final repo = ref.read(symptomRepositoryProvider);
    final nextSeverity = switch (current?.severity) {
      null => SymptomSeverity.mild,
      SymptomSeverity.mild => SymptomSeverity.moderate,
      SymptomSeverity.moderate => SymptomSeverity.severe,
      SymptomSeverity.severe => null,
    };
    if (nextSeverity == null) {
      await repo.removeSymptom(widget.date, type.id);
    } else {
      await repo.logSymptom(
        SymptomLog(
          date: widget.date,
          symptomTypeId: type.id,
          severity: nextSeverity,
        ),
      );
    }
  }

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/today');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final saved = ref.watch(dayLogProvider(widget.date));
    if (_draft == null && saved is AsyncData<DayLog?>) {
      _draft = saved.value ?? DayLog(date: widget.date);
      _notes.text = _draft!.notes ?? '';
    }
    final today = ref.watch(todayProvider);
    final title = widget.date == today
        ? l10n.logTitleToday
        : context.longDate(widget.date);

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          TextButton(
            key: const Key('logDone'),
            onPressed: _close,
            child: Text(l10n.actionDone),
          ),
        ],
      ),
      body: _draft == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                _Section(
                  title: l10n.logFlowTitle,
                  child: _ChoiceWrap<FlowLevel>(
                    keyPrefix: 'flow',
                    values: FlowLevel.values,
                    selected: _draft!.flow,
                    label: l10n.flow,
                    onSelected: (v) => _update((d) => d.copyWith(flow: v)),
                  ),
                ),
                _Section(
                  title: l10n.logMoodTitle,
                  child: _ChoiceWrap<int>(
                    keyPrefix: 'mood',
                    values: const [1, 2, 3, 4, 5],
                    selected: _draft!.mood,
                    label: l10n.mood,
                    onSelected: (v) => _update((d) => d.copyWith(mood: v)),
                  ),
                ),
                _Section(
                  title: l10n.logEnergyTitle,
                  child: _ChoiceWrap<int>(
                    keyPrefix: 'energy',
                    values: const [1, 2, 3, 4, 5],
                    selected: _draft!.energy,
                    label: l10n.energy,
                    onSelected: (v) => _update((d) => d.copyWith(energy: v)),
                  ),
                ),
                _Section(
                  title: l10n.logSymptomsTitle,
                  child: _SymptomChips(date: widget.date, onTap: _cycleSymptom),
                ),
                _PainMapTile(date: widget.date),
                _Section(
                  title: l10n.logNotesTitle,
                  child: TextField(
                    key: const Key('notes'),
                    controller: _notes,
                    maxLength: 5000,
                    minLines: 2,
                    maxLines: 6,
                    decoration: InputDecoration(
                      hintText: l10n.logNotesHint,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (_) {
                      _notesDebounce?.cancel();
                      _notesDebounce = Timer(
                        const Duration(milliseconds: 600),
                        () => _update((d) => d.copyWith(notes: _cleanNotes)),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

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
class _ChoiceWrap<T> extends StatelessWidget {
  const _ChoiceWrap({
    required this.keyPrefix,
    required this.values,
    required this.selected,
    required this.label,
    required this.onSelected,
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

class _SymptomChips extends ConsumerWidget {
  const _SymptomChips({required this.date, required this.onTap});

  final LocalDate date;
  final Future<void> Function(SymptomType, SymptomLog?) onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final types = ref.watch(symptomTypesProvider).value ?? const [];
    final logs = ref.watch(symptomLogsForDayProvider(date)).value ?? const [];
    final byType = {for (final l in logs) l.symptomTypeId: l};
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final t in types)
          () {
            final log = byType[t.id];
            final name = l10n.symptom(t);
            final dots = switch (log?.severity) {
              SymptomSeverity.mild => ' ·',
              SymptomSeverity.moderate => ' ··',
              SymptomSeverity.severe => ' ···',
              null => '',
            };
            return FilterChip(
              key: Key('symptom_${t.code}'),
              label: Text('$name$dots'),
              tooltip: log == null ? name : '$name, ${log.severity.name}',
              selected: log != null,
              onSelected: (_) => onTap(t, log),
            );
          }(),
      ],
    );
  }
}

class _PainMapTile extends ConsumerWidget {
  const _PainMapTile({required this.date});

  final LocalDate date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final count = ref.watch(painForDayProvider(date)).value?.length ?? 0;
    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      child: ListTile(
        key: const Key('openPainMap'),
        leading: const Icon(Icons.accessibility_new),
        title: Text(l10n.logPainMap),
        subtitle: Text(l10n.logPainMapCount(count)),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/log/${date.toIso()}/pain'),
      ),
    );
  }
}
