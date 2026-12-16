# Tithi ML (Layer B training)

This folder builds the **personal cycle-length model** that the app ships as `assets/ml/cycle_model.tflite`. Training happens here, on a computer, with **synthetic data only**. The phone only runs the finished model (with LiteRT). It never trains on, uploads or shares the user's data.

Layers C–F (unusual cycles, correlations, mood and energy forecast, Ask Tithi) are rule-based and statistical. They run in Dart on the phone and need nothing from this folder.

## What the model does

It predicts a **correction to the baseline** (Layer A, the weighted moving average) for the next cycle's length, plus its own **typical error** (a Laplace scale `b`, in days).

**Inputs:** 14 features, all available on the phone. See `tithi_ml/features.py` and `lib/features/ml/domain/cycle_features.dart`:
- the baseline length;
- the last 6 cycle lengths relative to it;
- how many cycles there are, their spread and their trend;
- an **ovulation signal** logged this cycle (a positive ovulation test, or a temperature rise by the "3 over 6" rule);
- the user's own **luteal length** from past signals.

**Network:** 14 → 32 → 16 → 2, ReLU. It has about 1,000 parameters; the TFLite file is 7 KB.

**Loss:** Laplace negative log-likelihood. The correction therefore learns the median, which minimises the error in days, and the scale is calibrated.

**When the app uses it (the gate):** all of these must hold, otherwise the app silently uses the baseline:
- 3+ cycles;
- the model loaded and ran without error;
- the output is finite;
- the correction is at most 30 days;
- the typical error is at most 5 days.

The range shown is ±1.6 b, which holds about 80% of outcomes.

## Synthetic data

`tithi_ml/synthetic.py` builds each cycle the way it happens in the body:

> length = ovulation day + luteal phase − 1

The luteal phase is fairly stable for each person (11–16 days). Variation comes from when ovulation happens.

| Profile | How it is generated |
|---|---|
| regular | 25–32-day cycles, ovulation varies by 0.8–2 days |
| irregular | 26–36-day mean, ovulation varies by 3.5–6.5 days, 8% chance of a late ovulation (+8–20 days) |
| pcos | ovulation late and right-skewed (log-normal), 8–25% anovulatory cycles of 45–95 days |
| perimenopause | cycles first shorten, then vary more; anovulatory cycles (40–100 days) become more common |

About a third of users never log fertility signs. The rest log them in 30–95% of cycles, with ±1-day noise, and each signal is only available from the day it would really be known.

## Reproduce

```bash
cd ml
python -m venv .venv
.venv/Scripts/python -m pip install -r requirements.txt   # Windows; use .venv/bin on Linux/macOS
.venv/Scripts/python generate_synthetic.py      # profile summary
.venv/Scripts/python train.py                   # -> artifacts/cycle_model_weights.npz
.venv/Scripts/python export_tflite.py           # -> assets/ml/*, test/fixtures/ml_parity.json
.venv/Scripts/python evaluate.py                # -> EVALUATION.md, evaluation.json
.venv/Scripts/python -m unittest discover -s tests   # fast checks (NumPy only)
```

**Seeds are fixed:**
- training users 1000+;
- validation users 2000+;
- evaluation users 5000+, never seen in training;
- the parity fixture 9000+.

## How Python and Dart are kept identical

`export_tflite.py` writes `test/fixtures/ml_parity.json`: 60 cases with Python's baseline, features, TFLite output and final decision. `test/features/ml/layer_b_test.dart` recomputes all of it in Dart and runs the **real** `.tflite` file through LiteRT. The `flutter_litert` package ships desktop libraries, so this also runs in CI. Every value must match.

## Results

See [EVALUATION.md](EVALUATION.md), which is generated and never edited by hand.
