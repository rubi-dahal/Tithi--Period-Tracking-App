import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/app/router.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/features/cycle_engine/cycle_engine_providers.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/insights/domain/pattern_detector.dart';
import 'package:tithi/features/insights/presentation/insight_widgets.dart';
import 'package:tithi/features/ml/domain/anomaly_detector.dart';
import 'package:tithi/features/ml/domain/correlation_engine.dart';
import 'package:tithi/features/ml/domain/mood_forecast.dart';
import 'package:tithi/features/ml/ml_insight_providers.dart';

/// Why the prediction is what it is, in one or two sentences.
List<String> predictionWhy(AppLocalizations l10n, PeriodPrediction p) => [
  if (p.source == PredictionSource.personalized) ...[
    l10n.mlModelPersonal(p.basis.cyclesUsed),
    if (p.basis.usedOvulationSignal) l10n.mlModelSignal,
    if (p.basis.lutealDays case final d?) l10n.mlModelLuteal(d),
  ] else
    switch (p.fallbackReason) {
      FallbackReason.coldStart => l10n.mlModelColdStart,
      FallbackReason.lowConfidence ||
      FallbackReason.implausible => l10n.mlModelUnsure,
      _ => l10n.mlModelStandard,
    },
];

String metricName(AppLocalizations l10n, ForecastMetric m) => switch (m) {
  ForecastMetric.mood => l10n.mlMetricMood,
  ForecastMetric.energy => l10n.mlMetricEnergy,
};

String anomalyText(AppLocalizations l10n, Anomaly a) {
  final usual = a.usualLow == a.usualHigh
      ? '${a.usualLow}'
      : l10n.mlRange(a.usualLow, a.usualHigh);
  return switch (a.metric) {
    AnomalyMetric.cycleLength => l10n.mlUnusualCycle(a.value, usual),
    AnomalyMetric.periodLength => l10n.mlUnusualPeriod(a.value, usual),
    AnomalyMetric.heavyDays => l10n.mlUnusualHeavy(a.value, usual),
  };
}

String linkText(AppLocalizations l10n, FactorLink link) =>
    switch ((link.pair, link.positive)) {
      (FactorPair.sleepMood, true) => l10n.mlLinkSleepMoodUp,
      (FactorPair.sleepMood, false) => l10n.mlLinkSleepMoodDown,
      (FactorPair.sleepEnergy, true) => l10n.mlLinkSleepEnergyUp,
      (FactorPair.sleepEnergy, false) => l10n.mlLinkSleepEnergyDown,
      (FactorPair.stressMood, true) => l10n.mlLinkStressMoodUp,
      (FactorPair.stressMood, false) => l10n.mlLinkStressMoodDown,
    };

String leadText(AppLocalizations l10n, SymptomLead lead) => l10n.mlLeadDays(
  l10n.symptom(lead.type),
  lead.daysBefore,
  lead.cyclesWith,
  lead.cyclesAnalyzed,
);

/// "Mood: likely better than usual on Dec 18, Dec 19" (or lower, or
/// steady) for each metric.
List<String> forecastLines(BuildContext context, MoodForecast f) {
  final l10n = context.l10n;
  final name = metricName(l10n, f.metric);
  String dates(List<ForecastedDay> days) =>
      days.map((d) => context.shortDate(d.date)).join(', ');
  return [
    if (f.goodDays.isNotEmpty) l10n.mlForecastGood(name, dates(f.goodDays)),
    if (f.lowDays.isNotEmpty) l10n.mlForecastLow(name, dates(f.lowDays)),
    if (f.goodDays.isEmpty && f.lowDays.isEmpty) l10n.mlForecastSteady(name),
  ];
}

