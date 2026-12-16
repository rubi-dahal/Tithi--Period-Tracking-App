# Phase 6 Report: On-device AI / ML

**Date:** 2026-12-16

All six layers run **on the phone**. There is no network code and no INTERNET permission, and training uses synthetic data only. Each layer either beats or matches its simple baseline, or the app falls back to that baseline. Every result shows why and how sure it is.

## 1. What was delivered (in the order the spec asks)

| # | Deliverable | Where |
|---|---|---|
| 1 | **Python scripts with a synthetic cycle generator** for regular, irregular, PCOS-like and perimenopausal profiles | `ml/tithi_ml/synthetic.py`, `ml/generate_synthetic.py`. Each cycle = ovulation day + luteal phase − 1; anovulatory cycles; logged ovulation tests and temperature rises with realistic noise and timing. See [ml/README.md](../ml/README.md). |
| 2 | **Layer B personal predictor exported to TFLite, with a safe fallback** | `ml/train.py`, `ml/export_tflite.py` → `assets/ml/cycle_model.tflite` (7,040 bytes) + `cycle_model.json`. In the app: `lib/features/ml/` (`PersonalizedPredictor`, `LiteRtCycleModel`, `OvulationDetector`, `CycleFeatures`), running on LiteRT (`flutter_litert` 4.4.0). |
| 3 | **Layer C anomaly detection** | `ml/domain/anomaly_detector.dart`: Tukey IQR fences on the user's own history (6+ earlier values), a minimum difference in days, and a robust z-score for confidence. Covers cycle length (longer or shorter), period length and heavy days. Insights card "Unusual for you". |
| 4 | **Layer D advanced correlation engine** | `ml/domain/correlation_engine.dart`. **Lag:** "Cramps tend to start about 2 days before your period (5 of 5 cycles)". This needs 3+ cycles, presence in 60%+ of them, at least 2× more often than at other times, and start days within 3 days of each other. **Links:** Pearson correlation for sleep↔mood, sleep↔energy and stress↔mood, with 14+ paired days, \|r\| ≥ 0.3 and Fisher z significance at 5%. |
| 5 | **Layer E mood and energy forecast** | `ml/domain/mood_forecast.dart`: a phase-aware ridge regression with 5 parts of the cycle (including the 5 premenstrual days). Shown **only if it beats "always your average"** in leave-one-cycle-out validation. It needs 20+ logs over 3+ finished cycles and forecasts 14 days. |
| 6 | **Layer F assistant using on-device templates and rules** | `ml/domain/assistant.dart`, `ml/presentation/assistant_screen.dart`. "Ask Tithi" is **opt-in**. Keyword rules match at word starts, and **crisis and urgent questions are checked first**. 8 suggested questions; answers come from the user's own data with the "why", confidence and a disclaimer. Questions are not stored. |
| 7 | **Evaluation report: MAE against the baseline for each profile** | `ml/evaluate.py` → [ml/EVALUATION.md](../ml/EVALUATION.md) (generated) and `ml/evaluation.json`. |

### How Layer B works

- **Correction, not replacement.** Layer A (the weighted moving average) always runs first. The model predicts a correction to it and its own typical error. The input is 14 features: history, spread, trend, an ovulation signal logged this cycle and the user's own luteal length.
- **Ovulation signals from the logs.**
  - Ovulation test: the first peak, else the first positive, means ovulation the next day.
  - Temperature: the "3 over 6" rule (three consecutive readings above the highest of the previous six, the last at least 0.2 °C higher).
- **The gate (identical in Python and Dart).** The baseline is used whenever any of these happens:
  - fewer than 3 cycles (cold start);
  - no model;
  - an error;
  - a non-finite output, or a correction over 30 days;
  - a typical error over 5 days (low confidence).

  The reason is kept, so the UI can say which estimate it used and why.
- **The range** is ±1.6 × the typical error (about 80% of outcomes).
- **Python and Dart stay in step.** `test/fixtures/ml_parity.json` (60 cases) holds Python's baseline, features, TFLite output and final decision. `layer_b_test.dart` recomputes everything in Dart and runs the real `.tflite` file through LiteRT (desktop LiteRT in `flutter test`, so this also runs in CI). Everything matches.

### Where it shows

- **Today:** the next-period card says "Personal estimate from your last N cycles. It also uses the ovulation sign you logged this cycle.", or the standard text.
- **Insights:**
  - new cards: How your next period is predicted (B), Unusual for you (C), When symptoms start and Links in your logs (D), Mood and energy forecast (E);
  - an "Ask Tithi" entry (F).
- **Settings:** an Ask Tithi switch.

## 2. Quality Gate

