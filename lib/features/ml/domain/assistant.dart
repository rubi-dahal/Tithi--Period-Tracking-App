import 'package:meta/meta.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/insights/domain/pattern_detector.dart';
import 'package:tithi/features/insights/domain/pms_analyzer.dart';
import 'package:tithi/features/ml/domain/anomaly_detector.dart';
import 'package:tithi/features/ml/domain/correlation_engine.dart';
import 'package:tithi/features/ml/domain/mood_forecast.dart';

/// What a question is about.
enum AssistantIntent {
  crisis,
  urgent,
  late,
  nextPeriod,
  fertile,
  regularity,
  patterns,
  mood,
  doctor,
  howItWorks,
  unknown,
}

/// Everything the assistant may use: the user's own summarised data,
/// already computed on the phone. Nothing is sent anywhere.
@immutable
class AssistantContext {
  const AssistantContext({
    required this.snapshot,
    this.patterns,
    this.anomalies,
    this.leads,
    this.links,
    this.moodForecast,
    this.energyForecast,
    this.pms,
  });

  final CycleSnapshot snapshot;
  final PatternReport? patterns;
  final InsightResult<List<Anomaly>>? anomalies;
  final InsightResult<List<SymptomLead>>? leads;
  final InsightResult<List<FactorLink>>? links;
  final InsightResult<MoodForecast>? moodForecast;
  final InsightResult<MoodForecast>? energyForecast;
  final PmsReport? pms;
}

/// An answer: the intent plus the context it is built from. The screen
/// turns it into words (and always adds the disclaimer).
@immutable
class AssistantAnswer {
  const AssistantAnswer(this.intent, this.context);

  final AssistantIntent intent;
  final AssistantContext context;
}

/// Layer F: on-device templates and rules. It matches the question to an
/// intent with keyword rules, then answers from the user's own data. Safety
/// comes first: crisis and urgent symptoms are checked before anything else,
/// and always get a "please get help now" answer.
///
/// English keywords only for now; the suggested questions work in any
/// language because they carry their intent.
abstract final class Assistant {
  /// Checked in this order; the first match wins.
  static const List<(AssistantIntent, List<String>)> rules = [
    (
      AssistantIntent.crisis,
      [
        'suicid',
        'kill myself',
        'end my life',
        'self harm',
        'self-harm',
        'hurt myself',
        'want to die',
      ],
    ),
    (
      AssistantIntent.urgent,
      [
        'faint',
        'passed out',
        'soak',
        'unbearable',
        'severe pain',
        'worst pain',
        "can't breathe",
        'cannot breathe',
        'chest pain',
        'bleeding heavily',
        'heavy bleeding',
        'pregnant and bleeding',
        'bleeding while pregnant',
        'high fever',
      ],
    ),
    (
      AssistantIntent.late,
      [r'late$', 'missed', 'delayed', 'overdue', 'skipped'],
    ),
    (
      AssistantIntent.fertile,
      ['fertile', 'ovulat', 'conceive', 'get pregnant', 'chance of pregnancy'],
    ),
    (
      AssistantIntent.doctor,
      [
        'doctor',
        'appointment',
        r'gp$',
        'gynae',
        'gyne',
        'clinic',
        'nurse',
        'midwife',
      ],
    ),
    (
      AssistantIntent.mood,
      ['mood', 'energy', 'tired', 'feel', 'good day', 'low day', 'forecast'],
    ),
    (
      AssistantIntent.patterns,
      [
        'pattern',
        'symptom',
        'headache',
        'cramp',
        'acne',
        'bloat',
        'trend',
        'notice',
        'unusual',
      ],
    ),
    (
      AssistantIntent.regularity,
      ['regular', 'irregular', 'cycle length', 'how long', 'vary', 'average'],
    ),
    (
      AssistantIntent.nextPeriod,
      ['next period', 'when', 'period start', 'period come', r'due$', 'expect'],
    ),
    (
      AssistantIntent.howItWorks,
      [
        'how do you',
        'how does',
        'predict',
        'privacy',
        'private',
        'data',
        'accura',
        r'ai$',
        'model',
      ],
    ),
  ];

  /// Suggested questions, shown as chips, each with its intent.
  static const List<AssistantIntent> suggestions = [
    AssistantIntent.nextPeriod,
    AssistantIntent.late,
    AssistantIntent.fertile,
    AssistantIntent.regularity,
    AssistantIntent.patterns,
    AssistantIntent.mood,
    AssistantIntent.doctor,
    AssistantIntent.howItWorks,
  ];

  /// Keywords match at the start of a word ("ovulat" matches "ovulating");
  /// a trailing $ means the whole word ("late$" does not match "ovulate").
  static AssistantIntent classify(String question) {
    final q = question.toLowerCase().replaceAll('’', "'");
    for (final (intent, words) in rules) {
      if (words.any((w) => _pattern(w).hasMatch(q))) return intent;
    }
    return AssistantIntent.unknown;
  }

  static RegExp _pattern(String keyword) {
    final whole = keyword.endsWith(r'$');
    final word = RegExp.escape(
      whole ? keyword.substring(0, keyword.length - 1) : keyword,
    );
    return RegExp(whole ? '\\b$word\\b' : '\\b$word');
  }

  static AssistantAnswer answer(String question, AssistantContext context) =>
      AssistantAnswer(classify(question), context);
}
