"""Exports the trained model to TFLite and writes the Dart parity fixture.

    python ml/export_tflite.py

Writes:
  assets/ml/cycle_model.tflite    the model the app loads
  assets/ml/cycle_model.json      metadata: feature version, gate, provenance
  test/fixtures/ml_parity.json    cases with Python's baseline, features and
                                  TFLite output; the Dart tests must agree

It checks that the TFLite model gives the same output as the TensorFlow
graph before writing anything.
"""

from __future__ import annotations

import datetime as dt
import json
from pathlib import Path

import numpy as np
import tensorflow as tf

from tithi_ml.dataset import all_cases
from tithi_ml.features import build
from tithi_ml.model import load_weights, metadata, to_tflite, write_metadata
from tithi_ml.predict import personalized
from tithi_ml.synthetic import PROFILES, generate

ROOT = Path(__file__).resolve().parent.parent
ARTIFACTS = Path(__file__).parent / "artifacts"
MODEL = ROOT / "assets" / "ml" / "cycle_model.tflite"
META = ROOT / "assets" / "ml" / "cycle_model.json"
FIXTURE = ROOT / "test" / "fixtures" / "ml_parity.json"


class TfliteRunner:
    def __init__(self, content: bytes):
        self.interpreter = tf.lite.Interpreter(model_content=content)
        self.interpreter.allocate_tensors()
        self.input = self.interpreter.get_input_details()[0]["index"]
        self.output = self.interpreter.get_output_details()[0]["index"]

    def __call__(self, features: np.ndarray) -> tuple[float, float]:
        self.interpreter.set_tensor(self.input, features.reshape(1, -1).astype(np.float32))
        self.interpreter.invoke()
        out = self.interpreter.get_tensor(self.output)[0]
        return float(out[0]), float(out[1])


def parity_cases(run: TfliteRunner) -> list[dict]:
    rng = np.random.default_rng(42)
    picked = []
    for i, profile in enumerate(PROFILES):
        cases = all_cases(generate(profile, 30, seed=9000 + i))
        # Cold start, short and long histories, with and without signals.
        for want in [lambda c: len(c.lengths) < 3,
                     lambda c: c.signal_day is None and len(c.lengths) >= 3,
                     lambda c: c.signal_day is not None,
                     lambda c: len(c.luteal_history) >= 2 and c.signal_day is not None,
                     lambda c: len(c.lengths) >= 10]:
            pool = [c for c in cases if want(c)]
            for j in rng.choice(len(pool), size=min(3, len(pool)), replace=False):
                picked.append(pool[j])
    out = []
    for c in picked:
        f = build(list(c.lengths), c.baseline, c.signal_day, list(c.luteal_history))
        shift, log_scale = run(f)
        r = personalized(list(c.lengths), c.baseline, c.baseline_half_width,
                         c.signal_day, list(c.luteal_history), run)
        out.append({
            "profile": c.profile,
            "lengths": list(c.lengths),
            "typical": c.typical,
            "signalDay": c.signal_day,
            "lutealHistory": list(c.luteal_history),
            "baseline": c.baseline,
            "baselineHalfWidth": c.baseline_half_width,
            "features": [float(v) for v in f],
            "output": [shift, log_scale],
            "result": {"length": r.length, "halfWidth": r.half_width,
                       "personalized": r.personalized, "reason": r.reason},
        })
    return out


def main() -> None:
    model = load_weights(ARTIFACTS / "cycle_model_weights.npz")
    content = to_tflite(model)
    run = TfliteRunner(content)

    # The TFLite model must match the TensorFlow graph.
    check = all_cases(generate("irregular", 50, seed=7777))
    worst = 0.0
    for c in check:
        f = build(list(c.lengths), c.baseline, c.signal_day, list(c.luteal_history))
        a = model.raw(tf.constant(f.reshape(1, -1))).numpy()[0]
        b = np.array(run(f))
        worst = max(worst, float(np.max(np.abs(a - b))))
    assert worst < 1e-4, f"TFLite differs from TensorFlow by {worst}"
    print(f"TFLite matches TensorFlow on {len(check)} cases (max diff {worst:.2e})")

    MODEL.parent.mkdir(parents=True, exist_ok=True)
    MODEL.write_bytes(content)
    info = (ARTIFACTS / "train_info.txt").read_text(encoding="utf-8")
    train_cases = int(info.split("\n")[0].split()[-1])
    write_metadata(META, metadata(dt.date.today().isoformat(), train_cases))
    FIXTURE.parent.mkdir(parents=True, exist_ok=True)
    cases = parity_cases(run)
    FIXTURE.write_text(json.dumps({"cases": cases}, indent=1) + "\n", encoding="utf-8")
    print(f"wrote {MODEL.relative_to(ROOT)} ({len(content)} bytes), "
          f"{META.relative_to(ROOT)}, {FIXTURE.relative_to(ROOT)} ({len(cases)} cases)")


if __name__ == "__main__":
    main()
