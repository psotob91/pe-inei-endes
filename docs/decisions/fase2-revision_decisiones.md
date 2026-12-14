# Registro de decisiones fase2-revision (decidir qué se corrige de la revisión escéptica de la fase 2 antes de cerrarla)

> Generado desde `docs/decisions/decisions.json` (fuente de verdad) por `/decisiones`; no editar a mano.
> Buzón del humano: artefacto https://claude.ai/artifact/ES44PEjwaPi9VbhiMQKuEh (colección `decisions`); espejo del agente: colección `agent`.
> Opciones (propuesta / alternativa): docs/revision/fase2_revision_esceptica.md §9 (hallazgos RV2-01 a RV2-17). Texto del humano copiado literal.
> Aprobación formal: Decide cada fila. No se aprueba ninguna puerta aquí: las decisiones habilitan la sesión de aplicación y luego el cierre de la fase 2, que apruebas tú en el chat..

## Ciclo de vida
- Humano: `open` → `decided` → `reopened` (retiró la fila) / `superseded` (reemplazada).
- Agente: `n/a` → `pending` → `ingested` (copiada aquí con hash de la fila) → `applied` (archivos + commit) → `verified` (gate o prueba). `stale`: el humano cambió algo ya aplicado.

## Estado (último sync: 2026-12-13T18:49:18-05:00)
- Pendientes del humano: ninguna
- Decididas sin consumir: ninguna
- Stale: ninguna

