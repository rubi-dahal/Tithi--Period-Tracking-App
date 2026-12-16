import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/motion/motion.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/core/widgets/screen_title.dart';
import 'package:tithi/core/widgets/tithi_switch_tile.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/period_editor.dart';

/// What the editor did, so the calendar can confirm it.
enum PeriodEditResult { saved, deleted }

/// Opens the Add / Edit period page over the tabs. Returns what happened,
/// or null if the user backed out.
Future<PeriodEditResult?> openPeriodEditor(
  BuildContext context, {
  Cycle? editing,
  LocalDate? start,
  LocalDate? end,
  bool ongoing = false,
}) => Navigator.of(context, rootNavigator: true).push<PeriodEditResult>(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => PeriodEditorPage(
      editing: editing,
      initialStart: start,
      initialEnd: end,
      initialOngoing: ongoing,
    ),
  ),
);

/// Add or edit one period by its start and end dates, for any month or
/// year. Mistakes are explained as they happen; overlaps are merged only
/// when the user agrees; nothing logged is cleared without asking.
class PeriodEditorPage extends ConsumerStatefulWidget {
  const PeriodEditorPage({
    this.editing,
    this.initialStart,
    this.initialEnd,
    this.initialOngoing = false,
    super.key,
  });

  final Cycle? editing;
  final LocalDate? initialStart;
  final LocalDate? initialEnd;
  final bool initialOngoing;

  @override
  ConsumerState<PeriodEditorPage> createState() => _PeriodEditorPageState();
}

