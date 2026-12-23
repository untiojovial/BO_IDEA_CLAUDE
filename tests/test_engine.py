"""Checks that do not reuse the innovation formulas they test."""
import itertools

import numpy as np

from roundlaw.engine import contributions, ei, run, values
from roundlaw.priors import grid, random_covariance, stationary


def posterior(K, S, y, noise=0.0):
    S = np.asarray(S, int)
    A = K[np.ix_(S, S)] + (noise ** 2 + 1e-10) * np.eye(len(S))
    W = np.linalg.solve(A, K[S]).T
    return W @ y, np.maximum(np.diag(K) - np.einsum('xs,sx->x', W, K[S]), 0)


def operational(K, k, real, rng, noise=0.0):
    """One campaign of the hallucinated policy, written with plain conditioning on a drawn f."""
    n = len(K)
    f = np.linalg.cholesky(K + 1e-10 * np.eye(n)) @ rng.standard_normal(n)
    S, y, seen = [], [], []                       # points, true readings, path seen by the policy
    for t in range(k):
        if t == 0:
            q = 0
        else:
            mu, var = posterior(K, S, np.array(seen), noise)
            q = int(np.argmax(ei(mu, np.sqrt(var), max(mu[S]))))
        reading = f[q] + noise * rng.standard_normal()
        if t == 0:
            mt, vt, ms = 0.0, K[q, q], 0.0
        else:
            a, v = posterior(K, S, np.array(y), noise)
            b, _ = posterior(K, S, np.array(seen), noise)
            mt, vt, ms = a[q], v[q], b[q]
        if t in real:
            seen.append(ms + reading - mt)        # transplant the real innovation
        else:
            seen.append(ms + np.sqrt(vt + noise ** 2) * rng.standard_normal())
        S.append(q)
        y.append(reading)
    mu, _ = posterior(K, S, np.array(seen), noise)
    return f[int(np.argmax(mu))]


def test_hallucination_identity_every_subset():
    """V(pi_A) = sum_{t in A} T_t for all A, by simulation of pi_A itself."""
    rng = np.random.default_rng(0)
    K = random_covariance(25, 12, rng)
    k, N = 4, 60000
    T = contributions(K, k, 'ei', N, 1)
    for s in range(1, k + 1):
        for A in itertools.combinations(range(k), s):
            v, _ = values(K, k, 'ei', N, 2 + hash(A) % 1000, A)
            ref = T[:, list(A)].sum(1)
            z = (v.mean() - ref.mean()) / np.sqrt(v.var() / N + ref.var() / N)
            assert abs(z) < 4.5, (A, z)


def test_operational_version_agrees():
    """Independent implementation: a drawn f, plain conditioning, noisy readings."""
    rng = np.random.default_rng(3)
    K = stationary(grid(1, 15), 'm52', 0.15)
    k, noise = 3, 0.3
    T = contributions(K, k, 'ei', 60000, 4, noise)
    for A in [(0,), (1,), (0, 2), (1, 2)]:
        v = np.array([operational(K, k, A, rng, noise) for _ in range(6000)])
        ref = T[:, list(A)].sum(1)
        z = (v.mean() - ref.mean()) / np.sqrt(v.var() / len(v) + ref.var() / len(ref))
        assert abs(z) < 4.5, (A, z, v.mean(), ref.mean())


def test_innovations_match_plain_posterior():
    rng = np.random.default_rng(5)
    K = random_covariance(20, 20, rng)
    st, om, _ = run(K, 5, 'ucb', 7, 6, noise=0.2)
    for i in range(7):
        _, var = posterior(K, st.Q[i], np.zeros(5), 0.2)
        assert np.allclose(var, st.var[i], atol=1e-7)
