"""Fast checks that need NumPy only (no TensorFlow).

    cd ml && python -m unittest discover -s tests
"""

from __future__ import annotations

import math
import unittest

import numpy as np

from tithi_ml import baseline
from tithi_ml.dataset import cases_for, matrix
from tithi_ml.features import N_FEATURES, build, luteal_estimate, slope
from tithi_ml.predict import GATE, personalized
from tithi_ml.synthetic import PROFILES, Cycle, User, generate


class BaselinePortTest(unittest.TestCase):
    """The same examples as test/features/cycle_engine/baseline_predictor_test.dart."""

    def test_no_history(self):
        b = baseline.predict([], 30)
        self.assertEqual((b.length, b.half_width), (30, 4))

    def test_one_cycle_blended(self):
        b = baseline.predict([34], 28)
        self.assertEqual((b.length, b.half_width), (30, 4))

    def test_two_cycles_round_half_up(self):
        b = baseline.predict([30, 32], 28)  # 30.5 -> 31, like Dart
        self.assertEqual((b.length, b.half_width), (31, 3))

    def test_three_cycles_ignore_typical(self):
        self.assertEqual(baseline.predict([30, 30, 30], 22).length, 30)

    def test_regular(self):
        b = baseline.predict([28] * 6, 28)
        self.assertEqual((b.length, b.half_width), (28, 1))

    def test_dart_round(self):
        self.assertEqual([baseline.dart_round(x) for x in (0.5, 1.5, 2.5, -0.5, 2.49)],
                         [1, 2, 3, -1, 2])


class SyntheticTest(unittest.TestCase):
    def test_deterministic(self):
        a = generate("pcos", 5, seed=3)
        b = generate("pcos", 5, seed=3)
        self.assertEqual(a, b)

    def test_cycles_are_consistent(self):
        for profile in PROFILES:
            for user in generate(profile, 40, seed=11):
                self.assertGreaterEqual(len(user.cycles), 6)
                self.assertTrue(15 <= user.typical <= 90)
                for c in user.cycles:
                    self.assertTrue(18 <= c.length <= 120, c)
                    if c.ovulation_day is not None:
                        luteal = c.length + 1 - c.ovulation_day
                        self.assertTrue(9 <= luteal <= 18, c)
                    if c.signal_day is not None:
                        self.assertIsNotNone(c.ovulation_day)
                        self.assertLessEqual(abs(c.signal_day - c.ovulation_day), 1)
                        self.assertLess(c.known_on, c.length)
                        self.assertIn(c.method, ("lh", "bbt"))

    def test_profiles_differ(self):
        def sd(profile):
            return np.median([np.std([c.length for c in u.cycles]) for u in generate(profile, 200, seed=5)])
        self.assertLess(sd("regular"), 2.5)
        self.assertGreater(sd("irregular"), 3.5)
        self.assertGreater(sd("pcos"), sd("irregular"))


class FeatureTest(unittest.TestCase):
    def test_layout(self):
        f = build([28, 30, 27, 33], 29, None, [])
        self.assertEqual(f.shape, (N_FEATURES,))
        self.assertAlmostEqual(f[0], 0.1, places=6)
        self.assertAlmostEqual(f[6], 0.4, places=6)   # most recent: 33 - 29
        self.assertAlmostEqual(f[3], -0.1, places=6)  # oldest: 28 - 29
        self.assertEqual(f[2], 0.0)                   # padding
        self.assertAlmostEqual(f[7], 4 / 12, places=6)
        self.assertEqual(f[10], 0.0)

    def test_signal_and_luteal(self):
        f = build([28, 28, 28], 28, 16, [13, 13, 14])
        self.assertEqual(f[10], 1.0)
        self.assertAlmostEqual(f[11], (16 + 13 - 1 - 28) / 10, places=6)
        self.assertEqual(f[12], 1.0)
        self.assertAlmostEqual(f[13], -0.2, places=6)

    def test_luteal_estimate(self):
        self.assertEqual(luteal_estimate([12]), (14, False))
        self.assertEqual(luteal_estimate([12, 13]), (13, True))   # 12.5 rounds up
        self.assertEqual(luteal_estimate([3, 30, 9, 9]), (10, True))  # implausible dropped, clamped

    def test_slope(self):
        self.assertEqual(slope([30, 32]), 0.0)
        self.assertAlmostEqual(slope([28, 30, 32, 34]), 2.0)

    def test_dataset(self):
        user = User("regular", 28, [Cycle(28, 15), Cycle(29, 16, 16, 15, "lh"), Cycle(28, 15, 15, 18, "bbt")])
        cases = cases_for(user)
        self.assertEqual([c.scenario for c in cases], ["start", "signal", "start", "signal"])
        self.assertEqual(cases[-1].luteal_history, (14,))  # 29 + 1 - 16
        x, y = matrix(cases)
        self.assertEqual(x.shape, (4, N_FEATURES))
        self.assertAlmostEqual(float(y[0]), (29 - cases[0].baseline) / 10, places=6)


class GateTest(unittest.TestCase):
    lengths = [28, 29, 30, 28]

    def run_with(self, out):
        return personalized(self.lengths, 29, 2, None, [], lambda f: out)

    def test_cold_start(self):
        r = personalized([28, 30], 29, 3, None, [], lambda f: (0.0, -2.0))
        self.assertEqual((r.personalized, r.reason, r.length), (False, "coldStart", 29))

    def test_model_used(self):
        r = self.run_with((0.2, math.log(0.1)))  # +2 days, scale 1 day
        self.assertEqual((r.personalized, r.length, r.half_width), (True, 31, 2))

    def test_low_confidence(self):
        r = self.run_with((0.0, math.log(GATE["maxScaleDays"] / 10 + 0.01)))
        self.assertEqual((r.personalized, r.reason), (False, "lowConfidence"))

    def test_implausible_and_error(self):
        self.assertEqual(self.run_with((3.5, -2.0)).reason, "implausible")
        self.assertEqual(self.run_with((float("nan"), -2.0)).reason, "implausible")

        def boom(_):
            raise RuntimeError("model failed")
        r = personalized(self.lengths, 29, 2, None, [], boom)
        self.assertEqual((r.reason, r.length, r.half_width), ("error", 29, 2))


if __name__ == "__main__":
    unittest.main()