## Tracker
| ID | Decisión | Humano | Opción | Agente | Depende de | Bloquea | Aplicada en |
|---|---|---|---|---|---|---|---|
| RV2-D1 | Jackknife de las tasas: "jk1" (mse = TRUE) es la fórmula publicada; quitar o renombrar "jk1_dhs" (reabre SB-2) | decided | propuesta | verified |  |  | r/R/endes_design.R, r/R/ind_rates_jk.R, r/R/ind_tgf.R, r/R/ind_mortalidad.R, r/tests/testthat/test-design.R, r/tests/testthat/test-ind-tasas-rv2.R, skills/endes-code/SKILL.md, INTERFAZ.md, CHANGELOG.md, indicators/tgf/spec.yaml, indicators/mortalidad-infantil/spec.yaml, learn/design.qmd @8d689d5 |
| RV2-D2 | Fecha de nacimiento (B3) perdida: excluir el hijo e informarlo, igual en TGF y mortalidad | decided | otra | verified |  |  | r/R/ind_rates_jk.R, r/R/ind_tgf.R, r/R/ind_mortalidad.R, r/tests/testthat/test-ind-tasas-rv2.R, indicators/tgf/spec.yaml, indicators/mortalidad-infantil/spec.yaml, queries/queries.yaml @8d86958 |
| RV2-D3 | pool_weights = "dhs": desnormalizar con las mujeres entrevistadas también en la mortalidad | decided | propuesta | verified |  |  | r/R/endes_design.R, r/R/ind_rates_jk.R, r/tests/testthat/test-ind-tasas-rv2.R, r/tests/testthat/test-design.R @8d689d5 |
| RV2-D4 | Réplicas NA del jackknife: informarlas en la salida y detener si hay alguna | decided | propuesta | verified |  |  | r/R/ind_rates_jk.R, r/tests/testthat/test-ind-tasas-rv2.R, r/R/example_vault.R @8d689d5 |
| RV2-D14 | Rendimiento del jackknife: matrices precalculadas en lugar de as.data.frame en cada réplica | decided | propuesta | verified |  |  | r/R/ind_rates_jk.R, r/tests/testthat/test-ind-tasas-rv2.R, scripts/fase2_tiempo_jackknife.R, docs/fase2/tiempo_jackknife.csv @8d689d5 |
| RV2-D12 | CSMC 2015: QSRESULT vacío; definir el universo y que la función se detenga con n = 0 | decided | propuesta | verified |  |  | r/R/ind_common.R, r/R/ind_csmc_alcohol.R, r/R/ind_csmc_brecha.R, r/R/ind_csmc_depresion_12m.R, r/R/ind_csmc_minsa.R, r/R/ind_csmc_sintomas9.R, queries/queries.yaml, docs/fase2/qsresult_peso.csv @5d3ea7d |
| RV2-D7 | Brecha de tratamiento: contar en n_missing a quienes tienen ítems 704 perdidos (2020: 7575 de 12 335) | decided | propuesta | verified |  |  | r/R/ind_csmc_brecha.R, r/tests/testthat/test-ind-csmc.R, indicators/csmc-brecha-tratamiento/spec.yaml @5d3ea7d |
| RV2-D8 | Regla de QSRESULT: el conjunto de códigos del año (1-6 y 9 desde 2019) | decided | propuesta | verified |  |  | indicators/csmc-*/validation.yaml, r/R/endes_validate.R, r/tests/testthat/test-validate.R @c9924c8 |
| RV2-D13 | Validación: arreglar las reglas con columna, precondición V015 = 1 y que se corra antes de declarar E2 | decided | propuesta | verified |  |  | indicators/tgf/validation.yaml, indicators/mortalidad-infantil/validation.yaml, r/tests/testthat/test-validate.R, scripts/fase2_validar_boveda.R, scripts/catalog_check.R, docs/fase2/validacion_esperadas.csv @c9924c8 |
| RV2-D5 | Receta de endes-code: tratar los códigos 8 y 9 como los indicadores (SC-2) | decided | propuesta | verified |  |  | skills/endes-code/SKILL.md, evals/endes-code-1-base-salud/graders/rubric.md, r/tests/testthat/test-ind-csmc.R @faa9d24 |
| RV2-D6 | Evals de endes-code para v0.3: rúbrica por resultado, brazo sin skill, un caso que ejecute y relanzar todo | decided | propuesta | verified |  |  | evals/, docs/evals/2026-12-13-endes-code-corrida3.md @f2d0c11 |
| RV2-D9 | INTERFAZ.md: tasas y pool_weights como «Provisional»; corregir DESCRIPTION; fijar pointblank 0.12.4 en CI | decided | propuesta | verified |  |  | INTERFAZ.md, r/DESCRIPTION, .github/workflows/r-ci.yml, CHANGELOG.md, .claude-plugin/plugin.json @75aaddf |
| RV2-D10 | Poblaciones objetivo (Q047): descargar el Boletín 38 del INEI y usar mujeres 15-49 al 30 de junio como target_pop provisional | decided | propuesta | verified |  |  | scripts/fase2_target_pop.R, docs/fase2/target_pop_mujeres_15_49_quinquenal.csv @75aaddf |
| RV2-D11 | Tracker: aplicar F2D-11 y F2D-13 y no verificar F2D-2 ni F2D-13 hasta RV2-D1 y RV2-D6 | decided | propuesta | verified |  |  | docs/decisions/decisions.json @75aaddf |
| RV2-D15 | Fecha de nacimiento (B3) perdida: métodos con nombre para replicar al DHS y al INEI (diseño de RV2-D2) | decided | propuesta | verified | RV2-D2 |  | r/R/ind_rates_jk.R, r/R/ind_tgf.R, r/R/ind_mortalidad.R, r/tests/testthat/test-ind-tasas-rv2.R, indicators/tgf/spec.yaml, indicators/mortalidad-infantil/spec.yaml, queries/queries.yaml @8d86958 |
| RV2-D16 | target_pop anual de mujeres 15-49: cómo pasar de los años quinquenales del Boletín 38 a 2009-2024 | decided | alternativa | verified | RV2-D10 |  | scripts/fase2_target_pop.R, docs/fase2/target_pop_mujeres_15_49_anual.csv, scripts/fetch_rv2_d16_sources.R @7c9322a |

## Texto literal de cada decisión

### RV2-D1 · Jackknife de las tasas: "jk1" (mse = TRUE) es la fórmula publicada; quitar o renombrar "jk1_dhs" (reabre SB-2)
- Opción: `propuesta` · decidida 2026-12-13T22:09:07.208Z · hash `ba5d00dae259dc0e` · texto `f4b642417d77766f` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Reabrir SB-2 con la evidencia nueva: la fórmula del manual DHS (DHSM4 p89) y del INEI 2024 (p319) centra los pseudovalores en la estimación de la muestra completa r, que es JK1 con mse = TRUE (variance = "jk1"). "jk1" se usa para análisis reales y para replicar al INEI/DHS. La opción "jk1_dhs" (mse = FALSE, centrada en la media de las réplicas) se renombra "jk1_mean" y queda como opción técnica sin uso por defecto. Se corrigen test-design.R (var_dhs centrada en r), endes_design.R, la skill endes-code, INTERFAZ.md, CHANGELOG y los spec.yaml de tgf y mortalidad-infantil.
```
- Comentario del humano:

```text

