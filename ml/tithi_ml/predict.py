"""Layer B as the app runs it: model output -> prediction, or fall back.

Mirrors `PersonalizedPredictor` in Dart. Kept free of TensorFlow: the model
is passed in as a function from features to (shift, log_scale).

The model's error is Laplace-distributed with scale b (days). The range shown
is the prediction +/- 1.6 b, which holds about 80% of outcomes
(1 - e^-1.6), rounded up to whole days and clamped to 1-14 like the
baseline's.
"""

from __future__ import annotations

import math
from dataclasses import dataclass
from typing import Callable

import numpy as np

from .baseline import MAX_CYCLE_LENGTH, MIN_CYCLE_LENGTH, dart_round
from .features import SCALE_DAYS, build

GATE = {
    "minCycles": 3,         # cold start: fewer cycles -> baseline
    "maxScaleDays": 5.0,    # low confidence -> baseline
    "maxShiftDays": 30.0,   # implausible output -> baseline
}
RANGE_SCALES = 1.6

Runner = Callable[[np.ndarray], tuple[float, float]]


@dataclass(frozen=True)
class Result:
    length: int
    half_width: int
    personalized: bool
    reason: str  # 'model', 'coldStart', 'lowConfidence', 'implausible', 'error'
    scale_days: float | None = None


def personalized(lengths: list[int], baseline_length: int, baseline_half_width: int,
                 signal_day: int | None, luteal_history: list[int], run: Runner) -> Result:
    def fallback(reason: str, scale: float | None = None) -> Result:
        return Result(baseline_length, baseline_half_width, False, reason, scale)

    if len(lengths) < GATE["minCycles"]:
        return fallback("coldStart")
    try:
        shift, log_scale = run(build(lengths, baseline_length, signal_day, luteal_history))
    except Exception:  # noqa: BLE001  (any model failure -> baseline)
        return fallback("error")
    if not (math.isfinite(shift) and math.isfinite(log_scale)):
        return fallback("implausible")
    shift_days = shift * SCALE_DAYS
    scale_days = math.exp(log_scale) * SCALE_DAYS
    if abs(shift_days) > GATE["maxShiftDays"]:
        return fallback("implausible", scale_days)
    if scale_days > GATE["maxScaleDays"]:
        return fallback("lowConfidence", scale_days)
    length = min(max(dart_round(baseline_length + shift_days), MIN_CYCLE_LENGTH), MAX_CYCLE_LENGTH)
    half_width = min(max(math.ceil(RANGE_SCALES * scale_days), 1), 14)
    return Result(length, half_width, True, "model", scale_days)
