# Revisión escéptica de la fase 2 (v0.2.0) — 2026-12-13

Revisor: Opus 5.5 · esfuerzo high, sesión limpia (no construyó nada de lo revisado). Sin subagentes. **No se cambió código,
specs, fichas ni decisiones**: este informe solo señala. Marcas: [V] leído en la fuente y página indicadas; derived = sale de un
script de esta revisión (en `docs/revision/scripts/fase2_*.R`, salidas de solo conteos en `docs/revision/fase2_*.csv`);
[C: motivo]; [P] propuesta del revisor. Páginas de PDF = marcador `=== PAGINA n ===` del `_txt` de la bóveda.

## 0. Comprobaciones de entrada

| Comprobación | Resultado |
|---|---|
| `/decisiones sync` | 0 decisiones abiertas del humano: no hay filas que leer del artefacto. `list`: F2D-11 y F2D-13 siguen `ingested` aunque la sesión C las implementó (indicadores E2 y evals con línea base); F2D-2, F2D-5, F2D-8, F2D-9, F2D-10 `applied` sin verificar. Ver RV2-14 |
| `Rscript scripts/catalog_check.R` | verde (0 reglas con falla) |
| `devtools::test()` en `r/` | 145 pruebas, 0 fallos, 1 aviso (data.table compilado con R 4.6.1) |
| `R CMD check --no-manual` (tarball en carpeta temporal) | `Status: OK` |

## 1. Resumen

| ID | Gravedad | Hallazgo | Dónde |
|---|---|---|---|
| RV2-01 | **alta** | `"jk1_dhs"` está rotulado al revés: la fórmula literal del manual DHS (p89) y del INEI 2024 (p319) centra los pseudovalores en la estimación de la muestra completa `r`, que es **JK1 con `mse = TRUE`** (`"jk1"`). `"jk1_dhs"` (`mse = FALSE`, centrado en la media) **no** es la fórmula publicada. La premisa de SB-2 es falsa | `r/R/endes_design.R` l. 32-33, 108-112; `r/tests/testthat/test-design.R` l. 104-139 |
| RV2-02 | **alta** | Un solo `B3` perdido en un hijo de madre entrevistada tumba `endes_ind_mortalidad` («All replicates contained NAs»); la ENDES tiene 2-3 por año en 2015, 2020 y 2024 | `r/R/ind_mortalidad.R` l. 66-72 |
| RV2-03 | **alta** | `pool_weights = "dhs"` desnormaliza con la suma de pesos de **las filas que recibe**; en la mortalidad recibe hijos, no mujeres, y el peso relativo entre años queda mal | `r/R/endes_design.R` l. 86-91; `r/R/ind_mortalidad.R` l. 38-40 |
| RV2-15 | **alta** | En 2015 `QSRESULT` está vacío (99,72 % perdido): los cinco indicadores de CSMC devuelven `n = 0` y `NaN` sin error en un año del DiD 2014-2024 | `r/R/ind_csmc_*.R`; `catalog/availability.csv` |
| RV2-16 | **alta** | Las reglas `B3 < V008` y `V011 < V008` están rotas (comparan contra texto: fallan exactamente la mitad de n con datos reales) y ningún indicador consume `endes_validate`: un `stop` no detiene nada | `indicators/{tgf,mortalidad-infantil}/validation.yaml`; `r/R/ind_*.R` |
| RV2-04 | media | `withReplicates` descarta en silencio (solo un aviso) las réplicas `NA` y conserva el factor (k−1)/k: el EE sale **subestimado**, no conservador. Irrelevante hoy a escala nacional; importa en cuanto haya dominios | `r/R/ind_tgf.R` l. 42; `r/R/ind_mortalidad.R` l. 46 |
| RV2-05 | media | La receta de la skill `endes-code` enseña `svymean(~I(QS707 == 1))`: cuenta el 8 como «no» en silencio y el 9 (que `endes_read` conserva con `user_na = TRUE`) como «no», contra SC-2 y contra la regla 4 de la propia skill; el eval 1 aprueba ese código | `skills/endes-code/SKILL.md` l. 66-72; `r/R/endes_read.R` l. 87 |
| RV2-06 | media | Los evals miden sobre todo el acceso al paquete y al catálogo; la rúbrica penaliza respuestas válidas sin plugin (unir por `V001`+`V002` = `HV001`+`HV002`) y la skill se corrigió con lo visto en una falla y solo se relanzó ese caso | `evals/endes-code-*`; `docs/evals/2026-12-13-endes-code*.json` |
| RV2-07 | **alta en 2020**, media otros años | `csmc-brecha-tratamiento` saca del universo, sin contarlas en `n_missing`, a las personas con ítems 704 perdidos; en 2020 son 7575 de 12 335 con QS703 = sí | `r/R/ind_csmc_brecha.R`; `r/R/ind_common.R` l. 30-31 |
| RV2-08 | media | Regla de validación `QSRESULT ∈ {1, 2}`: desde 2019 QSRESULT tiene los códigos 1-6 y 9 | `indicators/csmc-*/validation.yaml` |
| RV2-09 | baja | `INTERFAZ.md` declara el paquete «Estable desde v0.2.0» con un CI nunca ejecutado, `"jk1_dhs"` mal rotulado y `pool_weights = "dhs"` sin poblaciones objetivo | `INTERFAZ.md` |
| RV2-10 | baja | `r/DESCRIPTION` dice «No estima nada por su cuenta»; desde v0.2.0 el paquete trae 7 funciones que estiman | `r/DESCRIPTION` l. 4-7 |
| RV2-11 | baja | `pointblank (>= 0.12.4)` en Suggests y `any::pointblank` en el CI: el P12b aprobó 0.12.4, no versiones posteriores | `r/DESCRIPTION`; `.github/workflows/r-ci.yml` |
| RV2-17 | media | Una tasa nacional con jackknife tarda minutos (2015: ≈ 27 min la corrida de TGF × 2 + mortalidad); `as.data.frame` en cada réplica | `r/R/ind_tgf.R` l. 42; `r/R/ind_mortalidad.R` l. 42 |
| RV2-12 | baja | Las pruebas de las tasas comprueban la estimación contra implementaciones independientes, pero el **EE** solo contra el paso a paso, escrito por la misma sesión; no hay prueba de EE jackknife a mano | `r/tests/testthat/test-ind-tasas.R` |
| RV2-13 | info | Q047: hay una fuente candidata verificable (proyecciones del INEI por sexo y grupo quinquenal al 30 de junio, Boletín 38, 2019) | §7 |
| RV2-14 | info | Tracker: F2D-11 y F2D-13 sin `apply`; F2D-2 «applied» descansa en SB-2, que este informe refuta | `docs/decisions/decisions.json` |

