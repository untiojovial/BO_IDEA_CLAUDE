# Antes de enviar

## Imprescindible

- [ ] **Entender y comprobar cada demostración.** Firmas el artículo y tendrás que defenderlo ante los revisores. El orden más útil es: Teorema 2, Lema 7, Lema 9, Teorema 10, Lema 13, Teorema 12.
- [ ] **Que lo lea un experto** en probabilidad gaussiana o en optimización estocástica. El punto que más conviene atacar es la cota superior del Teorema 10, y después el Teorema 12, que es la demostración más larga y la más reciente.
- [x] Buscar precedentes en zbMATH Open y en el texto completo de OpenAlex. Sin encontrar ninguno (detalle en [`ORIGINALIDAD.md`](ORIGINALIDAD.md)).
- [x] Contrastar las referencias con su texto. Quedan tres que solo he podido ver por su reseña.
- [ ] **MathSciNet.** Solo funciona con la cuenta de una universidad. Términos: "adaptivity gap" con "Gaussian process", "value of adaptive information", "adaption" con "Gaussian measure" y "maximum".
- [ ] **Kadane, Wasilkowski y Woźniakowski (1988).** Conviene hojearlo: <https://doi.org/10.1016/0885-064X(88)90010-6>. El artículo ya no depende de él.
- [ ] **Afiliación y ORCID.** La revista exige el ORCID. El nombre lo tomé de tus manuscritos anteriores.

## Revista: *Mathematics of Operations Research*

El resultado trata del valor de decidir por etapas y es matemática con demostraciones completas. Alternativas: *SIAM/ASA Journal on Uncertainty Quantification* y *Journal of Machine Learning Research*.

- **Cuartil.** En SCImago (SJR 2025) es Q1. El cuartil del JCR no lo he podido confirmar; su factor de impacto de 2025 es 1,5. Si necesitas Q1 en el JCR, compruébalo antes de enviar.
- **Doble ciego** desde enero de 2026. Se permiten los preprints, así que el repositorio puede seguir siendo público.
- **Formato:** PDF, letra de 11 puntos, interlineado 1,5 y márgenes de una pulgada.
- **IA:** las revistas de INFORMS la permiten si se declara en los agradecimientos, con la herramienta y para qué se usó. Los autores responden de todo el contenido y enviar equivale a declarar que lo han revisado. **Por eso el primer punto de esta lista no se puede saltar.**

Qué enviar, ya preparado:

| Fichero | Contenido |
|---|---|
| [`paper/submission/manuscript.pdf`](../paper/submission/manuscript.pdf) | Artículo sin autor ni enlace al repositorio, en el formato de la revista |
| [`paper/submission/supplement.zip`](../paper/submission/supplement.zip) | Código, resultados, tests y Lean, sin datos que identifiquen |
| [`docs/carta_al_editor.md`](carta_al_editor.md) | Carta de presentación, en inglés |

Se regeneran con `paper/make_submission.sh`, que falla si encuentra tu nombre o el del repositorio.

## Objeciones probables

| Objeción | Respuesta |
|---|---|
| "El Teorema 2 es fácil una vez visto" | Es corto, pero exacto e inmejorable, y vale para cualquier covarianza y ruido. La parte técnica está en los Teoremas 8, 10 y 12. |
| "Los priors del peor caso son artificiales" | Sí, y el artículo lo dice. La tabla 2 enseña cuánto se pierde con kernels corrientes. |
| "La cota explícita es floja con `k` pequeño" | Cierto: por debajo de `k ≈ 100` no mejora la cota sencilla `√(2πk)`. El resultado exacto es asintótico. |
| "En la práctica la media no es constante" | La Proposición 15 prueba que entonces no hay cota multiplicativa posible. El Corolario 5 da la versión que sí se conserva. |

## Cómo reforzarlo

- Hallar la ley conjunta en rondas y ruido. El Teorema 12 resuelve la brecha total con ruido, pero no cuánto vale cada ronda.
- Cerrar el factor 2 del Corolario 11 cuando `R` es comparable a `√(k/(2 ln k))`.
- Formalizar en Lean el Lema 1, que completaría la verificación del Teorema 2.
