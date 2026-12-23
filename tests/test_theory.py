"""Attempts to break the lemmas behind the sharp constants."""
import itertools

import numpy as np
import pytest

from roundlaw.nested import trunk_gain
from roundlaw.theory import chi_mean, gap_upper, nested_full, nested_one_round, s_star, separation_factor


@pytest.mark.parametrize('shape', ['anti', 'walk', 'pair', 'random', 'orthogonal'])
@pytest.mark.parametrize('c', [0.5, 2.0])
def test_sequential_separation(shape, c):
    """X_j = xi_j + w_j with w_j adversarial in the span of the past; E max >= alpha - beta D."""
    rng = np.random.default_rng(1)
    n, N = 150, 20000
    W = np.zeros((n, n))
    for j in range(1, n):
        past = np.zeros(n)
        if shape == 'anti':
            past[:j] = -1                          # pushes down whenever the past is high
        elif shape == 'walk':
            past[:j] = 1
        elif shape == 'pair':
            past[j - 1] = -1                       # cancels the previous innovation
        elif shape == 'random':
            past[:j] = rng.standard_normal(j)
        if shape != 'orthogonal':
            W[j] = c * past / np.linalg.norm(past)
    X = rng.standard_normal((N, n)) @ (np.eye(n) + W).T
    top = np.maximum(X.max(1), 0)
    D = np.sqrt(1 + c * c)
    T = np.linspace(0.5, 3.5, 60)
    a, b = separation_factor(n, T)
    assert top.mean() + 4 * top.std() / np.sqrt(N) >= np.max(a - b * D)


def nested_value(m, R, S, N, rng):
    """E sup_a P_S f_a for coordinate designs, continuous spheres. S: dict prefix -> revealed coordinates.

    Prefixes are tuples of labels; every label is an independent uniform direction of the sphere, so only
    the paths that S follows matter. Exact up to Monte Carlo error.
    """
    dirs = {}
    z = {p: rng.standard_normal((N, m)) for p in S}
    best = np.zeros(N)
    for p in S:
        walk = np.zeros(N)
        for i, lab in enumerate(p):
            q = p[:i]
            if q in S:
                u = dirs.setdefault(p[:i + 1], (lambda v: v / np.linalg.norm(v))(rng.standard_normal(m)))
                walk += (z[q][:, :S[q]] * u[:S[q]]).sum(1)
        best = np.maximum(best, walk + np.linalg.norm(z[p][:, :S[p]], axis=1))
    return best.mean() / np.sqrt(R), best.std() / np.sqrt(R * N)


def test_one_round_bound_on_nested_spheres():
    rng = np.random.default_rng(2)
    m, R = 6, 5
    k = m * R
    designs = [{(0,) * i: m for i in range(R)},                                        # one trunk
               {(): m, **{(j,): m for j in range(4)}},                                 # a star
               {(): m, **{(j,): 1 for j in range(k - m)}},                             # many thin blocks
               {(j,): 1 for j in range(k)},
               {tuple(p): 2 for r in range(3) for p in itertools.product(range(3), repeat=r)}]
    bound = nested_one_round(m, R, k)
    for S in designs:
        assert sum(S.values()) <= k
        v, se = nested_value(m, R, S, 20000, rng)
        assert v - 4 * se <= bound
        assert nested_full(m, R) <= R * bound