Lo que está **bien** (comprobado aquí): la TGF y la mortalidad reproducen exactamente dos casos nuevos hechos a mano (§2), sin error
de uno en `[a1, a2)` ni en la ventana de meses 1-36; la excepción del último periodo sigue el texto de la guía (SC-1); los códigos 8 y 9,
el universo `QSRESULT == 1` (salvo 2015, RV2-15), la regla `inei` del PHQ-9 (H desde 1, A o B ≥ 2, 702 = mucho o poco) y el tratamiento de QS708 por año
coinciden con el catálogo; las páginas de los `label` existen; `endes_validate` no guarda extractos; versión 0.2.0 igual en
`plugin.json`, `DESCRIPTION`, `INTERFAZ.md`, `CHANGELOG.md` y el tag (b78f130); no hay `.sav`, `.zip` ni `.rds` en git.

## 2. Cuentas de las tasas contra la guía DHS-8

### 2.1 TGF (`r/R/ind_tgf.R`)
Regla [V: guía DHS-8 p210-212 y p222]: nacimientos con `1 <= v008 − b3 <= 36`, grupo de la madre `int((b3 − v011)/60)`, años-mujer en
los mismos 36 meses, TGF = 5 × Σ tasas; nacimientos antes de 15 o después de 49 fuera (p212).

Código: la mujer de edad `a0 = V008 − V011` meses en el mes de la entrevista tiene, en los meses 1-36, edades `a0−36 … a0−1`; los
meses del grupo g son la intersección con `[60g, 60g+59]` (l. 56-58). Es la misma cuenta que la de p211 (grupo alto
`int((v008−1−v011)/60)`, resto al grupo anterior). Nacimientos: l. 62-64.

**Caso nuevo a mano** (derived: `docs/revision/scripts/fase2_caso_tgf.R`; 8 mujeres, 4 conglomerados, 2019, V008 = 1430), elegido
para tocar los bordes:

| Mujer | a0 (meses) | Peso | Meses en la ventana | Exposición (años) | Nacimientos (B3 → grupo) |
|---|---|---|---|---|---|
| 1 | 240 (20 años justos) | 1 | 204-239 | 3,0 en 15-19 | 1429 → g3 (mes 1, entra); 1430 (mes de la entrevista, fuera) |
| 2 | 216 (18 años) | 2 | 180-215 (borde inferior de 15) | 3,0 en 15-19 | — |
| 3 | 200 | 1,5 | 164-199 | 20/12 en 15-19 (16 meses antes de los 15 no cuentan) | 1409 → madre de 179 meses (g2, fuera) |
| 4 | 599 | 0,5 | 563-598 | 3,0 en 45-49 | — |
| 5 | 361 | 1 | 325-360 | 35/12 en 25-29, 1/12 en 30-34 | 1394 (mes 36, entra) → g5; 1393 (mes 37, fuera) |
| 6 | 300 | 3 | 264-299 | 3,0 en 20-24 | 1429 y 1400 → g4 |
| 7 | 444 | 1 | 408-443 | 1,0 en 30-34, 2,0 en 35-39 | — |
| 8 | 510 | 2 | 474-509 | 0,5 en 35-39, 2,5 en 40-44 | 1399 → madre de 479 meses (g7) |

