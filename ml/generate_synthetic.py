"""Generates synthetic users and prints a summary of each profile.

    python ml/generate_synthetic.py [--users 200] [--seed 7] [--out FILE.json]

With --out, the users are also written as JSON for inspection. Training and
evaluation call the generator directly with fixed seeds, so nothing needs to
be saved first.
"""

from __future__ import annotations

import argparse
import json
from dataclasses import asdict
from pathlib import Path

import numpy as np

from tithi_ml.synthetic import PROFILES, generate


def summary(profile: str, users) -> str:
    lengths = np.array([c.length for u in users for c in u.cycles])
    per_user_sd = [np.std([c.length for c in u.cycles], ddof=1) for u in users]
    anov = np.mean([c.ovulation_day is None for u in users for c in u.cycles])
    logged = np.mean([c.signal_day is not None for u in users for c in u.cycles])
    return (f"{profile:14s} users {len(users):5d}  cycles {len(lengths):6d}  "
            f"length mean {lengths.mean():5.1f}  median {np.median(lengths):4.0f}  "
            f"p5-p95 {np.percentile(lengths, 5):3.0f}-{np.percentile(lengths, 95):3.0f}  "
            f"per-user sd {np.median(per_user_sd):4.1f}  anovulatory {anov:4.0%}  "
            f"signal logged {logged:4.0%}")


def main() -> None:
    p = argparse.ArgumentParser()
    p.add_argument("--users", type=int, default=200)
    p.add_argument("--seed", type=int, default=7)
    p.add_argument("--out", type=Path)
    args = p.parse_args()
    everything = {}
    for i, profile in enumerate(PROFILES):
        users = generate(profile, args.users, seed=args.seed * 100 + i)
        print(summary(profile, users))
        everything[profile] = [asdict(u) for u in users]
    if args.out:
        args.out.write_text(json.dumps(everything), encoding="utf-8")
        print(f"wrote {args.out}")


if __name__ == "__main__":
    main()
