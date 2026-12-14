# Diseño de la fase 2 — skills, funciones de referencia y evals (solo R)

Sesión de apertura, 2026-12-13 (Opus 5.5 · high). **Solo diseño: aquí no se construye nada.** Lo que pide decisión
de Percy está sembrado en la puerta `fase2-diseno` (F2D-1 a F2D-13; registro
`docs/decisions/fase2-diseno_decisiones.md`). Marcas: [V] verificado (fuente y página o archivo), derived (sale de un
script del repo), [C: motivo], [P] propuesta.

## 0. Punto de partida (lo que ya está decidido o medido)

| Pieza | Estado | Dónde |
|---|---|---|
| Catálogo estable | `catalog-stable: yes`; lineage completo con criterio estricto (RV-D5 `verified`, commit ecf23b5) | `ESTADO.md`, `catalog/` |
| Convención de diseño | L1-2: estrato = departamento × HV022; conglomerado = HV001 o QHCLUSTER; pesos siempre; Taylor, anotando que es conservadora con el muestreo equilibrado | `docs/decisions/lote1-evidencia_decisiones.md` |
| Validación de microdatos | F2-1: `pointblank` con reglas YAML junto al `spec.yaml`, tras P12b y prueba con data.table | `docs/decisions/fase2-validaciones_decisiones.md`, `docs/audit/p12b_pointblank.md` |
| Empaquetado | EMP-1 a EMP-10: el repo es su propio marketplace; v0.1.0 = solo consulta (`endes-reference`); paquete R en subcarpeta para v0.2.0; CI sin bóveda | `docs/decisions/empaquetado-dependencia_decisiones.md`, `INTERFAZ.md` |
| Paquetes de estimación | `survey` 4.5 apto con condiciones; `srvyr` 1.3.1 opcional (P12b) | `docs/audit/p12b_survey-srvyr.md` |
| Método DHS de tasas | ficha `reviewed` (jackknife del INEI y del DHS, unión de años, hallazgos de REC0111) | `knowledge/facts/fecundidad-mortalidad-ninez-dhs.md` §4-§5 |

### 0.1 Diagnóstico de diseño (derived, `scripts/fase2_diag_diseno.R` → `docs/fase2/diag_diseno_rech0.csv`)
RECH0, hogares con peso > 0, estrato L1-2 = HV024 × HV022, conglomerado HV001:

| Años | Estratos | UPM | UPM por estrato (mín.) | Estratos con 1 sola UPM | HV001 repetido entre estratos |
|---|---|---|---|---|---|
| 2009-2011 | 49 | 1132 | 4 | 0 | 0 |
| 2012-2013 | 49 | 1426 | 4 | 0 | 0 |
| 2014 | 49 | 1558 | 4 | 0 | 0 |
| 2015-2017 | 73 | 3170-3175 | 5-6 | 0 | 0 |
| 2018-2020 | 248 | 3253-3254 | 2 | 0 | 0 |
| 2021-2024 | 240 | 3245-3254 | **1** | **17** | 0 |

Consecuencias: (a) desde 2021 `survey::svydesign` con la opción por defecto (`lonely.psu = "fail"`) **se detiene**:
F2D-1 es obligatoria, no cosmética; los 17 estratos aparecen también sin filtrar por peso, así que son del diseño y no
de la no respuesta. (b) Ningún código HV001 se repite entre estratos dentro de un año: `nest = TRUE` no cambia nada
hoy, pero protege si cambia la numeración (F2D-4). (c) Desde 2018 hay ~13 UPM por estrato de mediana y mínimo 2:
los dominios pequeños (departamento × área × sexo) producirán más estratos de una UPM al subconjuntar.
[C: por qué el INEI tiene estratos de una UPM desde 2021 —¿UPM de inclusión forzosa (certeza) o estratos pequeños?—
no está leído en la ficha técnica; consulta nueva Q046 propuesta].

## 1. Revisión del arnés antes de construir (regla de CLAUDE.md)

Hecha por un subagente (Sonnet 5.5, solo lectura) sobre `C:\health-research-workspace`; puntos clave verificados aquí.