Tasas a mano: 15-19 = 1/11,5; 20-24 = 6/9; 25-29 = 1/2,9167; 30-34 = 0/1,0833; 35-39 = 2/3; 40-44 = 0/5; 45-49 = 0/1,5.
**TGF a mano = 8,815735; función = 8,815735** (derived). Matrices E3-E9 y B3-B9 de la función idénticas a la tabla.

### 2.2 Mortalidad (`r/R/ind_mortalidad.R`)
Regla [V: guía DHS-8 p348-350]: cohortes A `[t1−a2, t1−a1)`, B `[t1−a1, t2−a2)`, C `[t2−a2, t2−a1)`; muerte `a1 <= b7 < a2`;
sobreviviente `b5 = 1 o a1 <= b7`; ½ A + B + ½ C, y en el periodo que termina en la entrevista el numerador cuenta C entero
(p349, «*Special exception»). El código (l. 61-73) es literal a esa regla; el denominador de C usa sobrevivientes (errata de la
DHS-8 corregida, ficha §6).

**Caso nuevo a mano** (derived: `docs/revision/scripts/fase2_caso_mortalidad.R`; 10 hijos, periodo 0-4, t1 = 1370, t2 = 1430):
nacidos en 1429 vivo (C del segmento 0) y muerto a 0 meses (C, cuenta entero), en 1370 (B, borde inferior exacto de B), en 1369
(A, borde), en 1368 muerto a 2 meses (A del segmento 1-2), en 1427 muerto a 1 mes (B del 0, C del 1-2), en 1424 vivo, en 1418
muerto a 11 meses (C del 6-11), en 1360 muerto a 12 meses (A del 6-11: sobrevive al segmento, apilamiento a los 12) y en 1430
(mes de la entrevista: fuera de todo).

| Segmento | Numerador a mano | Denominador a mano | q a mano | q función |
|---|---|---|---|---|
| [0,1) | 1·1 + 2·1 + 2·½ = 4 | 6,5 | 0,615385 | 0,615385 |
| [1,3) | 1,5·½ + 1,5·1 = 2,25 | 2,5 | 0,9 | 0,9 |
| [3,6) | 0 | 0,75 | 0 | 0 |
| [6,12) | 0,5·1 = 0,5 | 0,75 | 0,666667 | 0,666667 |

Neonatal 615,3846 e infantil 987,1795 por mil a mano = función (derived). **No hay error de uno en `[a1, a2)`** ni en los periodos.

### 2.3 RV2-02 · un `B3` perdido tumba la mortalidad (alta)
`A`, `B` y `C` son `NA` cuando `B3` es `NA` (l. 66-68); `N_s` y `D_s` heredan el `NA`, `colSums` da `NA` en **todas** las réplicas y
`survey::withReplicates` se detiene: «All replicates contained NAs» (derived: mismo caso con un `B3 = NA`). La ficha §5 y el `spec.yaml`
(`universe.missing`) registran 2-3 `B3` perdidos en 2015, 2020 y 2024; con la bóveda: ver §2.5. La TGF, en cambio, los descarta en
silencio (l. 62, `%between%` con `NA`). [P] decidir con Percy: excluir el hijo e informarlo (como SC-2), o imputar como el DHS (Croft 1991,
guía p350); en ambos casos, la misma regla en TGF y mortalidad.

### 2.4 SC-1 (excepción del último periodo)
El código sigue el texto de la guía [V: p349]. La alternativa (código Stata del DHS: el niño de C que muere cuenta además como expuesto
entero) es la que usan las implementaciones públicas [C: lectura de un subagente en el traspaso, no repetida aquí]. Qué variante reproduce
mejor las cifras del INEI no está probado en este repo: la réplica E3 debería correr las dos y dejar que los datos publicados decidan.

### 2.5 Con la bóveda (derived: `docs/revision/fase2_tasas_boveda.csv`)
Solo terminó 2015 (la corrida se detuvo por tiempo: ≈ 27 minutos por año):

| Año | `B3` perdidos (hijos de entrevistadas) | Mortalidad infantil | TGF | EE `"jk1"` | EE `"jk1_dhs"` | gl |
|---|---|---|---|---|---|---|
| 2015 | 3 | **error: «All replicates contained NAs»** | 2,562 | 0,03592552 | 0,03592552 | 3168 |

- RV2-02 se confirma con datos reales en 2015. En 2020 y 2024 la regla de validación `B3` sin perdidos también falla (3 filas,
  `fase2_validate_boveda.csv`), así que la mortalidad de esos años debe fallar igual [C: no corrido por tiempo]. Con la bóveda, la
  mortalidad solo funcionaría en los años sin `B3` perdido.
