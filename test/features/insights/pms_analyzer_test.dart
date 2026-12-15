import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/insights/domain/pms_analyzer.dart';
import 'package:tithi/features/tracking/domain/symptom.dart';

/// Builds cycles and logs: for each cycle, what is logged on cycle days
/// 4–10 ("after") and in the 7 days before the next period ("before").
class _Fixture {
  _Fixture(this.cycleCount, {this.length = 28});

  final int cycleCount;
  final int length;
  final first = LocalDate(2026, 1, 5);
  final dayLogs = <DayLog>[];
  final symptomLogs = <SymptomLog>[];

  static const types = [
    SymptomType(id: 1, code: 'irritability', category: SymptomCategory.mood),
    SymptomType(id: 2, code: 'anxiety', category: SymptomCategory.mood),
    SymptomType(id: 3, code: 'bloating', category: SymptomCategory.digestion),
    SymptomType(
      id: 4,
      code: 'breast_tenderness',
      category: SymptomCategory.pain,
    ),
    SymptomType(id: 5, code: 'fatigue', category: SymptomCategory.body),
    SymptomType(id: 6, code: 'cravings', category: SymptomCategory.digestion),
    SymptomType(id: 7, code: 'headache', category: SymptomCategory.pain),
    SymptomType(id: 8, code: 'acne', category: SymptomCategory.skin),
    SymptomType(id: 99, code: 'custom_1', category: SymptomCategory.other),
  ];
  static int idOf(String code) => types.firstWhere((t) => t.code == code).id;

  List<Cycle> get cycles => [
    for (var i = 0; i <= cycleCount; i++)
      Cycle(
        startDate: first.addDays(i * length),
        periodEndDate: first.addDays(i * length + 4),
      ),
  ];

  LocalDate start(int cycle) => first.addDays(cycle * length);

  void log(LocalDate date, Map<String, SymptomSeverity> symptoms, {int? mood}) {
    dayLogs.add(DayLog(date: date, mood: mood ?? 3));
    for (final e in symptoms.entries) {
      symptomLogs.add(
        SymptomLog(date: date, symptomTypeId: idOf(e.key), severity: e.value),
      );
    }
  }

  /// Logs every day of both windows of [cycle].
  void cycle(
    int cycle, {
    required Map<String, SymptomSeverity> before,
    Map<String, SymptomSeverity> after = const {},
    int? moodBefore,
  }) {
    final s = start(cycle);
    for (var d = 3; d <= 9; d++) {
      log(s.addDays(d), after);
    }
    final next = start(cycle + 1);
    for (var d = 7; d >= 1; d--) {
      log(next.addDays(-d), before, mood: moodBefore);
    }
  }

  PmsReport analyze() => PmsAnalyzer.analyze(
    cycles: cycles,
    dayLogs: dayLogs,
    symptomLogs: symptomLogs,
    symptomTypes: types,
  );
}

const mild = SymptomSeverity.mild;
const moderate = SymptomSeverity.moderate;
const severe = SymptomSeverity.severe;

