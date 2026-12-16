import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/theme/tithi_tokens.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/core/widgets/screen_title.dart';
import 'package:tithi/features/cycle_engine/cycle_engine_providers.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/insights/domain/pattern_detector.dart';
import 'package:tithi/features/insights/insights_providers.dart';
import 'package:tithi/features/planner/domain/phase_forecast.dart';
import 'package:tithi/features/planner/domain/plan_event.dart';
import 'package:tithi/features/planner/domain/plan_note.dart';
import 'package:tithi/features/planner/domain/plan_suggestions.dart';

/// How far ahead plans can be made.
const int plannerMaxDaysAhead = 365;

/// How far ahead the Add plan form looks for suggested days.
const int plannerSuggestionDays = 28;

/// The user's phases from most to least energy, when their own logs show a
/// clear difference; null otherwise.
final energyOrderProvider = Provider<List<CyclePhase>?>((ref) {
  final energy = ref.watch(patternReportProvider)?.energy;
  if (energy is! Ready<PhaseAverages> || energy.value.lowest == null) {
    return null;
  }
  final entries = energy.value.averages.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return [for (final e in entries) e.key];
});

/// The user's own plans, and one prominent "Add plan" button. No forecast
/// dates or phases here: the day (and suggested days) are chosen inside the
/// Add plan form only.
class PlannerScreen extends ConsumerWidget {
  const PlannerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final today = ref.watch(todayProvider);
    final events = ref
        .watch(
          planEventsInRangeProvider((
            today,
            today.addDays(plannerMaxDaysAhead),
          )),
        )
        .value;