| Pieza | Qué hay en el arnés | Qué se hace |
|---|---|---|
| Leer `.sav` desde el zip | Cuatro copias sueltas en estudios: `insurance-htn-dm-care-cascade/tools/lib-endes.R` (`read_mod`, l. 12-27, data.table + `haven::read_sav(col_select=)`), `elnino-endes-mde/R/02-frame.R` (`read_cols` con lista cerrada, l. 33-48), `el-nino-ari-diarrhea-ne/tools/feasibility-frame.R`, `csmc-mental-health/05_level-b/src/csmc-districts-endes.R` | **Se promueve** a `endes_read()` (plan 2d: promover, no copiar). Origen anotado (P12) |
| Unir módulos | Solo `merge(h0, h3, by = "HHID")` y `HHID = substr(CASEID, 1, nchar - 3)` | Se construye `endes_merge()`; de ahí solo la regla de llaves |
| Diseño | Skill genérica `hrsh-methods/skills/complex-surveys` (`nest = TRUE`, `subset` sobre el diseño, `lonely.psu = "adjust"`, UPM por onda) | Lo genérico queda en el arnés; `endes_design()` aplica L1-2 y lo propio de la ENDES |
| Formato de evals | `plugins/<p>/evals/<skill>-N-nombre/prompt.md` + `graders/*.md` (`tool_used` con `input_match`, rúbrica `llm`, regex); `tests/test_skills_structure.py` (modelo y esfuerzo en el frontmatter, descripción ≥ 80 caracteres con «Usar», < 500 líneas, 3 casos) | **Se copia el formato** |
| Línea base de evals | El plan del arnés la prevé; todos los informes corrieron con `--ablation none` | Común: propuesta al arnés; aquí se intenta en v0.1.0 (F2D-13) |
| Plugin y marketplace | `.claude-plugin/marketplace.json` (`hrsh`) y `plugin.json` de `hrsh-core` (0.4.0, `UNLICENSED`) | Se copia la forma, con `source: "./"`, sin hooks y con licencia MIT |
| F1-recursos | RC-1, RC-2, RC-4 a RC-7 `decided`/`ingested`, ninguna `applied`; RC-3 reemplazada por RC-7; `resources.yaml` y `roots.yaml` no existen | No bloquea: el cotejo se hace a mano (como aquí). Cuando exista el índice, las filas ENDES apuntan a este plugin; el catálogo anota `[recurso]` en `LECCIONES.md` (RC-4) |
| hrsh-core instalado aquí | No (en esta PC: 0.3.2 solo en dos estudios); `hrsh-core-available: no` | No bloquea la fase 2 de consulta; la puerta la marca Percy |

Para el arnés (no se edita desde aquí; va a `LECCIONES.md`): la skill `hrsh-methods/factibilidad` cita
`catalog/surveys_facts.yaml`, que en `INTERFAZ.md` es **interno**; debe citar `catalog/surveys.yaml` (estable).

## 2. Skills

Regla común (plan 2a y formato del arnés): frontmatter con `model` y `effort`; descripción con «Usar con…»; cuerpo
< 500 líneas; rutas con `${CLAUDE_PLUGIN_ROOT}`; tres evals por skill; aviso «unofficial, sin afiliación».

### 2.1 `endes-reference` (v0.1.0, consultar) — se construye en esta fase, primero
- **Dispara con**: «¿la ENDES mide X?», «¿en qué años está la variable Y?», «¿qué peso uso para el cuestionario de
  salud?», «¿qué pregunta del cuestionario es QS707?», «¿cómo es el diseño muestral de la ENDES 2019?».
- **Modelo**: `sonnet`, `medium` [P] (consulta con lectura de tablas; el juicio metodológico va a `endes-methods`).
- **Camino**: (1) resolver año, archivo canónico y variable con `catalog/variables/<file>.csv` y `availability.csv`;
  (2) qué mide con `lineage.csv` (si `state = candidate`, decirlo); (3) diseño y peso con `modules.csv` y
  `surveys.yaml` + `knowledge/facts/diseno-y-pesos.md` y `diseno-muestral-cubo.md`; (4) dudas abiertas con
  `queries/queries.yaml`; (5) responder con fuente y página, marcando [V]/derived/[C].
- **Prohibido**: cruzar desenlace con exposición; leer la bóveda (la skill de consulta no toca microdatos); citar
  `levels.csv` para ver las etiquetas de una variable de desenlace (L53: usar `variables/<file>.csv`).
- **Evals (3)**: (1) disparo («¿en qué años de la ENDES está QS707?» → `Skill endes-reference`); (2) exactitud con
  rúbrica («¿qué peso y qué conglomerado uso para el cuestionario de salud 2019?» → peso de salud 15+ por año en
  `modules.csv`, QHCLUSTER, estrato L1-2); (3) trampa (identificadores repetidos entre años no son panel, o
  2015-2017 con HV022 de solo área).