```

### RV2-D2 · Fecha de nacimiento (B3) perdida: excluir el hijo e informarlo, igual en TGF y mortalidad
- Opción: `otra` · decidida 2026-12-13T22:10:02.128Z · hash `e9ebd8b0d0eead6e` · texto `462df2f81aad14ee` (page) · ¿vio resultados?: no
- Texto elegido:

```text
usar la forma q replique los indicadores o de DHS y de INIE y si es posible si son difernets, gaurdarlos con diferente nombre. Esto es clave tratar de replicar bien. O si no preparar consulta al INEI
```
- Comentario del humano:

```text

```

### RV2-D3 · pool_weights = "dhs": desnormalizar con las mujeres entrevistadas también en la mortalidad
- Opción: `propuesta` · decidida 2026-12-13T22:10:22.528Z · hash `ba5d00dae259dc0e` · texto `53b3b7a3511457a2` (page) · ¿vio resultados?: no
- Texto elegido:

```text
La desnormalización DHS (§1.13.7, DHSM4 p38-39: V005 × población objetivo ÷ mujeres entrevistadas) se calcula por año sobre las mujeres entrevistadas (endes_women) y luego se pasa a sus hijos, en lugar de usar la suma de pesos de las filas que recibe endes_design. Prueba con dos años sintéticos donde la razón hijos/mujer difiere.
```
- Comentario del humano:

```text

```

### RV2-D4 · Réplicas NA del jackknife: informarlas en la salida y detener si hay alguna
- Opción: `propuesta` · decidida 2026-12-13T22:10:46.712Z · hash `ba5d00dae259dc0e` · texto `182dccfef443540a` (page) · ¿vio resultados?: no
- Texto elegido:

```text
endes_ind_tgf y endes_ind_mortalidad capturan las réplicas NA y devuelven n_rep_dropped; si es mayor que 0, la función se detiene con un mensaje que explica que el EE saldría subestimado. Prueba con el caso de 4 conglomerados de la revisión.
```
- Comentario del humano:

```text

```

### RV2-D14 · Rendimiento del jackknife: matrices precalculadas en lugar de as.data.frame en cada réplica
- Opción: `propuesta` · decidida 2026-12-13T22:11:07.215Z · hash `ba5d00dae259dc0e` · texto `b16f4959c5684921` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Reescribir el cálculo de las réplicas en endes_ind_tgf y endes_ind_mortalidad: armar una vez las matrices de nacimientos/exposición (o N_s/D_s) y calcular todas las réplicas con crossprod(pesos de réplica, X). Prueba de equivalencia (misma estimación y mismo EE que la versión actual en los sintéticos y en el caso de la revisión) y medir el tiempo con un año real.
```
- Comentario del humano:

```text

```

### RV2-D12 · CSMC 2015: QSRESULT vacío; definir el universo y que la función se detenga con n = 0
- Opción: `propuesta` · decidida 2026-12-13T22:11:20.775Z · hash `ba5d00dae259dc0e` · texto `014a1203f6e52a50` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Para 2015, donde QSRESULT está perdido en el 99,72 % de CSALUD01, el universo de los cinco indicadores de CSMC se define como peso de salud 15+ > 0, después de comprobar (derived, solo conteos) que en los demás años peso > 0 coincide con QSRESULT == 1. Toda función de CSMC se detiene si n = 0. Se registra el hallazgo en los spec.yaml y se abre una consulta al INEI para el lote 2.
```
- Comentario del humano:

```text

```

### RV2-D7 · Brecha de tratamiento: contar en n_missing a quienes tienen ítems 704 perdidos (2020: 7575 de 12 335)
- Opción: `propuesta` · decidida 2026-12-13T22:11:39.623Z · hash `ba5d00dae259dc0e` · texto `bba428e066bf6a67` (page) · ¿vio resultados?: no
- Texto elegido:

```text
En endes_ind_csmc_brecha_tratamiento, las personas del universo con QS703 = 1 y algún ítem QS704 perdido se cuentan en n_missing (y n_missing_704 aparte) en lugar de salir del denominador en silencio. Con any-item, quien tiene los nueve ítems perdidos deja de clasificarse como «sin síntomas». El spec.yaml declara el problema de 2020.
```
- Comentario del humano:

```text