void main() {
  test('no logs: not enough data', () {
    final r = _Fixture(3).analyze();
    expect(r.pattern, PmsPattern.notEnoughData);
    expect(r.cyclesAnalyzed, 0);
  });

  test('one well-logged cycle is not enough', () {
    final f = _Fixture(3)
      ..cycle(0, before: {'bloating': moderate, 'fatigue': moderate});
    expect(f.analyze().pattern, PmsPattern.notEnoughData);
  });

  test('symptoms before periods that ease after: PMS pattern', () {
    final f = _Fixture(3);
    for (var c = 0; c < 3; c++) {
      f.cycle(
        c,
        before: {'bloating': moderate, 'breast_tenderness': mild},
        after: {'bloating': mild},
      );
    }
    final r = f.analyze();
    expect(r.pattern, PmsPattern.pms);
    expect(r.cyclesAnalyzed, 3);
    expect(r.cyclesSymptomatic, 3);
    expect(r.confidence, Confidence.medium);
    expect(r.topSymptoms, ['bloating', 'breast_tenderness']);
    expect(r.cycles.first.premenstrualMean, 3);
    expect(r.cycles.first.postmenstrualMean, 1);
  });

  test('symptoms all month long: no premenstrual pattern', () {
    final f = _Fixture(3);
    for (var c = 0; c < 3; c++) {
      f.cycle(
        c,
        before: {'bloating': moderate, 'fatigue': mild},
        after: {'bloating': moderate, 'fatigue': mild},
      );
    }
    expect(f.analyze().pattern, PmsPattern.none);
  });

  test('a small rise below the minimum score is not a pattern', () {
    final f = _Fixture(3);
    for (var c = 0; c < 3; c++) {
      f.cycle(c, before: {'bloating': mild});
    }
    expect(f.analyze().pattern, PmsPattern.none);
  });

  test('symptomatic in only 1 of 3 cycles: no pattern', () {
    final f = _Fixture(3)
      ..cycle(0, before: {'bloating': severe, 'fatigue': severe})
      ..cycle(1, before: {})
      ..cycle(2, before: {});
    final r = f.analyze();
    expect(r.pattern, PmsPattern.none);
    expect(r.cyclesSymptomatic, 1);
  });

  test('many symptoms with strong mood symptoms that clear after the '
      'period: PMDD-like pattern', () {
    final f = _Fixture(4);
    for (var c = 0; c < 4; c++) {
      f.cycle(
        c,
        before: {
          'irritability': severe,
          'anxiety': moderate,
          'bloating': moderate,
          'fatigue': moderate,
          'cravings': mild,
        },
      );
    }
    final r = f.analyze();
    expect(r.pattern, PmsPattern.pmddLike);
    expect(r.confidence, Confidence.high);
    expect(r.cycles.every((c) => c.pmddLike), isTrue);
    expect(r.cycles.first.strongMoodDays, 7);
  });

  test('low mood on the mood scale counts as a core mood symptom', () {
    final f = _Fixture(3);
    for (var c = 0; c < 3; c++) {
      f.cycle(
        c,
        before: {
          'bloating': moderate,
          'fatigue': moderate,
          'cravings': mild,
          'headache': mild,
        },
        moodBefore: 1,
      );
    }
    final r = f.analyze();
    expect(r.pattern, PmsPattern.pmddLike);
    expect(r.topSymptoms, contains('low_mood'));
  });

  test('many symptoms but no strong mood symptom: PMS, not PMDD-like', () {
    final f = _Fixture(3);
    for (var c = 0; c < 3; c++) {
      f.cycle(
        c,
        before: {
          'bloating': severe,
          'fatigue': moderate,
          'cravings': moderate,
          'headache': moderate,
          'acne': mild,
          'irritability': mild,
        },
      );
    }
    expect(f.analyze().pattern, PmsPattern.pms);
  });

  test('mood symptoms that continue after the period: not PMDD-like', () {
    final f = _Fixture(3);
    for (var c = 0; c < 3; c++) {
      f.cycle(
        c,
        before: {
          'irritability': severe,
          'anxiety': severe,
          'bloating': moderate,
          'fatigue': moderate,
          'cravings': moderate,
        },
        after: {'irritability': moderate},
      );
    }
    expect(f.analyze().pattern, PmsPattern.pms);
  });

  test('cycles with fewer than 3 logged days in a window are skipped', () {
    final f = _Fixture(3);
    for (var c = 0; c < 3; c++) {
      // Only 2 days logged before each period.
      final next = f.start(c + 1);
      f
        ..log(next.addDays(-2), {'bloating': severe})
        ..log(next.addDays(-1), {'bloating': severe});
      for (var d = 3; d <= 9; d++) {
        f.log(f.start(c).addDays(d), {});
      }
    }
    final r = f.analyze();
    expect(r.cyclesAnalyzed, 0);
    expect(r.pattern, PmsPattern.notEnoughData);
  });

  test('custom symptoms are not scored', () {
    final f = _Fixture(3);
    for (var c = 0; c < 3; c++) {
      final next = f.start(c + 1);
      for (var d = 7; d >= 1; d--) {
        f.dayLogs.add(DayLog(date: next.addDays(-d), mood: 3));
        f.symptomLogs.add(
          SymptomLog(
            date: next.addDays(-d),
            symptomTypeId: 99,
            severity: severe,
          ),
        );
      }
      for (var d = 3; d <= 9; d++) {
        f.log(f.start(c).addDays(d), {});
      }
    }
    expect(f.analyze().pattern, PmsPattern.none);
  });

  test('very short or very long cycles are skipped', () {
    final short = _Fixture(3, length: 16);
    for (var c = 0; c < 3; c++) {
      short.cycle(c, before: {'bloating': severe});
    }
    expect(short.analyze().cyclesAnalyzed, 0);
  });

  test('the result does not depend on the order of the cycles', () {
    final f = _Fixture(3);
    for (var c = 0; c < 3; c++) {
      f.cycle(c, before: {'bloating': moderate, 'fatigue': moderate});
    }
    final a = f.analyze();
    final b = PmsAnalyzer.analyze(
      cycles: f.cycles.reversed.toList(),
      dayLogs: f.dayLogs.reversed.toList(),
      symptomLogs: f.symptomLogs,
      symptomTypes: _Fixture.types,
    );
    expect(b.pattern, a.pattern);
    expect(b.cyclesSymptomatic, a.cyclesSymptomatic);
  });
}
