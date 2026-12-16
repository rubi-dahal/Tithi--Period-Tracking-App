import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/core/widgets/screen_title.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/insights/domain/pattern_detector.dart';
import 'package:tithi/features/insights/domain/pms_analyzer.dart';
import 'package:tithi/features/ml/domain/assistant.dart';
import 'package:tithi/features/ml/domain/mood_forecast.dart';
import 'package:tithi/features/ml/ml_insight_providers.dart';
import 'package:tithi/features/ml/presentation/ml_cards.dart';

/// Ask Tithi (Layer F): opt-in questions and answers about the user's own
/// data, worked out on the phone with rules and templates. Questions are
/// kept only while the screen is open. The suggested questions appear on
/// the first visit only, and each one goes away once it has been asked.
class AssistantScreen extends ConsumerStatefulWidget {
  const AssistantScreen({this.initialIntent, super.key});

  /// A question to answer as soon as the screen opens, e.g. "Why is my
  /// period late?" from the Today card.
  final AssistantIntent? initialIntent;

  @override
  ConsumerState<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends ConsumerState<AssistantScreen> {
  final _turns = <({String question, AssistantAnswer answer})>[];
  final _field = TextEditingController();
  final _scroll = ScrollController();

  /// Whether the suggestion chips are shown on this visit: only when they
  /// were never seen before (or Settings asked to show them again).
  bool? _showTips;
  bool _savingSeen = false;
  bool _askedInitial = false;

  @override
  void dispose() {
    _field.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Saves that the suggestions were seen. It happens as soon as they are
  /// shown, not when the screen closes: closing Tithi from recent apps
  /// never runs closing code, and the tabs keep this screen alive. They
  /// stay for the rest of this visit. A failure only means they may show
  /// once more, so it is ignored.
  Future<void> _markTipsSeen() async {
    if (_savingSeen) return;
    _savingSeen = true;
    try {
      final repo = ref.read(settingsRepositoryProvider);
      final current = await repo.get();
      if (!current.askTithiSuggestionsSeen) {
        await repo.save(current.copyWith(askTithiSuggestionsSeen: true));
      }
    } on Object {
      return;
    } finally {
      _savingSeen = false;
    }
  }

  Future<void> _setEnabled(bool on) async {
    final settings = ref.read(settingsProvider).value;
    if (settings == null) return;
    await ref
        .read(settingsRepositoryProvider)
        .save(settings.copyWith(aiAssistantEnabled: on));
  }

  void _ask(String question, {AssistantIntent? intent}) {
    final context = ref.read(assistantContextProvider);
    if (context == null || question.trim().isEmpty) return;
    setState(() {
      _turns.add((
        question: question.trim(),
        answer: intent == null
            ? Assistant.answer(question, context)
            : AssistantAnswer(intent, context),
      ));
      _field.clear();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final initial = widget.initialIntent;
    if (initial != null &&
        !_askedInitial &&
        ref.watch(assistantContextProvider) != null) {
      _askedInitial = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _ask(suggestion(l10n, initial), intent: initial);
      });
    }
    final settings = ref.watch(settingsProvider).value;
    // Keep the answers' inputs computed while the screen is open.
    ref.watch(assistantContextProvider);
    if (settings == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!settings.aiAssistantEnabled) {
      return Scaffold(
        appBar: AppBar(title: ScreenTitle(l10n.askTitle)),
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Icon(Icons.chat_bubble_outline, size: 48),
            const SizedBox(height: 16),
            Text(
              l10n.askOptInTitle,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Text(l10n.askOptInBody),
            const SizedBox(height: 24),
            FilledButton(
              key: const Key('askTurnOn'),
              onPressed: () => _setEnabled(true),
              child: Text(l10n.askTurnOn),
            ),
          ],
        ),
      );
    }

    final seen = settings.askTithiSuggestionsSeen;
    // First build: show them if never seen. Later, a reset from Settings
    // (seen turned back off) brings them back even on this same screen.
    if (_showTips == null || (!seen && !_showTips!)) _showTips = !seen;
    // A suggestion leaves once its question was asked on this visit, by
    // tapping it or by typing the same question.
    final asked = {for (final t in _turns) t.answer.intent};
    final remaining = [
      for (final intent in Assistant.suggestions)
        if (!asked.contains(intent)) intent,
    ];
    final showTips = _showTips! && remaining.isNotEmpty;
    if (_showTips! && !seen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_markTipsSeen());
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: ScreenTitle(l10n.askTitle),
        actions: [
          PopupMenuButton<void>(
            key: const Key('askMenu'),
            itemBuilder: (context) => [
              PopupMenuItem(
                key: const Key('askTurnOff'),
                onTap: () => _setEnabled(false),
                child: Text(l10n.askTurnOff),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              children: [
                Text(l10n.askIntro),
                const SizedBox(height: 12),
                for (final (i, t) in _turns.indexed) ...[
                  _Bubble(text: t.question, mine: true),
                  _AnswerCard(answer: t.answer, key: Key('answer_$i')),
                ],
                if (showTips) ...[
                  const SizedBox(height: 8),
                  Text(
                    l10n.askSuggestions,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    key: const Key('askSuggestions'),
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final intent in remaining)
                        ActionChip(
                          key: Key('ask_${intent.name}'),
                          label: Text(suggestion(l10n, intent)),
                          onPressed: () =>
                              _ask(suggestion(l10n, intent), intent: intent),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('askField'),
                      controller: _field,
                      maxLength: 200,
                      textInputAction: TextInputAction.send,
                      onSubmitted: _ask,
                      decoration: InputDecoration(
                        hintText: l10n.askHint,
                        counterText: '',
                      ),
                    ),
                  ),
                  IconButton(
                    key: const Key('askSend'),
                    tooltip: l10n.askSend,
                    icon: const Icon(Icons.send),
                    onPressed: () => _ask(_field.text),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String suggestion(AppLocalizations l10n, AssistantIntent intent) =>
    switch (intent) {
      AssistantIntent.nextPeriod => l10n.askQ_nextPeriod,
      AssistantIntent.late => l10n.askQ_late,
      AssistantIntent.fertile => l10n.askQ_fertile,
      AssistantIntent.regularity => l10n.askQ_regularity,
      AssistantIntent.patterns => l10n.askQ_patterns,
      AssistantIntent.mood => l10n.askQ_mood,
      AssistantIntent.doctor => l10n.askQ_doctor,
      AssistantIntent.howItWorks ||
      AssistantIntent.crisis ||
      AssistantIntent.urgent ||
      AssistantIntent.unknown => l10n.askQ_howItWorks,
    };

class _Bubble extends StatelessWidget {
  const _Bubble({required this.text, required this.mine});

  final String text;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: const BoxConstraints(maxWidth: 320),
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Semantics(
          label: context.l10n.askYou,
          child: Text(text, style: TextStyle(color: scheme.onPrimaryContainer)),
        ),
      ),
    );
  }
}

class _AnswerCard extends StatelessWidget {
  const _AnswerCard({required this.answer, super.key});

  final AssistantAnswer answer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final danger =
        answer.intent == AssistantIntent.crisis ||
        answer.intent == AssistantIntent.urgent;
    return Card(
      color: danger ? scheme.errorContainer : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (danger)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Icon(
                  Icons.warning_amber,
                  color: scheme.onErrorContainer,
                ),
              ),
            for (final line in answerLines(context, answer))
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  line,
                  style: danger
                      ? TextStyle(color: scheme.onErrorContainer)
                      : null,
                ),
              ),
            const SizedBox(height: 4),
            Text(
              l10n.askDisclaimer,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: danger ? scheme.onErrorContainer : null),
            ),
          ],
        ),
      ),
    );
  }
}

