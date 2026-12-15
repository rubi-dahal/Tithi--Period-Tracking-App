import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/time/clock.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/core/widgets/stepper_field.dart';
import 'package:tithi/features/medications/domain/medication.dart';
import 'package:tithi/features/medications/domain/medication_schedule.dart';

final _allMedicationsProvider = StreamProvider<List<Medication>>(
  (ref) => ref.watch(medicationRepositoryProvider).watchAll(),
);

final _dosesTodayProvider = StreamProvider<List<MedicationLog>>(
  (ref) => ref
      .watch(medicationRepositoryProvider)
      .watchDosesOn(ref.watch(todayProvider)),
);

/// Pills, patches, rings, injections and supplements: what is due today
/// (mark taken or skipped) and the full list. Reminder notifications build
/// on this data.
class MedicationsScreen extends ConsumerWidget {
  const MedicationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final today = ref.watch(todayProvider);
    final meds = ref.watch(_allMedicationsProvider).value ?? const [];
    final doses = ref.watch(_dosesTodayProvider).value ?? const [];
    final active = meds.where((m) => m.active).toList();
    final dueToday = active
        .where((m) => m.isDueOn(today) || m.schedule is AsNeededSchedule)
        .toList();
    final statusById = {
      for (final d in doses)
        if (d.doseIndex == 0) d.medicationId: d.status,
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.medsTitle)),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('addMedication'),
        onPressed: () => _edit(context, ref, null),
        icon: const Icon(Icons.add),
        label: Text(l10n.medsAdd),
      ),
      body: meds.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(l10n.medsEmpty, textAlign: TextAlign.center),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                Semantics(
                  header: true,
                  child: Text(l10n.medsToday, style: text.titleMedium),
                ),
                const SizedBox(height: 8),
                if (dueToday.isEmpty) Text(l10n.medsNothingDue),
                for (final m in dueToday)
                  _DoseRow(
                    medication: m,
                    status: statusById[m.id],
                    onSet: (status) async {
                      final repo = ref.read(medicationRepositoryProvider);
                      if (status == null) {
                        await repo.removeDose(m.id!, today);
                      } else {
                        await repo.logDose(
                          MedicationLog(
                            medicationId: m.id!,
                            date: today,
                            status: status,
                            takenAt: status == DoseStatus.taken
                                ? ref.read(clockProvider).now()
                                : null,
                          ),
                        );
                      }
                    },
                  ),
                const SizedBox(height: 24),
                Semantics(
                  header: true,
                  child: Text(l10n.medsAllTitle, style: text.titleMedium),
                ),
                const SizedBox(height: 8),
                for (final m in meds)
                  Card(
                    child: ListTile(
                      key: Key('medication_${m.id}'),
                      leading: Icon(_icon(m.kind)),
                      title: Text(m.name),
                      subtitle: Text(
                        m.active
                            ? '${l10n.medicationKind(m.kind)} · '
                                  '${l10n.schedule(m.schedule)}'
                            : l10n.medsStopped,
                      ),
                      onTap: () => _edit(context, ref, m),
                    ),
                  ),
              ],
            ),
    );
  }

  static IconData _icon(MedicationKind k) => switch (k) {
    MedicationKind.pill => Icons.medication_outlined,
    MedicationKind.patch => Icons.healing_outlined,
    MedicationKind.ring => Icons.radio_button_unchecked,
    MedicationKind.injection => Icons.vaccines_outlined,
    MedicationKind.supplement => Icons.eco_outlined,
    MedicationKind.other => Icons.medical_services_outlined,
  };

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    Medication? existing,
  ) async {
    final repo = ref.read(medicationRepositoryProvider);
    final result = await Navigator.of(context).push<Medication>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => MedicationEditor(
          existing: existing,
          today: ref.read(todayProvider),
        ),
      ),
    );
    if (result == null) return;
    if (result.id == null) {
      await repo.add(result);
    } else {
      await repo.update(result);
    }
  }
}

class _DoseRow extends StatelessWidget {
  const _DoseRow({
    required this.medication,
    required this.status,
    required this.onSet,
  });

