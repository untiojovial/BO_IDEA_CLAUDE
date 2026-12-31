# Cómo enviarlo a *Mathematics of Operations Research*

Se envía en el formulario de la revista (ScholarOne): <https://mc.manuscriptcentral.com/mathor>. Las normas están en <https://pubsonline.informs.org/page/moor/submission-guidelines>. Necesitas una cuenta con tu ORCID.

## Ficheros

| Fichero | Tipo en el formulario |
|---|---|
| `manuscript.pdf` | Documento principal. Es anónimo |
| `supplement.zip` | Material suplementario. Es anónimo |
| `cover_letter.pdf` | Carta. Lleva tu nombre: súbela solo como carta, nunca como material para revisores |

La carta y el suplemento están en [`paper/submission/`](../paper/submission). `manuscript.pdf` no está en GitHub, porque la plantilla de la revista prohíbe usarla para distribuir artículos en internet. Se envía aparte.

## Datos para copiar

**Título**

> What Is a Round of Adaptivity Worth? Sharp Laws for Gaussian Process Optimization

**Resumen** (147 palabras)

> Evaluating points in parallel saves time but gives up the chance to react to earlier results. We determine the largest possible loss when the unknown function has a Gaussian process prior on a finite domain, with constant mean and known covariance. The value per round never increases with the number of rounds, for every such prior and noise level. So halving the rounds keeps at least half of the value, and this cannot be improved. The proof is constructive: the feedback of any round can be replaced by samples from the posterior, and the value lost is exactly that round's contribution. Without noise, the largest ratio between fully sequential and single-batch values is asymptotically the square root of the ratio of the budget to twice its logarithm. Noise acts as a discount on the budget. With a nonconstant mean, or one unknown hyperparameter, no such bound exists.

**Palabras clave**

> Bayesian optimization; adaptivity gap; batch evaluation; Gaussian processes; sequential design; value of information

**Área.** Learning Theory, que también puede aparecer como *Learning & Computation*. Si no encaja, Stochastic Models.

**Clasificación MSC 2020**, si la pide: 62L05 (principal), 60G15, 90C15, 62K05.

**Autor.** Eduardo Pérez González. Independent researcher, Zaragoza, Spain. ORCID 0009-0007-0303-8839.

**Uso de IA**, si lo pregunta:

> Claude Code (Anthropic) was used to suggest the research question and ideas, to develop the results, to draft the proofs and the text, and to write the code and the Lean development. ChatGPT (OpenAI) was used to review the manuscript. Details are in the section "Use of artificial intelligence" of the manuscript.

**Datos y código**, si lo pregunta:

> All code, results, tests and the Lean development are in the supplementary material. The article uses no external data.

**Preprint**, si lo pregunta: sí. Hay una versión firmada en el repositorio público de GitHub.

## Lo que solo puedes contestar tú

- [ ] Financiación. Si no hubo: *This research received no external funding.*
- [ ] Conflictos de interés. Si no hay: *The author declares no competing interests.*
- [ ] Que el artículo no está enviado a otra revista. La carta ya lo afirma.
- [ ] Que has revisado, verificado y editado lo que generó la IA. El artículo dice que has revisado el manuscrito, incluidas las demostraciones.
- [ ] Abrir el PDF que genera el formulario y comprobar que no aparece tu nombre antes de confirmar.
