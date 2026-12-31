"""Closed-form constants and bounds of the paper."""
import numpy as np
from scipy.special import gammaln, log_ndtr, ndtr, ndtri


def s_star(k):
    """Leading term sqrt(k / (2 ln k)) of the largest adaptivity gap."""
    return np.sqrt(k / (2 * np.log(k)))


def chi_mean(m):
    """E||z|| for z standard normal in R^m."""
    return np.sqrt(2) * np.exp(gammaln((m + 1) / 2) - gammaln(m / 2))


def separation_factor(n, T):
    """(alpha, beta) with E max_{0<=j<=n} X_j >= alpha*eps - beta*D (Lemma: sequential separation)."""
    lphi = log_ndtr(T)
    q = ndtr(-T)
    hit = -np.expm1(n * lphi)                                 # 1 - Phi(T)^n
    pdf = np.exp(-0.5 * T * T) / np.sqrt(2 * np.pi)
    return T * hit, pdf / np.sqrt(ndtr(T) * q)


def gap_upper(k):
    """Best explicit bound on V_inf(k)/A_1(k) over the free parameters n and T; also min with sqrt(2 pi k)."""
    best, arg = np.sqrt(2 * np.pi * k), None
    for n in np.unique(np.round(np.geomspace(2, k - 1, 400)).astype(np.int64)):
        T = -ndtri(np.geomspace(0.05, 40, 200) / n * 1.0)
        T = T[np.isfinite(T) & (T >= 1)]
        if not len(T):
            continue
        a, b = separation_factor(n, T)
        val = np.sqrt(2 * np.pi * n) + np.sqrt(k + 1) * (1 + np.sqrt(2 * np.pi) * b) / a
        i = int(np.argmin(val))
        if val[i] < best:
            best, arg = float(val[i]), (int(n), float(T[i]))
    return best, arg


def nested_one_round(m, R, k):
    """Upper bound on V_1(k) for the nested-spheres prior with R levels of dimension m."""
    L = np.sqrt(2 * np.log(k))
    return L + 1 / L + (np.sqrt(m) + np.sqrt(2 * (np.log(k) + np.log(R)))) / np.sqrt(R)


def nested_full(m, R):
    """V_R(mR) of the nested-spheres prior (continuous spheres)."""
    return np.sqrt(R) * chi_mean(m)


def gap_lower(k, R):
    """Certified lower bound on sup V_R(k)/V_1(k): best m with m*R' <= k, R' <= R."""
    best = 1.0
    for Rp in np.unique(np.round(np.geomspace(1, R, 200)).astype(np.int64)):
        m = k // Rp
        if m >= 1:
            best = max(best, nested_full(m, Rp) / nested_one_round(m, Rp, k))
    return best
