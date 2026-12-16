import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/app/router.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/widgets/screen_title.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/insights/domain/pattern_detector.dart';
import 'package:tithi/features/insights/domain/pms_analyzer.dart';
import 'package:tithi/features/insights/insights_providers.dart';
import 'package:tithi/features/insights/presentation/insight_widgets.dart';
import 'package:tithi/features/ml/presentation/ml_cards.dart';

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
      appBar: AppBar(title: ScreenTitle(l10n.insightsTitle)),
      body: report == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                Text(l10n.insightsIntro),
                const SizedBox(height: 12),
                const AskTithiCard(),
                const PredictionModelCard(),
                _CyclesCard(result: report.cycleStats),
                const UnusualCard(),
                _SymptomTimingCard(result: report.symptomTimings),
                const SymptomLeadsCard(),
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
                const FactorLinksCard(),
                const _WeightCard(),
                const ForecastCard(),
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

class _CyclesCard extends StatelessWidget {
  const _CyclesCard({required this.result});

  final InsightResult<CycleStatsInsight> result;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return switch (result) {
      NeedsMoreData(:final have, :final need) => InsightCard(
        cardKey: const Key('insightCycles'),
        title: l10n.insightsCycles,
        children: [NeedsMoreRow(l10n.insightsNeedsCycles(have, need))],
      ),
      Ready(value: final s, :final confidence, :final basedOn) => InsightCard(
        cardKey: const Key('insightCycles'),
        title: l10n.insightsCycles,
        footer: ConfidenceFooter(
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
      NeedsMoreData(:final have, :final need) => InsightCard(
        cardKey: const Key('insightSymptoms'),
        title: l10n.insightsSymptomTiming,
        children: [NeedsMoreRow(l10n.insightsNeedsCycles(have, need))],
      ),
      Ready(value: final timings, :final confidence, :final basedOn) =>
        InsightCard(
          cardKey: const Key('insightSymptoms'),
          title: l10n.insightsSymptomTiming,
          footer: ConfidenceFooter(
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
      NeedsMoreData(:final have, :final need) => InsightCard(
        cardKey: cardKey,
        title: title,
        children: [NeedsMoreRow(l10n.insightsNeedsDays(have, need))],
      ),
      Ready(value: final a, :final confidence, :final basedOn) => InsightCard(
        cardKey: cardKey,
        title: title,
        footer: ConfidenceFooter(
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

    final footer = ConfidenceFooter(
      confidence: report.confidence,
      basedOn: l10n.insightsBasedOnCycles(report.cyclesAnalyzed),
    );
    return switch (report.pattern) {
      PmsPattern.notEnoughData => InsightCard(
        cardKey: const Key('insightPms'),
        title: l10n.pmsTitle,
        children: [
          NeedsMoreRow(
            l10n.insightsNeedsCycles(
              report.cyclesAnalyzed,
              PmsAnalyzer.minCycles,
            ),
          ),
        ],
      ),
      PmsPattern.none => InsightCard(
        cardKey: const Key('insightPms'),
        title: l10n.pmsTitle,
        footer: footer,
        children: [Text(l10n.insightsNoPms)],
      ),
      PmsPattern.pms || PmsPattern.pmddLike => InsightCard(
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

/// Shown only when weight tracking is on; opens the Weight screen.
class _WeightCard extends ConsumerWidget {
  const _WeightCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider).value;
    if (settings == null || !settings.weightEnabled) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final weights = ref.watch(weightsProvider).value ?? const [];
    return Card(
      key: const Key('insightWeight'),
      child: ListTile(
        leading: const Icon(Icons.monitor_weight_outlined),
        title: Text(l10n.weightInsightCard),
        subtitle: Text(
          weights.isEmpty
              ? l10n.weightInsightNone
              : l10n.weightInsightLatest(
                  context.weight(weights.last.kg, settings.weightUnit),
                ),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push(Routes.weight),
      ),
    );
  }
}
