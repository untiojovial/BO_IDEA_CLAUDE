# Originalidad

Última búsqueda: 31 de diciembre de 2026. Fuentes: arXiv, OpenAlex (también en texto completo), zbMATH Open (por su API) y búsqueda web general.

**Resultado:** no he encontrado ningún trabajo con la ley de las rondas, su optimalidad, la constante `√(k/(2 ln k))` ni su versión con ruido.
**Alcance:** no haber encontrado un precedente no demuestra que no exista. Falta MathSciNet, que requiere una suscripción institucional.

## Búsqueda en zbMATH Open

- `"adaptivity gap"`: 49 resultados. Son de sondeo estocástico, mochila, orientación, influencia y similares. Al añadir `Gaussian` o `"Gaussian process"` no queda ninguno.
- `"power of adaptivity"` (10), `"rounds of adaptivity"` (21), `"stochastic probing"` (36) y `"adaptive submodularity"` (16): ninguno trata un prior gaussiano con recompensa igual al máximo.
- `adaption & "Gaussian measure"`: solo Kadane y otros 1988.
- `"Wiener measure" & "global optimization"`: 11 resultados (Ritter, Calvin y otros). Es la rama más cercana que faltaba en el artículo. Estudia el ritmo del error para un proceso concreto, no el cociente de valores para todo prior.
- También se revisaron las 71 citas de Wasilkowski y Woźniakowski 1984 y las 8 de Kadane y otros 1988 que registra OpenAlex. Se miraron los títulos, y los resúmenes de las que parecían próximas.

Límite: zbMATH busca en títulos, resúmenes y reseñas, no en el texto completo.

## Búsqueda en texto completo (OpenAlex)

Para compensar la falta de MathSciNet se buscó dentro del texto de los artículos, tesis y congresos que OpenAlex tiene indexados:

- `"adaptivity gap"` con `"Gaussian process"` (48), con `"Bayesian optimization"` (19), con `"knowledge gradient"` (9), con `"multivariate normal"` (10) y con `Sudakov` (3).
- `"rounds of adaptivity"` con `"Gaussian process"` (48).
- `"adaptive information"` con `"Gaussian measure"` y `maximum` (16).

