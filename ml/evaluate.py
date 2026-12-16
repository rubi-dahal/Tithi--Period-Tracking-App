"""Evaluates the exported TFLite model against the baseline, per profile.

    python ml/evaluate.py

Evaluates assets/ml/cycle_model.tflite, the exact file the app ships, using
the app's fallback rules. It uses fresh synthetic users (seeds 5000+) that
were never seen in training, and writes ml/EVALUATION.md and
ml/evaluation.json.

Error is the absolute difference in days between the predicted and actual
next period start. Only cases with 3+ cycles of history count. With fewer,
the app always uses the baseline, so both are identical by design (their
number is reported).
"""

from __future__ import annotations

import json
import math
import time
from pathlib import Path

import numpy as np

from export_tflite import MODEL, TfliteRunner
from tithi_ml.dataset import all_cases
from tithi_ml.features import build, luteal_estimate
from tithi_ml.predict import GATE, personalized
from tithi_ml.synthetic import PROFILES, generate

HERE = Path(__file__).parent
TEST_USERS = 600  # per profile
IRREGULAR_PROFILES = ("irregular", "pcos", "perimenopause")
SCENARIOS = {"all": "All cases", "start": "At the start of a cycle (no ovulation signal yet)",
             "signal": "After an ovulation test or temperature rise was logged"}


def rule(c) -> int:
    """A simple signal rule for comparison: ovulation + luteal phase, else baseline."""
    if c.signal_day is None:
        return c.baseline
    luteal, _ = luteal_estimate(list(c.luteal_history))
    return c.signal_day + luteal - 1


def bootstrap_diff(a: np.ndarray, b: np.ndarray, rng, n: int = 2000) -> tuple[float, float]:
    """95% interval for mean(b) - mean(a) (negative = personalized better)."""
    idx = rng.integers(0, len(a), size=(n, len(a)))
    d = b[idx].mean(axis=1) - a[idx].mean(axis=1)
    return float(np.percentile(d, 2.5)), float(np.percentile(d, 97.5))


def evaluate(run: TfliteRunner) -> dict:
    rng = np.random.default_rng(0)
    results: dict = {"profiles": {}, "coldStartCases": 0}
    pooled = {s: {"base": [], "pers": []} for s in SCENARIOS}
    for i, profile in enumerate(PROFILES):
        cases = all_cases(generate(profile, TEST_USERS, seed=5000 + i))
        results["coldStartCases"] += sum(len(c.lengths) < GATE["minCycles"] for c in cases)
        cases = [c for c in cases if len(c.lengths) >= GATE["minCycles"]]
        rows = []
        for c in cases:
            r = personalized(list(c.lengths), c.baseline, c.baseline_half_width,
                             c.signal_day, list(c.luteal_history), run)
            rows.append((c, r))
        per = {}
        for s in SCENARIOS:
            sel = [(c, r) for c, r in rows if s == "all" or c.scenario == s]
            actual = np.array([c.actual for c, _ in sel])
            base = np.abs(np.array([c.baseline for c, _ in sel]) - actual).astype(float)
            pers = np.abs(np.array([r.length for _, r in sel]) - actual).astype(float)
            simple = np.abs(np.array([rule(c) for c, _ in sel]) - actual).astype(float)
            base_cov = np.mean([abs(c.baseline - c.actual) <= c.baseline_half_width for c, _ in sel])
            pers_cov = np.mean([abs(r.length - c.actual) <= r.half_width for c, r in sel])
            lo, hi = bootstrap_diff(base, pers, rng)
            buckets = {}
            for name, lo_n, hi_n in (("3-5", 3, 5), ("6-11", 6, 11), ("12+", 12, 10_000)):
                m = np.array([lo_n <= len(c.lengths) <= hi_n for c, _ in sel])
                if m.sum():
                    buckets[name] = {"cases": int(m.sum()), "baseline": float(base[m].mean()),
                                     "personalized": float(pers[m].mean())}
            per[s] = {
                "cases": len(sel),
                "baselineMae": float(base.mean()),
                "personalizedMae": float(pers.mean()),
                "signalRuleMae": float(simple.mean()),
                "differenceCi95": [lo, hi],
                "modelUsedShare": float(np.mean([r.personalized for _, r in sel])),
                "fallbacks": {k: int(sum(r.reason == k for _, r in sel))
                              for k in ("lowConfidence", "implausible", "error")},
                "baselineWithin3": float(np.mean(base <= 3)),
                "personalizedWithin3": float(np.mean(pers <= 3)),
                "baselineRangeCoverage": float(base_cov),
                "personalizedRangeCoverage": float(pers_cov),
                "byHistory": buckets,
            }
            pooled[s]["base"].append(base)
            pooled[s]["pers"].append(pers)
        results["profiles"][profile] = per
    results["overall"] = {}
    for s in SCENARIOS:
        b = np.concatenate(pooled[s]["base"])
        p = np.concatenate(pooled[s]["pers"])
        lo, hi = bootstrap_diff(b, p, rng)
        results["overall"][s] = {"cases": len(b), "baselineMae": float(b.mean()),
                                 "personalizedMae": float(p.mean()), "differenceCi95": [lo, hi]}
    return results


