---
name: endes-code
description: Programa análisis de la ENDES (INEI, Perú; catálogo NO OFICIAL) con las funciones ya probadas del paquete R peineiendes - leer un módulo de la bóveda local, unir módulos por sus llaves, declarar el diseño muestral (convención L1-2) y estimar los indicadores prioritarios (cinco de CSMC, tasa global de fecundidad y mortalidad neonatal/infantil) con error estándar. Usar con "lee la ENDES 2019", "une REC0111 con RECH0", "declara el diseño de la ENDES", "estima el tratamiento por depresión con su error estándar", "tasa global de fecundidad", "mortalidad infantil", antes de escribir código R nuevo para la ENDES.
argument-hint: "[tarea] [año o años]"
user-invocable: true
model: sonnet
effort: medium
allowed-tools: Read, Grep, Glob, Bash
---
<!-- Modelo y esfuerzo: sonnet, medium (código sobre funciones ya escritas; el juicio metodológico va a endes-methods, fase 3).
     Plugin pe-inei-endes v0.2.0 (F2D-13). Diseño: docs/fase2/diseno-fase2.md §2.2. Paquete: r/ (peineiendes). -->
# endes-code — «para X, llama a esta función»

Catálogo **no oficial**, sin afiliación al INEI ni a The DHS Program. Raíz del plugin: `${CLAUDE_PLUGIN_ROOT}` (si no está
definida, la carpeta que contiene `r/`, `catalog/` e `indicators/`). Las funciones viven en el paquete R `peineiendes`
(`r/`): se cargan con `pkgload::load_all("${CLAUDE_PLUGIN_ROOT}/r")` o se instalan con
`install.packages("${CLAUDE_PLUGIN_ROOT}/r", repos = NULL, type = "source")`. Estilo: R con `data.table`.

## Regla de oro
**Antes de escribir código nuevo para la ENDES, busca la función en la tabla de abajo.** Si no existe, escribe el código
en el estudio y propón su promoción al catálogo; no lo copies suelto. Para saber **qué** variable, año o peso usar,
consulta primero `endes-reference` (catálogo con fuente y página); esta skill es para **programar**.

## Reglas duras
1. **Nunca cruces desenlace con exposición** en una función genérica ni en un ejemplo: los indicadores son marginales por año.
2. **Microdatos solo en la bóveda** (`vault =`): nunca los copies a git ni los pegues en un informe. `endes/raw/` es de solo lectura.
3. **Los números salen de un script**, no del modelo: ejecuta la función y cita su resultado.
4. **Las opciones que el `spec.yaml` deja «para el estudio» no tienen defecto** (`code8`, `denominator`, `rule`, `pool_weights`):
   si la tarea no las fija, pregunta o declara la que usas y por qué. No elijas en silencio. Valores: `code8` = `"no"` (el 8 «no sabe»
   cuenta como no) o `"exclude"` (sale del denominador); `denominator` y `rule`: ver el `spec.yaml` del indicador; `pool_weights` = `"inei"`
   o `"dhs"`. El código 9 (perdido de usuario) y NA se excluyen siempre y se informan en `n_missing` (decisión SC-2).
5. **Los universos se declaran con `subset()` sobre el diseño**, nunca filtrando antes (convención L1-2). `endes_women()` solo
   quita a las no entrevistadas (`V015 != 1`); la edad la fija el indicador.
6. Las tasas usan jackknife de un conglomerado menos **sin estratos** (`variance = "jk1"`, centrado en la estimación completa: es
   la fórmula del manual DHS p89 y del INEI 2024 p319, para analizar y para replicar; `"jk1_mean"` es solo una opción técnica;
   `"jk1_dhs"` ya no existe). `survey` no admite JK1 con estratos. No declares a mano `strata` para una tasa. Si la función se
   detiene por réplicas sin tasa finita (`n_rep_dropped`) o por `B3` perdidos, **no lo rodees**: dilo; `b3_missing = "exclude"`
   es temporal y se declara.
7. Un mismo código de conglomerado u hogar en dos años **no** es la misma unidad: con varios años, estrato y UPM van
   pegados al año (lo hace `endes_design`); juntar años exige elegir `pool_weights` (`"inei"` o `"dhs"`).