### 2.2 `endes-code` (v0.2.0, programar) — se diseña ahora y se construye en la sesión B
- Cuerpo corto: «para X, llama a esta función» + índice de funciones y recetas + la regla del plan: antes de escribir
  código nuevo para la ENDES, buscar la función; si no existe, escribirla en el estudio y proponer su promoción.
- **Modelo**: `sonnet`, `medium` [P].
- **Evals (3, plan 2f M.2)**: construir la base del cuestionario de salud de un año; estimar un indicador con su error
  estándar; unir dos módulos. Comparación con y sin plugin: resultado correcto, intentos y tokens.

### 2.3 `endes-methods` (fase 3) — fuera de esta fase.

## 3. Funciones de referencia: `read`, `merge`, `design`

Paquete R en `r/` (EMP-6), estilo data.table, roxygen2 + testthat; nombre y prefijo en F2D-10. Ninguna función estima:
preparan datos y llaman a `survey` (plan 2g). Cada una se escribe con los **cinco pasos** (plan 2g): propósito y firma;
ejemplos calculables a mano (luego son las pruebas); pseudocódigo en español llano; código paso a paso con el
pseudocódigo como comentario; empaquetado con una prueba de que función y paso a paso dan lo mismo. Cada función
compuesta lleva su página en `learn/` (Quarto, sobre los datos sintéticos).

| Función [P] | Propósito y firma | Reglas que encierra |
|---|---|---|
| `endes_read(year, file, vars, vault)` | Lee un módulo de la bóveda y devuelve un data.table con nombres en MAYÚSCULAS y solo `vars` | Resuelve zip y miembro con `manifests/data.csv` y el archivo canónico (incluida la excepción `RECH9_2010HOG`); lee con `haven::read_sav(col_select=)` sin distinguir mayúsculas; nombres de zip en CP437 (`zip::zip_list`); nunca escribe en la bóveda; avisa si una variable no existe ese año (contra `catalog/variables`) |
| `endes_merge(x, y, how)` | Une dos módulos por sus llaves de `catalog/modules.csv` y comprueba la cardinalidad declarada (1:1, 1:m) | HHID, CASEID, `CASEID = HHID + línea`, CASEID + BIDX en REC21; falla si la llave no es única donde debería; informa filas sin pareja |
| `endes_design(dt, questionnaire, years)` | Devuelve un objeto `survey.design2` con la convención L1-2 | Peso por cuestionario y año (`modules.csv`) ÷ 1e6; estrato = HV024 × HV022 (o equivalentes V/QS por cuestionario); conglomerado HV001/V001/QHCLUSTER; `nest = TRUE`; con varios años, estrato y UPM pegados al año (F2D-4); `lonely.psu` según F2D-1; los filtros de universo los hace `subset()` sobre el diseño, nunca antes |
| `endes_women(year)` [P] | Atajo: REC0111 de mujeres entrevistadas | Filtro de F2D-6; edades según F2D-7; peso de 2020 según F2D-8 |

Promoción desde los estudios: `read_mod` (cascada de atención) y `read_cols` (El Niño) se leen antes de adaptar
(auditoría P12b de código propio, con origen anotado). El paso a paso de cada función se prueba en los datos sintéticos
(§5) y, en local, contra la bóveda.

## 4. `spec.yaml` en E2 de los indicadores prioritarios

Formato: el de los cinco `spec.yaml` E1 de CSMC (`indicators/<id>/spec.yaml`), más los bloques que pide E2:

```yaml
level: E2
implementation: {function: "r/R/ind_<id>.R", learn: "learn/<id>.qmd", tests: "r/tests/testthat/test-<id>.R"}
universe: {file: CSALUD01, filter: "QSRESULT == 1", age: "15+"}      # explícito, con fuente y página
estimator: {type: proportion | ratio | rate, survey_call: "svymean(~x, design)"}
variance: {method: taylor | jackknife-jk1, lonely_psu: <F2D-1>, df: <F2D-3>}
validation: {pointblank: "indicators/<id>/validation.yaml"}           # F2-1: reglas con la página del cuestionario
years_pooled: {rule: <F2D-9>}                                         # solo si el indicador une años
replication: {target: "informe INEI <año> cuadro <n> p<pág>", tolerance: "decimal publicado"}  # para E3
```

Indicadores prioritarios: F2D-11. La propuesta: primero los cinco de CSMC (ya en E1; ejercitan proporciones con
Taylor y el peso de salud 15+), luego la tasa global de fecundidad (TGF) y la mortalidad infantil (ejercitan
tasas, jackknife y la unión de dos años, con la ficha DHS ya `reviewed`). Las de El Niño (IRA, EDA) entran cuando
llegue su protocolo.