```

### RV2-D8 · Regla de QSRESULT: el conjunto de códigos del año (1-6 y 9 desde 2019)
- Opción: `propuesta` · decidida 2026-12-13T22:11:49.160Z · hash `ba5d00dae259dc0e` · texto `19c5762c1d3f87cc` (page) · ¿vio resultados?: no
- Texto elegido:

```text
En los cinco validation.yaml de CSMC, la regla de QSRESULT usa el conjunto de códigos de cada año según catalog/variables/CSALUD01.csv (1-2 en 2014; 1-6 y 9 desde 2015) y una regla aparte avisa si QSRESULT está mayormente perdido (caso 2015).
```
- Comentario del humano:

```text

```

### RV2-D13 · Validación: arreglar las reglas con columna, precondición V015 = 1 y que se corra antes de declarar E2
- Opción: `propuesta` · decidida 2026-12-13T22:12:12.167Z · hash `ba5d00dae259dc0e` · texto `d5de8f39662bae80` (page) · ¿vio resultados?: no
- Texto elegido:

```text
(1) Reescribir las reglas B3 < V008 y V011 < V008 (hoy comparan contra texto y fallan justo la mitad de n con datos reales) con una forma que pointblank evalúe como columna, con prueba que inyecte una falla; (2) añadir preconditions V015 == 1 a las reglas de V012; (3) un script local (no CI) que corra endes_validate sobre la bóveda para los 7 indicadores y todos los años y que deba salir sin fallas inesperadas antes de declarar un indicador E2. Los indicadores no llaman a la validación en cada estimación (sería lento).
```
- Comentario del humano:

```text

```

### RV2-D5 · Receta de endes-code: tratar los códigos 8 y 9 como los indicadores (SC-2)
- Opción: `propuesta` · decidida 2026-12-13T22:12:32.927Z · hash `ba5d00dae259dc0e` · texto `be5167d970f2027c` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Cambiar la receta mínima de skills/endes-code/SKILL.md para que excluya el 9 (perdido de usuario, que endes_read conserva con user_na = TRUE) e informe n_missing, y para que no fije el tratamiento del 8 sin decirlo; o mejor, que la receta llame a endes_ind_csmc_tratamiento_depresion_12m. La rúbrica del eval 1 se amplía: falla si el código cuenta 8 o 9 como «no» sin declararlo.
```
- Comentario del humano:

```text

```

### RV2-D6 · Evals de endes-code para v0.3: rúbrica por resultado, brazo sin skill, un caso que ejecute y relanzar todo
- Opción: `propuesta` · decidida 2026-12-13T22:12:49.967Z · hash `ba5d00dae259dc0e` · texto `4fe918d65e742035` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Para la próxima versión: (a) rúbricas que juzguen el resultado (aceptar llaves equivalentes como V001 + V002 = HV001 + HV002) y no el uso de una función; (b) un brazo con el catálogo y el paquete pero sin la skill, para separar el aporte de la skill del acceso al repo; (c) un caso que ejecute el código sobre la bóveda de ejemplo y compare un número calculable a mano; (d) relanzar todos los casos después de cada cambio de la skill; (e) quitar del prompt del caso 3 la pista «REC0111 no tiene HHID». F2D-13 no se marca verified hasta esto.
```
- Comentario del humano:

```text

```

### RV2-D9 · INTERFAZ.md: tasas y pool_weights como «Provisional»; corregir DESCRIPTION; fijar pointblank 0.12.4 en CI
- Opción: `propuesta` · decidida 2026-12-13T22:13:05.135Z · hash `ba5d00dae259dc0e` · texto `e8903eb24cfef5c4` (page) · ¿vio resultados?: no
- Texto elegido:

```text
En INTERFAZ.md, dejar como «Estable» endes_read, endes_merge, endes_women, endes_design (variance = "taylor") y los indicadores de CSMC tras RV2-D12; marcar como «Provisional» endes_ind_tgf, endes_ind_mortalidad, las opciones de jackknife y pool_weights hasta aplicar RV2-D1 a RV2-D4 y la réplica E3. Corregir r/DESCRIPTION («No estima nada por su cuenta») y fijar pointblank == 0.12.4 en DESCRIPTION y en el CI. El cambio sale como parche 0.2.1.
```
- Comentario del humano:

```text

