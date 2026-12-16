import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/core/widgets/screen_title.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/insights/domain/pattern_detector.dart';
import 'package:tithi/features/insights/presentation/insight_widgets.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';
import 'package:tithi/features/weight/domain/weight.dart';
import 'package:tithi/features/weight/presentation/weight_field.dart';

/// The weight log: latest weight, plain changes, a trend line, an optional
/// goal and how weight moves with the cycle. Neutral throughout: no BMI,
/// no "good" or "bad", no diet advice.
class WeightScreen extends ConsumerWidget {
  const WeightScreen({super.key});

  /// Days of history the trend chart shows, back from the latest weight.
  static const int chartDays = 90;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider).value;
    final weights = ref.watch(weightsProvider).value;
    final cycles = ref.watch(cyclesProvider).value;
    final Widget body;
    if (settings == null || weights == null || cycles == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (!settings.weightEnabled) {
      body = _TurnedOff(settings: settings);
    } else {
      final unit = settings.weightUnit;
      final latestFirst = weights.reversed.toList();
      body = ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(l10n.weightIntro),
          const SizedBox(height: 12),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.icon(
              key: const Key('addWeight'),
              onPressed: () => unawaited(showWeightEditor(context, ref)),
              icon: const Icon(Icons.add),
              label: Text(l10n.weightAdd),
            ),
          ),
          const SizedBox(height: 12),
          if (weights.isEmpty)
            Text(l10n.weightEmpty, key: const Key('weightEmpty'))
          else ...[
            _LatestCard(latest: weights.last, unit: unit),
            if (WeightAnalysis.sharpChange(weights))
              Card(
                key: const Key('weightSharpNote'),
                child: ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: Text(l10n.weightSharpNote),
                  subtitle: Text(l10n.noticeNotDiagnosis),
                ),
              ),
            _ChangesCard(weights: weights, unit: unit),
            if (weights.length >= 2)
              _TrendCard(
                weights: weights,
                unit: unit,
                goalKg: settings.goalWeightKg,
              ),
          ],
          _GoalCard(settings: settings, weights: weights),
          if (weights.isNotEmpty) ...[
            _PatternCard(
              result: PatternDetector.weightPattern(
                cycles: cycles,
                weightsKg: {for (final w in weights) w.date: w.kg},
                typicalPeriodLength: settings.averagePeriodLength,
              ),
              unit: unit,
            ),
            _SamePhaseCard(
              rows: WeightAnalysis.samePhase(
                cycles: cycles,
                entries: weights,
                typicalPeriodLength: settings.averagePeriodLength,
              ),
              unit: unit,
            ),
          ],
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              l10n.weightWaterNote,
              key: const Key('weightWaterNote'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          if (weights.isNotEmpty) ...[
            Semantics(
              header: true,
              child: Text(
                l10n.weightEntries,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 4),
            for (final e in latestFirst)
              ListTile(
                key: Key('weightEntry_${e.date.toIso()}'),
                contentPadding: EdgeInsets.zero,
                title: Text(context.weight(e.kg, unit)),
                subtitle: Text(context.fullDate(e.date)),
                trailing: const Icon(Icons.edit_outlined),
                onTap: () =>
                    unawaited(showWeightEditor(context, ref, editing: e)),
              ),
          ],
        ],
      );
    }
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.weightTitle)),
      body: body,
    );
  }
}

class _TurnedOff extends ConsumerWidget {
  const _TurnedOff({required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.weightOff,
              key: const Key('weightOff'),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(
              key: const Key('weightTurnOn'),
              onPressed: () async {
                final repo = ref.read(settingsRepositoryProvider);
                final latest = await repo.get();
                await repo.save(latest.copyWith(weightEnabled: true));
              },
              child: Text(l10n.weightTurnOn),
            ),
          ],
        ),
      ),
    );
  }
}

class _LatestCard extends StatelessWidget {
  const _LatestCard({required this.latest, required this.unit});

  final WeightEntry latest;
  final WeightUnit unit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Card(
      key: const Key('weightLatest'),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.weightLatest, style: text.titleMedium),
              Text(context.weight(latest.kg, unit), style: text.headlineMedium),
              Text(l10n.weightLatestOn(context.shortYearDate(latest.date))),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChangesCard extends StatelessWidget {
  const _ChangesCard({required this.weights, required this.unit});

  final List<WeightEntry> weights;
  final WeightUnit unit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final since = WeightAnalysis.sinceStart(weights);
    Widget row(String label, WeightChange? change, Key key) => MergeSemantics(
      key: key,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(label)),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                change == null
                    ? l10n.weightNoChange
                    : context.weightChange(change.kg, unit),
                textAlign: TextAlign.end,
              ),
            ),
          ],
        ),
      ),
    );
    return InsightCard(
      cardKey: const Key('weightChanges'),
      title: l10n.weightChanges,
      children: [
        for (final days in WeightAnalysis.windows)
          row(
            l10n.weightChangeOver(days),
            WeightAnalysis.changeOver(weights, days),
            Key('weightChange_$days'),
          ),
        row(
          l10n.weightSinceStart(context.shortYearDate(weights.first.date)),
          since,
          const Key('weightChange_start'),
        ),
      ],
    );
  }
}

