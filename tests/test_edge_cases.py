"""Degenerate and extreme cases of the statements: zero denominators, singular covariances, small budgets."""
import numpy as np
import pytest
from scipy.integrate import quad
from scipy.special import ndtr

from roundlaw.engine import contributions, run, values
from roundlaw.theory import chi_mean, gap_lower, gap_upper, nested_one_round, s_star, separation_factor


def pdf(t):
    return np.exp(-t * t / 2) / np.sqrt(2 * np.pi)


def test_repeated_evaluations_give_nothing_without_noise():
    K = np.array([[1, 1, .5], [1, 1, .5], [.5, .5, 1]])             # points 0 and 1 are the same variable
    st, _, _ = run(K, 4, lambda st, t, rng: np.full(st.N, [0, 1, 0, 1][t]), 5, 0)
    assert np.isfinite(st.C).all() and np.all(st.C[:, 1:] == 0)


def test_constant_prior_has_value_zero_for_every_rule():
    for tau in (0.0, 1.0):
        C = contributions(np.ones((4, 4)), 3, 'ei', 50000, 1, tau)
        m = C.sum(1)
        assert np.isfinite(m).all() and abs(m.mean()) < 5 * m.std() / np.sqrt(len(m))


def test_law_with_known_points_and_rank_one():
    F = np.array([[0.], [1], [-2], [1]])
    for tau in (0.0, 3.0):
        T = contributions(F @ F.T, 3, 'ucb', 40000, 2, tau)
        for A in [(0,), (1,), (0, 2)]:
            v, _ = values(F @ F.T, 3, 'ucb', 40000, 3, A, tau)
            ref = T[:, list(A)].sum(1)
            assert abs(v.mean() - ref.mean()) <= 4.5 * np.sqrt((v.var() + ref.var()) / 40000) + 1e-12


