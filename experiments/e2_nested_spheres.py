"""Rounds on the nested-spheres prior: attained V_r (trunk design) against the law V_R <= (R/r) V_r."""
import json
import pathlib

import numpy as np

from roundlaw.nested import trunk_gain
from roundlaw.theory import nested_full, nested_one_round

rng = np.random.default_rng(20261223)
rows = []
for R in (2, 4, 12):
    for m in (4, 16, 64, 256, 1024, 4096, 16384):
        for r in [x for x in (1, 2, 3, 4, 6) if R % x == 0 and x < R]:
            g, se = trunk_gain(m, R // r, R, 100000, rng)
            full, k = nested_full(m, R), m * R
            rows.append(dict(R=R, r=r, m=m, k=k, law=R / r, ratio_design=full / (r * g), se=full / (r * g) * se / g,
                             ratio_certified=full / (r * nested_one_round(m, R, k))))
            if m in (16, 256, 16384):
                print(f"R={R:2d} r={r} m={m:5d}: law {R / r:5.2f}   V_R/V_r(design) {full / (r * g):6.3f}"
                      f"   certified >= {rows[-1]['ratio_certified']:.3f}")
            assert full / (r * g) <= R / r + 5 * rows[-1]['se']
pathlib.Path('results/e2_nested_spheres.json').write_text(json.dumps(rows, indent=1))
