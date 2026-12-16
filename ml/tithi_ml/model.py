"""The Layer B network: a tiny multilayer perceptron with an uncertainty head.

    14 features -> 32 (ReLU) -> 16 (ReLU) -> 2: [shift, log_scale]

shift   correction to the baseline, in units of 10 days
log_scale  natural log of the Laplace scale b (typical error), in the same
           units; clipped so b stays between 0.5 and 30 days

It is trained with the Laplace negative log-likelihood. The shift learns the
median, which minimises the error in days, and the scale is honest: wide
where the data is unpredictable. The app falls back to the baseline when the
scale is too wide (see `GATE` in predict.py).

Plain TensorFlow (tf.Module + tf.function), no Keras, so the TFLite export
is a direct, dependency-light conversion of the same graph.
"""

from __future__ import annotations

import json
import math
from pathlib import Path

import numpy as np
import tensorflow as tf

from .features import FEATURE_VERSION, N_FEATURES, SCALE_DAYS
from .predict import GATE

HIDDEN = (32, 16)
LOG_SCALE_MIN = math.log(0.05)
LOG_SCALE_MAX = math.log(3.0)

# The app uses the model only when GATE holds (see predict.py, mirrored in Dart).


class CycleModel(tf.Module):
    def __init__(self, seed: int = 0):
        super().__init__()
        rng = np.random.default_rng(seed)
        sizes = (N_FEATURES, *HIDDEN, 2)
        self.weights_ = []
        self.biases_ = []
        for i, (a, b) in enumerate(zip(sizes[:-1], sizes[1:])):
            limit = math.sqrt(6.0 / (a + b))
            w = rng.uniform(-limit, limit, size=(a, b)).astype(np.float32)
            if i == len(sizes) - 2:
                w *= 0.1  # start near "no correction"
            self.weights_.append(tf.Variable(w, name=f"w{i}"))
            self.biases_.append(tf.Variable(np.zeros(b, np.float32), name=f"b{i}"))

    def raw(self, x: tf.Tensor) -> tf.Tensor:
        h = x
        last = len(self.weights_) - 1
        for i, (w, b) in enumerate(zip(self.weights_, self.biases_)):
            h = tf.matmul(h, w) + b
            if i < last:
                h = tf.nn.relu(h)
        shift = h[:, 0:1]
        log_scale = tf.clip_by_value(h[:, 1:2], LOG_SCALE_MIN, LOG_SCALE_MAX)
        return tf.concat([shift, log_scale], axis=1)

    @tf.function(input_signature=[tf.TensorSpec([1, N_FEATURES], tf.float32, name="features")])
    def serve(self, features: tf.Tensor) -> tf.Tensor:
        return self.raw(features)


def nll(y: tf.Tensor, out: tf.Tensor) -> tf.Tensor:
    """Laplace negative log-likelihood: the shift learns the median, which
    minimises absolute error in days (the metric that matters here)."""
    shift, log_scale = out[:, 0], out[:, 1]
    return tf.reduce_mean(log_scale + tf.abs(y - shift) / tf.exp(log_scale))


def train(x: np.ndarray, y: np.ndarray, x_val: np.ndarray, y_val: np.ndarray,
          epochs: int = 40, batch: int = 512, lr: float = 3e-3, seed: int = 0,
          log=print) -> CycleModel:
    tf.random.set_seed(seed)
    model = CycleModel(seed)
    opt = tf.optimizers.Adam(lr)
    variables = [*model.weights_, *model.biases_]

    @tf.function
    def step(xb, yb):
        with tf.GradientTape() as tape:
            loss = nll(yb, model.raw(xb))
        grads = tape.gradient(loss, variables)
        opt.apply_gradients(zip(grads, variables))
        return loss

    rng = np.random.default_rng(seed)
    best, best_values, patience = float("inf"), None, 0
    for epoch in range(epochs):
        order = rng.permutation(len(x))
        for i in range(0, len(x), batch):
            idx = order[i:i + batch]
            step(tf.constant(x[idx]), tf.constant(y[idx]))
        val = float(nll(tf.constant(y_val), model.raw(tf.constant(x_val))))
        log(f"epoch {epoch + 1:2d}  validation NLL {val:.4f}")
        if val < best - 1e-4:
            best, patience = val, 0
            best_values = [v.numpy().copy() for v in variables]
        else:
            patience += 1
            if patience >= 6:
                break
    for v, value in zip(variables, best_values):
        v.assign(value)
    return model


def save_weights(model: CycleModel, path: Path) -> None:
    arrays = {v.name.split(":")[0]: v.numpy() for v in [*model.weights_, *model.biases_]}
    np.savez(path, **arrays)


def load_weights(path: Path) -> CycleModel:
    model = CycleModel()
    data = np.load(path)
    for v in [*model.weights_, *model.biases_]:
        v.assign(data[v.name.split(":")[0]])
    return model


def to_tflite(model: CycleModel) -> bytes:
    fn = model.serve.get_concrete_function()
    converter = tf.lite.TFLiteConverter.from_concrete_functions([fn], model)
    return converter.convert()


def metadata(trained_on: str, train_cases: int) -> dict:
    return {
        "name": "tithi-cycle-length",
        "version": 1,
        "featureVersion": FEATURE_VERSION,
        "features": N_FEATURES,
        "outputs": ["shift", "logScale"],
        "scaleDays": SCALE_DAYS,
        "gate": GATE,
        "trainedOn": trained_on,
        "trainingCases": train_cases,
        "data": "synthetic only (see ml/README.md)",
    }


def write_metadata(path: Path, meta: dict) -> None:
    path.write_text(json.dumps(meta, indent=2) + "\n", encoding="utf-8")
