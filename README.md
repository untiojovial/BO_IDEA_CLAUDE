# ¿Cuánto vale una ronda de adaptación?

Artículo: **"What is a round of adaptivity worth? Sharp laws for Gaussian process optimization"**
([`paper/main.pdf`](paper/main.pdf), 19 páginas, en inglés, con todas las demostraciones). La versión anónima para la revista se genera con [`paper/make_submission.sh`](paper/make_submission.sh).

## La pregunta

En optimización bayesiana se pueden evaluar los puntos uno a uno, aprendiendo de cada resultado, o en lotes, que es más rápido pero más ciego. ¿Cuánto se puede perder al agrupar `k` evaluaciones en pocas rondas?

Jiang, Chai, González y Garnett (ICML 2020) aproximan la política secuencial óptima por el mejor lote, y dejan abierto si hay cotas explícitas de esa diferencia. El artículo da la respuesta para priors gaussianos.

## Resultados

`V_R(k)` es el mejor valor esperado con `k` evaluaciones en `R` rondas. Los teoremas suponen un dominio finito, media constante y covarianza conocida.

| Resultado | Enunciado | Estado |
|---|---|---|
| Ley de las rondas (Teorema 1) | `V_r(k) ≥ (r/R)·V_R(k)`, con cualquier covarianza y cualquier ruido | Demostrado. Núcleo en Lean 4 |
| La ley no se puede mejorar (Teorema 2) | El peor caso de `V_R/V_r` tiende a `R/r` | Demostrado |
| Valor total de adaptarse (Teorema 3) | Sin ruido, el peor caso de `V_k/V_1` es `(1+o(1))·√(k/(2 ln k))` | Demostrado |
| Lo mismo con ruido (Teorema 4) | Con ruido de varianza `τ²` y varianzas a priori de 1 como mucho, vale la misma fórmula con `κ = k/(1+τ²)` en lugar de `k`. Si `κ` está acotado, la ventaja también | Demostrado |
| Rondas y presupuesto a la vez (Corolario 4) | Cotas uniformes en `R`, separadas por un factor 2 como mucho en el límite | Demostrado |
| Dónde deja de valer (Proposiciones 1 y 2) | Con media no constante o un hiperparámetro desconocido no hay cota posible | Demostrado |

La idea central: una política de `R` rondas se puede ejecutar con solo `r` rondas reales si en las demás el resultado se sustituye por una muestra de su propia distribución a posteriori. Se ahorran rondas, no necesariamente evaluaciones. El valor de la política resultante es **exactamente** la suma de lo que aportaban las rondas que siguen siendo reales.

## Lo que no se afirma

- Las demostraciones las ha revisado el autor, con ayuda de sistemas de IA. No consta una revisión humana externa ni por pares. Ver [`AUDITORIA_FINAL_MOR.md`](AUDITORIA_FINAL_MOR.md).
- No se afirma nada para dominios infinitos, aunque las cotas no dependen del tamaño del dominio.
- En Lean están la identidad y la fracción `r/R` del Teorema 1 dadas innovaciones independientes, los Corolarios 1 y 2, el paso adaptativo del Lema 1, el Lema 3, el Lema 4 y las constantes del Teorema 4(a). No están los Teoremas 2, 3 y 4, las proposiciones ni la parte gaussiana del Lema 1.
- La cota superior explícita converge despacio: con `k = 10⁶` es unas 3 veces `√(k/(2 ln k))`.
- El peor caso no es el habitual. Con kernels corrientes y `k = 16`, un solo lote elegido con la heurística habitual conserva entre el 71 % y el 95 % del valor de la misma regla ejecutada en secuencia, sin ruido. En los cuatro casos que repetí con ruido, entre el 68 % y el 76 %.
- La novedad se ha buscado en arXiv, OpenAlex (también en texto completo), zbMATH Open y la web. **Falta MathSciNet.** Ver [`docs/ORIGINALIDAD.md`](docs/ORIGINALIDAD.md).

## Reproducir

```bash
python -m venv .venv && . .venv/bin/activate
pip install -e ".[dev]"
pytest -q                                      # 47 tests, menos de un minuto

python experiments/e1_gap_constants.py         # tabla 1 y figura 2
python experiments/e2_nested_spheres.py        # figura 1
python experiments/e3_standard_priors.py m52 0.1 ei   # tabla 2: un caso por ejecución

python experiments/e4_noise.py m52 0.1 ei      # tabla 3 (ruido): un caso por ejecución, unos 3 min

python paper/make_figures.py                   # tablas y figuras a partir de results/
cd paper && latexmk -pdf main.tex
```

Los casos de `e3` y `e4` son los nombres de fichero `results/e3_<kernel>_<longitud>_<regla>.json` y `results/e4_…`.

Lean (hace falta [elan](https://github.com/leanprover/elan)):

```bash
cd lean && lake exe cache get && lake build
```

## Estructura

- `paper/`: artículo, bibliografía, figuras.
- `src/roundlaw/`: simulador, priors y cotas.
- `experiments/`, `results/`, `tests/`: experimentos, sus salidas y las comprobaciones.
- `lean/`: verificación formal, un fichero por resultado.
- `docs/`: originalidad, lista de tareas y guía de envío.
- `AUDITORIA_FINAL_MOR.md`: última revisión científica, con lo que falta por comprobar.
