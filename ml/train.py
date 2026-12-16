"""Trains the Layer B model on synthetic users of all four profiles.

    python ml/train.py

Writes ml/artifacts/cycle_model_weights.npz. Then run export_tflite.py and
evaluate.py. Seeds are fixed, so the same code gives the same model.

Seeds: training users 1000+, validation users 2000+. evaluate.py uses
5000+, so no evaluation user is ever seen in training.
"""

from __future__ import annotations

import time
from pathlib import Path

from tithi_ml.dataset import all_cases, matrix
from tithi_ml.model import save_weights, train
from tithi_ml.synthetic import PROFILES, generate

TRAIN_USERS = 2500  # per profile
VAL_USERS = 300
ARTIFACTS = Path(__file__).parent / "artifacts"


def cases(users_per_profile: int, seed_base: int):
    out = []
    for i, profile in enumerate(PROFILES):
        out += all_cases(generate(profile, users_per_profile, seed=seed_base + i))
    return out


def main() -> None:
    t0 = time.time()
    train_cases = cases(TRAIN_USERS, 1000)
    val_cases = cases(VAL_USERS, 2000)
    x, y = matrix(train_cases)
    xv, yv = matrix(val_cases)
    print(f"training cases {len(x)}, validation cases {len(xv)}")
    model = train(x, y, xv, yv)
    ARTIFACTS.mkdir(exist_ok=True)
    save_weights(model, ARTIFACTS / "cycle_model_weights.npz")
    (ARTIFACTS / "train_info.txt").write_text(
        f"training cases {len(x)}\nvalidation cases {len(xv)}\n", encoding="utf-8")
    print(f"done in {time.time() - t0:.0f} s")


if __name__ == "__main__":
    main()