| # | Check | Result | Evidence |
|---|---|---|---|
| 1 | Personalized MAE no worse than the baseline overall, and better on irregular profiles (numbers shown) | ✅ **Pass** | See the table below and [ml/EVALUATION.md](../ml/EVALUATION.md): 2,400 unseen synthetic users, 29,709 predictions with 3+ cycles of history. **Overall: 5.97 → 5.04 days** (−0.93, 95% CI −0.97 to −0.90). **No profile and no moment is worse**: the worst change is +0.00 days for PCOS at cycle start. |
| 2 | Fallback to the baseline when the model is missing, errors or has low confidence (tested) | ✅ **Pass** | `layer_b_test.dart`, group "safe fallback":<br>• no model;<br>• the model throws (error reported, baseline returned);<br>• typical error 5.01 days (low confidence);<br>• NaN, infinity, or a +31-day correction (implausible);<br>• fewer than 3 cycles (the model is never even run);<br>• each returns exactly the baseline's range, date and confidence, plus the reason.<br>Group "loading": missing files, the wrong feature version, broken metadata and a corrupt model file all give "no model", and the app keeps working.<br>The UI test `assistant_test.dart` checks that the Insights card says which estimate is used in each case. |
| 3 | Inference under 100 ms and model file under 2 MB | ✅ **Pass (PC); phone run pending** | **Size:** 7,040 bytes (0.3% of the limit).<br>**PC (Python TFLite interpreter):** median 7 µs, p99 17 µs.<br>**Dart + LiteRT (in `flutter test`):** p99 asserted < 100 ms, passing.<br>**Phone:** `integration_test/ml_inference_test.dart` loads the bundled asset, checks known outputs and asserts p99 < 100 ms. It is pending the phone test.<br>**App size cost:** the LiteRT runtime adds 5.8 MB on arm64; its GPU accelerator was turned off, saving 3.3–3.9 MB per ABI. |
| 4 | Network inspection shows no data leaves the device | ✅ **Pass (static and APK); phone check pending** | The **release APK's permissions** were dumped with `aapt2`: **no `INTERNET` permission**, so Android blocks every socket.<br>The merged manifest does list `ACCESS_NETWORK_STATE`, `FOREGROUND_SERVICE` and `WAKE_LOCK`, added by `androidx.work` (pulled in by `home_widget`). These can read connectivity status but cannot send anything.<br>`test/app/no_network_test.dart` checks that:<br>• the main manifest has no INTERNET permission;<br>• no networking code (HttpClient, sockets, WebSocket, http/dio/firebase/ads/sentry imports) exists in `lib/`;<br>• no networking, analytics or ads packages are dependencies.<br>**Phone step:** Settings → Apps → Tithi → Mobile data & Wi-Fi should show 0 B after use. |
| 5 | Every AI insight shows a "why" and a confidence level | ✅ **Pass** | See the table in [COPY_REVIEW.md § Phase 6](COPY_REVIEW.md). Every Insights card from B–E has a confidence chip and "Based on N…", and every line says what it is based on ("4 of 5 cycles", "N days", "N% closer than your average", "Yours are usually 28 days"). Ask Tithi answers repeat the why and state confidence. Tests:<br>• `ml_cards_test.dart`: Unusual card chip and disclaimer, lead counts, link caution, forecast accuracy line;<br>• `assistant_test.dart`: "Confidence:" in the answer;<br>• `insights_screen_test.dart`. |
| 6 | Bias check: results reported separately for each cycle profile | ✅ **Pass** | [ml/EVALUATION.md](../ml/EVALUATION.md) reports **each profile separately** for every moment (all, start of cycle, after a signal), by length of history (3–5, 6–11, 12+ cycles) and for range coverage. Each change has a bootstrap 95% CI. |

### Layer B vs baseline (MAE in days, unseen synthetic users)

| Profile | All cases | At cycle start | After a logged ovulation signal | Model used | Range coverage |
|---|---|---|---|---|---|
| regular | 1.48 → **1.30** | 1.48 → 1.45 | 1.48 → **0.92** | 99% | 81% → 97% |
| irregular | 5.34 → **4.10** | 5.35 → 5.34 | 5.33 → **1.19** | 50% | 68% → 79% |
| PCOS-like | 9.05 → **7.64** | 9.77 → 9.77 | 6.99 → **1.49** | 27% | 69% → 74% |
| perimenopausal | 8.23 → **7.31** | 9.48 → 9.48 | 4.81 → **1.38** | 50% | 68% → 79% |
| **overall** | 5.97 → **5.04** | 6.51 → 6.50 | 4.56 → **1.23** | | |

