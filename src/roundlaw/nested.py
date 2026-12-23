"""The nested-spheres prior: exact simulation of trunk designs.

Payoff of a path u=(u_1..u_R): R^{-1/2} sum_l <u_l, z_{u_1..u_{l-1}}>, each z_p standard normal in R^m.
A round that reveals the L blocks along a pre-chosen path ("trunk") lets the decision maker leave the
trunk after any j < L steps in the best direction; it gains max_j (W_j + |z_j|)/sqrt(R), W a random walk.
Any round-limited policy that repeats this L = R/r blocks per round has value r * E max_j(...).
"""
import numpy as np


def trunk_gain(m, L, R, N, rng):
    """Mean and standard error of max_{0<=j<L} (W_j + |z_j|)/sqrt(R)."""
    step = rng.standard_normal((N, L))                       # <u_j, z_j>, u_j the trunk direction
    rest = rng.chisquare(m - 1, (N, L)) if m > 1 else np.zeros((N, L))
    norm = np.sqrt(step ** 2 + rest)
    walk = np.concatenate([np.zeros((N, 1)), np.cumsum(step, 1)[:, :-1]], 1)
    g = (walk + norm).max(1) / np.sqrt(R)
    return g.mean(), g.std() / np.sqrt(N)