/// The answer's sentences, built from the user's own data.
List<String> answerLines(BuildContext context, AssistantAnswer answer) {
  final l10n = context.l10n;
  final c = answer.context;
  final s = c.snapshot;
  final p = s.nextPeriod;
  final predicting =
      s.status != EngineStatus.paused && s.status != EngineStatus.notPredicting;
  String date(LocalDate d) => context.shortDate(d);

  List<String> statsLines() => switch (c.patterns?.cycleStats) {
    Ready(value: final st, :final confidence, :final basedOn) => [
      l10n.insightsCycleAverage(st.averageLength),
      l10n.insightsCycleRange(st.shortest, st.longest),
      if (st.irregular) ...[
        l10n.insightsCyclesVary(st.variation),
        l10n.noticeNotDiagnosis,
      ] else
        l10n.insightsCyclesSteady,
      '${l10n.confidence(confidence)} · ${l10n.insightsBasedOnCycles(basedOn)}',
    ],
    NeedsMoreData(:final have, :final need) => [
      l10n.insightsNeedsCycles(have, need),
    ],
    null => const [],
  };

  List<String> forecast(InsightResult<MoodForecast>? r, ForecastMetric m) =>
      switch (r) {
        Ready(value: final f, :final confidence) => [
          ...forecastLines(context, f),
          l10n.confidence(confidence),
        ],
        NeedsMoreData(:final have) => [
          l10n.mlForecastNeeds(metricName(l10n, m), have),
        ],
        null => const [],
      };

  switch (answer.intent) {
    case AssistantIntent.crisis:
      return [l10n.askCrisis];
    case AssistantIntent.urgent:
      return [l10n.askUrgent];
    case AssistantIntent.nextPeriod:
      if (!predicting) return [l10n.askPaused];
      if (p == null) return [l10n.askNoPrediction];
      return [
        l10n.askNextPeriod(
          date(p.range.start),
          date(p.range.end),
          l10n.confidence(p.confidence),
        ),
        ...predictionWhy(l10n, p),
      ];
    case AssistantIntent.late:
      if (!predicting) return [l10n.askPaused];
      if (p == null) return [l10n.askNoPrediction];
      return [
        if (s.status == EngineStatus.late)
          l10n.askLate(s.daysLate ?? 0)
        else
          l10n.askNotLate(date(p.range.start), date(p.range.end)),
        l10n.askLateReasons,
      ];
    case AssistantIntent.fertile:
      final w = s.fertileWindow;
      return [
        if (predicting && w != null)
          l10n.askFertile(
            date(w.window.start),
            date(w.window.end),
            date(w.estimatedOvulation),
          )
        else
          l10n.askNoFertile,
        l10n.homeFertileDisclaimer,
      ];
    case AssistantIntent.regularity:
      final lines = statsLines();
      return lines.isEmpty ? [l10n.askPatternsNone] : lines;
    case AssistantIntent.patterns:
      final lines = [
        if (c.leads case Ready(value: final leads))
          for (final lead in leads.take(3))
            '${leadText(l10n, lead)} (${l10n.confidence(lead.confidence)})',
        if (c.patterns?.symptomTimings case Ready(value: final timings))
          for (final t in timings.take(3))
            l10n.insightsSymptomInPhase(
              l10n.symptom(t.type),
              l10n.phase(t.phase),
              t.cyclesInPhase,
              t.cyclesWithSymptom,
            ),
        if (c.links case Ready(value: final links)) ...[
          for (final link in links.take(3)) linkText(l10n, link),
          if (links.isNotEmpty) l10n.mlLinksCaution,
        ],
      ];
      return lines.isEmpty ? [l10n.askPatternsNone] : lines;
    case AssistantIntent.mood:
      return [
        ...forecast(c.moodForecast, ForecastMetric.mood),
        ...forecast(c.energyForecast, ForecastMetric.energy),
      ];
    case AssistantIntent.doctor:
      final items = [
        if (c.patterns?.cycleStats case Ready(value: final st)) ...[
          l10n.insightsCycleAverage(st.averageLength),
          l10n.insightsCycleRange(st.shortest, st.longest),
        ],
        if (c.anomalies case Ready(value: final found))
          for (final a in found) anomalyText(l10n, a),
        if (c.pms case PmsReport(pattern: PmsPattern.pms) && final r)
          l10n.pmsPattern(r.cyclesSymptomatic, r.cyclesAnalyzed),
        if (c.pms case PmsReport(pattern: PmsPattern.pmddLike) && final r)
          l10n.pmsPmddPattern(r.cyclesSymptomatic, r.cyclesAnalyzed),
        if (c.leads case Ready(value: final leads))
          for (final lead in leads.take(3)) leadText(l10n, lead),
      ];
      return items.isEmpty
          ? [l10n.askDoctorNothing]
          : [l10n.askDoctorIntro, for (final i in items) '• $i'];
    case AssistantIntent.howItWorks:
      return [l10n.askHowItWorks, if (p != null) ...predictionWhy(l10n, p)];
    case AssistantIntent.unknown:
      return [l10n.askUnknown];
  }
}
