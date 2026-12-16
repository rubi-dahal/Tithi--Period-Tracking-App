import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/insights/domain/pattern_detector.dart';
import 'package:tithi/features/insights/domain/pms_analyzer.dart';
import 'package:tithi/features/insights/insights_providers.dart';

/// Patterns from the user's own logs. Every card shows how sure it is and
/// how much data it rests on, or how much more it needs; none is shown
/// from too little data. Anything that suggests a doctor says it is not a
/// diagnosis.
class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final report = ref.watch(patternReportProvider);
    final pms = ref.watch(pmsReportProvider);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.insightsTitle)),
      body: report == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                Text(l10n.insightsIntro),
                const SizedBox(height: 12),
                _CyclesCard(result: report.cycleStats),
                _SymptomTimingCard(result: report.symptomTimings),
                _PhaseAveragesCard(
                  cardKey: const Key('insightMood'),
                  title: l10n.insightsMood,
                  result: report.mood,
                ),
                _PhaseAveragesCard(
                  cardKey: const Key('insightEnergy'),
                  title: l10n.insightsEnergy,
                  result: report.energy,
                ),
                if (pms != null) _PmsInsightCard(report: pms),
                const SizedBox(height: 12),
                Text(l10n.insightsHowMeasured, style: text.bodySmall),
                const SizedBox(height: 4),
                Text(l10n.noticeNotDiagnosis, style: text.bodySmall),
              ],
            ),
    );
  }
}

/// A card with a title, content and a footer: the confidence and how much
/// data it rests on, or how much more is needed.
class _InsightCard extends StatelessWidget {
  const _InsightCard({
    required this.cardKey,
    required this.title,
    required this.children,
    this.footer,
  });

  final Key cardKey;
  final String title;
  final List<Widget> children;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      key: cardKey,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: text.titleMedium),
            ),
            const SizedBox(height: 8),
            ...children,
            if (footer != null) ...[const SizedBox(height: 12), footer!],
          ],
        ),
      ),
    );
  }
}

class _ConfidenceFooter extends StatelessWidget {
  const _ConfidenceFooter({required this.confidence, required this.basedOn});

  final Confidence confidence;
  final String basedOn;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 4,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Chip(
        avatar: const Icon(Icons.insights_outlined, size: 18),
        label: Text(context.l10n.confidence(confidence)),
      ),
      Text(basedOn, style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}

class _NeedsMore extends StatelessWidget {
  const _NeedsMore(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Icon(Icons.hourglass_empty, size: 20),
      const SizedBox(width: 8),
      Expanded(child: Text(message)),
    ],
  );
}

class _CyclesCard extends StatelessWidget {
  const _CyclesCard({required this.result});

  final InsightResult<CycleStatsInsight> result;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return switch (result) {
      NeedsMoreData(:final have, :final need) => _InsightCard(
        cardKey: const Key('insightCycles'),
        title: l10n.insightsCycles,
        children: [_NeedsMore(l10n.insightsNeedsCycles(have, need))],
      ),
      Ready(value: final s, :final confidence, :final basedOn) => _InsightCard(
        cardKey: const Key('insightCycles'),
        title: l10n.insightsCycles,
        footer: _ConfidenceFooter(
          confidence: confidence,
          basedOn: l10n.insightsBasedOnCycles(basedOn),
        ),
        children: [
          Text(l10n.insightsCycleAverage(s.averageLength)),
          Text(l10n.insightsCycleRange(s.shortest, s.longest)),
          if (s.averagePeriodLength case final p?)
            Text(l10n.insightsPeriodAverage(p)),
          const SizedBox(height: 8),
          if (s.irregular) ...[
            Text(
              l10n.insightsCyclesVary(s.variation),
              key: const Key('cyclesVary'),
            ),
            Text(
              l10n.noticeNotDiagnosis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ] else
            Text(l10n.insightsCyclesSteady),
        ],
      ),
    };
  }
}

class _SymptomTimingCard extends ConsumerWidget {
  const _SymptomTimingCard({required this.result});