class _PeriodEditorPageState extends ConsumerState<PeriodEditorPage> {
  late LocalDate _start;
  LocalDate? _end;
  late bool _ongoing;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final today = ref.read(todayProvider);
    final editing = widget.editing;
    final typical = ref.read(settingsProvider).value?.averagePeriodLength ?? 5;
    _start = widget.initialStart ?? editing?.startDate ?? today;
    _ongoing = editing != null && widget.initialEnd == null
        ? editing.periodEndDate == null
        : widget.initialOngoing;
    _end = widget.initialEnd ?? editing?.periodEndDate;
    if (_end == null && !_ongoing) {
      final guess = _start.addDays(typical - 1);
      _end = guess.isAfter(today) ? today : guess;
    }
  }

  PeriodDraft get _draft => PeriodDraft(
    start: _start,
    end: _ongoing ? null : _end,
    editing: widget.editing,
  );

  List<Cycle> get _cycles => ref.read(cyclesProvider).value ?? const [];

  Future<void> _pickStart() async {
    final today = ref.read(todayProvider);
    final picked = await showDatePicker(
      context: context,
      initialDate: _start.toDateTimeUtc(),
      firstDate: DateTime.utc(today.year - PeriodEditor.maxYearsBack),
      lastDate: today.toDateTimeUtc(),
    );
    if (picked == null) return;
    setState(() {
      final length = _end == null ? 0 : _start.daysUntil(_end!);
      _start = LocalDate.fromDateTime(picked);
      // Keep the same length when the start moves.
      final end = _start.addDays(length < 0 ? 0 : length);
      _end = end.isAfter(today) ? today : end;
    });
  }

  Future<void> _pickEnd() async {
    final today = ref.read(todayProvider);
    final current = _end ?? _start;
    final picked = await showDatePicker(
      context: context,
      initialDate: (current.isBefore(_start) ? _start : current)
          .toDateTimeUtc(),
      firstDate: _start.toDateTimeUtc(),
      lastDate: today.toDateTimeUtc(),
    );
    if (picked != null) {
      setState(() => _end = LocalDate.fromDateTime(picked));
    }
  }

  String _range(Cycle c) {
    final end = c.periodEndDate;
    return end == null
        ? context.l10n.periodOngoingRange(context.shortYearDate(c.startDate))
        : context.l10n.periodRange(
            context.shortYearDate(c.startDate),
            context.shortYearDate(end),
          );
  }

  Future<Set<LocalDate>> _bleedingAround(List<Cycle> involved) {
    final today = ref.read(todayProvider);
    var from = _start;
    for (final c in involved) {
      if (c.startDate.isBefore(from)) from = c.startDate;
    }
    return ref.read(periodServiceProvider).bleedingDays(from, today);
  }

  Future<void> _save() async {
    if (_busy) return;
    final l10n = context.l10n;
    final today = ref.read(todayProvider);
    final cycles = _cycles;
    final check = PeriodEditor.check(_draft, existing: cycles, today: today);
    if (check is! PeriodValid) return;
    setState(() => _busy = true);
    try {
      final bleeding = await _bleedingAround([
        ...check.overlaps,
        ?widget.editing,
      ]);
      final plan = PeriodEditor.plan(
        _draft,
        check,
        existing: cycles,
        bleedingDays: bleeding,
        today: today,
      );
      if (!mounted) return;
      if (check.overlaps.isNotEmpty) {
        final merge = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l10n.periodMergeTitle),
            content: Text(
              l10n.periodMergeBody(check.overlaps.length, _range(plan.period)),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(l10n.actionCancel),
              ),
              FilledButton(
                key: const Key('periodMergeConfirm'),
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(l10n.periodMerge),
              ),
            ],
          ),
        );
        if (merge != true || !mounted) return;
      }
      var clear = const <LocalDate>[];
      if (plan.orphanedFlowDays.isNotEmpty) {
        final count = plan.orphanedFlowDays.length;
        final yes = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l10n.periodOrphanTitle),
            content: Text(l10n.periodOrphanBody(count)),
            actions: [
              TextButton(
                key: const Key('periodOrphanKeep'),
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(l10n.periodOrphanKeep),
              ),
              FilledButton(
                key: const Key('periodOrphanClear'),
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(l10n.periodOrphanClear),
              ),
            ],
          ),
        );
        if (yes == null || !mounted) return;
        if (yes) clear = plan.orphanedFlowDays;
      }
      await ref.read(periodServiceProvider).save(plan, clearFlowOn: clear);
      unawaited(ref.read(hapticsProvider).tap());
      if (mounted) Navigator.of(context).pop(PeriodEditResult.saved);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final editing = widget.editing;
    if (editing == null || _busy) return;
    final today = ref.read(todayProvider);
    final cycles = _cycles;
    final flowDays = PeriodEditor.flowDaysOf(
      editing,
      existing: cycles,
      bleedingDays: await _bleedingAround([editing]),
      today: today,
    );
    if (!mounted) return;
    final result = await showDialog<_DeleteChoice>(
      context: context,
      builder: (_) =>
          _DeleteDialog(range: _range(editing), flowDayCount: flowDays.length),
    );
    if (result == null || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(periodServiceProvider)
          .delete(editing, clearFlowOn: result.clearFlow ? flowDays : const []);
      if (mounted) Navigator.of(context).pop(PeriodEditResult.deleted);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final today = ref.watch(todayProvider);
    final cycles = ref.watch(cyclesProvider).value ?? const <Cycle>[];
    final check = PeriodEditor.check(_draft, existing: cycles, today: today);
    final end = _ongoing ? today : _end!;
    final days = _start.daysUntil(end) + 1;

    Widget note(Key key, IconData icon, String message, {Color? color}) =>
        Padding(
          key: key,
          padding: const EdgeInsets.only(top: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: text.bodyMedium?.copyWith(color: color),
                ),
              ),
            ],
          ),
        );

    return Scaffold(
      appBar: AppBar(
        title: ScreenTitle(
          widget.editing == null ? l10n.periodAddTitle : l10n.periodEditTitle,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(l10n.periodEditorIntro, style: text.bodyMedium),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              key: const Key('periodStart'),
              leading: const Icon(Icons.event_outlined),
              title: Text(l10n.periodStartLabel),
              subtitle: Text(context.fullDate(_start)),
              trailing: const Icon(Icons.edit_calendar_outlined),
              onTap: _pickStart,
            ),
          ),
          Card(
            child: TithiSwitchTile(
              key: const Key('periodOngoing'),
              secondary: const Icon(Icons.more_horiz),
              title: Text(l10n.periodOngoing),
              subtitle: Text(l10n.periodOngoingHint),
              value: _ongoing,
              onChanged: (on) => setState(() {
                _ongoing = on;
                if (!on && _end == null) _end = today;
              }),
            ),
          ),
          if (!_ongoing)
            Card(
              child: ListTile(
                key: const Key('periodEnd'),
                leading: const Icon(Icons.event_available_outlined),
                title: Text(l10n.periodEndLabel),
                subtitle: Text(context.fullDate(_end!)),
                trailing: const Icon(Icons.edit_calendar_outlined),
                onTap: _pickEnd,
              ),
            ),
          if (days > 0)
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 4),
              child: Text(
                _ongoing
                    ? l10n.periodLengthSoFar(days)
                    : l10n.periodLength(days),
                key: const Key('periodLength'),
                style: text.titleSmall,
              ),
            ),
          switch (check) {
            PeriodInvalid(:final problem) => note(
              const Key('periodProblem'),
              Icons.error_outline,
              switch (problem) {
                PeriodProblem.endBeforeStart =>
                  l10n.periodProblemEndBeforeStart,
                PeriodProblem.startInFuture => l10n.periodProblemStartInFuture,
                PeriodProblem.endInFuture => l10n.periodProblemEndInFuture,
                PeriodProblem.ongoingNotLatest =>
                  l10n.periodProblemOngoingNotLatest,
              },
              color: scheme.error,
            ),
            PeriodValid(:final warnings, :final overlaps) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (warnings.contains(PeriodWarning.longPeriod))
                  note(
                    const Key('periodLongWarning'),
                    Icons.info_outline,
                    l10n.periodWarningLong,
                  ),
                if (overlaps.isNotEmpty)
                  note(
                    const Key('periodOverlapNote'),
                    Icons.merge_type,
                    l10n.periodOverlapNote,
                  ),
              ],
            ),
          },
          const SizedBox(height: 24),
          FilledButton(
            key: const Key('periodSave'),
            onPressed: check is PeriodValid && !_busy ? _save : null,
            child: Text(l10n.actionSave),
          ),
          if (widget.editing != null) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const Key('periodDelete'),
              onPressed: _busy ? null : _delete,
              icon: const Icon(Icons.delete_outline),
              label: Text(l10n.periodDelete),
            ),
          ],
        ],
      ),
    );
  }
}

class _DeleteChoice {
  const _DeleteChoice({required this.clearFlow});
  final bool clearFlow;
}

class _DeleteDialog extends StatefulWidget {
  const _DeleteDialog({required this.range, required this.flowDayCount});

  final String range;
  final int flowDayCount;

  @override
  State<_DeleteDialog> createState() => _DeleteDialogState();
}

class _DeleteDialogState extends State<_DeleteDialog> {
  bool _clearFlow = true;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.periodDeleteTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.periodDeleteBody(widget.range)),
            if (widget.flowDayCount > 0)
              CheckboxListTile(
                key: const Key('periodDeleteClearFlow'),
                contentPadding: EdgeInsets.zero,
                value: _clearFlow,
                onChanged: (v) => setState(() => _clearFlow = v ?? false),
                title: Text(l10n.periodDeleteClearFlow(widget.flowDayCount)),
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
          key: const Key('periodDeleteConfirm'),
          onPressed: () => Navigator.of(context).pop(
            _DeleteChoice(clearFlow: _clearFlow && widget.flowDayCount > 0),
          ),
          child: Text(l10n.periodDelete),
        ),
      ],
    );
  }
}