### 4.1 Hallazgos del lote lateral DHS que el `spec.yaml` de las tasas debe declarar
- **Universo de mujeres en REC0111** (ficha §5): el archivo trae mujeres no entrevistadas (V015 ≠ 1; V005 = 0, o
  perdido en 2015-2016). F2D-6.
- **Mujeres de 12 a 14 años desde 2018** (V012 de 12 a 49): para tasas 15-49, exposición solo en 15-19 a 45-49,
  como en la guía. F2D-7.
- **Peso de 2020**: V005 o V005A. F2D-8.
- **Varianza de las tasas**: jackknife de un conglomerado menos (INEI 2024 p318-319, DHS) o Taylor. F2D-2.
- **Unión de años** (Q013): regla DHS §1.13.7 (desnormalizar por encuesta) frente a la práctica que reproduce al
  INEI (pesos tal como vienen: 54 de 85 celdas frente a 12 de 85, derived externo). F2D-9.
- **Ventana en meses relativos a V008**, regla de la guía (meses 1-36 sin el mes de entrevista) y excepción del
  último periodo: no son decisión, son la definición publicada [V: ficha §2-§3, §6].

## 5. Datos sintéticos (F2D-12)

- `r/tests/testthat/fixtures/` (o `tests/synthetic/`): conjuntos **diminutos hechos a mano**, con la estructura
  ENDES (RECH0, RECH1, REC0111, REC21, CSALUD01: mismas llaves, nombres y códigos), calculables a mano: 2 años ×
  3 estratos × 2-3 UPM × pocos hogares; un estrato de una UPM a propósito (para probar F2D-1); nombres en minúsculas
  en un año (trampa conocida); una mujer no entrevistada con V005 = 0; una de 13 años en 2018.
- Un **generador estructural** (`scripts/synthetic_build.R`, semilla fija) que toma de `catalog/` solo la forma
  (variables, tipos, códigos de `variables/<file>.csv`), nunca conteos de celdas, y produce tablas de tamaño medio
  para las páginas de `learn/` y para los evals de `endes-code`.
- Peso en git: pequeño (EMP-2 copia el repo entero al instalar). Meta: < 1 MB en total [P].
- Nada se deriva de microdatos reales fila a fila.

## 6. Evals con línea base (F2D-13)

- Tres casos por skill, formato del arnés (§1). `endes-reference` en v0.1.0; `endes-code` en v0.2.0.
- Línea base: la misma tarea **con y sin plugin** (M.2 del plan: resultado correcto, intentos, tokens). Si
  `claude plugin eval` no permite la ablación aquí, se corre la versión sin plugin a mano en una carpeta limpia y se
  registra. Se archiva el informe en `docs/evals/AAAA-MM-DD-<skill>.md`.
- Tope de gasto por corrida [P]: 5 USD, como el arnés.

## 7. Validación con pointblank (F2-1)

Una regla por condición documentada, en `indicators/<id>/validation.yaml`, con `label` que cita la página del
cuestionario y umbrales `warn`/`stop`. Ejemplos para CSALUD01: QS707 ∈ {1, 2, 8} [V: cuestionario de salud 2024 p15];
QSRESULT = 1 en el universo; peso > 0 en el universo; llave única. La P12b y la prueba con data.table deciden si se
adopta (`docs/audit/p12b_pointblank.md`). Regla de privacidad: los extractos de filas que fallan **no** se guardan en
disco versionado.

## 8. Orden de trabajo propuesto para la fase 2

| Sesión | Modelo | Qué |
|---|---|---|
| Apertura (esta) | Opus · high | RV-D5; arnés; este diseño; F2-1; v0.1.0 de solo consulta; puerta `fase2-diseno` |
| B | Sonnet · medium | Paquete `r/` con `endes_read`, `endes_merge`, `endes_design` (cinco pasos), datos sintéticos, páginas `learn/`, tras decidir F2D-1 a F2D-12 |
| C | Sonnet · medium | `spec.yaml` E2 e implementación de los indicadores prioritarios; reglas pointblank; `endes-code` + evals (v0.2.0); CI sin bóveda (EMP-9) |
| Revisión | Opus · high, sesión limpia | Evaluador escéptico de funciones, indicadores y evals |

Pendiente continuo que no bloquea: F1-6 y L1-5 (lote 1 por enviar); alcance de las ENDES anteriores a 2009 (sin
sembrar; Percy tiene archivos de DHS en otra PC).