- Las dos opciones de varianza dan el mismo EE hasta el octavo dígito: RV2-01 es un error de rótulo y de decisión, no de número.
- La TGF 2015 no tuvo réplicas `NA` (RV2-04 no aparece a escala nacional).
- **RV2-17 (media, práctica)**: cada llamada nacional tarda minutos (la TGF 2015 con jackknife, unos 9 min [C: un tercio de los 27 min del año, no medido aparte]; la mortalidad, que falla al
  final, gasta el mismo tiempo antes de fallar). La función de `withReplicates` convierte `as.data.frame(data)` y recorta columnas en
  **cada una** de las ~3250 réplicas (`ind_tgf.R` l. 42; `ind_mortalidad.R` l. 42). [P] precalcular las matrices una vez y usar
  `crossprod(repweights, X)`; y validar `B3` antes de entrar a las réplicas.

## 3. Jackknife y diseño

### 3.1 RV2-01 · `"jk1_dhs"` no es la fórmula del DHS ni la del INEI (alta)
- Manual de muestreo DHS-6 [V: dhs-DHSM4-sampling-manual-dhs6 p89]: `SE²(r) = 1/(k(k−1)) Σ (r_i − r)²`, `r_i = k r − (k−1) r_(i)`, con
  «r is the estimate computed from the full sample of k clusters».
- INEI 2024 [V: inei-2024-InformePrincipal_ENDES_2024_Lib2016 p319]: la misma fórmula, con r = «la estimación de la tasa usando 3254
  segmentos censales».
- Álgebra: `r_i − r = (k−1)(r − r_(i))`, así que `Var = (k−1)/k · Σ (r_(i) − r)²` = **JK1 con `mse = TRUE`**. Centrar en la media de los
  pseudovalores (`mse = FALSE`) es otra fórmula, que el manual no imprime.
- La prueba `test-design.R` l. 110 define `var_dhs` centrada en `mean(pseudo)` y la llama «pseudovalores DHS»; de ahí sale SB-2 y el
  rótulo `"jk1_dhs"` en `endes_design.R` l. 32-33 y 108-112, en `INTERFAZ.md`, en los `spec.yaml` de `tgf` y `mortalidad-infantil` y en la skill.
- Consecuencia práctica: casi nula en el número (con ~3250 conglomerados la diferencia es del orden de la registrada en SB-2, 0,02 %
  en un ejemplo de 4 UPM), pero la decisión de Percy («para validación interna contra INEI o DHS … usar lo que hace exactamente DHS»)
  quedó implementada con la fórmula equivocada. Si el código Stata/R del DHS centrara en la media, sería otra fuente; no se leyó aquí
  [C: no leído en el código del DHS].
- [P] Reabrir SB-2 con esta evidencia: `"jk1"` (`mse = TRUE`) ya es la fórmula publicada; `"jk1_dhs"` se quita o se renombra
  (`"jk1_mean"`), y se corrige la prueba.

### 3.2 SB-1 (sin estratos)
Correcto frente a las dos fuentes (cada réplica quita un conglomerado de toda la muestra, k = total). Nota: sin estratos, el jackknife
es conservador frente a uno estratificado; es lo que publican DHS e INEI, así que replicar exige esto. `degf` del diseño replicado =
k − 1 (derived: 3 con 4 conglomerados), así que la t con ~3250 gl es ≈ normal; los informes usan ± 2 EE (las funciones dan ambos).

### 3.3 RV2-04 · réplicas `NA` (media)
Caso de §2.1 (4 conglomerados): al quitar el conglomerado 2, 3 o 4 un grupo de edad queda sin exposición y la réplica da `NaN`.
`survey` avisa «3 replicates gave NA results and were discarded» y calcula el EE con la única réplica válida **sin cambiar el factor
(k−1)/k**: EE = 0,3765 (derived; idéntico a la fórmula del manual sumando solo las réplicas finitas con k = 4). Es decir, cada réplica
descartada cuenta como si no aportara varianza: el EE queda sesgado **hacia abajo**. Las funciones no capturan el aviso ni lo
devuelven en la salida.
- ¿Importa con muestras reales? A escala nacional no: quitar uno de ~3250 conglomerados nunca deja un grupo quinquenal 15-49 ni un
  segmento de edad sin expuestos (derived §2.5: ninguna réplica `NA` en la TGF 2015; mortalidad no comprobada). Importará cuando se estimen tasas por departamento o área
  con pocos conglomerados (segmentos [3,6) y [6,12) de la mortalidad con pocos nacimientos), algo que las funciones de v0.2.0 todavía
  no ofrecen.
- [P] devolver en la salida el número de réplicas descartadas y detenerse (o avisar alto) si hay alguna.

