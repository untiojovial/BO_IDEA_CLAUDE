"""Test priors on finite sets."""
import numpy as np


def grid(d, m):
    g = np.linspace(0, 1, m)
    return np.stack(np.meshgrid(*[g] * d, indexing='ij'), -1).reshape(-1, d)


def stationary(X, kind, ell):
    r = np.sqrt(((X[:, None] - X[None]) ** 2).sum(-1)) / ell
    if kind == 'se':
        return np.exp(-0.5 * r ** 2)
    if kind == 'm52':
        s = np.sqrt(5) * r
        return (1 + s + s * s / 3) * np.exp(-s)
    if kind == 'm32':
        s = np.sqrt(3) * r
        return (1 + s) * np.exp(-s)
    if kind == 'm12':
        return np.exp(-r)
    raise ValueError(kind)


def random_covariance(n, rank, rng, decay=1.0):
    B = rng.standard_normal((n, rank)) * (np.arange(1, rank + 1) ** (-decay / 2))
    return B @ B.T