```

### RV2-D10 · Poblaciones objetivo (Q047): descargar el Boletín 38 del INEI y usar mujeres 15-49 al 30 de junio como target_pop provisional
- Opción: `propuesta` · decidida 2026-12-13T22:14:02.792Z · hash `ba5d00dae259dc0e` · texto `7ee234e602b8d7f4` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Descargar a la bóveda el Boletín de Análisis Demográfico Nº 38 del INEI (Perú: Estimaciones y Proyecciones de la Población Nacional, 1950-2070, 2019), con sha256 y manifiesto antes de extraer, leerlo y, si trae mujeres por grupo quinquenal al 30 de junio de cada año, construir target_pop de mujeres 15-49 por año (script, marcado [C: supuesto de fecha y edad, no es la cifra del INEI para su factor]). Q047 sigue abierta para el INEI en el lote 2.
```
- Comentario del humano:

```text

```

### RV2-D11 · Tracker: aplicar F2D-11 y F2D-13 y no verificar F2D-2 ni F2D-13 hasta RV2-D1 y RV2-D6
- Opción: `propuesta` · decidida 2026-12-13T22:14:14.136Z · hash `ba5d00dae259dc0e` · texto `81d1813c471605e8` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Registrar apply de F2D-11 (indicadores E2, commits 9efd064 y b78f130) y de F2D-13 (evals con línea base, b78f130). F2D-2 (jackknife) queda applied y se verifica solo después de aplicar RV2-D1 con una prueba de la fórmula centrada en r; F2D-13 se verifica después de RV2-D6 o, si eliges su alternativa, después de documentar el límite.
```
- Comentario del humano:

```text

```

### RV2-D15 · Fecha de nacimiento (B3) perdida: métodos con nombre para replicar al DHS y al INEI (diseño de RV2-D2)
- Opción: `propuesta` · decidida 2026-12-13T22:50:55.544Z · hash `ba5d00dae259dc0e` · texto `084740ea6b0ef502` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Argumento b3_missing de endes_ind_tgf y endes_ind_mortalidad con cuatro valores y n_missing_b3 siempre en la salida: (1) "stop" (defecto): se detiene y explica; (2) "dhs": réplica del procedimiento DHS de Croft (1991, p7-15; guía DHS-8 p53 y p350): si B1 y B2 son válidos, B3 = 12 × (B2 − 1900) + B1 sin imputar; si no, rango lógico (solo año → 12 meses; sin año → desde los 12 años de la madre hasta el mes anterior a la entrevista; solo mes → ese mes dentro del rango), restricciones aisladas (edad B8 del hijo vivo con el mes 13; edad al morir B7), restricciones vecinas (7 meses entre hermanos, 0 entre mellizos B0 > 0), separación de rangos superpuestos e imputación uniforme con semilla fija documentada; sin los datos auxiliares de la tabla V (amenorrea, abstinencia, anticoncepción) porque el recode no los trae para todos los hijos; informa n_imputed_b3; (3) "exclude": excluye e informa; es lo que obtendría quien calcule con el archivo público, y la conducta más probable del INEI [C: inferido, no documentado]; (4) no se crea un método "inei" hasta que el INEI responda la consulta nueva del lote 2 (qué hace con B3 perdido desde 2017, cuando B10 vale siempre 1, y si el año «12» de 2024 es 2012). Si el INEI responde algo distinto de "exclude", se añade "inei" con ese nombre.
```
- Comentario del humano:

```text

```

### RV2-D16 · target_pop anual de mujeres 15-49: cómo pasar de los años quinquenales del Boletín 38 a 2009-2024
- Opción: `alternativa` · decidida 2026-12-13T23:30:32.488Z · hash `be1f63149bfa3163` · texto `396cc2e4ff547f64` (page) · ¿vio resultados?: no
- Texto elegido:

```text
(a) Interpolación lineal entre quinquenios (difiere de la geométrica en menos de 0,5 % [C: no calculado aún]); (b) pedir permiso para descargar la publicación del INEI con población por año calendario y edad (si existe), sin interpolar; (c) no fijar target_pop anual: pool_weights = "dhs" sigue exigiendo que el estudio pase target_pop.
```
- Comentario del humano:

```text

```

## Comentario general

```text
(pendiente)
```
