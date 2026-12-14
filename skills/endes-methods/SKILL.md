---
name: endes-methods
description: Decide qué enfoque usar ante un problema metodológico PROPIO de la ENDES (INEI, Perú; catálogo NO OFICIAL) según las pautas del catálogo (guidance/) - unir años y reescalar pesos (regla del INEI para replicar, regla DHS para modelos propios; conglomerado año-V001), estratos con una sola UPM y UPM únicas en dominios (diferencia R-Stata), y el índice de riqueza (HV270/HV271) que no se compara entre años. Usar con "uno 2023 y 2024 de la ENDES, ¿qué hago con los pesos?", "¿cómo combino años de la ENDES?", "¿qué hago con los estratos de una sola UPM?", "mi EE no coincide con Stata", "¿puedo comparar el quintil de riqueza entre años?", antes de decidir un análisis con varios años o dominios pequeños de la ENDES.
argument-hint: "[problema] [años]"
user-invocable: true
model: sonnet
effort: medium
allowed-tools: Read, Grep, Glob
---
<!-- Modelo y esfuerzo: sonnet, medium (aplicar pautas ya escritas con su estado; redactar pautas nuevas es Opus · high).
     Plugin pe-inei-endes v0.2.x (F3A-10, fase 3 S4, 2026-12-14). El método general de encuestas complejas NO vive aquí:
     hrsh-methods, skill complex-surveys (arnés, C:\health-research-workspace\health-research-study-harness\plugins\hrsh-methods). -->
# endes-methods — lo que cambia por ser ENDES

Catálogo **no oficial**, sin afiliación al INEI ni a The DHS Program. Raíz: `${CLAUDE_PLUGIN_ROOT}` (si no está definida,
la carpeta que contiene `guidance/`, `catalog/` y `r/`).

**Esta skill no enseña métodos.** El método general (declarar el diseño, dominios sin filtrar, Taylor, réplicas, faltantes)
es de la skill `complex-surveys` del plugin `hrsh-methods`: úsala si está instalada y dilo si no. Aquí solo va lo que cambia
por ser ENDES, y cada recomendación sale de una **pauta** de `guidance/` con su estado.

## Reglas duras
1. **Lee la pauta antes de recomendar** (`guidance/G-*.md`) y cita su id, versión y **estado**. Toda pauta, `approved`
   o `provisional`, se presenta como **pauta del catálogo no oficial** (dilo con esas palabras): `approved` = aprobada
   por el curador del catálogo, no por el INEI; `provisional` = «recomendación provisional del catálogo, sin aprobar».
   Nunca como posición ni regla del INEI o del DHS.
2. **No decidas por el estudio.** Presenta la recomendación de la pauta, las alternativas, qué se gana y qué se pierde, y
   la dirección del sesgo si la pauta la da. La decisión es del investigador.
3. **Marca cada afirmación** como en la pauta: [V] fuente y página, derived (script del repo), [C: motivo], [P].
   No inventes cifras: copia las de la pauta con su origen.
4. **La ENDES no es panel.** Un mismo código de conglomerado, hogar o persona en dos años no es la misma unidad.
5. Si el problema no tiene pauta, dilo, aplica `complex-surveys` y propone una pauta nueva (problema, opciones,
   recomendación, sustento, alcance) para que el catálogo la estudie. No improvises una regla «de la ENDES».

## Pautas (`guidance/`)

| Si el problema es… | Pauta | Lo esencial |
|---|---|---|
| Unir dos o más años; qué hacer con HV005/V005/peso 15+; cómo armar estrato y UPM al unir | `G-001-unir-anios-pesos.md` | Replicar al INEI: `pool_weights = "inei"` (pesos tal cual). Modelos propios: `"dhs"` (desnormalizar con población objetivo, DHSM4 §1.13.7). Siempre UPM = año-V001 y estrato = año × estrato; V001 sin año solo como sensibilidad. El EE publicado con años unidos no se reproduce aún (Q053). |
| Estratos con una sola UPM (17 por año en 2021-2024); dominios donde solo una UPM tiene casos; EE de R ≠ Stata | `G-002-upm-unicas.md` | Paquete: `adjust` + `adjust.domain.lonely = TRUE` (F2D-1, se mantiene). Stata `singleunit(centered)` = `adjust` sin ajuste de dominio. Para replicar con Stata, correr también `FALSE` (coincide a 1e-15). Diferencia ≤ 0,5 % del EE en lo medido. |
| Quintil o puntaje de riqueza entre años; unir años con riqueza | `G-003-indice-riqueza.md` | `HV270` es relativo a cada año (≈ 20 % por quintil cada año; escala de `HV271` distinta por año). Usarlo como posición dentro del año; no comparar niveles entre años. Para riqueza comparable: índice propio armonizado o CWI (experimental, Rutstein y Staveteig 2014). Ojo: en 2004-2008 el DHS ancló el índice de Perú al de 2000. |

Estado de cada pauta y su decisión en el tracker: `guidance/README.md`.

## Camino por defecto
1. Identifica el problema y los años. Si hay varios años, G-001 siempre aplica; si hay dominios pequeños o 2021-2024, G-002;
   si aparece riqueza, G-003.
2. Lee la pauta entera (son cortas). Responde con: recomendación, alternativas con lo que se gana y se pierde, estado de la
   pauta, consultas abiertas (`queries/queries.yaml`) que podrían cambiarla.
3. Para el código: las funciones están en el paquete `peineiendes` (skill `endes-code`): `endes_design(pool_weights = )`,
   `endes_lonely_report()`. Para variables, pesos y años: skill `endes-reference`.
4. Para el método general (por qué no filtrar antes del diseño, Taylor frente a réplicas, imputación): `complex-surveys`.