**Honest reading:**
- **Where the gain comes from.** Almost all of it comes from **logged ovulation signals**. At the start of a cycle, history alone carries little beyond the weighted average, so the model essentially matches the baseline there; it is never worse.
- **The model vs a simple rule.** With a signal, a simple rule (ovulation + personal luteal length) is about as good, and slightly better for PCOS-like (1.30 vs 1.49) and irregular (1.14 vs 1.19) cycles. The model's advantages are calibrated ranges and the fallback when unsure. Closing this small gap is a follow-up; see section 4.
- **When the model is used.** It defers to the baseline in 50–73% of irregular, PCOS-like and perimenopausal cases, because it knows it is unsure there.
- **Synthetic data only.** Real accuracy can differ, which is why the baseline stays in place and the UI always shows a range.

### The model's first version was rejected

Training first used a Gaussian loss. It met the overall gate, but at the **start of a cycle it was 0.03 days worse** than the baseline for regular and perimenopausal profiles (CI excluding 0). Rather than hide that behind a tolerance, the loss was switched to Laplace, which learns the median and so minimises error in days. The retrained model is no worse anywhere. The evaluation's "no profile or moment worse" check uses a 0.01-day tolerance.

### Standing checks

| Check | Result |
|---|---|
| `flutter analyze` | ✅ No issues found |
| `dart format --set-exit-if-changed` | ✅ Clean |
| `flutter test` | ✅ **623 passed, 0 failed** (Phase 5: 537) |
| Coverage, generated code excluded | ✅ **91.5%** (5496 / 6005 lines) |
| Python unit tests (`ml/tests`, NumPy only, now also in CI) | ✅ 18 passed |
| `flutter build apk --release` | ✅ 91.6 MB (all 3 ABIs in one APK; Play delivers one ABI per device), 49 s incremental |
| `flutter build apk --debug` | ✅ Built in 88 s |

### New tests

- `layer_b_test.dart` (16): parity with Python on the real model, size and speed, metadata, the signal effect, every fallback, loading failures.
- `ovulation_detector_test.dart` (13): LH, peak over positive, 3-over-6 including the exact 0.2 °C floating-point edge, gaps, too few or too spread lows, one estimate per cycle, and the engine passing signal day and luteal history to the model.
- `insight_layers_test.dart` (22): Layers C, D and E. Thresholds and one below them, "needs more data", confidence, an irregular history needing a bigger difference, the missed-log interaction, the forecast refusing when it doesn't beat the average.
- `assistant_test.dart` (27): 19 phrasing → intent cases (including "ovulate" not matching "late" and "chocolate"), safety first, the opt-in flow, answers from real data, too-little-data answers, turning it off, personal vs standard vs cold-start wording.
- `ml_cards_test.dart` (1, end to end): seeded logs → Unusual, lead, link and forecast cards with their exact text.
- `no_network_test.dart` (3).
- `layout_test.dart`: Ask Tithi with answers and the opt-in screen, at 360 dp and 1.0× / 2.0× text.
- `ml/tests/test_tithi_ml.py` (18): baseline port (same examples as the Dart tests), generator determinism and consistency, feature layout, gate.

### Bugs found by the tests

- **"Ovulate" read as "late".** Substring matching sent "When do I ovulate?" to the late-period answer. It now matches at word boundaries.
- **"Usually 28 to 28 days".** When the usual range is a single value, the card now says "usually 28 days".
- **Floating point in the 3-over-6 rule.** 36.6 − 36.4 is 0.1999… in binary, so an exact 0.2 °C rise was missed. A tiny epsilon fixes it, and a test covers it.
- **The missed-log interaction.** In a regular history, a 60-day cycle is treated by the engine as a period that wasn't logged, so Layer C correctly doesn't call it "unusual". The tests document this.

## 3. Pending on the phone

- `flutter test integration_test/ml_inference_test.dart`: the model loads from assets with LiteRT on the device, gives correct outputs and runs with p99 < 100 ms. The numbers go in this report.
- **Network:** use the app, including Ask Tithi, then check Settings → Apps → Tithi → data usage shows 0 B.
- Still pending from earlier phases: encryption at rest, 60 fps profile run, notifications and widget ([NOTIFICATIONS_TEST_STEPS.md](NOTIFICATIONS_TEST_STEPS.md)).

## 4. Follow-ups (not blocking)

- With a logged signal, add the simple signal rule as a candidate, and pick between it and the model per user by their own past error. This should close the 0.05–0.19-day gap on PCOS-like and irregular cycles.
- Ask Tithi understands English keywords only; suggested questions work in every language. Nepali keywords come with the Nepali translation in Phase 9.
- Layer B can take symptoms, sleep and HRV/BBT trends once Health Connect arrives (Phase 8, v1.1).