    Future<void> edit({PlanEvent? existing}) =>
        _openEditor(context, ref, existing: existing, on: today);

    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.plannerTitle)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Pinned above the list, so it stays in reach with many plans.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: FilledButton.icon(
              key: const Key('addPlan'),
              onPressed: edit,
              icon: const Icon(Icons.add),
              label: Text(l10n.plannerAdd),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                if (events == null)
                  const Center(child: CircularProgressIndicator())
                else if (events.isEmpty)
                  Padding(
                    key: const Key('plannerEmpty'),
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Column(
                      children: [
                        const Icon(Icons.event_note_outlined, size: 48),
                        const SizedBox(height: 12),
                        Text(
                          l10n.plannerEmptyTitle,
                          style: text.titleMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.plannerEmptyBody,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                else
                  for (final e in events)
                    _EventTile(
                      event: e,
                      when: context.weekdayDate(e.date),
                      onTap: () => edit(existing: e),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openEditor(
    BuildContext context,
    WidgetRef ref, {
    required LocalDate on,
    PlanEvent? existing,
  }) async {
    final result = await Navigator.of(context, rootNavigator: true)
        .push<_EditorResult>(
          MaterialPageRoute(
            fullscreenDialog: true,
            builder: (_) => PlanEditor(
              today: ref.read(todayProvider),
              initialDate: existing?.date ?? on,
              existing: existing,
            ),
          ),
        );
    final repo = ref.read(plannerRepositoryProvider);
    switch (result) {
      case _Save(:final event):
        await repo.save(event);
      case _Delete(:final id):
        await repo.delete(id);
      case null:
        break;
    }
  }
}

/// One plan: its title, its note if any, and its own date on a small line.
class _EventTile extends StatelessWidget {
  const _EventTile({
    required this.event,
    required this.when,
    required this.onTap,
  });

  final PlanEvent event;
  final String when;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Card(
      child: ListTile(
        key: Key('plan_${event.id}'),
        leading: Icon(categoryIcon(event.category)),
        title: Text(event.title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (event.notes != null) Text(event.notes!),
            Text(when, style: text.bodySmall?.copyWith(color: muted)),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}

IconData categoryIcon(PlanCategory c) => switch (c) {
  PlanCategory.workout => Icons.fitness_center,
  PlanCategory.work => Icons.work_outline,
  PlanCategory.social => Icons.groups_outlined,
  PlanCategory.selfCare => Icons.spa_outlined,
  PlanCategory.travel => Icons.flight_outlined,
  PlanCategory.other => Icons.event_outlined,
};

sealed class _EditorResult {
  const _EditorResult();
}

final class _Save extends _EditorResult {
  const _Save(this.event);

  final PlanEvent event;
}

final class _Delete extends _EditorResult {
  const _Delete(this.id);

  final int id;
}

/// Add or edit a plan. Suggests days whose expected phase suits the kind
/// of plan.
class PlanEditor extends ConsumerStatefulWidget {
  const PlanEditor({
    required this.today,
    required this.initialDate,
    this.existing,
    super.key,
  });

  final LocalDate today;
  final LocalDate initialDate;
  final PlanEvent? existing;

  @override
  ConsumerState<PlanEditor> createState() => _PlanEditorState();
}

class _PlanEditorState extends ConsumerState<PlanEditor> {
  late final _title = TextEditingController(text: widget.existing?.title);
  late final _notes = TextEditingController(text: widget.existing?.notes);
  late PlanCategory _category =
      widget.existing?.category ?? PlanCategory.workout;
  late LocalDate _date = widget.initialDate;
  bool _showTitleError = false;

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _save() {
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _showTitleError = true);
      return;
    }
    Navigator.of(context).pop(
      _Save(
        PlanEvent(
          id: widget.existing?.id,
          date: _date,
          title: title,
          category: _category,
          notes: _notes.text,
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.toDateTimeUtc(),
      firstDate: widget.today.toDateTimeUtc(),
      lastDate: widget.today.addDays(plannerMaxDaysAhead).toDateTimeUtc(),
    );
    if (picked != null) {
      setState(() => _date = LocalDate.fromDateTime(picked));
    }
  }

  /// A soft "may" note when the picked day falls in a predicted period or
  /// the fertile window. Never blocks saving; only shown in this form.
  Widget? _note(BuildContext context, CycleSnapshot? snapshot) {
    if (snapshot == null) return null;
    final note = PlanNote.forDate(snapshot, _date);
    if (note == null) return null;
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = [
      switch (note.kind) {
        PlanNoteKind.period => l10n.planNotePeriod,
        PlanNoteKind.fertile => l10n.planNoteFertile,
      },
      if (note.rough) l10n.planNoteRough,
    ].join(' ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DecoratedBox(
        key: const Key('planNote'),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(TithiTokens.radiusField),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, size: 20, color: scheme.primary),
              const SizedBox(width: 12),
              Expanded(child: Text(text)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final existing = widget.existing;
    final snapshot = ref.watch(cycleSnapshotProvider).value;
    final energyOrder = ref.watch(energyOrderProvider);
    final busy = {
      for (final e
          in ref
                  .watch(
                    planEventsInRangeProvider((
                      widget.today,
                      widget.today.addDays(plannerMaxDaysAhead),
                    )),
                  )
                  .value ??
              const <PlanEvent>[])
        if (e.id != existing?.id) e.date,
    };
    final suggestions = snapshot == null
        ? const <LocalDate>[]
        : PlanSuggestions.goodDays(
            _category,
            PhaseForecast.range(snapshot, widget.today, plannerSuggestionDays),
            busy: busy,
            energyOrder: energyOrder,
          );
    final personal =
        energyOrder != null &&
        const {
          PlanCategory.workout,
          PlanCategory.work,
          PlanCategory.social,
        }.contains(_category);

    return Scaffold(
      appBar: AppBar(
        title: ScreenTitle(
          existing == null ? l10n.plannerAdd : l10n.plannerEdit,
        ),
        actions: [
          TextButton(
            key: const Key('savePlan'),
            onPressed: _save,
            child: Text(l10n.plannerSave),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          TextField(
            key: const Key('planTitle'),
            controller: _title,
            maxLength: PlanEvent.maxTitleLength,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.plannerWhat,
              errorText: _showTitleError ? l10n.plannerTitleRequired : null,
            ),
            onChanged: (_) {
              if (_showTitleError) setState(() => _showTitleError = false);
            },
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in PlanCategory.values)
                ChoiceChip(
                  key: Key('planCategory_${c.name}'),
                  avatar: Icon(categoryIcon(c), size: 18),
                  label: Text(l10n.planCategory(c)),
                  selected: _category == c,
                  onSelected: (_) => setState(() => _category = c),
                ),
            ],
          ),
          const SizedBox(height: 8),
          ListTile(
            key: const Key('planDate'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event),
            title: Text(l10n.plannerDay),
            subtitle: Text(context.longDate(_date)),
            onTap: _pickDate,
          ),
          ?_note(context, snapshot),
          if (suggestions.isNotEmpty) ...[
            Text(l10n.plannerGoodDays, style: text.titleSmall),
            const SizedBox(height: 4),
            Text(
              personal ? l10n.planWhyPersonal : l10n.planWhy(_category),
              style: text.bodySmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final d in suggestions)
                  ChoiceChip(
                    key: Key('goodDay_${d.toIso()}'),
                    label: Text(context.weekdayDate(d)),
                    selected: _date == d,
                    onSelected: (_) => setState(() => _date = d),
                  ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          TextField(
            key: const Key('planNotes'),
            controller: _notes,
            maxLength: PlanEvent.maxNotesLength,
            maxLines: 3,
            minLines: 1,
            decoration: InputDecoration(labelText: l10n.plannerNotes),
          ),
          if (existing?.id case final id?) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              key: const Key('deletePlan'),
              onPressed: () => Navigator.of(context).pop(_Delete(id)),
              icon: const Icon(Icons.delete_outline),
              label: Text(l10n.plannerDelete),
            ),
          ],
        ],
      ),
    );
  }
}
