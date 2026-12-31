# Supplementary material

Code, results, tests and formal verification for the manuscript "What Is a Round of Adaptivity Worth?".

| Folder | Content |
|---|---|
| `src/roundlaw/` | Simulator of adaptive and compiled policies, priors, and the bounds of the paper |
| `experiments/` | One script per experiment |
| `results/` | Output of the scripts, as used in the tables and figures |
| `tests/` | Checks of the round law, of the inequalities in the proofs and their degenerate cases, and of optimal values on small problems |
| `lean/` | Lean 4 proofs, listed below |

## Reproduce

```bash
pip install -e ".[dev]"
pytest -q                                             # under a minute
python experiments/e1_gap_constants.py                # Table 1 and Figure 2
python experiments/e2_nested_spheres.py               # Figure 1
python experiments/e3_standard_priors.py m52 0.1 ei   # Table 2 and Figure 3, one case per run
python experiments/e4_noise.py m52 0.1 ei             # Table 3, one case per run, a few minutes
```

The cases of `e3` and `e4` are the file names in `results/`: covariance, length and rule.

```bash
cd lean && lake exe cache get && lake build
```

The build prints the axioms used by each result. They are the three standard ones.

| File in `lean/RoundLaw/` | Statement of the paper |
|---|---|
| `Law.lean` | Identity (3) and the fraction r/R of Theorem 1, Corollaries 1 and 2, given independent innovations. In Corollary 2 the last contribution is assumed nonnegative |
| `Adaptive.lean` | The step of Lemma 1 from fixed designs to adaptive designs |
| `Separation.lean` | Lemma 3, second inequality, also for standard normal variables |
| `Energy.lean` | Lemma 4 |
| `Constants.lean` | The arithmetic of the constants in the proof of Theorem 4(a) |

Not formalized: that the innovations of a fixed design are independent standard normal variables, Theorems 2, 3 and 4, and the propositions.
