# Antes de enviar

## Pendientes

- [x] **Revisión de los teoremas por el autor.** Confirmada el 24 de diciembre de 2026.
- [ ] **Leer los cambios del 31 de diciembre** (tabla de abajo). El artículo declara que has revisado las demostraciones, y la del Lema 4 es nueva.
- [ ] **Lectura por un experto humano.** No consta. La revisión del 25 de diciembre la hizo otra IA. No es obligatoria para enviar, pero sí recomendable: ver qué mirar en [`AUDITORIA_FINAL_MOR.md`](../AUDITORIA_FINAL_MOR.md).
- [x] **Resumen** de 147 palabras y sin fórmulas (el máximo es 150).
- [x] **Bibliografía** numerada, con el estilo `amsplain` y citas del tipo "Garnett [5]".
- [x] **Afiliación y ORCID.** Investigador independiente, Zaragoza, 0009-0007-0303-8839. Están en la versión firmada y en la carta, no en la anónima.
- [x] **Plantilla oficial** de la revista (versión del 26 de febrero de 2026).
- [x] **Declaración de IA** en su propio apartado, con el uso real, las instrucciones generales que recibió y la versión del modelo. La versión solo consta en el PDF que se envía.
- [x] **Cambios de la tabla de abajo** revisados, según confirma el autor el 25 de diciembre de 2026.
- [ ] **Segunda IA.** La declaración dice que ChatGPT revisó el manuscrito. Confirma que fue esa y, si la sabes, la versión.
- [x] Buscar precedentes en zbMATH Open y en el texto completo de OpenAlex. Sin encontrar ninguno (detalle en [`ORIGINALIDAD.md`](ORIGINALIDAD.md)).
- [x] Contrastar las referencias con su texto. Quedan tres que solo he podido ver por su reseña.
- [ ] **MathSciNet.** Solo funciona con la cuenta de una universidad. Términos: "adaptivity gap" con "Gaussian process", "value of adaptive information", "adaption" con "Gaussian measure" y "maximum".
- [ ] **Kadane, Wasilkowski y Woźniakowski (1988).** Conviene hojearlo: <https://doi.org/10.1016/0885-064X(88)90010-6>. El artículo ya no depende de él.

## Cambios del 25 de diciembre

La plantilla numera por separado teoremas, lemas, corolarios y proposiciones. Los números cambian:

| Antes | Ahora | | Antes | Ahora |
|---|---|---|---|---|
| Teorema 2 (ley de las rondas) | Teorema 1 | | Lema 7 | Lema 2 |
| Teorema 8 (no se puede mejorar) | Teorema 2 | | Lema 9 | Lema 3 |
| **Teorema 10 (valor total)** | **Teorema 3** | | Lema 13 (energía) | Lema 4 |
| **Teorema 12 (con ruido)** | **Teorema 4** | | Corolarios 3, 4, 5 y 11 | Corolarios 1, 2, 3 y 4 |
| Proposiciones 14 y 15 | Proposiciones 1 y 2 | | Observación 6 | Observación 1 |

| Dónde | Qué se ha aclarado |
|---|---|
| Sección 2 | Todos los resultados son para dominios finitos. Se ha quitado la frase que los extendía a procesos separables sin demostrarlo |
| Sección 2, ecuación (2) | Los denominadores solo se anulan si el prior es constante. Ese caso se excluye |
| Sección 3 | Una ronda simulada sustituye el resultado, no necesariamente las evaluaciones |
| Teorema 3 | La demostración trabaja en un espacio gaussiano de dimensión finita, y se dice por qué |
| Teorema 4 | Se escribe qué significa "uniforme en el ruido" y de qué dependen los errores. Se explica por qué la información auxiliar no cambia el valor |
| Sección 9 | El ejemplo del movimiento browniano queda fuera de los teoremas y se presenta así |

## Cambios del 31 de diciembre

| Dónde | Qué ha cambiado |
|---|---|
| Lema 4 | Demostración nueva y más corta, con la misma constante. Verificada en Lean |
| Sección 2 | Los óptimos se alcanzan. Las variables de relleno son nuevas en cada ronda, y así entran las covarianzas singulares |
| Lema 1 | El pasado incluye esas variables |
| Teorema 2 | Se cuenta el valor 0 entre las variables de la última ronda |
| Ecuación (7) y Teorema 4(a) | Casos 0/0 cuando no hay ruido. El ruido se indexa por tiempo, y se dice por qué se puede aplicar el Lema 1 |
| Teorema 4(b) | Se define la palabra de los puntos coordenados |
| Sección 8 | Qué está formalizado en Lean y qué no |

## Revista: *Mathematics of Operations Research*

El resultado trata del valor de decidir por etapas y es matemática con demostraciones completas. Alternativas: *SIAM/ASA Journal on Uncertainty Quantification* y *Journal of Machine Learning Research*.

- **Cuartil.** En SCImago (SJR 2025) es Q1. El cuartil del JCR no lo he podido confirmar; su factor de impacto de 2025 es 1,5. Si necesitas Q1 en el JCR, compruébalo antes de enviar.
- **Doble ciego** desde enero de 2026. Se permiten los preprints, así que el repositorio puede seguir siendo público.
- **Formato:** el de la plantilla oficial, con un máximo de 40 páginas sin contar referencias. El manuscrito tiene 24 en total.
- **IA:** se permite si se declara en un apartado propio, con el uso que se le dio, el modelo y, si intervino en el desarrollo matemático, un resumen de las instrucciones. No puede figurar como autora. Enviar el artículo equivale a declarar que los autores han revisado, verificado y editado lo que generó la IA.
- **Revisores.** Quien ya ha leído el artículo no debe proponerse como revisor. El agradecimiento se añade tras la aceptación y con su permiso, porque la revisión es anónima.

Qué enviar y qué poner en cada campo: [`COMO_ENVIAR.md`](COMO_ENVIAR.md). Los ficheros se regeneran con `AI_MODEL='…' paper/make_submission.sh CARPETA_DE_LA_PLANTILLA`, que falla si encuentra tu nombre o el del repositorio.

## Objeciones probables

| Objeción | Respuesta |
|---|---|
| "El Teorema 1 es fácil una vez visto" | Es corto, pero exacto e inmejorable, y vale para cualquier covarianza y ruido. La parte técnica está en los Teoremas 2, 3 y 4. |
| "Los priors del peor caso son artificiales" | Sí, y el artículo lo dice. La tabla 2 enseña cuánto se pierde con kernels corrientes. |
| "La cota explícita es floja con `k` pequeño" | Cierto: por debajo de `k ≈ 100` no mejora la cota sencilla `√(2πk)`. El resultado exacto es asintótico. |
| "En la práctica la media no es constante" | La Proposición 2 prueba que entonces no hay cota multiplicativa posible. El Corolario 3 da la versión que sí se conserva. |

## Cómo reforzarlo

- Hallar la ley conjunta en rondas y ruido. El Teorema 4 resuelve la brecha total con ruido, pero no cuánto vale cada ronda.
- Cerrar el factor 2 del Corolario 4 cuando `R` es comparable a `√(k/(2 ln k))`.
- Formalizar en Lean la parte gaussiana del Lema 1, que completaría la verificación del Teorema 1.
