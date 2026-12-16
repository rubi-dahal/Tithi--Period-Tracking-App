import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/motion/motion.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/theme/tithi_tokens.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/core/widgets/screen_title.dart';
import 'package:tithi/features/data_export/data/file_gateway.dart';
import 'package:tithi/features/data_export/export_providers.dart';
import 'package:tithi/features/data_import/data/import_service.dart';
import 'package:tithi/features/data_import/domain/csv_reader.dart';
import 'package:tithi/features/data_import/domain/date_formats.dart';
import 'package:tithi/features/data_import/domain/import_plan.dart';
import 'package:tithi/features/data_import/import_providers.dart';

/// Settings → Import period history: pick a CSV file, say which column is
/// which, confirm the date format when it's ambiguous, preview what will
/// be added and skipped, import, and undo the last import.
class ImportScreen extends ConsumerStatefulWidget {
  const ImportScreen({super.key});

  @override
  ConsumerState<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends ConsumerState<ImportScreen> {
  String? _fileName;
  CsvTable? _table;
  ColumnMapping? _mapping;
  bool _preset = false;

  /// The user's answer when day-first and month-first both fit.
  DateLayout? _chosenLayout;
  ImportPlan? _plan;
  ImportBatch? _done;
  String? _error;
  bool _busy = false;

  void _reset() => setState(() {
    _fileName = null;
    _table = null;
    _mapping = null;
    _preset = false;
    _chosenLayout = null;
    _plan = null;
    _done = null;
    _error = null;
  });

  Future<void> _pick() async {
    final l10n = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final file = await ref
          .read(fileGatewayProvider)
          .pick(maxBytes: CsvReader.maxBytes);
      if (file == null) return;
      final table = CsvReader.read(file.bytes);
      if (table.rows.isEmpty) throw const CsvException(CsvProblem.empty);
      final guess = ColumnGuess.guess(table.header);
      setState(() {
        _fileName = file.name;
        _table = table;
        _preset = ColumnGuess.isTithiExport(table.header);
        _mapping =
            guess ?? const ColumnMapping(layout: ImportLayout.periods, date: 0);
        _chosenLayout = null;
      });
    } on FileTooLargeException {
      setState(() => _error = l10n.importErrorTooLarge);
    } on CsvException catch (e) {
      setState(
        () => _error = switch (e.problem) {
          CsvProblem.empty => l10n.importErrorEmpty,
          CsvProblem.tooLarge => l10n.importErrorTooLarge,
          CsvProblem.malformed => l10n.importErrorMalformed,
        },
      );
    } on Object catch (e) {
      debugPrint('Tithi: could not read the chosen file: ${e.runtimeType}');
      setState(() => _error = l10n.importErrorOpen);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  DateDetection _detect(CsvTable table, ColumnMapping mapping) =>
      DateFormats.detect([
        for (final row in table.rows)
          for (final c in mapping.dateColumns) row[c],
      ]);

  DateLayout? _layoutFor(DateDetection d) =>
      d.ambiguous ? _chosenLayout : d.best;

  Future<void> _preview() async {
    final table = _table;
    final mapping = _mapping;
    if (table == null || mapping == null) return;
    final layout = _layoutFor(_detect(table, mapping));
    if (layout == null) return;
    setState(() => _busy = true);
    try {
      final cycles = await ref.read(cycleRepositoryProvider).getAll();
      final logged = await ref.read(importServiceProvider).loggedDays();
      final settings = ref.read(settingsProvider).value;
      final plan = ImportPlanner.plan(
        table,
        mapping,
        layout,
        existing: cycles,
        loggedDays: logged,
        today: ref.read(todayProvider),
        typicalPeriodLength: settings?.averagePeriodLength ?? 5,
      );
      if (mounted) setState(() => _plan = plan);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _import() async {
    final plan = _plan;
    if (plan == null || plan.isEmpty) return;
    final l10n = context.l10n;
    setState(() => _busy = true);
    try {
      final batch = await ref
          .read(importServiceProvider)
          .apply(plan, fileName: _fileName ?? 'import.csv');
      unawaited(ref.read(hapticsProvider).tap());
      if (mounted) setState(() => _done = batch);
    } on Object catch (e) {
      debugPrint('Tithi: import failed: ${e.runtimeType}');
      if (mounted) setState(() => _error = l10n.importErrorSave);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _undo(ImportBatch batch) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        key: const Key('importUndoDialog'),
        title: Text(l10n.importUndoTitle),
        content: Text(l10n.importUndoBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            key: const Key('importUndoConfirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.importUndoConfirm),
          ),
        ],
      ),
    );
    if (yes != true) return;
    await ref.read(importServiceProvider).undo(batch.id);
    if (!mounted) return;
    _reset();
    messenger.showSnackBar(SnackBar(content: Text(l10n.importUndoDone)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final table = _table;
    final mapping = _mapping;
    final plan = _plan;
    final done = _done;
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.importTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          if (_error case final error?)
            Card(
              key: const Key('importError'),
              color: Theme.of(context).colorScheme.errorContainer,
              child: ListTile(
                leading: Icon(
                  Icons.error_outline,
                  color: Theme.of(context).colorScheme.onErrorContainer,
                ),
                title: Text(
                  error,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onErrorContainer,
                  ),
                ),
              ),
            ),
          if (done != null)
            ..._doneView(context, done)
          else if (table != null && mapping != null && plan != null)
            ..._previewView(context, plan)
          else if (table != null && mapping != null)
            ..._mappingView(context, table, mapping)
          else
            ..._introView(context),
        ],
      ),
    );
  }

  List<Widget> _introView(BuildContext context) {
    final l10n = context.l10n;
    final last = ref.watch(lastImportProvider).value;
    return [
      Text(l10n.importIntro),
      const SizedBox(height: TithiTokens.space4),
      FilledButton.icon(
        key: const Key('importPick'),
        onPressed: _busy ? null : _pick,
        icon: const Icon(Icons.upload_file_outlined),
        label: Text(l10n.importPick),
      ),
      if (last != null) ...[
        const SizedBox(height: TithiTokens.space5),
        Card(
          key: const Key('importLast'),
          child: Padding(
            padding: const EdgeInsets.all(TithiTokens.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.importLast(
                    last.periodCount,
                    context.longDate(LocalDate.fromDateTime(last.createdAt)),
                  ),
                ),
                const SizedBox(height: TithiTokens.space2),
                OutlinedButton.icon(
                  key: const Key('importUndo'),
                  onPressed: () => _undo(last),
                  icon: const Icon(Icons.undo),
                  label: Text(l10n.importUndo),
                ),
              ],
            ),
          ),
        ),
      ],
    ];
  }

  List<Widget> _mappingView(
    BuildContext context,
    CsvTable table,
    ColumnMapping mapping,
  ) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final detection = _detect(table, mapping);
    final layout = _layoutFor(detection);
    final periods = mapping.layout == ImportLayout.periods;

    void update(ColumnMapping m) => setState(() {
      _mapping = m;
      _chosenLayout = null;
    });

    Widget column(
      String key,
      String label,
      int? value,
      ValueChanged<int?> onChanged, {
      bool optional = true,
    }) => Padding(
      padding: const EdgeInsets.only(bottom: TithiTokens.space3),
      child: DropdownButtonFormField<int?>(
        key: Key('importCol_$key'),
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        items: [
          if (optional) DropdownMenuItem<int?>(child: Text(l10n.importColNone)),
          for (final (i, h) in table.header.indexed)
            DropdownMenuItem<int?>(
              value: i,
              child: Text(
                h.isEmpty ? '${i + 1}' : h,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        onChanged: onChanged,
      ),
    );

    final samples = [
      for (final row in table.rows)
        if (row[mapping.date].trim().isNotEmpty) row[mapping.date],
    ].take(3);

    return [
      Text(
        l10n.importFile(table.rows.length, _fileName ?? ''),
        style: text.titleMedium,
      ),
      if (_preset) ...[
        const SizedBox(height: TithiTokens.space2),
        Text(l10n.importTithiPreset, key: const Key('importPreset')),
      ],
      const SizedBox(height: TithiTokens.space4),
      Text(l10n.importLayout, style: text.titleSmall),
      const SizedBox(height: TithiTokens.space2),
      SegmentedButton<ImportLayout>(
        key: const Key('importLayout'),
        segments: [
          ButtonSegment(
            value: ImportLayout.periods,
            label: Text(l10n.importLayoutPeriods),
          ),
          ButtonSegment(
            value: ImportLayout.days,
            label: Text(l10n.importLayoutDays),
          ),
        ],
        selected: {mapping.layout},
        onSelectionChanged: (s) =>
            update(ColumnMapping(layout: s.first, date: mapping.date)),
      ),
      const SizedBox(height: TithiTokens.space4),
      column(
        'date',
        periods ? l10n.importColStart : l10n.importColDate,
        mapping.date,
        (v) => update(
          ColumnMapping(
            layout: mapping.layout,
            date: v ?? 0,
            end: mapping.end,
            flow: mapping.flow,
            periodMarker: mapping.periodMarker,
          ),
        ),
        optional: false,
      ),
      if (periods)
        column(
          'end',
          l10n.importColEnd,
          mapping.end,
          (v) => update(
            ColumnMapping(layout: mapping.layout, date: mapping.date, end: v),
          ),
        )
      else ...[
        column(
          'flow',
          l10n.importColFlow,
          mapping.flow,
          (v) => update(
            ColumnMapping(
              layout: mapping.layout,
              date: mapping.date,
              flow: v,
              periodMarker: mapping.periodMarker,
            ),
          ),
        ),
        column(
          'period',
          l10n.importColPeriod,
          mapping.periodMarker,
          (v) => update(
            ColumnMapping(
              layout: mapping.layout,
              date: mapping.date,
              flow: mapping.flow,
              periodMarker: v,
            ),
          ),
        ),
        if (!mapping.complete)
          Text(
            l10n.importNeedFlow,
            key: const Key('importNeedFlow'),
            style: text.bodySmall,
          ),
      ],
      const SizedBox(height: TithiTokens.space2),
      Text(l10n.importDateFormat, style: text.titleSmall),
      const SizedBox(height: TithiTokens.space2),
      if (detection.candidates.isEmpty)
        Text(l10n.importDateNone, key: const Key('importDateNone'))
      else ...[
        if (detection.ambiguous) ...[
          Text(l10n.importDateAsk, key: const Key('importDateAsk')),
          RadioGroup<DateLayout>(
            groupValue: _chosenLayout,
            onChanged: (v) => setState(() => _chosenLayout = v),
            child: Column(
              children: [
                RadioListTile<DateLayout>(
                  key: const Key('importDayFirst'),
                  contentPadding: EdgeInsets.zero,
                  value: DateLayout.dayFirst,
                  title: Text(l10n.importDayFirst),
                ),
                RadioListTile<DateLayout>(
                  key: const Key('importMonthFirst'),
                  contentPadding: EdgeInsets.zero,
                  value: DateLayout.monthFirst,
                  title: Text(l10n.importMonthFirst),
                ),
              ],
            ),
          ),
        ],
        // A live preview: how the first dates read with the current choice.
        if (layout != null)
          for (final raw in samples)
            Text(
              l10n.importDateRead(raw, _readAs(context, raw, layout)),
              key: Key('importSample_$raw'),
              style: text.bodyMedium,
            ),
      ],
      const SizedBox(height: TithiTokens.space4),
      FilledButton(
        key: const Key('importPreview'),
        onPressed: !_busy && mapping.complete && layout != null
            ? _preview
            : null,
        child: Text(l10n.importPreviewButton),
      ),
      TextButton(onPressed: _reset, child: Text(l10n.actionCancel)),
    ];
  }

  String _readAs(BuildContext context, String raw, DateLayout layout) {
    final d = DateFormats.parse(raw, layout);
    return d == null ? context.l10n.importNotADate : context.longDate(d);
  }

  List<Widget> _previewView(BuildContext context, ImportPlan plan) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    const shown = 20;
    final skipped = plan.skipped;
    return [
      Text(
        l10n.importWillAdd(plan.periods.length),
        key: const Key('importWillAdd'),
        style: text.titleMedium,
      ),
      for (final p in plan.periods.reversed.take(shown))
        Text(
          p.periodEndDate == null
              ? l10n.importNoEnd(context.longDate(p.startDate))
              : l10n.importRange(
                  context.longDate(p.startDate),
                  context.longDate(p.periodEndDate!),
                ),
        ),
      if (plan.periods.length > shown)
        Text(l10n.importMorePeriods(plan.periods.length - shown)),
      if (plan.flows.isNotEmpty) ...[
        const SizedBox(height: TithiTokens.space2),
        Text(
          l10n.importWillFlow(plan.flows.length),
          key: const Key('importWillFlow'),
        ),
      ],
      if (plan.estimatedEnd != null) ...[
        const SizedBox(height: TithiTokens.space2),
        Text(
          l10n.importEstimated(
            ref.read(settingsProvider).value?.averagePeriodLength ?? 5,
          ),
          key: const Key('importEstimated'),
        ),
      ],
      if (plan.flowDaysKept > 0) ...[
        const SizedBox(height: TithiTokens.space2),
        Text(l10n.importFlowKept(plan.flowDaysKept)),
      ],
      if (plan.unknownFlow > 0) ...[
        const SizedBox(height: TithiTokens.space2),
        Text(l10n.importUnknownFlow(plan.unknownFlow)),
      ],
      if (skipped.isNotEmpty) ...[
        const SizedBox(height: TithiTokens.space4),
        Text(
          l10n.importSkipped(skipped.length),
          key: const Key('importSkipped'),
          style: text.titleSmall,
        ),
        for (final s in skipped.take(50))
          Text(
            l10n.importSkipLine(s.line, _reason(l10n, s.reason)),
            style: text.bodySmall,
          ),
        if (skipped.length > 50)
          Text(l10n.importMorePeriods(skipped.length - 50)),
      ],
      const SizedBox(height: TithiTokens.space4),
      if (plan.isEmpty)
        Text(l10n.importNothing, key: const Key('importNothing')),
      FilledButton(
        key: const Key('importConfirm'),
        onPressed: !_busy && !plan.isEmpty ? _import : null,
        child: Text(l10n.importConfirm),
      ),
      TextButton(
        key: const Key('importBack'),
        onPressed: () => setState(() => _plan = null),
        child: Text(l10n.actionBack),
      ),
    ];
  }

  List<Widget> _doneView(BuildContext context, ImportBatch batch) {
    final l10n = context.l10n;
    return [
      Text(
        l10n.importDone(batch.periodCount),
        key: const Key('importDone'),
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: TithiTokens.space4),
      FilledButton(
        key: const Key('importFinish'),
        onPressed: () => Navigator.of(context).maybePop(),
        child: Text(l10n.importDoneButton),
      ),
      const SizedBox(height: TithiTokens.space2),
      OutlinedButton.icon(
        key: const Key('importUndo'),
        onPressed: () => _undo(batch),
        icon: const Icon(Icons.undo),
        label: Text(l10n.importUndo),
      ),
    ];
  }

  static String _reason(AppLocalizations l10n, SkipReason r) => switch (r) {
    SkipReason.noDate => l10n.importReasonNoDate,
    SkipReason.badDate => l10n.importReasonBadDate,
    SkipReason.endBeforeStart => l10n.importReasonEndBeforeStart,
    SkipReason.future => l10n.importReasonFuture,
    SkipReason.duplicateInFile => l10n.importReasonDuplicateInFile,
    SkipReason.overlapsInFile => l10n.importReasonOverlapsInFile,
    SkipReason.alreadyInTithi => l10n.importReasonAlreadyInTithi,
    SkipReason.overlapsTithi => l10n.importReasonOverlapsTithi,
  };
}
