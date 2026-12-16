"""The Layer B feature vector. Mirrors `cycle_features.dart` exactly.

Inputs, all available on the phone:
  lengths          used cycle lengths, oldest first
  baseline         Layer A's predicted length for the next cycle
  signal_day       this cycle's ovulation day estimated from an ovulation test
                   or a temperature rise, or None
  luteal_history   past luteal lengths (next start - estimated ovulation)

The model predicts the *correction* to the baseline, in units of 10 days,
plus how unsure it is. With no signal and a steady history the right answer
is close to 0, so the model starts from a strong prior.
"""

from __future__ import annotations

import numpy as np

from .baseline import median, sample_sd

FEATURE_VERSION = 1
N_FEATURES = 14
SCALE_DAYS = 10.0
HISTORY = 6
DEFAULT_LUTEAL = 14
MIN_LUTEAL, MAX_LUTEAL = 10, 17
PLAUSIBLE_LUTEAL = (7, 20)


def luteal_estimate(history: list[int]) -> tuple[int, bool]:
    """Median of the last 6 plausible luteal lengths, if there are 2 or more."""
    usable = [x for x in history if PLAUSIBLE_LUTEAL[0] <= x <= PLAUSIBLE_LUTEAL[1]][-HISTORY:]
    if len(usable) < 2:
        return DEFAULT_LUTEAL, False
    m = median(usable)
    est = int(np.floor(m + 0.5))
    return min(max(est, MIN_LUTEAL), MAX_LUTEAL), True


def slope(ys: list[int]) -> float:
    """Least-squares slope of ys against 0, 1, 2, ... (days per cycle)."""
    m = len(ys)
    if m < 3:
        return 0.0
    xm = (m - 1) / 2
    ym = sum(float(y) for y in ys) / m
    num = 0.0
    den = 0.0
    for i, y in enumerate(ys):
        num += (i - xm) * (y - ym)
        den += (i - xm) * (i - xm)
    return num / den


def build(lengths: list[int], baseline: int, signal_day: int | None,
          luteal_history: list[int]) -> np.ndarray:
    f = np.zeros(N_FEATURES, dtype=np.float64)
    f[0] = (baseline - 28) / SCALE_DAYS
    recent = lengths[-HISTORY:]
    for i, length in enumerate(reversed(recent)):
        f[HISTORY - i] = (length - baseline) / SCALE_DAYS
    f[7] = min(len(lengths), 12) / 12
    f[8] = (sample_sd(recent) or 0.0) / SCALE_DAYS
    f[9] = slope(recent) / 5
    luteal, has_luteal = luteal_estimate(luteal_history)
    if signal_day is not None:
        f[10] = 1.0
        f[11] = (signal_day + luteal - 1 - baseline) / SCALE_DAYS
    if has_luteal:
        f[12] = 1.0
        f[13] = (luteal - DEFAULT_LUTEAL) / 5
    return f.astype(np.float32)
