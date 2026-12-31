"""Optimal values over all policies on small problems, against the laws of the paper.

Budget 3. Dynamic programming over every choice of evaluations, with a grid for each reading. The rows of
`obs` and `pay` are the coefficients of the observations Y_q and of the payoffs f_a on a white vector.
"""
import itertools

import numpy as np
import pytest

TOL = 0.02                                                          # relative error of the coarse grid


def grid(m, top=6.0):
    x = np.linspace(-top, top, m)
    w = np.exp(-x * x / 2)
    return x, w / w.sum()


Z, WZ = grid(121)


def optimal_values(obs, pay=None, tau=0.0, m=25):
    """(V_1, V_2, V_3) and (A_1, A_2, A_3) for budget 3. The second triple needs `pay=None` and `tau=0`."""
    same = pay is None
    F = np.asarray(obs, float) if same else np.vstack([obs, pay])
    K, n = F @ F.T, len(obs)
    Y, WY = grid(m)
    act = slice(None) if same else slice(n, None)

    def coefficients(past, q):
        r = K[q] - sum((c * c[q] for c in past), np.zeros(len(K)))
        s2 = r[q] + tau ** 2
        return r / np.sqrt(s2) if s2 > 1e-12 else 0 * r

    T = np.zeros((1 + same, n, n, n, m, m))
    for q in range(n):
        c1 = coefficients([], q)
        for p in range(n):
            c2 = coefficients([c1], p)
            mu = c1 * Y[:, None, None] + c2 * Y[None, :, None]      # posterior means after two readings
            for r in range(n):
                c3 = coefficients([c1, c2], r)
                T[0, q, p, r] = (mu[..., act, None] + c3[act, None] * Z).max(2) @ WZ
                if same:
                    own = [q, p, r]
                    T[1, q, p, r] = (mu[..., own, None] + c3[own, None] * Z).max(2) @ WZ
    out = []
    for t in T:
        inner = t @ WY                                              # mean over the second reading
        two = max(((t.max(2) @ WY) @ WY).max(), (inner.max((1, 2)) @ WY).max())
        out.append(((inner @ WY).max(), two, ((t.max(2) @ WY).max(1) @ WY).max()))
    return out


def check(obs, pay=None, tau=0.0):
    """Every law that applies; returns V_3 / V_1."""
    v, *rest = optimal_values(obs, pay, tau)
    v1, v2, v3 = v
    s = TOL * v3
    assert 0 < v1 <= v2 + s and v2 <= v3 + s
    assert v2 <= 2 * v1 + s and v3 <= 3 * v1 + s and 2 * v3 <= 3 * v2 + s                    # Theorem 1
    assert v3 <= np.sqrt(6 * np.pi) * v1 + s                                                 # Proposition 1
    if pay is None:
        top = (np.asarray(obs, float) ** 2).sum(1).max()
        assert v3 <= (3 + np.sqrt(16 * np.pi * (12 / (1 + tau ** 2 / top) + 6))) * v1 + s    # Theorem 4(a)
        if tau == 0:
            a1, a2, a3 = rest[0]
            assert a1 <= v1 + s and a3 <= 2 * a2 + s                                         # Corollary 2
    return v3 / v1


def sign_tree(depth=3):
    """The example of Proposition 1: observations z_p, payoffs of the paths."""
    words = [w for d in range(depth) for w in itertools.product((-1, 1), repeat=d)]
    pay = np.zeros((2 ** depth, len(words)))
    for i, s in enumerate(itertools.product((-1, 1), repeat=depth)):
        for d in range(depth):
            pay[i, words.index(s[:d])] = s[d] / np.sqrt(depth)
    return np.eye(len(words)), pay


@pytest.mark.parametrize('tau, least', [(0.0, 1.15), (1.0, 1.1), (30.0, 1.05)])
def test_laws_where_adaptivity_matters(tau, least):
    assert check(*sign_tree(), tau) > least


RNG = np.random.default_rng(7)
G = RNG.standard_normal((5, 5))
OPTIMIZATION = {
    'full rank': G,
    'duplicate and known points': np.vstack([G[:3], G[0], 0 * G[0]]),
    'rank one': G[:, :1],
    'large common part': np.hstack([G[:, :4], np.full((5, 1), 30.0)]),
    'independent': np.eye(5),
}


@pytest.mark.parametrize('name', OPTIMIZATION)
def test_laws_on_optimization_problems(name):
    for tau in (0.0, 1.0):
        check(OPTIMIZATION[name], None, tau)


def test_known_values():
    fine = dict(m=61)
    (v1, _, _), (a1, _, _) = optimal_values(np.eye(3), **fine)
    assert v1 == pytest.approx(1.5 / np.sqrt(np.pi), rel=4e-3) and a1 == pytest.approx(v1)    # E max of three
    v, _ = optimal_values([[1.], [-1.]], None, 2.0, **fine)
    assert np.allclose(v, np.sqrt(2 / np.pi) / np.sqrt(1 + 4 / 3), rtol=4e-3)                 # three noisy readings
    v, = optimal_values(*sign_tree(), **fine)
    assert v[2] == pytest.approx(np.sqrt(6 / np.pi), rel=4e-3)                                # Proposition 1, k = 3


def test_constant_prior_is_the_only_zero():
    for tau in (0.0, 1.0):
        assert np.allclose(optimal_values(np.ones((2, 1)), None, tau)[0], 0, atol=1e-9)
    assert optimal_values([[1., 0], [1., 1e-2]])[0][0] > 1e-3
