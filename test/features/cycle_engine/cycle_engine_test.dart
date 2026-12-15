import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/cycle_engine.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

import '../../fixtures/cycle_profiles.dart';

void main() {
  const engine = CycleEngine();
  final first = LocalDate(2026, 1, 1);

  CycleSnapshot analyze(
    List<Cycle> cycles, {
    required LocalDate today,
    LifeStage lifeStage = LifeStage.track,
    List<DateRange> pauses = const [],
    int typicalCycle = 28,
    int typicalPeriod = 5,
  }) => engine.analyze(
    EngineInput(
      cycles: cycles,
      today: today,
      lifeStage: lifeStage,
      pauses: pauses,
      typicalCycleLength: typicalCycle,
      typicalPeriodLength: typicalPeriod,
    ),
  );

  group('status', () {
    test('first-time user with no periods: noData, no prediction', () {
      final s = analyze([], today: first);
      expect(s.status, EngineStatus.noData);
      expect(s.nextPeriod, isNull);
      expect(s.cycleDay, isNull);
      expect(s.estimatedPeriodLength, 5);
    });

    test('one logged period: active, cold-start prediction', () {
      final s = analyze([Cycle(startDate: first)], today: first.addDays(3));
      expect(s.status, EngineStatus.active);
      expect(s.cycleDay, 4);
      expect(s.nextPeriod!.basis.isColdStart, isTrue);
      expect(s.nextPeriod!.confidence, Confidence.low);
    });

    test('pregnancy pauses predictions', () {
      final cycles = cyclesFrom(first, CycleProfiles.regular28);
      final s = analyze(
        cycles,
        today: cycles.last.startDate.addDays(40),
        lifeStage: LifeStage.pregnancy,
      );
      expect(s.status, EngineStatus.paused);
      expect(s.nextPeriod, isNull);
      expect(s.fertileWindow, isNull);
      expect(s.currentCycle, cycles.last);
    });

    test('postpartum pauses predictions', () {
      final s = analyze(
        [Cycle(startDate: first)],
        today: first.addDays(100),
        lifeStage: LifeStage.postpartum,
      );
      expect(s.status, EngineStatus.paused);
    });

    test('menopause: history kept, no predictions', () {
      final cycles = cyclesFrom(first, [30, 60]);
      final s = analyze(
        cycles,
        today: cycles.last.startDate.addDays(200),
        lifeStage: LifeStage.menopause,
      );
      expect(s.status, EngineStatus.notPredicting);
      expect(s.nextPeriod, isNull);
      expect(s.cycleDay, 201);
      expect(s.samples, hasLength(2));
    });

    test('menopause with no history is notPredicting, not noData', () {
      final s = analyze([], today: first, lifeStage: LifeStage.menopause);
      expect(s.status, EngineStatus.notPredicting);
    });

    test('late after the end of the predicted range', () {
      final cycles = cyclesFrom(first, CycleProfiles.regular28);
      final last = cycles.last.startDate;
      // Range is day 27..29 after the last start; day 32 is 4 days late.
      final s = analyze(cycles, today: last.addDays(32));
      expect(s.status, EngineStatus.late);
      expect(s.daysLate, 4);
      expect(s.daysUntilExpected, -4);
    });

    test('not late on the last day of the range', () {
      final cycles = cyclesFrom(first, CycleProfiles.regular28);
      final s = analyze(cycles, today: cycles.last.startDate.addDays(29));
      expect(s.status, EngineStatus.active);
      expect(s.daysLate, isNull);
    });

    test('periods logged in the future are ignored', () {
      final s = analyze([
        Cycle(startDate: first),
        Cycle(startDate: first.addDays(60)),
      ], today: first.addDays(10));
      expect(s.currentCycle!.startDate, first);
      expect(s.samples, isEmpty);
    });
  });

  group('samples and exclusions', () {
    test('cycle lengths are measured start to next start', () {
      final s = analyze(
        cyclesFrom(first, [28, 30, 26]),
        today: LocalDate(2026, 4, 1),
      );
      expect(s.samples.map((x) => x.lengthDays), [28, 30, 26]);
      expect(s.samples.every((x) => x.isUsed), isTrue);
    });

    test('cycles the user excluded are not used', () {
      final cycles = cyclesFrom(first, [28, 45, 28, 28]);
      cycles[1] = cycles[1].copyWith(excludeFromStats: true);
      final s = analyze(cycles, today: cycles.last.startDate);
      expect(s.samples[1].excludedBecause, ExclusionReason.userExcluded);
      expect(s.nextPeriod!.basis.cyclesUsed, 3);
      expect(s.nextPeriod!.predictedCycleLength, 28);
    });

    test('cycles overlapping a pregnancy are excluded', () {
      final cycles = cyclesFrom(first, [28, 300, 28, 28, 28]);
      final pregnancy = DateRange(first.addDays(40), first.addDays(300));
      final s = analyze(
        cycles,
        today: cycles.last.startDate,
        pauses: [pregnancy],
      );
      expect(s.samples[1].excludedBecause, ExclusionReason.lifeStagePause);
      expect(s.nextPeriod!.predictedCycleLength, 28);
    });

    test('bleeding under 10 days after a period is not a cycle', () {
      final cycles = cyclesFrom(first, [28, 7, 21, 28, 28]);
      final s = analyze(cycles, today: cycles.last.startDate);
      expect(s.samples[1].excludedBecause, ExclusionReason.implausiblyShort);
    });

    test('a skipped log in a regular history is detected and ignored', () {
      final cycles = cyclesFrom(first, [28, 28, 56, 28, 28, 28]);
      final s = analyze(cycles, today: cycles.last.startDate);
      expect(s.samples[2].excludedBecause, ExclusionReason.likelyMissedLog);
      expect(s.irregularity.suspectedMissedLogs, [s.samples[2]]);
      expect(s.nextPeriod!.predictedCycleLength, 28);
      expect(s.nextPeriod!.confidence, Confidence.high);
    });

    test('a triple-length gap is also detected', () {
      final cycles = cyclesFrom(first, [30, 30, 30, 91, 30]);
      final s = analyze(cycles, today: cycles.last.startDate);
      expect(s.samples[3].excludedBecause, ExclusionReason.likelyMissedLog);
    });

    test('long cycles in an irregular history are kept (PCOS-like)', () {
      final cycles = cyclesFrom(first, CycleProfiles.pcosLike);
      final s = analyze(cycles, today: cycles.last.startDate);
      expect(s.samples.every((x) => x.isUsed), isTrue);
      expect(s.irregularity.suspectedMissedLogs, isEmpty);
    });

    test('a gap of 4+ cycles is kept and flagged, never silently ignored', () {
      final cycles = cyclesFrom(first, [28, 28, 28, 28, 120]);
      final s = analyze(cycles, today: cycles.last.startDate);
      expect(s.samples.last.isUsed, isTrue);
      expect(s.irregularity.hasVeryLongCycles, isTrue);
    });
  });

  group('irregularity report', () {
    test('regular history has no flags', () {
      final cycles = cyclesFrom(first, CycleProfiles.regular28);
      final r = analyze(cycles, today: cycles.last.startDate).irregularity;
      expect(r.irregular, isFalse);
      expect(r.variationDays, 0);
      expect(r.hasShortCycles || r.hasLongCycles, isFalse);
    });

    test('short, long and irregular profiles are flagged', () {
      IrregularityReport report(List<int> lengths) {
        final c = cyclesFrom(first, lengths);
        return analyze(c, today: c.last.startDate).irregularity;
      }

      expect(report([20, 19, 20, 21, 20]).hasShortCycles, isTrue);
      expect(report(CycleProfiles.long).hasLongCycles, isTrue);
      expect(report(CycleProfiles.irregular).irregular, isTrue);
      expect(report(CycleProfiles.perimenopausal).irregular, isTrue);
    });

    test('fewer than 3 cycles: no variation reported', () {
      final c = cyclesFrom(first, [28, 40]);
      final r = analyze(c, today: c.last.startDate).irregularity;
      expect(r.variationDays, isNull);
      expect(r.irregular, isFalse);
    });
  });

  group('cycle day and phases (regular 28, 5-day period)', () {
    final cycles = cyclesFrom(first, CycleProfiles.regular28);
    final start = cycles.last.startDate;
    CycleSnapshot on(int cycleDay) =>
        analyze(cycles, today: start.addDays(cycleDay - 1));

    test('day 1 is the period start', () {
      expect(on(1).cycleDay, 1);
      expect(on(1).moonFraction, 0);
    });

    test('menstrual during the period', () {
      expect(on(1).phase, CyclePhase.menstrual);
      expect(on(5).phase, CyclePhase.menstrual);
    });

    test('follicular after the period, before ovulation', () {
      expect(on(6).phase, CyclePhase.follicular);
      expect(on(13).phase, CyclePhase.follicular);
    });

    test('ovulatory around estimated ovulation (day 15)', () {
      expect(on(14).phase, CyclePhase.ovulatory);
      expect(on(15).phase, CyclePhase.ovulatory);
      expect(on(16).phase, CyclePhase.ovulatory);
    });

    test('luteal after ovulation, including when late', () {
      expect(on(17).phase, CyclePhase.luteal);
      expect(on(28).phase, CyclePhase.luteal);
      expect(on(35).phase, CyclePhase.luteal);
    });

    test('moon fraction grows through the cycle and stops at 1', () {
      expect(on(15).moonFraction, closeTo(14 / 28, 1e-9));
      expect(on(60).moonFraction, 1.0);
    });

    test('a logged period end overrides the estimate', () {
      final c = [...cycles];
      c[c.length - 1] = c.last.copyWith(periodEndDate: start.addDays(1));
      final s = analyze(c, today: start.addDays(2));
      expect(s.phase, CyclePhase.follicular);
      expect(s.estimatedPeriodLength, 2);
    });
  });

  group('period length estimate', () {
    test('ongoing period uses the median of past periods', () {
      final cycles = [
        Cycle(startDate: first, periodEndDate: first.addDays(3)), // 4
        Cycle(
          startDate: first.addDays(28),
          periodEndDate: first.addDays(33),
        ), // 6
        Cycle(
          startDate: first.addDays(56),
          periodEndDate: first.addDays(61),
        ), // 6
        Cycle(startDate: first.addDays(84)), // ongoing
      ];
      final s = analyze(cycles, today: first.addDays(85));
      expect(s.estimatedPeriodLength, 6);
      expect(s.phase, CyclePhase.menstrual);
    });

    test('no ended periods uses the typical length', () {
      final s = analyze(
        [Cycle(startDate: first)],
        today: first,
        typicalPeriod: 7,
      );
      expect(s.estimatedPeriodLength, 7);
    });
  });

  group('fertile window', () {
    test('regular 28: ovulation ~14 days before the next period', () {
      final cycles = cyclesFrom(first, CycleProfiles.regular28);
      final start = cycles.last.startDate;
      final f = analyze(cycles, today: start).fertileWindow!;
      expect(f.estimatedOvulation, start.addDays(14));
      // Next period range day 27..29 → ovulation 11..17 → fertile 6..18.
      expect(f.ovulationRange, DateRange(start.addDays(11), start.addDays(17)));
      expect(f.window, DateRange(start.addDays(6), start.addDays(18)));
      expect(f.window.contains(f.estimatedOvulation), isTrue);
      expect(f.confidence, Confidence.high);
    });

    test('short cycles never place fertile days before the period ends', () {
      final cycles = cyclesFrom(first, [18, 18, 18, 18], periodLength: 6);
      final start = cycles.last.startDate;
      final f = analyze(cycles, today: start).fertileWindow!;
      expect(f.ovulationRange.start.isBefore(start.addDays(6)), isFalse);
      expect(f.window.start.isBefore(start), isFalse);
    });

    test('shown when trying to conceive', () {
      final cycles = cyclesFrom(first, CycleProfiles.regular28);
      final s = analyze(
        cycles,
        today: cycles.last.startDate,
        lifeStage: LifeStage.tryingToConceive,
      );
      expect(s.fertileWindow, isNotNull);
    });

    for (final MapEntry(key: name, value: lengths)
        in CycleProfiles.all.entries) {
      test('$name: window is ordered and inside the cycle', () {
        final cycles = cyclesFrom(first, lengths);
        final start = cycles.last.startDate;
        final s = analyze(cycles, today: start);
        final f = s.fertileWindow!;
        expect(f.window.start.isBefore(start), isFalse);
        expect(f.window.contains(f.ovulationRange.start), isTrue);
        expect(f.window.contains(f.ovulationRange.end), isTrue);
        expect(f.window.end.isBefore(s.nextPeriod!.range.end), isTrue);
      });
    }
  });

  group('every active snapshot has a range and a confidence', () {
    for (final MapEntry(key: name, value: lengths)
        in CycleProfiles.all.entries) {
      test(name, () {
        final cycles = cyclesFrom(first, lengths);
        for (var d = 0; d < 90; d += 7) {
          final s = analyze(cycles, today: cycles.last.startDate.addDays(d));
          expect(s.nextPeriod, isNotNull);
          expect(s.nextPeriod!.range.lengthInDays, greaterThanOrEqualTo(3));
          expect(Confidence.values, contains(s.nextPeriod!.confidence));
          expect(s.phase, isNotNull);
        }
      });
    }
  });

  test('deterministic: same input gives an equal snapshot', () {
    final cycles = cyclesFrom(first, CycleProfiles.irregular);
    final today = cycles.last.startDate.addDays(10);
    final a = analyze(cycles, today: today);
    final b = analyze(cycles.reversed.toList(), today: today);
    expect(a, b);
    expect(a.hashCode, b.hashCode);
  });

  test('performance: 10 years of history analysed in under 50 ms', () {
    final lengths = [for (var i = 0; i < 130; i++) 24 + (i * 7) % 12];
    final cycles = cyclesFrom(first, lengths);
    final today = cycles.last.startDate.addDays(5);
    analyze(cycles, today: today); // warm-up (JIT)
    final sw = Stopwatch()..start();
    const runs = 100;
    for (var i = 0; i < runs; i++) {
      analyze(cycles, today: today);
    }
    sw.stop();
    final perRunMs = sw.elapsedMicroseconds / runs / 1000;
    // Printed so the Phase 2 report can quote the real number.
    // ignore: avoid_print
    print(
      'cycle engine: ${perRunMs.toStringAsFixed(3)} ms per analysis '
      '(${cycles.length} cycles)',
    );
    expect(perRunMs, lessThan(50));
  });
}
