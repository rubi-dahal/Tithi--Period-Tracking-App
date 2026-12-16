"""Exact port of the app's Layer A `BaselinePredictor` (baseline_predictor.dart).

`test/fixtures/ml_parity.json` holds cases computed here, and the Dart test
checks the Dart predictor gives the same length and half-width for each.
"""

from __future__ import annotations

import math
from dataclasses import dataclass

WINDOW = 6
MIN_CYCLE_LENGTH = 15
MAX_CYCLE_LENGTH = 180
IRREGULAR_VARIATION_DAYS = 8


def dart_round(x: float) -> int:
    """Dart's `num.round()`: halves round away from zero."""
    return int(math.floor(x + 0.5)) if x >= 0 else -int(math.floor(-x + 0.5))


def mean(xs: list[float]) -> float:
    return sum(float(x) for x in xs) / len(xs)


def sample_sd(xs: list[float]) -> float | None:
    if len(xs) < 2:
        return None
    m = mean(xs)
    return math.sqrt(sum((x - m) * (x - m) for x in xs) / (len(xs) - 1))


def median(xs: list[float]) -> float:
    s = sorted(xs)
    mid = len(s) // 2
    return float(s[mid]) if len(s) % 2 == 1 else (s[mid - 1] + s[mid]) / 2


@dataclass(frozen=True)
class Baseline:
    length: int
    half_width: int
    sd: float | None


def predict(lengths: list[int], typical: int) -> Baseline:
    recent = lengths[-WINDOW:]
    n = len(recent)
    weights = list(range(1, n + 1))
    prior = 0 if n >= 3 else 3 - n
    values = [*recent, *([typical] if prior > 0 else [])]
    all_weights = [*weights, *([prior] if prior > 0 else [])]
    num = 0.0
    den = 0.0
    for v, w in zip(values, all_weights):
        num += v * w
        den += w
    wma = num / den
    variation = (max(recent) - min(recent)) if n >= 3 else None
    irregular = variation is not None and variation >= IRREGULAR_VARIATION_DAYS
    centre = (wma + median(recent)) / 2 if irregular else wma
    length = min(max(dart_round(centre), MIN_CYCLE_LENGTH), MAX_CYCLE_LENGTH)
    sd = sample_sd(recent)
    if n == 0:
        spread = 4.0
    elif n == 1:
        spread = 3.5
    elif n == 2:
        spread = max(sd, 2.5)
    else:
        spread = max(sd, 1.0)
    half_width = min(max(math.ceil(spread), 1), 14)
    return Baseline(length=length, half_width=half_width, sd=sd)
