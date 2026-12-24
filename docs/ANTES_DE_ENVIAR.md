# Antes de enviar

## Imprescindible

- [ ] **Entender y comprobar cada demostración.** Firmas el artículo y tendrás que defenderlo ante los revisores. El orden más útil es: Teorema 2, Lema 7, Lema 9, Teorema 10, Lema 13, Teorema 12.
- [ ] **Que lo lea un experto** en probabilidad gaussiana o en optimización estocástica. El punto que más conviene atacar es la cota superior del Teorema 10, y después el Teorema 12, que es la demostración más larga y la más reciente.
- [x] Buscar precedentes en zbMATH Open. Hecho en diciembre de 2026, sin encontrar ninguno (detalle en [`ORIGINALIDAD.md`](ORIGINALIDAD.md)).
- [ ] **Buscar precedentes en MathSciNet**, con el acceso de una universidad: "adaptivity gap" con "Gaussian process", "value of adaptive information", "adaption" con "Gaussian measure" y "maximum".
- [ ] **Leer el texto completo de Kadane, Wasilkowski y Woźniakowski (1988)**, sobre todo los ejemplos 1 y 2. Debería abrirse gratis en un navegador: <https://doi.org/10.1016/0885-064X(88)90010-6>.
- [ ] **Leer las referencias** que solo están comprobadas por sus datos bibliográficos (lista en [`ORIGINALIDAD.md`](ORIGINALIDAD.md)).
- [ ] **Revisar autoría y afiliación.** El nombre lo tomé de tus manuscritos anteriores. Falta la afiliación.
- [ ] **Adaptar la declaración de uso de IA** a la política de la revista. La actual dice que la IA propuso el problema y escribió las demostraciones, el código y el borrador.
- [ ] Quitar la frase de "Related work" que cuenta dónde se buscó, o actualizarla con MathSciNet.
- [ ] Este repositorio ya es público, así que el borrador puede leerlo cualquiera. Decide si te conviene, y si la revista usa revisión anónima quita del artículo el enlace al repositorio.

## Revista

1. **Mathematics of Operations Research.** Primera opción: el resultado trata del valor de decidir por etapas y es matemática con demostraciones completas.
2. **SIAM/ASA Journal on Uncertainty Quantification.** Si se quiere dar más peso a los procesos gaussianos.
3. **Journal of Machine Learning Research.** Si se amplía la parte experimental.

Comprueba en el JCR el cuartil vigente de cada una en su categoría. No lo he verificado.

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