## Mapa: para X, llama a Y
| Para… | Función | Notas |
|---|---|---|
| leer un módulo de un año | `endes_read(year, file, vars, vault)` | archivo canónico en mayúsculas (`RECH0`, `REC0111`, `REC21`, `CSALUD01`); devuelve `YEAR` y nombres en MAYÚSCULAS aunque el `.sav` venga en minúsculas |
| unir dos módulos | `endes_merge(x, y, by, card, how)` | deduce llaves (`CASEID+BIDX`, `CASEID`, `HHID`); si `x` trae `CASEID` e `y` solo `HHID`, saca `HHID = CASEID` sin los 3 últimos caracteres; verifica la cardinalidad (`"1:1"`, `"m:1"`, `"1:m"`) |
| mujeres entrevistadas de REC0111 | `endes_women(year, vars, vault)` | `V015 == 1`; no filtra por edad |
| declarar el diseño | `endes_design(dt, questionnaire, year, variance, pool_weights, target_pop)` | `"household"`, `"women"`, `"health15"`, `"health12"`; los archivos de salud no traen HV022/HV024: une antes `RECH0` por `HHID` |
| estratos con una UPM | `endes_lonely_report(design, domain)` | 17 estratos desde 2021; `lonely.psu = "adjust"` ya lo fija `endes_design` |
| IC con la t de los gl del diseño | `endes_ci(est, design)` | F2D-3 |
| tratamiento por depresión en 12 meses | `endes_ind_csmc_tratamiento_depresion_12m(year, vault, code8)` | |
| puntaje de 9 ítems y reglas ≥ 10, ≥ 15, INEI | `endes_ind_csmc_sintomas_depresivos_9items(year, vault, measure)` | |
| brecha de tratamiento entre quienes tuvieron síntomas | `endes_ind_csmc_brecha_tratamiento(year, vault, denominator, code8)` | descriptivo, no causal |
| tratamiento por alcohol | `endes_ind_csmc_tratamiento_alcohol(year, vault, denominator, code8)` | 2020 y 2021: mira `n_missing` |
| tratamiento en el MINSA | `endes_ind_csmc_tratamiento_minsa(year, vault, rule, denominator, code8)` | 2022 se detiene (Q036) |
| tasa global de fecundidad | `endes_ind_tgf(year, vault, variance, pool_weights, target_pop, b3_missing)` | meses 1-36 sin el mes de la entrevista; informa `n_missing_b3`, `n_rep_dropped` |
| mortalidad neonatal, posneonatal e infantil | `endes_ind_mortalidad(year, vault, measure, period, variance, pool_weights, target_pop, b3_missing)` | tabla de vida de cohorte DHS; `B3` perdido detiene (2015, 2020, 2024) |
| validar los microdatos de un indicador | `endes_validate(indicator, year, vault, rules_dir)` | solo conteos; sin extractos ni informe HTML |

## Camino por defecto
1. Resuelve la tarea con la tabla. Si es un indicador prioritario, llama a su función y **no la reimplementes**.
2. Si la tarea es nueva, arma la base con `endes_read` → `endes_merge` → `endes_design` y estima con `survey`
   (`svymean`, `svyratio`, `withReplicates` en los diseños de réplicas) sobre `subset()` del diseño.
3. Usa `endes_ci()` para el IC y comunica `df`, `n` y `n_missing`; avisa los estratos con una UPM.
4. Para una función nueva repetible: cinco pasos (propósito y firma; ejemplos calculables a mano; pseudocódigo; código
   paso a paso; empaquetado con la prueba de equivalencia), como en `r/inst/pasoapaso/` y `learn/`.
5. Ejecuta, comprueba contra el ejemplo calculable a mano si lo hay y reporta con [V]/derived/[C: motivo].

## Receta mínima (base de salud 15+ de un año, con diseño)
Si el indicador ya tiene función, llámala: excluye el 9 e informa `n_missing`, y el 8 lo fija el estudio (SC-2, RV2-D5).
```r
library(data.table); library(peineiendes)
vault <- "<ruta a la bóveda>"                       # carpeta que contiene endes/raw/
endes_ind_csmc_tratamiento_depresion_12m(2019, vault, code8 = "exclude")   # o "no": decláralo siempre
```
A mano (tarea nueva), con el mismo tratamiento de los códigos:
```r
salud <- endes_read(2019, "CSALUD01", c("HHID", "QHCLUSTER", "QSRESULT", "PESO15_AMAS", "QS707"), vault)
hogar <- endes_read(2019, "RECH0", c("HHID", "HV022", "HV024"), vault)[, YEAR := NULL]
d     <- endes_merge(salud, hogar, by = "HHID", card = "m:1")
d[QS707 == 9, QS707 := NA]                          # 9 = perdido de usuario (endes_read lo conserva): se excluye
d[QS707 == 8, QS707 := NA]                          # 8 = no sabe: AQUÍ se excluye; si lo cuentas como «no», dilo
des   <- endes_design(d, "health15", year = 2019)   # el diseño se declara con todas las filas
u     <- subset(des, QSRESULT == 1 & !is.na(QS707)) # universo y casos válidos con subset(), no filtrando la tabla
est   <- survey::svymean(~I(QS707 == 1), u)
endes_ci(est, u)
n_missing <- d[QSRESULT == 1, sum(is.na(QS707))]    # infórmalo junto a df y n
```
(El nombre del peso de salud 15+ cambia por año: `catalog/modules.csv`; `endes_design` ya lo sabe.)

## Cuando no hay función
Dilo, escribe el código en el estudio con el mismo estilo y propón a Percy su promoción al catálogo (se registra en
`LECCIONES.md` o como consulta). No inventes nombres de función ni de variable: verifícalos en `r/NAMESPACE` y en
`catalog/variables/<archivo>.csv`.