class _TrendCard extends StatelessWidget {
  const _TrendCard({
    required this.weights,
    required this.unit,
    required this.goalKg,
  });

  final List<WeightEntry> weights;
  final WeightUnit unit;
  final double? goalKg;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final from = weights.last.date.addDays(-WeightScreen.chartDays);
    final shown = [
      for (final w in weights)
        if (!w.date.isBefore(from)) w,
    ];
    final points = shown.length >= 2
        ? shown
        : weights.sublist(weights.length - 2);
    final low = points.map((w) => w.kg).reduce(math.min);
    final high = points.map((w) => w.kg).reduce(math.max);
    return InsightCard(
      cardKey: const Key('weightTrend'),
      title: l10n.weightTrend,
      children: [
        Semantics(
          label: l10n.weightChartLabel(
            points.length,
            context.shortYearDate(points.first.date),
            context.shortYearDate(points.last.date),
            context.weight(low, unit),
            context.weight(high, unit),
          ),
          child: ExcludeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(context.weight(high, unit), style: text.bodySmall),
                SizedBox(
                  height: 160,
                  child: CustomPaint(
                    key: const Key('weightChart'),
                    painter: WeightChartPainter(
                      points: [for (final p in points) (p.date, p.kg)],
                      goalKg: goalKg,
                      line: scheme.primary,
                      goalLine: scheme.outline,
                      grid: scheme.outlineVariant,
                    ),
                  ),
                ),
                Text(context.weight(low, unit), style: text.bodySmall),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.shortYearDate(points.first.date),
                        style: text.bodySmall,
                      ),
                    ),
                    Text(
                      context.shortYearDate(points.last.date),
                      style: text.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// A plain line through the weights, by date. The goal, when set and near
/// enough to the weights to fit, is a dashed line.
class WeightChartPainter extends CustomPainter {
  WeightChartPainter({
    required this.points,
    required this.goalKg,
    required this.line,
    required this.goalLine,
    required this.grid,
  });

  /// Oldest first; at least two.
  final List<(LocalDate, double)> points;
  final double? goalKg;
  final Color line;
  final Color goalLine;
  final Color grid;

  @override
  void paint(Canvas canvas, Size size) {
    final first = points.first.$1;
    final span = math.max(1, first.daysUntil(points.last.$1));
    var low = points.map((p) => p.$2).reduce(math.min);
    var high = points.map((p) => p.$2).reduce(math.max);
    final goal = goalKg;
    // Show the goal only when it is within a sensible distance of the data,
    // so a far-off goal does not flatten the line.
    final showGoal =
        goal != null && (goal - (low + high) / 2).abs() <= (high - low) + 5;
    if (showGoal) {
      low = math.min(low, goal);
      high = math.max(high, goal);
    }
    final pad = math.max(0.5, (high - low) * 0.1);
    low -= pad;
    high += pad;
    double x(LocalDate d) => first.daysUntil(d) / span * size.width;
    double y(double kg) =>
        size.height - (kg - low) / (high - low) * size.height;

    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (final f in [0.0, 0.5, 1.0]) {
      canvas.drawLine(
        Offset(0, size.height * f),
        Offset(size.width, size.height * f),
        gridPaint,
      );
    }
    if (showGoal) {
      final gy = y(goal);
      final dash = Paint()
        ..color = goalLine
        ..strokeWidth = 1.5;
      for (var dx = 0.0; dx < size.width; dx += 10) {
        canvas.drawLine(
          Offset(dx, gy),
          Offset(math.min(dx + 5, size.width), gy),
          dash,
        );
      }
    }
    final path = Path();
    for (final (i, (d, kg)) in points.indexed) {
      final o = Offset(x(d), y(kg));
      i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = line
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
    final dot = Paint()..color = line;
    for (final (d, kg) in points) {
      canvas.drawCircle(Offset(x(d), y(kg)), 3.5, dot);
    }
  }

  @override
  bool shouldRepaint(WeightChartPainter old) =>
      old.goalKg != goalKg ||
      old.line != line ||
      old.goalLine != goalLine ||
      old.grid != grid ||
      !_samePoints(old.points, points);

  static bool _samePoints(
    List<(LocalDate, double)> a,
    List<(LocalDate, double)> b,
  ) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

class _GoalCard extends ConsumerWidget {
  const _GoalCard({required this.settings, required this.weights});

  final AppSettings settings;
  final List<WeightEntry> weights;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final unit = settings.weightUnit;
    final goalKg = settings.goalWeightKg;
    final progress = WeightAnalysis.goal(weights, goalKg);
    return InsightCard(
      cardKey: const Key('weightGoalCard'),
      title: l10n.weightGoal,
      children: [
        if (goalKg == null)
          Text(l10n.weightGoalNone)
        else ...[
          Text(l10n.weightGoalValue(context.weight(goalKg, unit))),
          if (progress != null) ...[
            const SizedBox(height: 8),
            LinearProgressIndicator(
              key: const Key('weightGoalProgress'),
              value: progress.fraction,
              semanticsLabel: l10n.weightGoal,
            ),
            const SizedBox(height: 4),
            Text(
              progress.reached
                  ? l10n.weightGoalReached
                  : l10n.weightGoalToGo(
                      context.weight(progress.remainingKg, unit),
                    ),
              key: const Key('weightGoalStatus'),
            ),
          ],
        ],
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            TextButton(
              key: const Key('weightGoalEdit'),
              onPressed: () => unawaited(_editGoal(context, ref, settings)),
              child: Text(
                goalKg == null ? l10n.weightGoalSet : l10n.weightGoalChange,
              ),
            ),
            if (goalKg != null)
              TextButton(
                key: const Key('weightGoalRemove'),
                onPressed: () async {
                  final repo = ref.read(settingsRepositoryProvider);
                  final latest = await repo.get();
                  await repo.save(latest.copyWith(goalWeightKg: null));
                },
                child: Text(l10n.weightGoalRemove),
              ),
          ],
        ),
      ],
    );
  }
}

Future<void> _editGoal(
  BuildContext context,
  WidgetRef ref,
  AppSettings settings,
) async {
  final kg = await showDialog<double>(
    context: context,
    builder: (_) =>
        _GoalDialog(initial: settings.goalWeightKg, unit: settings.weightUnit),
  );
  if (kg == null) return;
  final repo = ref.read(settingsRepositoryProvider);
  final latest = await repo.get();
  await repo.save(latest.copyWith(goalWeightKg: kg));
}

class _GoalDialog extends StatefulWidget {
  const _GoalDialog({required this.initial, required this.unit});

  final double? initial;
  final WeightUnit unit;

  @override
  State<_GoalDialog> createState() => _GoalDialogState();
}

class _GoalDialogState extends State<_GoalDialog> {
  late WeightInput _input = widget.initial == null
      ? const WeightEmpty()
      : WeightValid(widget.initial!);

  void _save() {
    if (_input case WeightValid(:final kg)) Navigator.of(context).pop(kg);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.weightGoal),
      content: SingleChildScrollView(
        child: WeightField(
          fieldKey: const Key('goalField'),
          kg: widget.initial,
          unit: widget.unit,
          autofocus: true,
          onChanged: (i) => setState(() => _input = i),
          onSubmitted: _save,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          key: const Key('weightGoalSave'),
          onPressed: _input is WeightValid ? _save : null,
          child: Text(l10n.actionSave),
        ),
      ],
    );
  }
}

