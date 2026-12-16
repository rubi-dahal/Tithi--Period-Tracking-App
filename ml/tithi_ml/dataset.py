"""Turns synthetic users into prediction cases, the way the app meets them.

For each user and each cycle k (from the second one on), the history is the
cycles before k, and the answer is cycle k's length. Two moments are used:

  start   day 1 of cycle k: no ovulation signal yet
  signal  the day the user's logged signal for cycle k becomes known (only
          when they logged one)

Luteal history comes only from earlier cycles with a logged signal.
"""

from __future__ import annotations

from dataclasses import dataclass

import numpy as np

from . import baseline as base
from .features import N_FEATURES, build
from .synthetic import User


@dataclass(frozen=True)
class Case:
    profile: str
    scenario: str  # 'start' or 'signal'
    lengths: tuple[int, ...]
    typical: int
    signal_day: int | None
    luteal_history: tuple[int, ...]
    baseline: int
    baseline_half_width: int
    actual: int


def cases_for(user: User) -> list[Case]:
    out: list[Case] = []
    for k in range(1, len(user.cycles)):
        history = user.cycles[:k]
        lengths = tuple(c.length for c in history)
        luteal = tuple(c.length + 1 - c.signal_day for c in history if c.signal_day is not None)
        b = base.predict(list(lengths), user.typical)
        target = user.cycles[k]
        common = dict(profile=user.profile, lengths=lengths, typical=user.typical,
                      luteal_history=luteal, baseline=b.length,
                      baseline_half_width=b.half_width, actual=target.length)
        out.append(Case(scenario="start", signal_day=None, **common))
        if target.signal_day is not None:
            out.append(Case(scenario="signal", signal_day=target.signal_day, **common))
    return out


def all_cases(users: list[User]) -> list[Case]:
    return [c for u in users for c in cases_for(u)]


def matrix(cases: list[Case]) -> tuple[np.ndarray, np.ndarray]:
    """Features (n, 14) and targets (n,) in units of 10 days off the baseline."""
    x = np.zeros((len(cases), N_FEATURES), dtype=np.float32)
    y = np.zeros(len(cases), dtype=np.float32)
    for i, c in enumerate(cases):
        x[i] = build(list(c.lengths), c.baseline, c.signal_day, list(c.luteal_history))
        y[i] = (c.actual - c.baseline) / 10.0
    return x, y
