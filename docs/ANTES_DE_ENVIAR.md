# Antes de enviar

## Pendientes

- [x] **Revisión de los teoremas por el autor.** Confirmada el 24 de diciembre de 2026.
- [x] **Resumen** de 146 palabras y sin fórmulas (el máximo es 150).
- [x] **Bibliografía** numerada, con el estilo `amsplain` y citas del tipo "Garnett [5]".
- [x] **Afiliación y ORCID.** Investigador independiente, Zaragoza, 0009-0007-0303-8839. Están en la versión firmada y en la carta, no en la anónima.
- [x] **Declaración de IA** en su propio apartado, al final del artículo, con el uso real y las instrucciones generales que recibió.
- [ ] **Versión del modelo de IA.** La revista pide indicarla. Se añade en `\aitool`, en `paper/main.tex`.
- [ ] **Lectura por un experto** en probabilidad gaussiana (recomendable). Lo que más conviene atacar es la cota superior del Teorema 10 y, después, el Teorema 12.
- [x] Buscar precedentes en zbMATH Open y en el texto completo de OpenAlex. Sin encontrar ninguno (detalle en [`ORIGINALIDAD.md`](ORIGINALIDAD.md)).
- [x] Contrastar las referencias con su texto. Quedan tres que solo he podido ver por su reseña.
- [ ] **MathSciNet.** Solo funciona con la cuenta de una universidad. Términos: "adaptivity gap" con "Gaussian process", "value of adaptive information", "adaption" con "Gaussian measure" y "maximum".
- [ ] **Kadane, Wasilkowski y Woźniakowski (1988).** Conviene hojearlo: <https://doi.org/10.1016/0885-064X(88)90010-6>. El artículo ya no depende de él.

## Revista: *Mathematics of Operations Research*

El resultado trata del valor de decidir por etapas y es matemática con demostraciones completas. Alternativas: *SIAM/ASA Journal on Uncertainty Quantification* y *Journal of Machine Learning Research*.

- **Cuartil.** En SCImago (SJR 2025) es Q1. El cuartil del JCR no lo he podido confirmar; su factor de impacto de 2025 es 1,5. Si necesitas Q1 en el JCR, compruébalo antes de enviar.
- **Doble ciego** desde enero de 2026. Se permiten los preprints, así que el repositorio puede seguir siendo público.
- **Formato:** PDF, letra de 11 puntos, interlineado 1,5, márgenes de una pulgada y un máximo de 40 páginas sin contar referencias. El manuscrito tiene 21 en total.
- **IA:** se permite si se declara en un apartado propio, con el uso que se le dio, el modelo y, si intervino en el desarrollo matemático, un resumen de las instrucciones. No puede figurar como autora. Enviar el artículo equivale a declarar que los autores han revisado, verificado y editado lo que generó la IA.
- **Sin comprobar en la fuente:** la web de la revista no admite acceso automático y estas normas las he leído a través de un buscador. Falta confirmar si el primer envío exige la plantilla `MOR-template.tex`: <https://pubsonline.informs.org/page/moor/submission-guidelines>.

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