def test_two_point_batch_for_every_budget():
    """floor(k/2) >= k/3 for k >= 2, and the value of the two-point design against its bound."""
    k = np.arange(2, 5000)
    assert np.all(3 * (k // 2) >= k) and 3 * (1 // 2) < 1           # k = 1 is excluded
    for D in (1e-3, 1.0, 2.0):
        for tau in (0.0, 1e-3, 1.0, 1e3):
            exact = D ** 2 / np.sqrt(2 * np.pi * (D ** 2 + 2 * tau ** 2 / (k // 2)))
            assert np.all(exact >= D ** 2 / np.sqrt(2 * np.pi * (D ** 2 + 6 * tau ** 2 / k)) * (1 - 1e-12))


@pytest.mark.parametrize('k', [1, 2, 3, 10])
def test_centred_noise_projection(k):
    """Projection of N_t = eta_t - mean of 2k variables on its past: coefficients -1/m, variance 1 - 1/m."""
    S = np.eye(k) - 1 / (2 * k)
    for t in range(1, k + 1):
        m = 2 * k - t + 1
        past = np.arange(t - 1)
        c = np.linalg.solve(S[np.ix_(past, past)], S[past, t - 1]) if t > 1 else np.zeros(0)
        assert np.allclose(c, -1 / m)
        v = S[t - 1, t - 1] - c @ S[past, t - 1]
        assert v == pytest.approx(1 - 1 / m) and v >= 0.5


@pytest.mark.parametrize('tau', [0.0, 1e-6, 1.0, 1e6])
def test_auxiliary_information_in_degenerate_problems(tau):
    """Signal in the innovations after O = f(x0) + tau * mean noise, with f(x0) = 0, repeats and rank one."""
    k = 4
    cases = [np.array([[0.], [1.]]), np.array([[1.], [1.], [-1.]]), np.array([[1e3, 0], [1e3, 1.], [1e3, -1.]])]
    for F in cases:
        g = F - F[0]
        D2 = (g ** 2).sum(1).max()
        for idx in ([0, 0, 0, 0], [1, 1, 1, 1], [0, 1, 0, len(F) - 1]):
            noise = tau * np.eye(2 * k)
            V = np.hstack([np.vstack([F[0], F[idx]]), np.vstack([noise.mean(0), noise[:k]])])
            Q = []
            for v in V:
                w = v.copy()
                for _ in range(3):
                    for q in Q:
                        w = w - (w @ q) * q
                s = np.linalg.norm(w)
                Q.append(w / s if s > 1e-7 * max(np.linalg.norm(v), 1e-300) else 0 * w)
            U = np.array(Q)[1:, :F.shape[1]]
            B, s, _ = np.linalg.svd(g.T, full_matrices=False)
            on_g = U @ B[:, s > 1e-9 * s[0]]
            assert np.isfinite(U).all()
            assert (on_g ** 2).sum(1).max() <= 8 * D2 / (D2 + tau ** 2) * (1 + 1e-6)


def test_sequential_separation_exactly():
    """E X_I for the least favourable means w_j = -D' (xi_1 + ... + xi_{j-1}) / sqrt(j-1), in closed form."""
    for n in (1, 2, 3, 10, 1000):
        j = np.arange(1, n + 1)
        for T in (1e-3, 0.5, 1.0, 3.0, 8.0):
            q, p = ndtr(-T), ndtr(T)
            for eps in (0.0, 1e-6, 1.0):
                for W in (0.0, 1.0, 50.0):
                    D = np.hypot(W, eps)
                    exact = np.sum(eps * pdf(T) * p ** (j - 1)
                                   + W * np.sqrt(j - 1) * q * p ** (j - 1) * pdf(T) / p)
                    worst = np.sum(eps * pdf(T) * p ** (j - 1)
                                   - W * np.sqrt(j - 1) * q * p ** (j - 1) * pdf(T) / p)
                    a, b = separation_factor(n, T)
                    assert min(exact, worst) >= a * eps - b * D - 1e-12


def test_gaussian_excess():
    """E (X - s)_+ <= e exp(-s^2/2) for X normal with variance e <= 1 and s >= 1."""
    for e in (1e-6, 0.01, 0.3, 1.0):
        for s in (1.0, 2.0, 6.0):
            r = np.sqrt(e)
            assert r * (pdf(s / r) - s / r * ndtr(-s / r)) <= e * np.exp(-s * s / 2)


def test_repeated_noisy_readings_of_one_vector():
    """Posterior mean of z from n readings <v_i, z> + tau eta_i: variance at most n/(n + tau^2) in any direction."""
    rng = np.random.default_rng(0)
    for tau in (0.01, 1.0, 100.0):
        for n in (1, 2, 7):
            v = rng.standard_normal((n, 3))
            v /= np.linalg.norm(v, axis=1)[:, None]
            v[-1] = v[0]
            P = np.eye(3) - np.linalg.inv(np.eye(3) + v.T @ v / tau ** 2)
            top = np.linalg.eigvalsh(P)[-1]
            assert top <= n / (n + tau ** 2) + 1e-9 and n / (n + tau ** 2) <= min(1, n / (1 + tau ** 2)) + 1e-12


def test_no_bound_with_a_nonconstant_mean():
    """(4 G + H) / Gamma of Proposition 2(a) decreases to zero."""
    ray = lambda r: r * np.exp(-r * r / 2)
    over = lambda x: (np.sqrt(np.pi / 2) * 2 * ndtr(-x) if x > 0
                      else -x + np.sqrt(np.pi / 2))                 # E(|z'| - x)_+ for z' in the plane
    ratio = []
    for M in (4, 8, 16):
        gam = quad(lambda r: ray(r) * over(M - r), 0, M, epsabs=0, limit=300)[0] \
            + quad(lambda r: ray(r) * over(M - r), M, M + 12, epsabs=0)[0]
        G = quad(lambda r: pdf(r) * over(M - r), -M, M, epsabs=0, limit=300, points=[M / 2])[0] \
            + quad(lambda r: pdf(r) * over(M - r), M, M + 12, epsabs=0)[0]
        ratio.append((4 * G + over(M)) / gam)
    assert ratio[0] > ratio[1] > ratio[2] and ratio[2] < 0.25


def test_bounds_at_small_and_huge_budgets():
    for k in (3, 4, 5, 10, 99):
        up = gap_upper(k)[0]
        assert np.isfinite(up) and up <= np.sqrt(2 * np.pi * k) * (1 + 1e-12)
        assert chi_mean(k - 1) / np.sqrt(2 * np.log(k)) <= up       # the sphere of Theorem 3
    with np.errstate(all='raise'):                                  # k * R exceeds 64-bit integers here
        for k in (10 ** 10, 10 ** 12):
            assert np.isfinite(nested_one_round(np.int64(1), np.int64(k), k))
            assert 0.97 < gap_lower(k, k) / s_star(k) < 1
