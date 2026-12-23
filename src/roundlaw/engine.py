"""Batched simulation of round-limited policies in innovation coordinates.

A centred Gaussian vector f on a finite set X has covariance K. When points q_1, q_2, ... are
evaluated, f = sum_t c_t xi_t + (unseen part), with xi_t iid N(0,1) and c_t in R^n a deterministic
function of q_1..q_t (Lemma 1 of the paper). A policy sees the path `om`; the truth moves along `xi`.
Both coincide in a real round; in a hallucinated round `om` is an independent copy.
"""
import numpy as np
from scipy.special import ndtr


def ei(mu, sd, best):
    u = (mu - best) / np.maximum(sd, 1e-12)
    pdf = np.exp(-0.5 * u * u) / np.sqrt(2 * np.pi)
    return np.where(sd > 1e-9, sd * (u * ndtr(u) + pdf), np.maximum(mu - best, 0))


class State:
    """N independent campaigns on the same prior; all arrays are (N, n) or (N, t, n)."""

    def __init__(self, K, N, noise=0.0, mean=None):
        self.K, self.N, self.n, self.noise = K, N, K.shape[0], noise
        self.C = np.zeros((N, 0, self.n))
        self.var = np.tile(np.diag(K).copy(), (N, 1))
        m = np.zeros(self.n) if mean is None else np.asarray(mean, float)
        self.mu_om = np.tile(m, (N, 1))      # posterior mean seen by the policy
        self.mu_xi = np.tile(m, (N, 1))      # posterior mean given the real values
        self.Q = np.zeros((N, 0), int)
        self.best = np.full(N, -np.inf)      # incumbent seen by the policy

    def coefficients(self, q):
        """c_t for the next evaluation at q (one index per campaign)."""
        r = np.arange(self.N)
        cq = self.C[r, :, q]
        cov = self.K[q] - np.einsum('nt,ntx->nx', cq, self.C)
        s2 = np.maximum(self.var[r, q], 0) + self.noise ** 2
        ok = s2 > 1e-10
        return np.where(ok[:, None], cov / np.sqrt(np.where(ok, s2, 1.0))[:, None], 0.0)

    def evaluate(self, q, om, xi):
        r = np.arange(self.N)
        c = self.coefficients(q)
        self.C = np.concatenate([self.C, c[:, None, :]], axis=1)
        self.var = np.maximum(self.var - c ** 2, 0)
        self.mu_om = self.mu_om + c * om[:, None]
        self.mu_xi = self.mu_xi + c * xi[:, None]
        self.Q = np.concatenate([self.Q, q[:, None]], axis=1)
        self.best = np.maximum(self.best, self.mu_om[r, q])


def ei_rule(st, t, rng):
    if t == 0:
        return np.full(st.N, int(np.argmax(np.diag(st.K) + 1e-9 * np.arange(st.n)[::-1])))
    return np.argmax(ei(st.mu_om, np.sqrt(st.var), st.best[:, None]), axis=1)


def ucb_rule(st, t, rng, beta=2.0):
    return np.argmax(st.mu_om + beta * np.sqrt(st.var), axis=1)


def thompson_rule(st, t, rng):
    """Exact Thompson sampling: residual process = prior draw minus its projection."""
    L = np.linalg.cholesky(st.K + 1e-9 * np.eye(st.n))
    g = rng.standard_normal((st.N, st.n)) @ L.T
    s = State(st.K, st.N, st.noise)
    for j in range(st.Q.shape[1]):               # innovations of g along the same points
        q = st.Q[:, j]
        c = st.C[:, j]
        r = np.arange(st.N)
        s2 = np.maximum(s.var[r, q], 0) + st.noise ** 2
        z = (g[r, q] + st.noise * rng.standard_normal(st.N) - s.mu_xi[r, q]) / np.sqrt(np.maximum(s2, 1e-10))
        z = np.where(s2 > 1e-10, z, 0.0)
        s.mu_xi = s.mu_xi + c * z[:, None]
        s.var = np.maximum(s.var - c ** 2, 0)
    return np.argmax(st.mu_om + g - s.mu_xi, axis=1)


RULES = {'ei': ei_rule, 'ucb': ucb_rule, 'ts': thompson_rule}


def run(K, k, rule, N, seed, real=None, noise=0.0, mean=None, seed_om=None):
    """Sequential policy with k one-point rounds; `real` is the set A of real rounds (default: all).

    Returns the state and the path seen by the policy. Terminal action of the policy: argmax mu_om.
    """
    rng = np.random.default_rng(seed)
    xi = rng.standard_normal((N, k))
    fake = rng.standard_normal((N, k))
    keep = np.ones(k, bool) if real is None else np.isin(np.arange(k), list(real))
    om = np.where(keep, xi, fake)
    st = State(K, N, noise, mean)
    f = RULES[rule] if isinstance(rule, str) else rule
    for t in range(k):
        st.evaluate(f(st, t, rng), om[:, t], xi[:, t])
    return st, om, xi


def contributions(K, k, rule, N, seed, noise=0.0, mean=None):
    """Per-campaign contributions c_t(a) xi_t of every round, shape (N, k); their mean is T_t."""
    st, om, _ = run(K, k, rule, N, seed, None, noise, mean)
    a = np.argmax(st.mu_om, axis=1)
    return st.C[np.arange(N), :, a] * om


def values(K, k, rule, N, seed, real=None, noise=0.0, mean=None):
    """(value with the policy's own action, value with the action argmax of the real posterior mean).

    The real posterior mean only uses evaluations made up to the last real round.
    """
    st, om, xi = run(K, k, rule, N, seed, real, noise, mean)
    r = np.arange(N)
    a = np.argmax(st.mu_om, axis=1)
    last = k if real is None else max(real) + 1
    m = 0 if mean is None else np.asarray(mean, float)
    mu = m + np.einsum('ntx,nt->nx', st.C[:, :last], xi[:, :last])
    return st.mu_xi[r, a], mu.max(axis=1)


def batch_values(K, k, sizes, rule, N, seed, noise=0.0):
    """Usual batch heuristic: pick each batch with sampled fantasies, then replace them by the data."""
    rng = np.random.default_rng(seed)
    st = State(K, N, noise)
    f = RULES[rule]
    t = 0
    r = np.arange(N)
    for b in sizes:
        start_mu = st.mu_xi.copy()
        xis = rng.standard_normal((N, b))
        for j in range(b):
            st.evaluate(f(st, t, rng), rng.standard_normal(N), xis[:, j])
            t += 1
        st.mu_om = st.mu_xi.copy()               # the data replace the fantasies
        st.best = np.max(np.take_along_axis(st.mu_xi, st.Q, axis=1), axis=1)
    return st.mu_xi.max(axis=1)