class _PatternCard extends StatelessWidget {
  const _PatternCard({required this.result, required this.unit});

  final InsightResult<WeightPattern> result;
  final WeightUnit unit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final why = Text(
      l10n.weightPatternWhy,
      style: Theme.of(context).textTheme.bodySmall,
    );
    return switch (result) {
      NeedsMoreData(:final have, :final need) => InsightCard(
        cardKey: const Key('weightPattern'),
        title: l10n.weightPatternTitle,
        children: [
          NeedsMoreRow(l10n.weightNeedsCycles(have, need)),
          const SizedBox(height: 8),
          why,
        ],
      ),
      Ready(value: final p, :final confidence, :final basedOn) => InsightCard(
        cardKey: const Key('weightPattern'),
        title: l10n.weightPatternTitle,
        footer: ConfidenceFooter(
          confidence: confidence,
          basedOn: l10n.insightsBasedOnCycles(basedOn),
        ),
        children: [
          Text(
            p.risesBeforePeriod
                ? l10n.weightPatternRises(
                    context.weight(p.averageDifferenceKg, unit),
                    p.higherBefore,
                    p.compared,
                  )
                : l10n.weightPatternNone,
            key: const Key('weightPatternText'),
          ),
          const SizedBox(height: 8),
          why,
        ],
      ),
    };
  }
}

