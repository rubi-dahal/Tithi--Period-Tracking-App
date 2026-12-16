import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/core/widgets/screen_title.dart';
import 'package:tithi/features/cycle_engine/cycle_engine_providers.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/insights/domain/pattern_detector.dart';
import 'package:tithi/features/insights/insights_providers.dart';
import 'package:tithi/features/planner/domain/phase_forecast.dart';
import 'package:tithi/features/planner/domain/plan_event.dart';
import 'package:tithi/features/planner/domain/plan_suggestions.dart';

/// Days shown with their expected phase. Plans further ahead are listed
/// under "Later".
const int plannerDays = 28;

/// How far ahead plans can be made.
const int plannerMaxDaysAhead = 365;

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

/// Plans for the coming weeks next to each day's expected phase, with
/// suggested days for a new plan.
class PlannerScreen extends ConsumerWidget {
  const PlannerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final today = ref.watch(todayProvider);
    final snapshot = ref.watch(cycleSnapshotProvider).value;
    final events = ref
        .watch(
          planEventsInRangeProvider((
            today,
            today.addDays(plannerMaxDaysAhead),
          )),
        )
        .value;
    if (snapshot == null || events == null) {
      return Scaffold(
        appBar: AppBar(title: ScreenTitle(l10n.plannerTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final forecast = PhaseForecast.range(snapshot, today, plannerDays);
    final hasForecast = forecast.first != null;
    final byDay = <LocalDate, List<PlanEvent>>{};
    for (final e in events) {
      byDay.putIfAbsent(e.date, () => []).add(e);
    }
    final lastShown = today.addDays(plannerDays - 1);
    final later = [
      for (final e in events)
        if (e.date.isAfter(lastShown)) e,
    ];

    Future<void> edit({PlanEvent? existing, LocalDate? on}) =>
        _openEditor(context, ref, existing: existing, on: on ?? today);

    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.plannerTitle)),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('addPlan'),
        onPressed: edit,
        icon: const Icon(Icons.add),
        label: Text(l10n.plannerAdd),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          Text(l10n.plannerIntro),
          if (!hasForecast)
            Card(
              key: const Key('plannerNoForecast'),
              child: ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text(l10n.plannerNoForecast),
              ),
            ),
          const SizedBox(height: 8),
          for (var i = 0; i < plannerDays; i++)
            _DayRow(
              date: today.addDays(i),
              isToday: i == 0,
              forecast: forecast[i],
              events: byDay[today.addDays(i)] ?? const [],
              onAdd: () => edit(on: today.addDays(i)),
              onOpen: (e) => edit(existing: e),
            ),
          if (later.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 16, 0, 8),
              child: Semantics(
                header: true,
                child: Text(
                  l10n.plannerLater,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
            for (final e in later)
              _EventTile(
                event: e,
                subtitle: context.weekdayDate(e.date),
                onTap: () => edit(existing: e),
              ),
          ],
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

class _DayRow extends StatelessWidget {
  const _DayRow({
    required this.date,
    required this.isToday,
    required this.forecast,
    required this.events,
    required this.onAdd,
    required this.onOpen,
  });

  final LocalDate date;
  final bool isToday;
  final ForecastDay? forecast;
  final List<PlanEvent> events;
  final VoidCallback onAdd;
  final ValueChanged<PlanEvent> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final f = forecast;
    final label = isToday
        ? '${l10n.plannerToday} · ${context.weekdayDate(date)}'
        : context.weekdayDate(date);
    final notes = [
      if (f != null) l10n.phase(f.phase),
      if (f != null && f.periodLikely) l10n.plannerPeriodLikely,
      if (f != null && f.fertile) l10n.plannerFertile,
      if (f != null && f.projected) l10n.plannerRough,
    ];
    return Padding(
      key: Key('planDay_${date.toIso()}'),
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: text.titleSmall?.copyWith(
                        color: isToday ? scheme.primary : null,
                      ),
                    ),
                    if (notes.isNotEmpty)
                      Text(
                        notes.join(' · '),
                        style: text.bodySmall?.copyWith(
                          fontStyle: f!.projected ? FontStyle.italic : null,
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                key: Key('addPlan_${date.toIso()}'),
                tooltip: l10n.plannerAddOn(context.weekdayDate(date)),
                onPressed: onAdd,
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
          for (final e in events) _EventTile(event: e, onTap: () => onOpen(e)),
          const Divider(height: 8),
        ],
      ),
    );
  }
}

class _EventTile extends StatelessWidget {
  const _EventTile({required this.event, required this.onTap, this.subtitle});

  final PlanEvent event;
  final VoidCallback onTap;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final details = [
      ?subtitle,
      l10n.planCategory(event.category),
      ?event.notes,
    ];
    return Card(
      child: ListTile(
        key: Key('plan_${event.id}'),
        leading: Icon(categoryIcon(event.category)),
        title: Text(event.title),
        subtitle: Text(details.join(' · ')),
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
            PhaseForecast.range(snapshot, widget.today, plannerDays),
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
