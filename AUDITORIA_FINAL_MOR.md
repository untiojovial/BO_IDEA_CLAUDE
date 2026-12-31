# Auditoría científica final

Manuscrito: *What Is a Round of Adaptivity Worth? Sharp Laws for Gaussian Process Optimization*. Fecha: 31 de diciembre de 2026.

**Quién la ha hecho.** Un sistema de IA, el mismo que ayudó a escribir el artículo. No es una revisión independiente ni humana, y no la sustituye.

**Resultado.** No he encontrado ningún enunciado falso ni ha hecho falta restringir ningún teorema. Sí había huecos de redacción en las demostraciones, un error numérico sin efecto en el artículo y dos afirmaciones incorrectas en los documentos que lo acompañan. Todo está corregido. Que no aparezca un error no prueba que no lo haya: las partes que dependen solo de la lectura están al final.

## 1. Demostraciones

Se han leído línea por línea. "Lean" significa que un ordenador ha comprobado la demostración de lo que se indica.

| Resultado | Lectura | Comprobación adicional |
|---|---|---|
| Lema 1 (innovaciones) | Correcto tras aclaración | Lean: el paso de diseños fijos a adaptativos. No: que las innovaciones de un diseño fijo sean normales e independientes |
| Teorema 1 (ley de las rondas) | Correcto | Lean: la identidad y la fracción `r/R` para innovaciones independientes. Óptimos calculados con 3 evaluaciones |
| Corolarios 1 y 2 | Correctos tras aclaración | Lean, el 2 suponiendo que la última ronda no aporta menos que cero. El artículo lo demuestra |
| Corolario 3 | Correcto | Solo lectura |
| Lema 2 y Teorema 2 (optimalidad) | Correctos tras aclaración | Simulación de diseños concretos |
| Lema 3 (separación) | Correcto | Lean, también para la normal. Test con la fórmula exacta |
| Teorema 3 (brecha total) y Corolario 4 | Correctos | Solo lectura, salvo el Lema 3 |
| Lema 4 (energía) | Correcto, con demostración nueva | Lean |
| Teorema 4(a) | Correcto tras aclaración | Lean: las constantes. Tests del resto de desigualdades |
| Teorema 4(b) | Correcto tras aclaración | Tests de algunas desigualdades. El resto, solo lectura |
| Proposición 1 | Correcta tras aclaración | Valor `√(2k/π)` recalculado para `k = 3` |
| Proposición 2 | Correcta | Test numérico del límite de (a) |

### Los puntos que pedías mirar

- **Cota energética.** Correcta. La demostración nueva es más corta: `M = Σ u_t ζ_t` es una martingala en el espacio de recompensas, `E‖M‖² ≤ kρ`, y la contribución es `E⟨h(a), M⟩ ≤ ε√(kρ)`. La constante no cambia.
- **Descuento `κ = k/(1+τ²)`.** Sale de que la señal de cada innovación es a lo sumo `v/(v+τ²) ≤ 1/(1+τ²)` si las varianzas a priori no pasan de 1. Esa hipótesis es necesaria y está en el enunciado.
- **Información auxiliar.** `O = f(x₀) + τ·η̄` usa el promedio de `2k` ruidos, de los que `k` son los de las evaluaciones. Es legítimo porque la política lo ignora, así que su valor no cambia. Faltaba decir que el ruido se indexa por tiempo y que por eso sigue valiendo el Lema 1. La proyección de coeficiente `−1/m` y la varianza `1 − 1/m` se han comprobado.
- **Uniformidad en el ruido.** Los errores dependen solo de `κ`. Las condiciones que se usan (`k ≥ κ`, `n+1 ≤ k`, `κ ≥ (ln κ)⁸`, `R ≥ κ/m − 1`) se cumplen todas cuando `κ` crece, sea cual sea `τ`.
- **Denominadores nulos.** Solo con prior constante, que está excluido, y en tres casos `0/0` sin ruido que no estaban escritos: `O = 0`, residuo nulo y `v + τ² = 0`. Ya lo están.
- **Covarianzas singulares.** Cubiertas por las variables de relleno del Lema 1.
- **Presupuestos pequeños.** Los cocientes piden `k ≥ 2`. Con `k = 1` y recomendando un punto evaluado, `A₁(1) = 0`. Las cotas asintóticas no dicen nada útil con `k` pequeño, y el artículo ya lo advierte.

## 2. Búsqueda de contraejemplos

- `k = 2`: unos 1.600 problemas de optimización al azar o mejorados paso a paso, con todas las políticas. El mayor `V₂/V₁` fue 1,19. La ley permite 2.
- `k = 3`: unos 2.300 problemas al azar, con y sin ruido, y 350 variaciones del árbol de signos de la Proposición 1. El mayor `V₃/V₁` fue 1,42, el del propio árbol. La ley permite 3.
- Casos degenerados: puntos duplicados, varianza nula, rango uno, componente común muy grande, ruido de `10⁻⁶` a `10⁶`.

