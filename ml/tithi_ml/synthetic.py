"""Synthetic cycle histories for four profiles.

Every cycle is built the way it happens in the body:

    length = ovulation day + luteal phase - 1

The luteal phase (ovulation to the next period) is fairly stable for each
person, at about 11-16 days. Most of the variation in cycle length comes from
the day ovulation happens. Anovulatory cycles have no ovulation and are often
long.

Users also log fertility signs, sometimes. With an ovulation (LH) test, a
positive result is taken as ovulation the next day. With basal body
temperature, a rise sustained for 3 days places ovulation on the day before
the rise. Both are noisy by about a day, and are only known some days into
the cycle.

All randomness comes from one seeded generator, so a seed always gives the
same users.
"""

from __future__ import annotations

from dataclasses import dataclass, field

import numpy as np

PROFILES: tuple[str, ...] = ("regular", "irregular", "pcos", "perimenopause")

MIN_LENGTH = 18
MAX_LENGTH = 120
MIN_TYPICAL = 15  # AppSettings.minCycleLength
MAX_TYPICAL = 90  # AppSettings.maxCycleLength


@dataclass(frozen=True)
class Cycle:
    length: int
    """Days from this period start to the next one."""

    ovulation_day: int | None
    """True cycle day of ovulation (day 1 = first period day); None if none."""

    signal_day: int | None = None
    """Ovulation day as estimated from the user's logs; None if not logged."""

    known_on: int | None = None
    """Cycle day on which the logged signal becomes available."""

    method: str | None = None
    """'lh' (ovulation test) or 'bbt' (temperature); None if not logged."""


@dataclass
class User:
    profile: str
    typical: int
    """Typical cycle length the user entered at onboarding."""

    cycles: list[Cycle] = field(default_factory=list)


def _clip_int(x: float, lo: int, hi: int) -> int:
    return int(min(max(round(x), lo), hi))


def _cycle(rng: np.random.Generator, ovulation: float | None, luteal_mu: float,
           luteal_sd: float, p_log: float, anovulatory_length: float | None = None) -> Cycle:
    if ovulation is None:
        length = _clip_int(anovulatory_length or 60, MIN_LENGTH, MAX_LENGTH)
        return Cycle(length=length, ovulation_day=None)
    o = max(8, int(round(ovulation)))
    luteal = _clip_int(rng.normal(luteal_mu, luteal_sd), 9, 18)
    length = o + luteal - 1
    if length > MAX_LENGTH:
        o = MAX_LENGTH - luteal + 1
        length = MAX_LENGTH
    if length < MIN_LENGTH:
        o = MIN_LENGTH - luteal + 1
        length = MIN_LENGTH
    if rng.random() >= p_log:
        return Cycle(length=length, ovulation_day=o)
    noise = int(rng.choice([-1, 0, 1], p=[0.2, 0.6, 0.2]))
    signal = o + noise
    if rng.random() < 0.6:
        method, known = "lh", signal - 1  # positive test the day before
    else:
        method, known = "bbt", signal + 3  # 3 high temperatures after the rise
    if known >= length:  # would only be known after the next period
        return Cycle(length=length, ovulation_day=o)
    return Cycle(length=length, ovulation_day=o, signal_day=signal,
                 known_on=known, method=method)


def _logging_rate(rng: np.random.Generator) -> float:
    # About a third of people never log fertility signs.
    return 0.0 if rng.random() < 0.35 else float(rng.uniform(0.3, 0.95))


def _typical(rng: np.random.Generator, cycles: list[Cycle]) -> int:
    first = [c.length for c in cycles[:3]]
    return _clip_int(np.mean(first) + rng.normal(0, 2), MIN_TYPICAL, MAX_TYPICAL)


def regular(rng: np.random.Generator, n: int) -> User:
    luteal_mu = float(np.clip(rng.normal(13.5, 1.0), 11, 16))
    mean_len = rng.uniform(25, 32)
    o_mu, o_sd = mean_len - luteal_mu + 1, rng.uniform(0.8, 2.0)
    p_log = _logging_rate(rng)
    cycles = [_cycle(rng, rng.normal(o_mu, o_sd), luteal_mu, 0.8, p_log) for _ in range(n)]
    return User("regular", _typical(rng, cycles), cycles)


def irregular(rng: np.random.Generator, n: int) -> User:
    luteal_mu = float(np.clip(rng.normal(13.0, 1.2), 10, 16))
    mean_len = rng.uniform(26, 36)
    o_mu, o_sd = mean_len - luteal_mu + 1, rng.uniform(3.5, 6.5)
    p_log = _logging_rate(rng)
    cycles = []
    for _ in range(n):
        o = rng.normal(o_mu, o_sd)
        if rng.random() < 0.08:  # stress, illness, travel: late ovulation
            o += rng.uniform(8, 20)
        cycles.append(_cycle(rng, o, luteal_mu, 1.0, p_log))
    return User("irregular", _typical(rng, cycles), cycles)


def pcos(rng: np.random.Generator, n: int) -> User:
    luteal_mu = float(np.clip(rng.normal(12.5, 1.2), 10, 15))
    base = rng.uniform(14, 20)
    scale = rng.uniform(8, 18)
    p_anovulatory = rng.uniform(0.08, 0.25)
    p_log = _logging_rate(rng)
    cycles = []
    for _ in range(n):
        if rng.random() < p_anovulatory:
            cycles.append(_cycle(rng, None, luteal_mu, 1.2, p_log,
                                 anovulatory_length=rng.uniform(45, 95)))
        else:
            o = base + rng.lognormal(np.log(scale), 0.45)
            cycles.append(_cycle(rng, o, luteal_mu, 1.2, p_log))
    return User("pcos", _typical(rng, cycles), cycles)


def perimenopause(rng: np.random.Generator, n: int) -> User:
    """The transition: cycles first shorten, then vary more and skip ovulation."""
    t0 = rng.uniform(0.0, 0.6)
    span = rng.uniform(0.25, 0.5)
    p_log = _logging_rate(rng)
    start_len = rng.uniform(25, 30)
    cycles = []
    for i in range(n):
        t = t0 + span * i / max(n - 1, 1)
        luteal_mu = 13.0 - 2.0 * t
        p_anovulatory = 0.02 + 0.35 * t * t
        if rng.random() < p_anovulatory:
            cycles.append(_cycle(rng, None, luteal_mu, 1.2, p_log,
                                 anovulatory_length=rng.uniform(40, 100)))
            continue
        o_mu = start_len - 13.0 + 1 - 4.0 * t
        o_sd = 1.5 + 8.0 * t * t
        cycles.append(_cycle(rng, rng.normal(o_mu, o_sd), luteal_mu, 1.2, p_log))
    return User("perimenopause", _typical(rng, cycles), cycles)


GENERATORS = {
    "regular": regular,
    "irregular": irregular,
    "pcos": pcos,
    "perimenopause": perimenopause,
}


def generate(profile: str, users: int, seed: int, min_cycles: int = 6,
             max_cycles: int = 18) -> list[User]:
    """`users` histories of one profile, each 6-18 cycles long."""
    rng = np.random.default_rng(seed)
    gen = GENERATORS[profile]
    return [gen(rng, int(rng.integers(min_cycles, max_cycles + 1))) for _ in range(users)]
