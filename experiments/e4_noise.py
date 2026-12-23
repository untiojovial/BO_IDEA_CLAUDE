"""Ordinary priors with noise: value of a rule run sequentially, and fraction kept by the usual batch heuristic.

Usage: python e4_noise.py KIND ELL RULE   (one prior and one rule per process)
"""
import json
import pathlib
import sys

import numpy as np

from roundlaw.engine import batch_values, values
from roundlaw.priors import grid, stationary

kind, ell, rule = sys.argv[1], float(sys.argv[2]), sys.argv[3]
k, N = 16, 4000
K = stationary(grid(2, 16), kind, ell)
rows = []
for tau in (0.0, 0.5, 1.0, 2.0, 4.0):
    _, s = values(K, k, rule, N, 21, None, tau)
    kept = {}
    for r in (1, 2, 4):
        b = batch_values(K, k, [k // r] * r, rule, N, 30 + r, tau)
        q = b.mean() / s.mean()
        kept[r] = [float(q), float(np.hypot(b.std(), q * s.std()) / np.sqrt(N) / s.mean())]
    rows.append(dict(tau=tau, kappa=k / (1 + tau ** 2), V=float(s.mean()), kept=kept))
pathlib.Path(f'results/e4_{kind}_{ell}_{rule}.json').write_text(json.dumps(rows, indent=1))
for d in rows:
    print(kind, ell, rule, d['tau'], round(d['kappa'], 1), round(d['V'], 3), {r: np.round(v, 3).tolist() for r, v in d['kept'].items()})