De cada consulta se miraron los títulos de los 40 primeros resultados, y los resúmenes de los que parecían próximos. Ninguno contiene los teoremas. Los más cercanos tratan recompensas submodulares, cajas independientes (*Pandora's box*) o identificación de hipótesis.

## Actualización del 31 de diciembre de 2026

- **arXiv:** 12 consultas. `"adaptivity gap"` con `Gaussian` en el resumen, o con `"Gaussian process"` en cualquier campo, da 0 resultados. Con `"Bayesian optimization"` da 2: el de búsqueda activa de 2018, ya citado, y otro que solo coincide en las palabras.
- **OpenAlex:** 8 consultas, y los trabajos desde 2024 que citan a Jiang y otros 2020 (22), a Jiang y otros 2018 (3) y a Desautels y otros 2014 (60 de 83). Se miraron los títulos.
- **zbMATH Open:** 9 consultas. `"adaptivity gap"` de 2025 y 2026 da 9 resultados, todos de problemas discretos.

Ninguno contiene los teoremas. Los nuevos más próximos:

| Trabajo | Qué hace | Diferencia | Leído |
|---|---|---|---|
| Krieg, Novak, Ullrich 2026 ([2610.33733](https://arxiv.org/abs/2610.33733)) | La ventaja de adaptarse en problemas lineales sobre conjuntos convexos está acotada por un factor de orden `n` | Peor caso y problemas lineales; aquí valor medio y un máximo | Resumen e introducción |
| Tao 2026 ([2611.28252](https://arxiv.org/abs/2611.28252)) | Valor minimax de adaptarse a los resultados al estimar una media de Bernoulli | Otro modelo y otro criterio | Resumen e introducción |
| Dughmi y otros 2026 ([2609.04059](https://arxiv.org/abs/2609.04059)) | Caja de Pandora por lotes | Cajas independientes con coste | Resumen e introducción |
| De Azevedo, Hennebelle 2026 ([2611.39973](https://arxiv.org/abs/2611.39973)) | Brecha en maximización de influencia | Grafos | Resumen |
| Hadad 2026 ([Zenodo](https://doi.org/10.5281/zenodo.25530699)) | Cinco lecturas adaptativas frente a ocho fijas en un contraste gaussiano concreto | Un ejemplo de contraste de hipótesis, no de optimización | Resumen |

En el repositorio de la Universidad de Columbia aparecieron dos informes que no se habían visto. Ninguno trata cocientes de valor ni recompensas que sean un máximo:

- Traub, Wasilkowski y Woźniakowski 1984, *When Is Nonadaptive Information as Powerful as Adaptive Information?* ([PDF](https://academiccommons.columbia.edu/doi/10.7916/D8NV9S9H/download)). Repasa cuándo ayuda adaptarse. En caso medio solo trata problemas lineales, también con error estocástico, y ahí no ayuda. Leídos los pasajes sobre caso medio y problemas no lineales.
- Kadane y Wasilkowski 1983, *Average Case ε-Complexity in Computer Science: A Bayesian View* ([PDF](https://academiccommons.columbia.edu/doi/10.7916/D8959RGB/download)). Relaciona la información adaptativa con los experimentos secuenciales; en análisis factorial, lo secuencial no mejora. Leídos el resumen y los pasajes sobre diseño secuencial.

## Trabajos más cercanos

| Trabajo | Qué hace | Diferencia | Leído |
|---|---|---|---|
| Jiang, Chai, González, Garnett 2020 ([1909.04568](https://arxiv.org/abs/1909.04568)) | Aproxima la política óptima por el mejor lote y pregunta por cotas explícitas | Aquí se dan para media constante, y se prueba que no existen con media no constante | Los pasajes relevantes |
| Jiang, Malkomes, Moseley, Garnett 2018 ([1811.08871](https://arxiv.org/abs/1811.08871)) | Cota inferior de la brecha en búsqueda activa | Otro modelo, no gaussiano | El teorema 2 |
| Gupta, Nagarajan, Singla 2017 ([1608.00673](https://arxiv.org/abs/1608.00673)) | Brecha constante en sondeo estocástico, recorriendo un camino al azar del árbol de la política | La idea del camino es la misma y se cita. Allí los elementos son independientes y se pierde un factor; aquí unas rondas son reales y el valor es exacto | Introducción y esquema de la sección 3 |
| Maiti, Xu, Jamieson 2026 ([2605.15663](https://arxiv.org/abs/2605.15663)) | Brecha polinómica en bandits lineales | Criterio minimax con confianza fija; aquí es bayesiano con presupuesto fijo | Resumen e introducción |
| Li, Liu, Zhang 2025 ([2504.15547](https://arxiv.org/abs/2504.15547)) | Sondeo con funciones subaditivas | Elementos independientes | Resumen |
| Gupta, Moseley, Zhou 2026 ([2606.09729](https://arxiv.org/abs/2606.09729)) | Sondeo bayesiano en grafos | Correlación dada por un grafo | Resumen |
| Ghuge, Gupta, Nagarajan 2024 ([2106.16115](https://arxiv.org/abs/2106.16115)) | Rondas frente a calidad en cobertura submodular | Otro objetivo | Resumen |
| Arias-Castro, Candès, Davenport 2013 ([1111.4646](https://arxiv.org/abs/1111.4646)) | Con ruido, medir de forma adaptativa apenas mejora la estimación de señales dispersas | Criterio minimax y error cuadrático, probado con contrastes; aquí es optimización bayesiana, con constante exacta | Resumen, introducción y teoremas 1 y 2 |
| Wasilkowski, Woźniakowski 1984 ([PDF](https://academiccommons.columbia.edu/doi/10.7916/D8JM2JK6/download)) | Adaptarse no ayuda, en media, en problemas lineales con medidas ortogonalmente invariantes | Solo problemas lineales. Dice expresamente que no había trabajos sobre los no lineales en caso medio | Enunciados, introducción y demostración del teorema principal |
| Kadane, Wasilkowski, Woźniakowski 1988 ([zbMATH 0661.94004](https://zbmath.org/0661.94004)) | Lo extiende a ruido normal aditivo e independiente; dos ejemplos muestran que falla con otros ruidos | Solo problemas lineales | Resumen detallado en zbMATH; **falta el texto completo** |
| Ritter 1990; Calvin, Hefter, Herzwurm 2017 ([1601.01276](https://arxiv.org/abs/1601.01276)) | En el movimiento browniano, el error sin adaptación es de orden `n^(-1/2)` y con ella baja más rápido que cualquier polinomio | Ritmo del error para un proceso; aquí, valor para todo prior y presupuesto | Ritter: reseña de zbMATH. Calvin y otros: introducción y teorema 1 |
| Garnett 2023, *Bayesian Optimization* ([PDF](https://bayesoptbook.com)) | Define la brecha de adaptación en optimización bayesiana (p. 254) | No da ninguna cota | Sección 11.3, pp. 252 a 255 |
| Myers 2026 ([Zenodo](https://doi.org/10.5281/zenodo.25256390)) | Ventaja en información de medir de forma adaptativa con fuentes no gaussianas | Con fuentes gaussianas la ventaja es cero; aquí la recompensa es un máximo | Secciones 1 a 3 |
| Wang, Powell 2018 ([1606.04624](https://arxiv.org/abs/1606.04624)) | Ve la selección del mejor con prior gaussiano como maximización adaptativa | Analiza la política *knowledge gradient* bajo submodularidad, que puede fallar; aquí no se supone | Pasajes sobre submodularidad |

Otras referencias, contrastadas con su texto:

| Referencia | Qué se comprobó |
|---|---|
| Krause, Guestrin 2007 ([PDF](https://las.inf.ethz.ch/files/krause07nonmyopic-long.pdf)) | Sección 4 y teorema 1. Con covarianza conocida no hay ventaja secuencial para aprender el proceso; con un parámetro desconocido, el exceso está acotado por su entropía |
| Esfandiari, Karbasi, Mirrokni 2021 ([1911.03620](https://arxiv.org/abs/1911.03620)) | Resumen y teorema 12: basta un número polilogarítmico de rondas |
| Desautels, Krause, Burdick 2014 ([1206.6402](https://arxiv.org/abs/1206.6402)) | Resumen y discusión de la cota: el factor no depende del tamaño del lote |
| Li, Scarlett 2022 ([2110.07788](https://arxiv.org/abs/2110.07788)) | Resumen: `O(log log T)` lotes |
| Ginsbourger, Le Riche, Carraro 2010 ([HAL](https://hal.science/hal-00260579)) | Sección 4.2: los valores ficticios son la media o una constante, no muestras |
| Wilson, Hutter, Deisenroth 2018 ([1805.10196](https://arxiv.org/abs/1805.10196)) | Pasajes sobre valores ficticios muestreados de la distribución a posteriori |

**Sin leer por completo:** Kadane y otros 1988, Ritter 1990 y Li e Ylvisaker 1989 (solo sus reseñas en zbMATH) y el libro de Vershynin (solo se comprobó en qué sección está la desigualdad). El artículo no se apoya en ninguna demostración de los tres primeros: el hecho lineal que se les atribuye se deduce del Lema 1, y ahora se escribe ahí.

## Qué es conocido y qué es nuevo

- **Conocido:** que la covarianza a posteriori de un proceso gaussiano no depende de los valores observados, y que por eso adaptarse no ayuda en problemas lineales. También es habitual elegir lotes con muestras a posteriori, y convertir una política adaptativa en una no adaptativa recorriendo un camino simulado.
- **No encontrado en la búsqueda:** la identidad exacta para el valor de la política compilada, la ley `r/R` y su optimalidad, el lema de separación secuencial con su constante, el orden exacto de la brecha total y el descuento `κ = k/(1+τ²)` por ruido.

## Relación con tus otros repositorios

He revisado todos los que tratan de optimización bayesiana. Ninguno trata el valor de las rondas de adaptación. El más cercano es BO_NOISE, que estudia lotes, pero con números aleatorios comunes.