### 3.4 RV2-03 · `pool_weights = "dhs"` con la tabla de hijos (alta, latente)
`.design_3_weights` (l. 90) hace `w / sum(w) × target_pop` por año sobre las filas recibidas. La regla DHS [V: DHSM4 p38-39]: V005* =
V005 × mujeres del país ÷ mujeres entrevistadas. Para la TGF las filas son las mujeres (bien, salvo las que caen por `V011` perdido).
Para la mortalidad `endes_ind_mortalidad` pasa `K` (hijos, l. 38-40): el factor del año queda en población ÷ Σ pesos de **hijos**, y el
peso relativo entre años se distorsiona en la razón hijos/mujer de cada año. Hoy no se puede usar (no hay `target_pop`, Q047), por eso es
latente. [P] desnormalizar con el total de mujeres entrevistadas del año antes de pasar a hijos (el factor se calcula en `endes_women`).

## 4. Indicadores de CSMC

| Punto | Revisión | Marca |
|---|---|---|
| Código 9 | `endes_read` lee con `user_na = TRUE` y `.na9` lo vuelve `NA`: bien | derived (código) |
| Código 8 | argumento `code8` sin defecto en los cuatro de tratamiento: bien | |
| Universo `QSRESULT == 1` con `subset()` sobre el diseño | bien (`ind_common.R` l. 37-38), salvo 2015 (RV2-15) | |
| Regla `inei` | ≥ 5 ítems con umbral 2 salvo H (≥ 1), A o B ≥ 2, `QS702 ∈ {1,2}`, `NA` si falta un ítem: coincide con la ficha PHQ-9 (actualización 2026-12-08) | [V: `knowledge/facts/cuestionario-salud-phq9.md`; códigos en `catalog/variables/CSALUD01.csv`] |
| QS708 | letras 2014-2021 (códigos A-J, X, Y de una letra cada año, `catalog/qs708_codes.csv`), `QS708_*` desde 2023, 2022 se detiene (Q036): bien. Las letras se separan carácter a carácter; correcto mientras ningún año 2014-2021 tenga códigos de dos letras (ninguno en `qs708_codes.csv`) | derived (catálogo) |
| Filtro 730/206 | quien nunca bebió (206 = 2) y no responde 730 cuenta como no tratado en `all-15plus`: coincide con el `spec.yaml` [V: cuestionario 2019 p19, bloque 730] | |
| RV2-07 | En `brecha` con `score-ge10`/`score-ge15`, un ítem 704 perdido deja el puntaje `NA`, `den` pasa a `FALSE` (l. 30 de `ind_common.R`) y la persona sale del universo **sin** contar en `n_missing` (que solo cuenta `den & is.na(num)`). Con `any-item` el `na.rm = TRUE` la clasifica con los ítems que tiene. Pequeño en número (ver tabla de abajo), pero `n_missing` subestima lo excluido | derived (código) |

### 4.1 SC-2 con la bóveda (derived: `docs/revision/fase2_csmc_nmissing.csv`, `fase2_csmc_universo.csv`; solo conteos)
Porcentaje perdido del desenlace dentro del universo (`n_missing / (n + n_missing)`), con `code8 = "no"`:

| Año | QSRESULT = 1 | depresión 12m | síntomas 9 (inei) | brecha (any / ≥10) | alcohol (todos / alguna vez bebió) | MINSA amplio |
|---|---|---|---|---|---|---|
| 2014 | 14 241 | 0 | 0 | 0 / 0 | 0,01 / 0 | 0 |
| **2015** | **0** | **n = 0** | **n = 0** | **n = 0** | **n = 0** | **n = 0** |
| 2016-2019 | 31 920-34 077 | 0 | 0 | 0 / 0 | 0,04-0,06 / 0 | 0 |
| **2020** | 32 012 | 0 | 0 | 0 / 0 | **44,54 / 50,10** (14 258 perdidos) | 0 |
| 2021 | 31 787 | 0 | 0 | 0 / 0 | **6,54 / 7,17** | 0 |
| 2022-2024 | 30 761-31 534 | 0 | 0 | 0 / 0 | 0,01-0,02 / 0 | 0 (2022 se detiene) |

En el universo no hay ítems 700 perdidos ni pesos perdidos en ningún año; QS707 = 8 aparece 3-29 veces por año (derived).

**RV2-15 · 2015 queda vacío (alta).** En CSALUD01 2015, `QSRESULT` está perdido en el 99,72 % de las filas (solo 96 con valor 5,
«incompleta») [derived: `catalog/availability.csv`, `catalog/levels.csv`]. Con el universo `QSRESULT == 1` los cinco indicadores de CSMC
devuelven **`n = 0` y `est = NaN` sin error ni aviso** en 2015, un año del DiD 2014-2024 del estudio. Ni el `spec.yaml`, ni la ficha PHQ-9,
ni `queries.yaml` registran que QSRESULT 2015 esté vacío (búsqueda de texto: 0 coincidencias). [P] decidir el universo de 2015 con
Percy (p. ej. peso de salud > 0, que en los demás años coincide con `QSRESULT == 1` según `catalog/modules.csv` [C: coincidencia no
comprobada fila a fila]) y que la función se detenga con `n = 0`.

