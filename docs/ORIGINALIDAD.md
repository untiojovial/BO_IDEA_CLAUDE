# Originalidad

Fecha de la búsqueda: diciembre de 2026. Fuentes: arXiv, OpenAlex y búsqueda web general.

**Resultado:** no he encontrado ningún trabajo con la ley de las rondas, su optimalidad, la constante `√(k/(2 ln k))` ni su versión con ruido.
**Alcance:** no haber encontrado un precedente no demuestra que no exista. Faltan MathSciNet y zbMATH, que requieren acceso.

## Trabajos más cercanos

| Trabajo | Qué hace | Diferencia | Leído |
|---|---|---|---|
| Jiang, Chai, González, Garnett 2020 ([1909.04568](https://arxiv.org/abs/1909.04568)) | Aproxima la política óptima por el mejor lote y pregunta por cotas explícitas | Aquí se dan para media constante, y se prueba que no existen con media no constante | Los pasajes relevantes |
| Jiang, Malkomes, Moseley, Garnett 2018 ([1811.08871](https://arxiv.org/abs/1811.08871)) | Cota inferior de la brecha en búsqueda activa | Otro modelo, no gaussiano | El teorema 2 |
| Gupta, Nagarajan, Singla 2017 ([1608.00673](https://arxiv.org/abs/1608.00673)) | Brecha constante en sondeo estocástico | Elementos independientes; aquí hay correlación y la brecha crece | Por encima |
| Maiti, Xu, Jamieson 2026 ([2605.15663](https://arxiv.org/abs/2605.15663)) | Brecha polinómica en bandits lineales | Criterio minimax con confianza fija; aquí es bayesiano con presupuesto fijo | Resumen e introducción |
| Li, Liu, Zhang 2025 ([2504.15547](https://arxiv.org/abs/2504.15547)) | Sondeo con funciones subaditivas | Elementos independientes | Resumen |
| Gupta, Moseley, Zhou 2026 ([2606.09729](https://arxiv.org/abs/2606.09729)) | Sondeo bayesiano en grafos | Correlación dada por un grafo | Resumen |
| Ghuge, Gupta, Nagarajan 2024 ([2106.16115](https://arxiv.org/abs/2106.16115)) | Rondas frente a calidad en cobertura submodular | Otro objetivo | Resumen |
| Arias-Castro, Candès, Davenport 2013 ([1111.4646](https://arxiv.org/abs/1111.4646)) | Con ruido, medir de forma adaptativa apenas mejora la estimación de señales dispersas | Criterio minimax y error cuadrático, probado con contrastes; aquí es optimización bayesiana, con constante exacta | Resumen, introducción y teoremas 1 y 2 |
| Wang, Powell 2018 ([1606.04624](https://arxiv.org/abs/1606.04624)) | Ve la selección del mejor con prior gaussiano como maximización adaptativa | Analiza la política *knowledge gradient* bajo submodularidad, que puede fallar; aquí no se supone | Pasajes sobre submodularidad |

De las demás referencias del artículo solo he comprobado los datos bibliográficos (Wasilkowski y Woźniakowski 1984, Kadane y otros 1988, Krause y Guestrin 2007, Esfandiari y otros, Desautels y otros, Li y Scarlett, Ginsbourger y otros, Wilson y otros, Vershynin). **Hay que leerlas antes de enviar**, sobre todo las dos primeras: son la raíz clásica del argumento y donde sería más probable un precedente.

## Qué es conocido y qué es nuevo

- **Conocido:** que la covarianza a posteriori de un proceso gaussiano no depende de los valores observados, y que por eso adaptarse no ayuda en problemas lineales. También es habitual elegir lotes con muestras a posteriori.
- **No encontrado en la búsqueda:** la identidad exacta para el valor de la política compilada, la ley `r/R` y su optimalidad, el lema de separación secuencial con su constante, el orden exacto de la brecha total y el descuento `κ = k/(1+τ²)` por ruido.

## Relación con tus otros repositorios

He revisado todos los que tratan de optimización bayesiana. Ninguno trata el valor de las rondas de adaptación. El más cercano es BO_NOISE, que estudia lotes, pero con números aleatorios comunes.