/// Layer B: which estimate is used and why.
class PredictionModelCard extends ConsumerWidget {
  const PredictionModelCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final snapshot = ref.watch(cycleSnapshotProvider).value;
    final p = snapshot?.nextPeriod;
    final lines = switch (snapshot?.status) {
      EngineStatus.paused || EngineStatus.notPredicting => [l10n.mlModelPaused],
      _ when p == null => [l10n.mlModelNoData],
      _ => predictionWhy(l10n, p),
    };
    return InsightCard(
      cardKey: const Key('insightModel'),
      title: l10n.mlModelTitle,
      footer: p == null
          ? null
          : ConfidenceFooter(
              confidence: p.confidence,
              basedOn: l10n.insightsBasedOnCycles(p.basis.cyclesUsed),
            ),
      children: [
        for (final line in lines) Text(line),
        const SizedBox(height: 8),
        Text(l10n.mlModelHow, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

/// Layer C: the latest cycle or period outside the user's usual range.
class UnusualCard extends ConsumerWidget {
  const UnusualCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final result = ref.watch(anomaliesProvider);
    const key = Key('insightUnusual');
    return switch (result) {
      null => const SizedBox.shrink(),
      NeedsMoreData(:final have, :final need) => InsightCard(
        cardKey: key,
        title: l10n.mlUnusualTitle,
        children: [NeedsMoreRow(l10n.insightsNeedsCycles(have, need))],
      ),
      Ready(value: final found, :final confidence, :final basedOn) =>
        InsightCard(
          cardKey: key,
          title: l10n.mlUnusualTitle,
          footer: ConfidenceFooter(
            confidence: found.isEmpty ? confidence : found.first.confidence,
            basedOn: l10n.insightsBasedOnCycles(basedOn),
          ),
          children: [
            if (found.isEmpty) Text(l10n.mlUnusualNone),
            for (final a in found)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  anomalyText(l10n, a),
                  key: Key('unusual_${a.metric.name}'),
                ),
              ),
            if (found.isNotEmpty) ...[
              Text(l10n.mlUnusualAdvice),
              const SizedBox(height: 4),
              Text(
                l10n.noticeNotDiagnosis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
    };
  }
}

/// Layer D: symptoms that start at a regular time before the period.
class SymptomLeadsCard extends ConsumerWidget {
  const SymptomLeadsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    const key = Key('insightLeads');
    return switch (ref.watch(symptomLeadsProvider)) {
      null => const SizedBox.shrink(),
      NeedsMoreData(:final have, :final need) => InsightCard(
        cardKey: key,
        title: l10n.mlLeadsTitle,
        children: [NeedsMoreRow(l10n.insightsNeedsCycles(have, need))],
      ),
      Ready(value: final leads, :final confidence, :final basedOn) =>
        InsightCard(
          cardKey: key,
          title: l10n.mlLeadsTitle,
          footer: ConfidenceFooter(
            confidence: confidence,
            basedOn: l10n.insightsBasedOnCycles(basedOn),
          ),
          children: [
            if (leads.isEmpty) Text(l10n.mlLeadsNone),
            for (final lead in leads.take(5))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      leadText(l10n, lead),
                      key: Key('lead_${lead.type.code}'),
                    ),
                    Text(
                      l10n.confidence(lead.confidence),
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

/// Layer D: links between sleep, stress, mood and energy.
class FactorLinksCard extends ConsumerWidget {
  const FactorLinksCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final small = Theme.of(context).textTheme.bodySmall;
    const key = Key('insightLinks');
    return switch (ref.watch(factorLinksProvider)) {
      null => const SizedBox.shrink(),
      NeedsMoreData(:final have, :final need) => InsightCard(
        cardKey: key,
        title: l10n.mlLinksTitle,
        children: [NeedsMoreRow(l10n.mlLinksNeeds(have, need))],
      ),
      Ready(value: final links, :final confidence, :final basedOn) =>
        InsightCard(
          cardKey: key,
          title: l10n.mlLinksTitle,
          footer: ConfidenceFooter(
            confidence: confidence,
            basedOn: l10n.insightsBasedOnDays(basedOn),
          ),
          children: [
            if (links.isEmpty) Text(l10n.mlLinksNone),
            for (final link in links)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      linkText(l10n, link),
                      key: Key('link_${link.pair.name}'),
                    ),
                    Text(
                      l10n.mlLinkDays(
                        link.strong ? l10n.mlLinkStrong : l10n.mlLinkModerate,
                        link.days,
                      ),
                      style: small,
                    ),
                  ],
                ),
              ),
            if (links.isNotEmpty) Text(l10n.mlLinksCaution, style: small),
          ],
        ),
    };
  }
}

/// Layer E: likely good and low days in the next 2 weeks.
class ForecastCard extends ConsumerWidget {
  const ForecastCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final small = Theme.of(context).textTheme.bodySmall;
    final results = {
      for (final m in ForecastMetric.values)
        m: ref.watch(moodForecastProvider(m)),
    };
    if (results.values.any((r) => r == null)) return const SizedBox.shrink();
    final ready = [
      for (final r in results.values)
        if (r case Ready<MoodForecast>()) r,
    ];
    final best = ready.isEmpty
        ? null
        : ready.reduce((a, b) => a.basedOn >= b.basedOn ? a : b);
    return InsightCard(
      cardKey: const Key('insightForecast'),
      title: l10n.mlForecastTitle,
      footer: best == null
          ? null
          : ConfidenceFooter(
              confidence: best.confidence,
              basedOn: l10n.insightsBasedOnDays(best.basedOn),
            ),
      children: [
        for (final MapEntry(key: metric, value: r) in results.entries)
          switch (r!) {
            NeedsMoreData(:final have) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: NeedsMoreRow(
                l10n.mlForecastNeeds(metricName(l10n, metric), have),
              ),
            ),
            Ready(value: final f) => Padding(
              key: Key('forecast_${metric.name}'),
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final line in forecastLines(context, f)) Text(line),
                  Text(
                    l10n.mlForecastAccuracy((f.improvement * 100).round()),
                    style: small,
                  ),
                ],
              ),
            ),
          },
        Text(l10n.mlForecastHow, style: small),
      ],
    );
  }
}

/// Entry point to Ask Tithi.
class AskTithiCard extends StatelessWidget {
  const AskTithiCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Card(
      key: const Key('askTithiCard'),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: const Icon(Icons.chat_bubble_outline),
        title: Text(l10n.askTitle),
        subtitle: Text(l10n.askIntro),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push(Routes.ask),
      ),
    );
  }
}