def timing(run: TfliteRunner) -> dict:
    f = build([28, 30, 27, 33, 29], 29, 16, [14, 13])
    for _ in range(50):
        run(f)
    samples = []
    for _ in range(2000):
        t = time.perf_counter()
        run(f)
        samples.append((time.perf_counter() - t) * 1e6)
    return {"medianMicros": float(np.median(samples)), "p99Micros": float(np.percentile(samples, 99))}


def gate_checks(res: dict) -> dict:
    o = res["overall"]["all"]
    overall_ok = o["personalizedMae"] <= o["baselineMae"]
    irregular_ok = all(res["profiles"][p]["all"]["personalizedMae"] < res["profiles"][p]["all"]["baselineMae"]
                       for p in IRREGULAR_PROFILES)
    no_profile_worse = all(res["profiles"][p][s]["personalizedMae"] <= res["profiles"][p][s]["baselineMae"] + 0.01
                           for p in PROFILES for s in SCENARIOS)
    return {"overallNoWorse": overall_ok, "betterOnIrregular": irregular_ok,
            "noProfileWorse": no_profile_worse}


def markdown(res: dict, size: int, t: dict, checks: dict) -> str:
    def f(x):
        return f"{x:.2f}"

    lines = [
        "# Layer B evaluation: personalized predictor vs baseline",
        "",
        "Generated by `ml/evaluate.py`. **Do not edit by hand.**",
        "",
        "## What was measured",
        "",
        f"- **Model:** `assets/ml/cycle_model.tflite` ({size:,} bytes), the exact file the app ships, run through the same fallback rules as the app.",
        f"- **Data:** {TEST_USERS} new synthetic users per profile, never seen in training (seeds 5000+).",
        "- **Error:** absolute difference in days between the predicted and actual next period start.",
        "- **Lower is better.**",
        f"- **Cold start:** only cases with 3 or more past cycles count. With fewer, the app always uses the baseline, so the two are identical. {res['coldStartCases']:,} such cases are left out.",
        "- **Two moments:**",
        "  - at the **start** of a cycle;",
        "  - after the user **logged an ovulation test or a temperature rise** in that cycle.",
        "- **Synthetic data only.** Real-world accuracy can differ. That is why the baseline stays as the fallback and the app shows a range and a confidence level, never a single date.",
        "",
        "## Quality Gate",
        "",
        "| Check | Result |",
        "|---|---|",
        f"| Personalized MAE no worse than baseline overall | {'✅' if checks['overallNoWorse'] else '❌'} {f(res['overall']['all']['personalizedMae'])} vs {f(res['overall']['all']['baselineMae'])} days |",
        f"| Better on irregular profiles (irregular, PCOS-like, perimenopausal) | {'✅' if checks['betterOnIrregular'] else '❌'} see table |",
        f"| No profile or moment more than 0.01 days worse | {'✅' if checks['noProfileWorse'] else '❌'} |",
        f"| Model file under 2 MB | {'✅' if size < 2 * 1024 * 1024 else '❌'} {size / 1024:.1f} KB |",
        f"| Inference under 100 ms (PC, TFLite interpreter) | {'✅' if t['p99Micros'] < 100_000 else '❌'} median {t['medianMicros']:.0f} µs, p99 {t['p99Micros']:.0f} µs |",
        "",
        "Inference time on the phone is measured by `integration_test/ml_inference_test.dart`.",
        "",
        "## Results by profile (bias check)",
        "",
    ]
    for s, title in SCENARIOS.items():
        lines += [f"### {title}", "",
                  "| Profile | Cases | Baseline MAE | Personalized MAE | Change (95% CI) | Within 3 days: baseline → personalized | Model used | Simple signal rule MAE |",
                  "|---|---|---|---|---|---|---|---|"]
        for p in PROFILES:
            r = res["profiles"][p][s]
            d = r["personalizedMae"] - r["baselineMae"]
            lines.append(
                f"| {p} | {r['cases']:,} | {f(r['baselineMae'])} | **{f(r['personalizedMae'])}** | "
                f"{d:+.2f} ({r['differenceCi95'][0]:+.2f} to {r['differenceCi95'][1]:+.2f}) | "
                f"{r['baselineWithin3']:.0%} → {r['personalizedWithin3']:.0%} | {r['modelUsedShare']:.0%} | "
                f"{f(r['signalRuleMae'])} |")
        o = res["overall"][s]
        lines.append(f"| **overall** | {o['cases']:,} | {f(o['baselineMae'])} | **{f(o['personalizedMae'])}** | "
                     f"{o['personalizedMae'] - o['baselineMae']:+.2f} ({o['differenceCi95'][0]:+.2f} to {o['differenceCi95'][1]:+.2f}) | | | |")
        lines.append("")
    lines += ["### By length of history (all cases)", "",
              "| Profile | 3–5 cycles | 6–11 cycles | 12+ cycles |", "|---|---|---|---|"]
    for p in PROFILES:
        b = res["profiles"][p]["all"]["byHistory"]
        cells = [f"{f(b[k]['baseline'])} → {f(b[k]['personalized'])} (n={b[k]['cases']:,})" if k in b else "–"
                 for k in ("3-5", "6-11", "12+")]
        lines.append(f"| {p} | " + " | ".join(cells) + " |")
    lines += ["", "### Range coverage (share of actual starts inside the shown range)", "",
              "| Profile | Baseline | Personalized |", "|---|---|---|"]
    for p in PROFILES:
        r = res["profiles"][p]["all"]
        lines.append(f"| {p} | {r['baselineRangeCoverage']:.0%} | {r['personalizedRangeCoverage']:.0%} |")
    lines += [
        "",
        "## How to read this",
        "",
        "- **Change** is personalized minus baseline. Negative means the model is better, and the interval is a bootstrap 95% confidence interval.",
        "- **Model used** is the share of cases where the model's own uncertainty was low enough (typical error b at most 5 days). In the others, the app falls back to the baseline.",
        "- **Simple signal rule** is shown for transparency: it is ovulation + personal luteal length when a signal is logged, else the baseline. Most of the gain on irregular profiles comes from logged ovulation signals. The model adds calibrated uncertainty and uses history when there is no signal.",
        "- **At the start of a cycle**, the history alone carries little extra information beyond the baseline's weighted average, so the two are close there by design.",
        "",
    ]
    return "\n".join(lines)


def main() -> None:
    content = MODEL.read_bytes()
    run = TfliteRunner(content)
    res = evaluate(run)
    t = timing(run)
    checks = gate_checks(res)
    res.update({"modelBytes": len(content), "timing": t, "qualityGate": checks})
    (HERE / "evaluation.json").write_text(json.dumps(res, indent=2) + "\n", encoding="utf-8")
    (HERE / "EVALUATION.md").write_text(markdown(res, len(content), t, checks), encoding="utf-8")
    o = res["overall"]["all"]
    print(f"overall MAE baseline {o['baselineMae']:.3f}  personalized {o['personalizedMae']:.3f}")
    for p in PROFILES:
        r = res["profiles"][p]["all"]
        print(f"  {p:14s} {r['baselineMae']:.3f} -> {r['personalizedMae']:.3f}  used {r['modelUsedShare']:.0%}")
    print(f"checks {checks}  timing {t}  size {len(content)}")
    assert math.isfinite(o["personalizedMae"])


if __name__ == "__main__":
    main()
