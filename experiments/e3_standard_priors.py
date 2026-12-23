"""Rounds on ordinary priors: profile T_t, the exact identity, and what r rounds keep.

Usage: python e3_standard_priors.py KIND ELL RULE   (one prior and one rule per process)
"""
import json
import pathlib
import sys

import numpy as np

from roundlaw.engine import batch_values, contributions, values
from roundlaw.priors import grid, stationary

kind, ell, rule = sys.argv[1], float(sys.argv[2]), sys.argv[3]
k, N = 16, 4000
K = stationary(grid(2, 16), kind, ell)
C = contributions(K, k, rule, N, 11)
T, se = C.mean(0), C.std(0) / np.sqrt(N)
V = C.sum(1).mean()
# E max f, the ceiling of any policy
L = np.linalg.cholesky(K + 1e-9 * np.eye(len(K)))
emax = float((np.random.default_rng(5).standard_normal((20000, len(K))) @ L.T).max(1).mean())
out = dict(kind=kind, ell=ell, rule=rule, k=k, N=N, V=float(V), V_se=float(C.sum(1).std() / np.sqrt(N)), emax=emax,
           T=T.tolist(), T_se=se.tolist(), rounds=[])
# rounds are ranked on an independent sample, so that the prediction is not biased by the selection
order = np.argsort(-contributions(K, k, rule, N, 12).mean(0))
for r in (1, 2, 4, 8):
    A = sorted(int(i) for i in order[:r])                         # the r most valuable rounds
    B = [int(x) for x in np.linspace(0, k, r + 1)[1:] - 1]        # evenly spaced real rounds
    own, pol = values(K, k, rule, N, 100 + r, A)
    _, polB = values(K, k, rule, N, 200 + r, B)
    bat = batch_values(K, k, [k // r] * r, rule, N, 300 + r)
    pred = T[A].sum()
    z = (own.mean() - pred) / np.sqrt(own.var() / N + C[:, A].sum(1).var() / N)
    out['rounds'].append(dict(r=r, A=A, law=r / k, identity_pred=float(pred), identity_run=float(own.mean()), z=float(z),
                              best_mean=float(pol.mean()), even_mean=float(polB.mean()), batch=float(bat.mean()),
                              batch_se=float(bat.std() / np.sqrt(N))))
pathlib.Path(f'results/e3_{kind}_{ell}_{rule}.json').write_text(json.dumps(out, indent=1))
print(kind, ell, rule, f'V={V:.3f} Emax={emax:.3f} T1..4={np.round(T[:4], 3)}')
for d in out['rounds']:
    print('   r=%2d law %.3f | identity %.3f vs run %.3f (z=%+.1f) | kept: A* %.3f even %.3f batch %.3f' % (
        d['r'], d['law'], d['identity_pred'], d['identity_run'], d['z'], d['best_mean'] / V, d['even_mean'] / V, d['batch'] / V))