def test_trunk_never_beats_the_law():
    rng = np.random.default_rng(3)
    for R, r in [(4, 1), (4, 2), (6, 3)]:
        for m in (2, 8, 64):
            g, se = trunk_gain(m, R // r, R, 40000, rng)
            assert nested_full(m, R) <= (R / r) * r * (g + 5 * se)


def test_constants():
    assert chi_mean(1) == pytest.approx(np.sqrt(2 / np.pi))
    ratios = [gap_upper(10 ** e)[0] / s_star(10 ** e) for e in (4, 6, 8, 10, 12)]
    assert all(x > y > 1 for x, y in zip(ratios, ratios[1:]))


def test_sign_tree_gap_has_no_logarithm():
    """Decoupled readings: V_k = sqrt(2k/pi), while a trunk or a full binary subtree stays O(1)."""
    rng = np.random.default_rng(4)
    for k in (15, 63, 255):
        z = rng.standard_normal((20000, k))
        walk = np.concatenate([np.zeros((20000, 1)), np.cumsum(z, 1)[:, :-1]], 1)
        trunk = (walk + np.abs(z)).max(1).mean() / np.sqrt(k)
        best = np.zeros((20000, 1))
        depth = int(np.log2(k + 1))
        i = 0
        for d in range(depth):
            w = 2 ** d
            block = z[:, i:i + w]
            best = np.stack([best + block, best - block], -1).reshape(20000, -1)
            i += w
        tree = best.max(1).mean() / np.sqrt(k)
        assert max(trunk, tree) < 1.6


def signal_parts(signal, noise):
    """Signal parts of the normalised innovations of observations with given signal and noise coefficients."""
    Q = []
    for v in np.hstack([signal, noise]):
        w = v.copy()
        for _ in range(2):
            for q in Q:
                w = w - (w @ q) * q
        s = np.linalg.norm(w)
        Q.append(w / s if s > 1e-10 else 0 * w)
    return np.array(Q)[:, :signal.shape[1]]


def test_noisy_innovations_carry_little_signal():
    """The three deterministic inequalities in the proof of the noisy total gap, on random designs."""
    rng = np.random.default_rng(0)
    for _ in range(800):
        d, n, k = int(rng.integers(1, 6)), int(rng.integers(2, 7)), int(rng.integers(2, 12))
        tau = 10 ** rng.uniform(-2, 2)
        F = rng.standard_normal((n, d)) * 10 ** rng.uniform(-2, 0.5, (n, 1))
        F += rng.standard_normal(d) * 10 ** rng.uniform(-2, 3)            # a large common component
        s2 = (F ** 2).sum(1).max()
        idx = rng.integers(0, n, k)
        U = signal_parts(F[idx], tau * np.eye(k))
        assert (U ** 2).sum(1).max() <= s2 / (s2 + tau ** 2) * (1 + 1e-9)
        g = F - F[0]
        D2 = (g ** 2).sum(1).max()
        noise = tau * np.eye(2 * k)
        U = signal_parts(np.vstack([F[0], F[idx]]), np.vstack([noise.mean(0), noise[:k]]))
        B, s, _ = np.linalg.svd(g.T, full_matrices=False)
        on_g = U @ B[:, s > 1e-9 * s[0]]
        assert (on_g[1:] ** 2).sum(1).max() <= 8 * D2 / (8 * D2 + tau ** 2) * (1 + 1e-6)
        first = np.abs(g @ F[0]) / np.sqrt(F[0] @ F[0] + tau ** 2 / k)
        assert np.all(np.abs(g @ U[0]) <= np.sqrt(2) * first + 1e-6 * np.sqrt(D2))


def test_energy_lemma_with_adaptive_policies():
    from roundlaw.engine import values
    rng = np.random.default_rng(1)
    for seed in range(12):
        n, k, tau = int(rng.integers(3, 30)), int(rng.integers(2, 14)), 10 ** rng.uniform(-1, 1)
        F = rng.standard_normal((n, int(rng.integers(1, n + 1))))
        F /= np.linalg.norm(F, axis=1).max()
        for rule in ('ei', 'ucb'):
            _, v = values(F @ F.T, k, rule, 2000, seed, None, tau)
            assert v.mean() <= np.sqrt(k / (1 + tau ** 2)) + 4 * v.std() / np.sqrt(2000)


def test_energy_lemma_is_attained_by_the_sphere():
    from roundlaw.theory import chi_mean
    for tau in (0.0, 1.0, 10.0):
        m = 4000                                                          # coordinates seen once, then the best direction
        assert 0.999 < chi_mean(m) / np.sqrt(1 + tau ** 2) / np.sqrt(m / (1 + tau ** 2)) <= 1
