# Phase 2 Report: Cycle Engine (Baseline Predictor, Layer A)

**Date:** 2026-12-15

## 1. What was delivered

All the engine code is pure Dart in `lib/features/cycle_engine/domain/`. It never reads the clock or the database, so the same input always gives the same output.

| File | Role |
|---|---|
| `prediction.dart` | Result types: `DateRange`, `Confidence` (low/medium/high), `PeriodPrediction` (range, expected day, confidence, basis), `FertileWindow`, `CyclePhase`, `EngineStatus`, `CycleSample` with `ExclusionReason`, `IrregularityReport`, `CycleSnapshot` |
| `stats.dart` | Mean, median, weighted mean, sample SD, coefficient of variation |
| `baseline_predictor.dart` | **Layer A.** A `PeriodPredictor` interface, which the personalized model implements in Phase 6, and the baseline algorithm |
| `cycle_engine.dart` | Measures cycles, excludes the ones that shouldn't count, then works out the cycle day, phase, moon fraction, late status, fertile window and irregularities |
| `../cycle_engine_providers.dart` | `cycleSnapshotProvider`: the live snapshot built from cycles, settings and today's date |

### How the baseline predicts

1. **Cycle lengths** are measured from each period start to the next. Cycles are left out of the averages (with the reason recorded) when:
   - the user excluded them
   - they overlap a pregnancy or postpartum time
   - they are shorter than 10 days (likely mid-cycle bleeding)
   - in an otherwise regular history, they are about **2× or 3×** a normal cycle (likely a missed log)
2. **Weighted moving average** of the last 6 cycles, with weights 1…6 so recent cycles count most.
3. **Cold start:** with fewer than 3 cycles, the typical length from onboarding is blended in with weight (3 − n), and the result is marked as a cold start so the UI can say so.
4. **Irregular history** (recent cycles vary by 8+ days): the centre is the average of the weighted mean and the median, so one extreme cycle can't swing it.
5. **Range** = expected day ± the standard deviation rounded up. The floors are 4 days with no history, 3.5 with one cycle, 2.5 with two and 1 day after that; the range is capped at ±14.
6. **Confidence:**
   - **High:** 4+ cycles and SD ≤ 2
   - **Medium:** 3+ cycles and SD ≤ 5
   - **Low:** anything else
7. **Fertile window:** ovulation is estimated 12–16 days before the next period (14 most likely). The window runs from 5 days before to 1 day after, and never starts before the current period has ended. It is informational only; the UI will always say it is not contraception.
8. **Phases:**
   - menstrual: until the logged or estimated period end
   - follicular: from then until 1 day before ovulation
   - ovulatory: ovulation ±1 day
   - luteal: after that, including when the period is late
9. **Status:** `noData`, `active`, `late` (today is past the end of the range; `daysLate` is counted from the expected day), `paused` (pregnancy or postpartum) or `notPredicting` (menopause). Starts logged in the future are ignored.

## 2. Quality Gate

| Check | Result |
|---|---|
| 30+ unit tests pass, including irregular, PCOS-like and short/long fixtures | ✅ **76 engine tests**, all passing. The full suite is 179 tests, all passing. |
| Predictions are deterministic and under 50 ms | ✅ **0.29–0.34 ms** per analysis of 131 cycles (10 years), averaged over 100 runs. A determinism test checks that shuffled input gives an equal snapshot. |
| Engine test coverage is 90% or higher | ✅ **97.9%** (323/330 lines). `baseline_predictor.dart`, `cycle_engine.dart`, `prediction.dart` and `stats.dart` are each at 100%. |
| Output always includes a range and a confidence level | ✅ A test checks every profile at 13 points across 90 days: there is always a range of at least 3 days and a confidence level. |

`flutter analyze`: **No issues found.**

### Fixture profiles (`test/fixtures/cycle_profiles.dart`)

| Profile | Lengths | Predicted | Confidence |
|---|---|---|---|
| regular28 | 28 ×6 | 28 (±1) | High |
| regularNoisy | 27–29 | 28 | High |
| short | 21–24 | 22 | High |
| long | 36–39 | 38 | High |
| irregular | 25–41 | blended weighted mean + median | Medium or Low; wider range |
| pcosLike | 35–75 | blended | Low; range ≥ 21 days |
| perimenopausal | 21–60 | blended | Low; flagged irregular |

### Edge cases covered by tests

First-time user (no data), a single period, two periods, skipped logs (2× and 3× gaps), a 120-day gap in a regular history (kept and flagged, see below), user-excluded cycles, pregnancy overlap, bleeding under 10 days, pregnancy and postpartum pausing predictions, menopause with and without history, the late boundary (last day of the range is not late), starts logged in the future, an ongoing period without an end, a logged end overriding the estimate, short cycles where the fertile window would fall inside the period, TTC mode, and the predicted-length clamp (15–180 days).

## 3. A design fix found by the tests

At first the missed-log rule also matched gaps of about 4 cycles: a 120-day gap in a regular 28-day history was treated as missed logs and silently ignored. Several missing periods in a row are more likely real and deserve a gentle "talk to a doctor" note. The rule now stops at 3×. Longer gaps are kept and raise `hasVeryLongCycles`, which feeds the irregularity alerts in Phase 5.