**RV2-07 ampliado (alta en 2020).** QS704A-I está perdido en el 85,7 % de CSALUD01 en 2020, frente a 73,4-73,8 % en 2019 y 2021
[derived: `catalog/availability.csv`]; la regla de validación «QS704 de 0 a 3 si QS703 es sí» falla en 7575 de 12 335 personas con QS703 = 1
en 2020 (derived: `fase2_validate_boveda.csv`). En `brecha` con `any-item`, quien tiene los nueve ítems perdidos queda con
`anyitem = FALSE` (`na.rm = TRUE`) y sale del denominador como «sin síntomas»; con puntaje, sale por `NA`. En los dos casos
`n_missing = 0`: en 2020 la brecha se calcula sobre una subpoblación de los sintomáticos sin que la salida lo diga.

¿Es defendible excluir los perdidos (SC-2)? [P] Sí como análisis principal **descriptivo por año** cuando la fracción perdida es baja:
el sesgo es acotado y el supuesto (perdidos ignorables dentro del año) es débil pero explícito. Donde la fracción es alta (QS730 en 2020,
y 2021), la exclusión cambia la población a la que se refiere la estimación (los respondientes del modo de entrevista que sí preguntó
730) y el sesgo puede ir en cualquier dirección; ahí la alternativa honesta es reportar cotas (todos los perdidos «sí» / todos «no»)
junto a la estimación, no imputar en silencio. Para el DiD 2014-2024 del estudio, una discontinuidad de perdidos en 2020-2021 es una
amenaza de medición, no un detalle.

## 5. Validación (`indicators/*/validation.yaml`, `r/R/endes_validate.R`)

Corrida con la bóveda real: 7 indicadores × 2014, 2015, 2019, 2020, 2022 y 2024, 738 reglas evaluadas (derived:
`fase2_validate_boveda.csv`, solo conteos). **0 `eval_error`**, pero las reglas fallan mucho, y nada consume ese resultado: los
indicadores no llaman a `endes_validate`, así que un `stop = TRUE` no detiene ninguna estimación. Las pruebas solo corren en los
sintéticos, donde todo pasa. Esa es la forma en que hoy «pasa en silencio» la validación: no en `pointblank`, sino en que nadie la mira.

| Regla | Años con fallas | Fallas (máx.) / n | Lectura |
|---|---|---|---|
| `B3 < V008` (mortalidad) y `V011 < V008` (TGF), `col_vals_lt` con `value: ['~', V008]` | todos | exactamente n/2 (37 278 / 74 556; 18 461 / 36 922) | **regla rota (RV2-16)**: el n es el doble de las filas y falla justo la mitad; la referencia a la columna `V008` quedó serializada como el vector `c("~", "V008")` y se compara contra texto [C: inferido de n = 2 × filas; no depurado en `pointblank`]. En los sintéticos pasa [C: no se depuró por qué] |
| `QSRESULT ∈ {1, 2}` (5 de CSMC) | 2015, 2019, 2020, 2022, 2024 | 34 583 / 34 971 (2015); 1504-2563 desde 2019 | **regla mal especificada (RV2-08)**: desde 2019 QSRESULT tiene los códigos 1-6 y 9; en 2015 casi todo es `NA` (RV2-15) |
| `V012` entre 12 y 49; hasta 2017 entre 15 y 49 | todos; 2014-2015 | 2865; 889 | falsa alarma: son las no entrevistadas con `V012` perdido; falta `preconditions` con `V015 == 1` (el `NA` cuenta como falla) |
| `B3` sin perdidos | 2015, 2020, 2024 | 3 | detección correcta (alimenta RV2-02) |
| `QS704A-I` de 0 a 3 si QS703 = sí | 2020 | 7575 / 12 335 | detección correcta de un problema real (RV2-07 ampliado) |

Solo 2014 pasa todas las reglas de CSMC; ningún año pasa las de las tasas.

- **Extractos:** `interrogate(extract_failed = FALSE, extract_tbl_checked = FALSE)` y la salida es un `data.table` de conteos
  (`endes_validate.R` l. 32-35): no se escribe nada a disco. Bien. La tabla validada vive en `options()` durante la llamada y se
  restaura al salir.
- **Páginas de los `label`:** comprobadas en `endes-2019-CuestionarioSalud` (`_txt`): 700, 702, 703 y 707 en p15; 704 y 707 en p16; 708 en
  p17; 730 en p19; 206 en p6 [V]. Las de la guía DHS-8 (p210, p346, p347, p350) existen y tratan lo citado [V].