class _SamePhaseCard extends StatelessWidget {
  const _SamePhaseCard({required this.rows, required this.unit});

  final List<CyclePhaseWeights> rows;
  final WeightUnit unit;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return InsightCard(
      cardKey: const Key('weightSamePhase'),
      title: l10n.weightSamePhase,
      children: [
        Text(l10n.weightSamePhaseHint, style: text.bodySmall),
        for (final row in rows.reversed) ...[
          const SizedBox(height: 12),
          Text(
            l10n.weightSamePhaseCycle(context.shortYearDate(row.cycleStart)),
            style: text.titleSmall,
          ),
          for (final phase in CyclePhase.values)
            if (row.averages[phase] case final kg?)
              MergeSemantics(
                child: Row(
                  children: [
                    Expanded(child: Text(l10n.phase(phase))),
                    Text(context.weight(kg, unit)),
                  ],
                ),
              ),
        ],
      ],
    );
  }
}

/// Adds a weight, or edits [editing]. Saving onto a day that already has a
/// weight replaces it (one weight per day); the dialog says so first.
Future<void> showWeightEditor(
  BuildContext context,
  WidgetRef ref, {
  WeightEntry? editing,
}) async {
  final settings = await ref.read(settingsRepositoryProvider).get();
  if (!context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  final result = await showDialog<_EditorResult>(
    context: context,
    builder: (_) => _WeightDialog(
      editing: editing,
      unit: settings.weightUnit,
      today: ref.read(todayProvider),
      existing: {
        for (final w in ref.read(weightsProvider).value ?? <WeightEntry>[])
          w.date,
      },
    ),
  );
  if (result == null) return;
  final repo = ref.read(weightRepositoryProvider);
  switch (result) {
    case _Delete():
      await repo.deleteDay(editing!.date);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.weightDeleted)));
    case _Save(:final entry):
      if (editing != null && editing.date != entry.date) {
        await repo.deleteDay(editing.date);
      }
      await repo.save(entry);
  }
}

sealed class _EditorResult {
  const _EditorResult();
}

class _Save extends _EditorResult {
  const _Save(this.entry);
  final WeightEntry entry;
}

class _Delete extends _EditorResult {
  const _Delete();
}

class _WeightDialog extends StatefulWidget {
  const _WeightDialog({
    required this.editing,
    required this.unit,
    required this.today,
    required this.existing,
  });

  final WeightEntry? editing;
  final WeightUnit unit;
  final LocalDate today;
  final Set<LocalDate> existing;

  @override
  State<_WeightDialog> createState() => _WeightDialogState();
}

class _WeightDialogState extends State<_WeightDialog> {
  late LocalDate _date = widget.editing?.date ?? widget.today;
  late WeightInput _input = widget.editing == null
      ? const WeightEmpty()
      : WeightValid(widget.editing!.kg);

  bool get _replaces =>
      widget.existing.contains(_date) && _date != widget.editing?.date;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.toDateTimeUtc(),
      firstDate: DateTime(widget.today.year - 30),
      lastDate: widget.today.toDateTimeUtc(),
    );
    if (picked != null) setState(() => _date = LocalDate.fromDateTime(picked));
  }

  void _save() {
    if (_input case WeightValid(:final kg)) {
      Navigator.of(context).pop(_Save(WeightEntry(date: _date, kg: kg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(widget.editing == null ? l10n.weightAdd : l10n.weightEdit),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              key: const Key('weightDate'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_outlined),
              title: Text(l10n.weightDateLabel(context.shortYearDate(_date))),
              onTap: _pickDate,
            ),
            const SizedBox(height: 8),
            WeightField(
              kg: widget.editing?.kg,
              unit: widget.unit,
              label: l10n.weightField,
              autofocus: widget.editing == null,
              onChanged: (i) => setState(() => _input = i),
              onSubmitted: _save,
            ),
            if (_replaces) ...[
              const SizedBox(height: 8),
              Text(l10n.weightReplaceNote, key: const Key('weightReplaceNote')),
            ],
          ],
        ),
      ),
      actions: [
        if (widget.editing != null)
          TextButton(
            key: const Key('weightDeleteEntry'),
            onPressed: () => Navigator.of(context).pop(const _Delete()),
            child: Text(l10n.weightDelete),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          key: const Key('weightSave'),
          onPressed: _input is WeightValid ? _save : null,
          child: Text(l10n.actionSave),
        ),
      ],
    );
  }
}