  final InsightResult<List<SymptomTiming>> result;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return switch (result) {
      NeedsMoreData(:final have, :final need) => _InsightCard(
        cardKey: const Key('insightSymptoms'),
        title: l10n.insightsSymptomTiming,
        children: [_NeedsMore(l10n.insightsNeedsCycles(have, need))],
      ),
      Ready(value: final timings, :final confidence, :final basedOn) =>
        _InsightCard(
          cardKey: const Key('insightSymptoms'),
          title: l10n.insightsSymptomTiming,
          footer: _ConfidenceFooter(
            confidence: confidence,
            basedOn: l10n.insightsBasedOnCycles(basedOn),
          ),
          children: [
            if (timings.isEmpty) Text(l10n.insightsNoSymptomTiming),
            for (final t in timings.take(6))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.insightsSymptomInPhase(
                        l10n.symptom(t.type),
                        l10n.phase(t.phase),
                        t.cyclesInPhase,
                        t.cyclesWithSymptom,
                      ),
                      key: Key('timing_${t.type.code}'),
                    ),
                    Text(
                      l10n.confidence(t.confidence),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
          ],
        ),
    };
  }
}

class _PhaseAveragesCard extends StatelessWidget {
  const _PhaseAveragesCard({
    required this.cardKey,
    required this.title,
    required this.result,
  });

  final Key cardKey;
  final String title;
  final InsightResult<PhaseAverages> result;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = NumberFormat(
      '0.0',
      Localizations.localeOf(context).toString(),
    );
    return switch (result) {
      NeedsMoreData(:final have, :final need) => _InsightCard(
        cardKey: cardKey,
        title: title,
        children: [_NeedsMore(l10n.insightsNeedsDays(have, need))],
      ),
      Ready(value: final a, :final confidence, :final basedOn) => _InsightCard(
        cardKey: cardKey,
        title: title,
        footer: _ConfidenceFooter(
          confidence: confidence,
          basedOn: l10n.insightsBasedOnDays(basedOn),
        ),
        children: [
          if (a.lowest case final low?)
            Text(l10n.insightsLowHigh(l10n.phase(low), l10n.phase(a.highest!)))
          else
            Text(l10n.insightsSteady),
          const SizedBox(height: 8),
          for (final p in CyclePhase.values)
            if (a.averages[p] case final v?)
              Text(l10n.insightsPhaseAverage(l10n.phase(p), format.format(v))),
        ],
      ),
    };
  }
}

class _PmsInsightCard extends ConsumerWidget {
  const _PmsInsightCard({required this.report});

  final PmsReport report;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final types = ref.watch(symptomTypesProvider).value ?? const [];
    String name(String code) {
      for (final t in types) {
        if (t.code == code) return l10n.symptom(t);
      }
      return code == 'low_mood' ? l10n.symptom_low_mood : code;
    }

    final footer = _ConfidenceFooter(
      confidence: report.confidence,
      basedOn: l10n.insightsBasedOnCycles(report.cyclesAnalyzed),
    );
    return switch (report.pattern) {
      PmsPattern.notEnoughData => _InsightCard(
        cardKey: const Key('insightPms'),
        title: l10n.pmsTitle,
        children: [
          _NeedsMore(
            l10n.insightsNeedsCycles(
              report.cyclesAnalyzed,
              PmsAnalyzer.minCycles,
            ),
          ),
        ],
      ),
      PmsPattern.none => _InsightCard(
        cardKey: const Key('insightPms'),
        title: l10n.pmsTitle,
        footer: footer,
        children: [Text(l10n.insightsNoPms)],
      ),
      PmsPattern.pms || PmsPattern.pmddLike => _InsightCard(
        cardKey: const Key('insightPms'),
        title: l10n.pmsTitle,
        footer: footer,
        children: [
          Text(
            report.pattern == PmsPattern.pmddLike
                ? l10n.pmsPmddPattern(
                    report.cyclesSymptomatic,
                    report.cyclesAnalyzed,
                  )
                : l10n.pmsPattern(
                    report.cyclesSymptomatic,
                    report.cyclesAnalyzed,
                  ),
          ),
          if (report.topSymptoms.isNotEmpty)
            Text(l10n.pmsTopSymptoms(report.topSymptoms.map(name).join(', '))),
          Text(
            l10n.noticeNotDiagnosis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    };
  }
}
