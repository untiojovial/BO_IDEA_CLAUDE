"""Figures and table of the paper, from results/*.json."""
import glob
import json
import pathlib

import matplotlib
matplotlib.use('pdf')
import matplotlib.pyplot as plt
import numpy as np

ROOT = pathlib.Path(__file__).resolve().parents[1]
OUT = ROOT / 'paper' / 'figures'
OUT.mkdir(exist_ok=True)
INK, SEC, GRID, AXIS, BLUE = '#191919', '#666666', '#e7e7e7', '#c2c2c2', '#257de0'
plt.rcParams.update({'font.family': 'serif', 'font.serif': ['Latin Modern Roman', 'DejaVu Serif'], 'mathtext.fontset': 'cm',
                     'font.size': 9, 'axes.edgecolor': AXIS, 'axes.labelcolor': SEC, 'xtick.color': SEC, 'ytick.color': SEC,
                     'text.color': INK, 'axes.spines.top': False, 'axes.spines.right': False, 'axes.linewidth': 0.8,
                     'axes.grid': True, 'grid.color': GRID, 'grid.linewidth': 0.6, 'axes.axisbelow': True, 'pdf.fonttype': 42,
                     'xtick.minor.visible': False, 'ytick.minor.visible': False})


def load(name):
    return json.loads((ROOT / 'results' / name).read_text())


# 1. the law is attained
rows = load('e2_nested_spheres.json')
fig, axs = plt.subplots(1, 3, figsize=(6.4, 2.2), constrained_layout=True)
for ax, (R, r) in zip(axs, [(2, 1), (12, 3), (12, 1)]):
    d = [x for x in rows if x['R'] == R and x['r'] == r]
    k = [x['k'] for x in d]
    law = R / r
    ax.fill_between(k, [x['ratio_certified'] for x in d], [x['ratio_design'] for x in d], color=BLUE, alpha=0.18, lw=0)
    ax.plot(k, [x['ratio_design'] for x in d], color=BLUE, lw=1.6)
    ax.plot(k, [x['ratio_certified'] for x in d], color=BLUE, lw=1.6)
    ax.axhline(law, color=SEC, lw=1.2, ls=(0, (6, 4)))
    ax.text(k[0], law * 1.02, f'law $R/r={law:g}$', va='bottom', color=SEC)
    ax.set_xscale('log')
    ax.set_ylim(0, law * 1.18)
    ax.set_title(f'$R={R}$ rounds cut to $r={r}$', fontsize=9, loc='left')
    ax.set_xlabel('evaluations $k$')
axs[0].set_ylabel('$V_R(k)/V_r(k)$')
fig.savefig(OUT / 'law.pdf')

# 2. phase diagram
d = load('e1_gap_constants.json')
fig, ax = plt.subplots(figsize=(4.4, 2.7), constrained_layout=True)
k = 10 ** 6
p = [x for x in d['phase'] if x['k'] == k]
R = np.array([x['R'] for x in p])
s = np.sqrt(k / (2 * np.log(k)))
ax.fill_between(R, [x['lower'] for x in p], [x['upper'] for x in p], color=BLUE, alpha=0.18, lw=0)
ax.plot(R, [x['lower'] for x in p], color=BLUE, lw=1.6)
ax.plot(R, [x['upper'] for x in p], color=BLUE, lw=1.6)
ax.plot(R, np.minimum(R, s), color=SEC, lw=1.2, ls=(0, (6, 4)))
ax.set_xscale('log')
ax.set_yscale('log')
ax.set_ylim(0.8, 2000)
ax.text(3e6, gap := p[-1]['upper'], 'proved upper bound', va='center', color=SEC, fontsize=8)
ax.text(3e6, s * 1.12, r'$\min(R,s_*(k))$', va='bottom', color=SEC, fontsize=8)
ax.text(3e6, p[-1]['lower'] * 0.86, 'proved lower bound', va='top', color=SEC, fontsize=8)
ax.set_xlim(1, 1.4e6)
ax.set_xlabel('rounds $R$')
ax.set_ylabel(r'largest $V_R(k)/V_1(k)$')
fig.savefig(OUT / 'phase.pdf')

# 3. ordinary priors
files = sorted(glob.glob(str(ROOT / 'results' / 'e3_*.json')))
E = [json.loads(open(f).read()) for f in files]
fig, ax = plt.subplots(figsize=(4.4, 2.6), constrained_layout=True)
r = [1, 2, 4, 8, 16]
for e in E:
    ax.plot(r, [x['batch'] / e['V'] for x in e['rounds']] + [1], color=BLUE, lw=1.3, alpha=0.55)
ax.plot(r, [x / 16 for x in r], color=SEC, lw=1.2, ls=(0, (6, 4)))
ax.set_xscale('log', base=2)
ax.set_xticks(r, r)
ax.set_ylim(0, 1.06)
ax.text(1.15, 0.63, 'eight prior/rule pairs', color=INK, fontsize=8)
ax.text(5.2, 0.11, 'guarantee $r/16$ for every prior', color=SEC, fontsize=8)
ax.set_xlabel('rounds $r$ for the same 16 evaluations')
ax.set_ylabel('value kept')
fig.savefig(OUT / 'ordinary.pdf')

# table
name = {'m52': r'Mat\'ern 5/2', 'm12': r'Mat\'ern 1/2', 'se': 'Squared exp.'}
rule = {'ei': 'EI', 'ucb': 'UCB', 'ts': 'Thompson'}
lines = []
for e in sorted(E, key=lambda e: (e['rule'] != 'ei', e['rule'], e['kind'], e['ell'])):
    kept = ' & '.join(f"{x['batch'] / e['V']:.2f}" for x in e['rounds'])
    z = max(abs(x['z']) for x in e['rounds'])
    lines.append(f"{name[e['kind']]} & {e['ell']:g} & {rule[e['rule']]} & {e['V']:.2f} & {e['emax']:.2f} & {kept} & {z:.1f}\\\\")
(ROOT / 'paper' / 'table_ordinary.tex').write_text('\n'.join(lines) + '\\bottomrule\n')
lines, worst = [], 0
for f in sorted(glob.glob(str(ROOT / 'results' / 'e4_*.json')), key=lambda f: (f.endswith('ucb.json'), f)):
    kind, ell, ru = pathlib.Path(f).stem[3:].split('_')
    rows = json.loads(open(f).read())
    worst = max([worst] + [x['kept']['1'][1] for x in rows])
    lines.append(f"{name[kind]} & {ell} & {rule[ru]} & " + ' & '.join(f"{x['kept']['1'][0]:.2f}" for x in rows) + '\\\\')
(ROOT / 'paper' / 'table_noise.tex').write_text('\n'.join(lines) + '\\bottomrule\n')
print('largest standard error in the noise table', worst)
g = [x for x in d['gap'] if x['k'] in (10 ** 4, 10 ** 6, 10 ** 8, 10 ** 12)]
(ROOT / 'paper' / 'table_gap.tex').write_text('\n'.join(
    f"$10^{{{int(round(np.log10(x['k'])))}}}$ & {x['s_star']:,.1f} & {x['lower_ratio']:.3f} & {x['nested_ratio']:.3f} & {x['upper_ratio']:.2f}\\\\" for x in g) + '\\bottomrule\n')
print(open(ROOT / 'paper' / 'table_ordinary.tex').read(), open(ROOT / 'paper' / 'table_gap.tex').read())