- **Umbrales enteros:** `warn_count: 1`, `stop_count: 10` en los siete: bien (P12b, error #625).
- Las pruebas de `test-validate.R` se omiten dentro de `R CMD check` (la copia del paquete no trae `indicators/`); solo las corre
  `devtools::test`. El CI corre ambos, así que queda cubierto, pero conviene saberlo.

## 6. Evals de `endes-code` (RV2-06)

- **Qué miden.** La rúbrica 1 exige `endes_read`/`endes_merge`/`endes_design` o, si no, el peso `PESO15_AMAS`, y falla «si lee los .sav con
  haven a mano ignorando las funciones del paquete». Sin plugin el modelo no puede conocer el paquete: la línea base falla por
  construcción. La corrida sin plugin del caso 1 (evidencia del juez en el JSON) sí usó `PESO15_AMAS`, `QSRESULT` y `HV022` desde RECH0, y
  falló por no usar el paquete. Es decir, 0/9 sin plugin mide **acceso al paquete y al catálogo**, como admite el informe, no la calidad
  de la skill.
- **Benevolencia y rigidez.** El caso 3 sin plugin unió REC0111 y RECH0 por `V001 + V002 = HV001 + HV002` con `relationship =
  "many-to-one"` y comprobación de filas: es una unión válida [C: equivalencia V002 = HV002 en la ENDES no verificada aquí], y la rúbrica la
  reprueba («FAIL si une por HV001»). El grader castiga una respuesta correcta sin plugin; la diferencia con/sin plugin queda inflada.
  En sentido opuesto, el caso 1 con plugin aprobó código que cuenta QS707 = 8 y 9 como «no» (RV2-05): la rúbrica no mira los códigos
  del desenlace.
- **Grader `skill-fired`.** Con plugin, el paso exige además que se invoque la skill; pero el plugin trae todo el repo y `Read/Glob/Grep`
  permiten leer `r/R/` directamente: el acierto puede venir de leer el código, no de la skill. No hay un brazo «plugin sin skill».
- **Ajuste a la vista.** La corrida 1 dio 8/9; se editó `SKILL.md` tras ver la falla del caso 2 y se relanzó **solo** el caso 2. Los casos 1 y
  3 no se volvieron a correr con la skill nueva, y el 9/9 mezcla dos versiones de la skill. Además, la falla del caso 2 era razonable (el
  modelo no eligió `code8` en silencio porque no pudo leer el catálogo) y el juez la reprobó.
- **Prompt que regala la trampa.** El caso 3 dice «Veo que REC0111 no tiene HHID».
- [P] Para v0.3: (a) rúbricas por resultado y no por función (aceptar llaves equivalentes); (b) un brazo con el catálogo y el paquete pero
  sin la skill, para separar el aporte de la skill; (c) un caso que ejecute el código sobre la bóveda de ejemplo y compare números;
  (d) relanzar todos los casos tras cada cambio de la skill.

## 7. Contrato (`INTERFAZ.md`, `CHANGELOG.md`, `plugin.json`, `DESCRIPTION`)
- Versión **0.2.0** en `.claude-plugin/plugin.json`, `r/DESCRIPTION`, `INTERFAZ.md` y `CHANGELOG.md`; el tag `v0.2.0` apunta a
  b78f130 (= HEAD al empezar) [derived: git]. `marketplace.json` no lleva versión (correcto: la versión vive solo en `plugin.json`).
- Git: ningún `.sav`, `.dta`, `.zip`, `.rds` ni `.parquet` versionado; el archivo más grande es `catalog/lineage.csv` (5,0 MB, umbral de
  partición del contrato). `docs/fase2/check_funciones_boveda.csv` son conteos de diseño. Sintéticos a mano en `r/inst/extdata/`.
- RV2-09: «Paquete R `peineiendes` (Estable desde v0.2.0)». Con RV2-01 a RV2-03 abiertas, el CI sin correr (EMP-9 `ingested`) y la réplica
  E3 pendiente, «Estable» promete más de lo probado. [P] marcar como «Estable» solo `endes_read`, `endes_merge`, `endes_women` y
  `endes_design(variance = "taylor")`, y como «Provisional» las tasas y `pool_weights`.
- RV2-10: `DESCRIPTION` («No estima nada por su cuenta») contradice a los indicadores.
- RV2-11: `pointblank (>= 0.12.4)` y `any::pointblank` en el CI frente a un P12b de 0.12.4.

## 8. Poblaciones objetivo por año (Q047, Q048) — RV2-13
Candidata [C: solo resumen de buscador, no descargada ni leída]: INEI, *Perú: Estimaciones y Proyecciones de la Población Nacional,
1950-2070*, Boletín de Análisis Demográfico Nº 38 (mayo de 2019), con población por sexo y grupo quinquenal de edad **al 30 de junio**
de cada año. Bastaría para mujeres 15-49 (7 grupos) por año; no da 12-49 (12-14 está dentro del grupo 10-14) ni la fecha de campo de
cada ENDES. La serie por edades simples del INEI llega a 2050 en una publicación anterior (Boletín Especial Nº 17, 2009) [C: solo
resumen de buscador]. Las proyecciones de 2019 son anteriores al censo de 2017 ajustado y a la pandemia [C: memoria del modelo].
- Qué cierra y qué no: permitiría usar `pool_weights = "dhs"` con un supuesto explícito (población al 30 de junio del año de la encuesta,
  mujeres 15-49), no con la cifra que usa el INEI para su factor de expansión (Q047 sigue abierta para el INEI). Como solo importa el peso
  **relativo** entre años, un error común de escala en la proyección se cancela; lo que no se cancela es un error en la razón entre
  dos años.
- [P] Descargar el Boletín 38 a la bóveda (respaldo con sha256 y manifiesto, antes de extraer), registrar la fuente y que Percy decida si
  basta como `target_pop` provisional.

## 9. Entradas propuestas para el tracker (no sembradas: las decide Percy)

| ID propuesto | Puerta | Propuesta | Alternativa |
|---|---|---|---|
| RV2-D1 | fase2-revision | Reabrir SB-2: `"jk1"` (`mse = TRUE`) es la fórmula publicada (DHS p89, INEI p319) y se usa para análisis y para replicar; `"jk1_dhs"` se quita o se renombra `"jk1_mean"`; se corrige `test-design.R`, la skill, `INTERFAZ.md` y los dos `spec.yaml` | Mantener ambas opciones con el rótulo corregido |
| RV2-D2 | fase2-revision | `B3` perdido: excluir el hijo en TGF y mortalidad, informarlo en una columna `n_missing_b3`, y una prueba con un `B3 = NA` | Imputar como el DHS (Croft 1991) |
| RV2-D3 | fase2-revision | `pool_weights = "dhs"`: factor por año con las mujeres entrevistadas (de `endes_women`) también en la mortalidad; prueba con dos años | Prohibir `"dhs"` en la mortalidad hasta tener Q047 |
| RV2-D4 | fase2-revision | Réplicas `NA`: devolver `n_rep_dropped` y detener si es > 0 | Solo avisar en la salida |
| RV2-D5 | fase2-revision | Receta de `endes-code` y rúbrica 1: tratar 8 y 9 como los indicadores (8 lo decide el estudio; 9 fuera e informado) | Quitar la receta y remitir a la función |
| RV2-D6 | fase2-revision | Evals v0.3: rúbricas por resultado, brazo sin skill, un caso que ejecute, relanzar todo tras cada cambio | Mantener y documentar el límite |
| RV2-D7 | fase2-revision | `brecha` con puntaje: contar los ítems perdidos en `n_missing` | Documentarlo en el `spec.yaml` |
| RV2-D8 | fase2-revision | Validación: `QSRESULT` en el conjunto del año (1-6, 9 desde 2019; 1-2 en 2014-2018 según el catálogo) | Validar solo `QSRESULT == 1` en el universo |
| RV2-D9 | fase2-revision | `INTERFAZ.md`: tasas y `pool_weights` como «Provisional»; corregir `DESCRIPTION`; fijar `pointblank == 0.12.4` en CI | Dejar «Estable» y anotar los límites |
| RV2-D10 | fase2-revision | Q047: descargar el Boletín 38 del INEI y usar mujeres 15-49 al 30 de junio como `target_pop` provisional, marcado [C] | Esperar la respuesta del INEI (lote 2) |
| RV2-D12 | fase2-revision | Universo de CSMC en 2015 (QSRESULT vacío): definirlo por peso de salud > 0 tras comprobar que coincide con `QSRESULT == 1` en los demás años; la función se detiene con `n = 0`; consulta al INEI | Excluir 2015 del catálogo de CSMC y declararlo en los `spec.yaml` |
| RV2-D13 | fase2-revision | Validación: arreglar las reglas con columna (`B3 < V008`, `V011 < V008`), añadir `V015 == 1` a las de `V012`, y que los indicadores llamen a las reglas (o las pruebas en local las corran sobre la bóveda) antes de declarar E2 | Dejar la validación como paso manual documentado |
| RV2-D14 | fase2-revision | Rendimiento del jackknife: matrices precalculadas y `crossprod`, con prueba de equivalencia contra la versión actual | Dejarlo y documentar el tiempo |
| RV2-D11 | fase2-diseno | `apply` de F2D-11 (indicadores E2) y F2D-13 (evals): no aplicar `verify` de F2D-13 hasta RV2-D6 | — |

## 10. Archivos de esta revisión
- Scripts: `docs/revision/scripts/fase2_caso_tgf.R`, `fase2_caso_mortalidad.R` (casos a mano sobre una bóveda sintética temporal),
  `fase2_tasas_boveda.R`, `fase2_csmc_nmissing.R`, `fase2_validate_boveda.R` (bóveda real; solo estimaciones nacionales de tasas y conteos).
- Salidas (conteos y estimaciones nacionales; sin filas): `docs/revision/fase2_*.csv`.