  final Medication medication;
  final DoseStatus? status;
  final ValueChanged<DoseStatus?> onSet;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final id = medication.id;
    final asNeeded = medication.schedule is AsNeededSchedule;
    final state = switch (status) {
      DoseStatus.taken => l10n.medsTaken,
      DoseStatus.skipped => l10n.medsSkipped,
      DoseStatus.late => l10n.medsTaken,
      null => l10n.medsNotMarked,
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              label: l10n.medsDoseSemantics(medication.name, state),
              excludeSemantics: true,
              child: Text(
                medication.name,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                ChoiceChip(
                  key: Key('dose_${id}_taken'),
                  label: Text(l10n.medsTaken),
                  selected: status == DoseStatus.taken,
                  onSelected: (on) => onSet(on ? DoseStatus.taken : null),
                ),
                if (!asNeeded)
                  ChoiceChip(
                    key: Key('dose_${id}_skipped'),
                    label: Text(l10n.medsSkipped),
                    selected: status == DoseStatus.skipped,
                    onSelected: (on) => onSet(on ? DoseStatus.skipped : null),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

enum _ScheduleType { daily, cyclic, everyNDays, asNeeded }

/// Add or edit one medication. Pops the edited [Medication], or null.
class MedicationEditor extends StatefulWidget {
  const MedicationEditor({required this.today, this.existing, super.key});

  final Medication? existing;
  final LocalDate today;

  @override
  State<MedicationEditor> createState() => _MedicationEditorState();
}

class _MedicationEditorState extends State<MedicationEditor> {
  late final _name = TextEditingController(text: widget.existing?.name ?? '');
  late MedicationKind _kind = widget.existing?.kind ?? MedicationKind.pill;
  late _ScheduleType _type = switch (widget.existing?.schedule) {
    CyclicSchedule() => _ScheduleType.cyclic,
    EveryNDaysSchedule() => _ScheduleType.everyNDays,
    AsNeededSchedule() => _ScheduleType.asNeeded,
    _ => _ScheduleType.daily,
  };
  late TimeOfDayValue _time =
      widget.existing?.schedule.reminderTime ?? const TimeOfDayValue(9, 0);
  late int _activeDays = switch (widget.existing?.schedule) {
    CyclicSchedule(:final activeDays) => activeDays,
    _ => 21,
  };
  late int _breakDays = switch (widget.existing?.schedule) {
    CyclicSchedule(:final breakDays) => breakDays,
    _ => 7,
  };
  late int _interval = switch (widget.existing?.schedule) {
    EveryNDaysSchedule(:final intervalDays) => intervalDays,
    _ => 7,
  };
  late LocalDate _start = widget.existing?.startDate ?? widget.today;
  bool _showError = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  MedicationSchedule get _schedule => switch (_type) {
    _ScheduleType.daily => DailySchedule(time: _time),
    _ScheduleType.cyclic => CyclicSchedule(
      activeDays: _activeDays,
      breakDays: _breakDays,
      time: _time,
    ),
    _ScheduleType.everyNDays => EveryNDaysSchedule(
      intervalDays: _interval,
      time: _time,
    ),
    _ScheduleType.asNeeded => const AsNeededSchedule(),
  };

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _showError = true);
      return;
    }
    final existing = widget.existing;
    final med = existing == null
        ? Medication(
            name: name,
            kind: _kind,
            schedule: _schedule,
            startDate: _start,
          )
        : existing.copyWith(
            name: name,
            kind: _kind,
            schedule: _schedule,
            startDate: _start,
          );
    Navigator.of(context).pop(med);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _time.hour, minute: _time.minute),
    );
    if (picked != null) {
      setState(() => _time = TimeOfDayValue(picked.hour, picked.minute));
    }
  }

  Future<void> _pickStart() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _start.toDateTimeUtc(),
      firstDate: widget.today.addDays(-365 * 2).toDateTimeUtc(),
      lastDate: widget.today.addDays(365).toDateTimeUtc(),
    );
    if (picked != null) {
      setState(() => _start = LocalDate.fromDateTime(picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final existing = widget.existing;
    String typeLabel(_ScheduleType t) => switch (t) {
      _ScheduleType.daily => l10n.scheduleDaily,
      _ScheduleType.cyclic => l10n.scheduleCyclic(_activeDays, _breakDays),
      _ScheduleType.everyNDays => l10n.scheduleEveryNDays(_interval),
      _ScheduleType.asNeeded => l10n.scheduleAsNeeded,
    };
    final timeText = MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay(hour: _time.hour, minute: _time.minute));

    return Scaffold(
      appBar: AppBar(
        title: Text(existing == null ? l10n.medsAddTitle : l10n.medsEditTitle),
        actions: [
          TextButton(
            key: const Key('saveMedication'),
            onPressed: _save,
            child: Text(l10n.actionSave),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          TextField(
            key: const Key('medicationName'),
            controller: _name,
            maxLength: 100,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.medsName,
              errorText: _showError ? l10n.medsNameRequired : null,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          Text(l10n.medsKind, style: text.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final k in MedicationKind.values)
                ChoiceChip(
                  key: Key('kind_${k.name}'),
                  label: Text(l10n.medicationKind(k)),
                  selected: k == _kind,
                  onSelected: (_) => setState(() => _kind = k),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(l10n.medsSchedule, style: text.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in _ScheduleType.values)
                ChoiceChip(
                  key: Key('schedule_${t.name}'),
                  label: Text(typeLabel(t)),
                  selected: t == _type,
                  onSelected: (_) => setState(() => _type = t),
                ),
            ],
          ),
          if (_type == _ScheduleType.cyclic) ...[
            const SizedBox(height: 16),
            DayStepper(
              label: l10n.medsActiveDays,
              value: _activeDays,
              min: 1,
              max: 365,
              onChanged: (v) => setState(() => _activeDays = v),
            ),
            const SizedBox(height: 8),
            DayStepper(
              label: l10n.medsBreakDays,
              value: _breakDays,
              min: 0,
              max: 365,
              onChanged: (v) => setState(() => _breakDays = v),
            ),
          ],
          if (_type == _ScheduleType.everyNDays) ...[
            const SizedBox(height: 16),
            DayStepper(
              label: l10n.medsInterval,
              value: _interval,
              min: 1,
              max: 366,
              onChanged: (v) => setState(() => _interval = v),
            ),
          ],
          if (_type != _ScheduleType.asNeeded) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              key: const Key('medicationTime'),
              onPressed: _pickTime,
              icon: const Icon(Icons.schedule),
              label: Text(l10n.medsTime(timeText)),
            ),
          ],
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const Key('medicationStart'),
            onPressed: _pickStart,
            icon: const Icon(Icons.event),
            label: Text(l10n.medsStarts(context.longDate(_start))),
          ),
          if (existing != null && existing.active) ...[
            const SizedBox(height: 24),
            TextButton.icon(
              key: const Key('stopMedication'),
              onPressed: () => Navigator.of(context).pop(
                existing.copyWith(
                  active: false,
                  endDate: widget.today.isBefore(existing.startDate)
                      ? existing.startDate
                      : widget.today,
                ),
              ),
              icon: const Icon(Icons.stop_circle_outlined),
              label: Text(l10n.medsStop),
            ),
          ],
        ],
      ),
    );
  }
}
