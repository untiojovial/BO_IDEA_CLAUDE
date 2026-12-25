# Supplementary material

Code, results, tests and formal verification for the manuscript "What Is a Round of Adaptivity Worth?".

| Folder | Content |
|---|---|
| `src/roundlaw/` | Simulator of adaptive and compiled policies, priors, and the bounds of the paper |
| `experiments/` | One script per experiment |
| `results/` | Output of the scripts, as used in the tables and figures |
| `tests/` | Checks of the round law, of exact optima on small problems and of the inequalities in the proofs |
| `lean/` | Lean 4 proof of the identity behind the round law, given independent innovations |

## Reproduce

```bash
pip install -e ".[dev]"
pytest -q                                             # about 20 seconds
python experiments/e1_gap_constants.py                # Table 1 and Figure 2
python experiments/e2_nested_spheres.py               # Figure 1
python experiments/e3_standard_priors.py m52 0.1 ei   # Table 2 and Figure 3, one case per run
python experiments/e4_noise.py m52 0.1 ei             # Table 3, one case per run, a few minutes
```

The cases of `e3` and `e4` are the file names in `results/`: covariance, length and rule.

```bash
cd lean && lake exe cache get && lake build
```
