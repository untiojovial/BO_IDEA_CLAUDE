"""Explicit two-sided bounds on the largest adaptivity gap, and the phase diagram in (R, k)."""
import json
import pathlib

import numpy as np

from roundlaw.theory import gap_lower, gap_upper, s_star

out = {'gap': [], 'phase': []}
for e in (2, 3, 4, 5, 6, 8, 10, 12):
    k = 10 ** e
    up, arg = gap_upper(k)
    two = np.sqrt(k - 1.5) / np.sqrt(2 * np.log(k))
    out['gap'].append(dict(k=k, s_star=s_star(k), upper=up, upper_ratio=up / s_star(k), n_T=arg,
                           lower_two_rounds=two, lower_ratio=two / s_star(k), nested_ratio=gap_lower(k, k) / s_star(k)))
    print(f"k=1e{e:<2} s*={s_star(k):10.2f}  upper/s*={up / s_star(k):.3f}  incumbent lower/s*={two / s_star(k):.3f}"
          f"  nested lower/s*={gap_lower(k, k) / s_star(k):.3f}  (n,T)={arg}")
for e in (4, 6, 8):
    k = 10 ** e
    up = gap_upper(k)[0]
    for R in np.unique(np.round(np.geomspace(1, k, 40)).astype(int)):
        out['phase'].append(dict(k=k, R=int(R), upper=float(min(R, up)), lower=float(gap_lower(k, int(R)))))
pathlib.Path('results/e1_gap_constants.json').write_text(json.dumps(out, indent=1))