Ninguna desigualdad falla. Son problemas pequeños: ponen a prueba la ley, pero no los límites de los Teoremas 2, 3 y 4(b).

## 3. Problemas detectados y correcciones

| Gravedad | Problema | Corrección |
|---|---|---|
| Media | Teorema 4(a): no se justificaba que el Lema 1 siguiera valiendo con `O` y con el ruido por tiempo | Justificado |
| Media | Teorema 4(a) y ecuación (7): casos `0/0` sin ruido | Tratados |
| Media | El README y la lista de envío daban por hecha la lectura de un experto humano. No consta | Retirado |
| Media | El README del suplemento anunciaba tests de óptimos exactos que no existían | Los tests existen y el texto se ha ajustado |
| Baja | `theory.py`: `k·R` desbordaba los enteros de 64 bits para `k ≥ 10¹⁰`. En la Tabla 1, la celda de `k = 10¹²` pasa de 0,98176 a 0,98175 | Corregido, con test. La tabla impresa no cambia |
| Baja | Lema 1: la independencia se decía respecto a las observaciones, no a las variables de relleno | Corregido |
| Baja | Los corolarios usaban una política óptima sin decir que existe | Añadido: el óptimo se alcanza por inducción hacia atrás |
| Baja | Teorema 2: al acotar la última ronda no se contaba el valor 0 de los puntos ya evaluados | Aclarado. La cota no cambia |
| Baja | Teorema 4(b): faltaba definir la palabra de los puntos coordenados | Definida |

## 4. Lean 4

Compila completo con Mathlib v4.20.0, sin `sorry`. Los 13 resultados que se listan usan solo los axiomas estándar (`propext`, `Classical.choice`, `Quot.sound`).

| Fichero | Contenido | Estado |
|---|---|---|
| `Law.lean` | Identidad y ley `r/R`; Corolarios 1 y 2 | Corolarios nuevos |
| `Adaptive.lean` | Paso adaptativo del Lema 1 | Nuevo |
| `Separation.lean` | Lema 3 | Nuevo |
| `Energy.lean` | Lema 4 | Nuevo |
| `Constants.lean` | Constantes del Teorema 4(a) | Nuevo |

**Sin formalizar:** la normalidad e independencia de las innovaciones de un diseño fijo, la unión de las piezas con `V_R(k)` y `A_R(k)`, los Teoremas 2, 3 y 4, el Lema 2, los Corolarios 3 y 4 y las proposiciones.

## 5. Tests y experimentos

- 47 tests, 27 de ellos nuevos. Pasan todos desde el suplemento descomprimido.
- Los 14 ficheros de resultados se reprodujeron byte a byte antes de los cambios. Después solo cambian dos números de `e1`, por el desbordamiento.
- Tablas y figuras: iguales.

## 6. Referencias

Búsqueda repetida en arXiv, OpenAlex y zbMATH Open, sin encontrar precedentes. El detalle, con lo que se ha leído de cada trabajo, está en [`docs/ORIGINALIDAD.md`](docs/ORIGINALIDAD.md).

- **MathSciNet: no consultado.** Requiere una suscripción que no tengo. La página de búsqueda carga, pero no he buscado en ella.
- **Kadane, Wasilkowski y Woźniakowski (1988): sin leer completo.** No está en el repositorio de Columbia ni lo he encontrado en abierto. Lo que el artículo le atribuye coincide con su resumen y con un informe de 1984 de dos de sus autores y Traub, que sí he consultado.
- Solo por reseña: Ritter (1990) y Li e Ylvisaker (1989). Ninguna demostración depende de ellos.
- Citar a Krieg, Novak y Ullrich (2026) es opcional. No lo he añadido.

## 7. Lo que requiere un matemático

Por orden de prioridad:

1. **Teorema 4(b), cota inferior.** Es la demostración más larga y no está formalizada. Mirar el reparto de las palabras en clases según `e_p`, el número de caminos de cada clase y la suma de los errores.
2. **Teorema 4(b), cota superior.** La elección de `n = κ/(ln κ)⁸` y la comparación entre `ε`, `D` y el error de los promedios.
3. **Teorema 3.** La elección voraz de puntos y el paso que da información gratis.
4. **Lema 2 y Teorema 2.** Que revelar los vectores de los prefijos basta, y la cota de `A_r`.
5. **Proposición 1.** La descomposición en cadenas.

## 8. Antes de enviar

- **Leer los cambios de hoy.** El artículo declara que el autor ha revisado las demostraciones, y la del Lema 4 es nueva. La lista está en [`docs/ANTES_DE_ENVIAR.md`](docs/ANTES_DE_ENVIAR.md).
- **Confirmar la segunda IA.** El artículo dice que fue ChatGPT. Es una deducción a partir de los enlaces de la revisión.
- El artículo no se ha enviado a ninguna revista.
