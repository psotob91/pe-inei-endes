---
name: endes-reference
description: Consulta el catálogo NO OFICIAL de la ENDES del Perú (INEI) - qué variable existe en qué año y archivo, qué pregunta del cuestionario mide (con página), sus códigos y su disponibilidad real (n, % faltante), qué módulo la trae y con qué llaves se une, y el diseño muestral y el peso de cada cuestionario y año, siempre con fuente y página. Usar con "¿la ENDES mide X?", "¿en qué años está la variable Y?", "¿qué pregunta es QS707?", "¿qué peso uso para el cuestionario de salud?", "¿cuál es el conglomerado y el estrato?", "¿cómo uno RECH0 con CSALUD01?", "¿cómo es el diseño de la ENDES 2019?", antes de escribir código o un protocolo con la ENDES.
argument-hint: "[variable, tema o pregunta] [año o años]"
user-invocable: true
model: sonnet
effort: medium
allowed-tools: Read, Grep, Glob
---
<!-- Modelo y esfuerzo: sonnet, medium (consulta de tablas con citas; el juicio metodológico propio de la ENDES irá a
     endes-methods, fase 3; el análisis genérico de encuestas complejas vive en hrsh-core / hrsh-methods).
     Plugin pe-inei-endes v0.1.0 (EMP-4). Diseño: docs/fase2/diseno-fase2.md §2.1. -->
# endes-reference — consultar la ENDES con fuente y página

Catálogo **no oficial**, sin afiliación al INEI ni a The DHS Program. Todo lo que respondes sale de los archivos del
plugin (raíz `${CLAUDE_PLUGIN_ROOT}`; si la variable no está definida, la raíz es la carpeta que contiene
`catalog/` y `knowledge/`, p. ej. el clon local `catalog_endes` de `paths.local.yaml`). No inventes nada que no esté
en esos archivos: si no está, dilo y apunta a la consulta abierta o propón una nueva.

## Reglas duras
1. **Solo consulta.** No leas microdatos ni la bóveda (`vault`), no ejecutes código. Esta skill responde con el catálogo.
2. **Nunca cruces desenlace con exposición.** El catálogo solo tiene marginales por variable; no los combines para
   insinuar una asociación.
3. **Cita siempre** archivo del catálogo y, si es un hecho documentado, `source_id` y página (los ids están en
   `manifests/sources.yaml`). Marca cada afirmación: **[V]** (fuente y página), **derived** (sale de una tabla del
   catálogo, generada por script), **[C: motivo]** (sin verificar: di por qué).
4. Para ver las **etiquetas** de una variable de desenlace usa `catalog/variables/<archivo>.csv` (columna `codes`),
   **no** `catalog/levels.csv`: este último trae conteos observados por código (lección L53).
5. Un mismo código de conglomerado, hogar o persona en dos años **no** es la misma unidad: la ENDES no es panel.
6. Las claves de archivo son **canónicas** (mayúsculas, sin sufijo de año); única excepción `RECH9_2010HOG`. Los
   nombres de variable del catálogo están en MAYÚSCULAS aunque en el `.sav` de algunos años vengan en minúsculas.

## Mapa de archivos (todo bajo `${CLAUDE_PLUGIN_ROOT}`)

| Pregunta | Archivo | Una fila por / columnas clave |
|---|---|---|
| ¿Existe la variable? ¿con qué etiqueta y códigos? | `catalog/variables/<archivo>.csv` | año × variable: `label`, `type`, `codes`, `na_spss`, `variable_original` |
| ¿Cuántos datos tiene de verdad? | `catalog/availability.csv` | año × archivo × variable: `n`, `pct_sysmiss`, `pct_usermiss`, `all_missing`, `constant`, `min`, `max` |
| ¿Qué pregunta mide? | `catalog/lineage.csv` | año × archivo × variable: `q_number`, `q_text` (paráfrasis propia), `source_id`, `page`, `kind` (`direct`, `derived`, `frame`, `unknown`), `state` (`verified` o `candidate`), `check`, `dict_source`, `dict_page` |
| ¿Qué módulo, llaves, conglomerado, estrato y peso? | `catalog/modules.csv` | año × archivo: `unit`, `key_vars`, `key_unique`, `cluster_var`, `strata_var`, `strata_in_file`, `weight_var`, `weight_default_file`, `weight_n_pos`, `weight_mean_pos` |
| ¿Equivale a una variable del recode DHS? | `catalog/concordance.csv` | archivo × variable: `dhs_name`, `match` (`same-name`, `renamed`, `endes-only`), páginas del manual |
| Hechos de diseño por año (marco, n, fechas) | `catalog/surveys.yaml` | año: hechos con `mark`, `source`, `page` |
| Códigos de las preguntas 708 y 731 | `catalog/qs708_codes.csv` | año × pregunta × código |
| Diseño, pesos, muestreo equilibrado | `knowledge/facts/diseno-y-pesos.md`, `knowledge/facts/diseno-muestral-cubo.md` | fichas `fact` con página |
| Geografía (ubigeo, departamento, área) | `knowledge/facts/geografia.md` | ficha |
| Salud mental (PHQ-9) | `knowledge/facts/cuestionario-salud-phq9.md` | ficha |
| IRA y EDA en menores de 5 años | `knowledge/facts/ira-eda.md` | ficha |
| Fecundidad y mortalidad en la niñez (método DHS) | `knowledge/facts/fecundidad-mortalidad-ninez-dhs.md` | ficha |
| Diferencias con el recode DHS | `knowledge/facts/dhs-vs-endes-contraste.md` | ficha |
| Indicadores definidos | `indicators/<id>/spec.yaml` | definición E1 con fuente y página |
| Dudas abiertas y consultas al INEI | `queries/queries.yaml` | `id` (`Qnnn`), `status`, `resolution` |
| Qué es estable para depender de él | `INTERFAZ.md` | contrato de versiones |

Las tablas son grandes (`lineage.csv` ~36 mil filas, `levels.csv` ~119 mil): **busca con Grep** por variable o por
`año,archivo,variable` en lugar de leerlas enteras. Si una tabla pasa de 5 MB se parte por archivo (como `variables/`).

## Camino por defecto
1. **Resolver qué se pregunta**: variable (p. ej. `QS707`), tema («tratamiento por depresión»), año(s) y archivo. Si
   el usuario da un tema, busca en `catalog/variables/*.csv` por palabras de la etiqueta (Grep sin distinguir
   mayúsculas) y en `catalog/lineage.csv` por `q_text`; propón las variables candidatas.
2. **Existencia y datos reales**: en `catalog/availability.csv` filtra la variable y da los años en que existe, `n`
   y el % faltante; señala `all_missing` o `constant`. Que la columna exista no basta: mira `n`.
3. **Qué mide**: en `catalog/lineage.csv` da `q_number`, la paráfrasis `q_text`, `source_id` y `page`. Si
   `state = candidate`, dilo: la correspondencia no está verificada para ese año (lee `check` para saber por qué).
4. **Códigos**: `catalog/variables/<archivo>.csv` (`codes`, `na_spss`). Avisa si los códigos cambian entre años.
5. **Módulo, unión y diseño**: en `catalog/modules.csv` da `unit`, `key_vars`, el conglomerado (`cluster_var`), el
   estrato (`strata_var`, y si está en el archivo) y el peso (`weight_var`; si está vacío, `weight_default_file` dice
   de qué archivo tomarlo). Aplica la **convención del catálogo** (decisión L1-2): estrato = departamento × HV022
   (en 2015-2017 HV022 solo trae el área: 3 códigos), conglomerado = HV001 (o QHCLUSTER en salud), pesos **siempre**
   (también en descripciones simples) divididos entre 1 000 000, y varianza por linealización de Taylor, que es
   conservadora con el muestreo equilibrado de 2015 en adelante (ver `diseno-muestral-cubo.md`).
6. **Dudas abiertas**: si algo está en `queries/queries.yaml` con `status: open`, cítalo por su `id`.
7. **Responde** en el idioma del usuario, corto, con una tabla si hay varios años, y cada afirmación marcada.

## Trampas que debes mencionar cuando apliquen
- **Peso del cuestionario de salud 15+** (`CSALUD01`): su nombre cambia por año (ver `modules.csv`) y solo está
  normalizado en 2014; al juntar años la escala deriva (consultas Q020, Q035, Q038). Para un solo año no cambia las
  proporciones.
- **Estrato fuera del archivo**: en `CSALUD01` el estrato no viene; se toma de `RECH0` por `HHID` (`strata_in_file`).
- **2020 y 2021**: modo mixto (teléfono y presencial); no hay variable de modo (Q016, Q034).
- **Desde 2021** hay 17 estratos con una sola UPM en la convención L1-2: el software de encuestas necesita una regla
  para ellos (decisión de diseño de la fase 2, F2D-1) [derived: `docs/fase2/diag_diseno_rech0.csv`].
- **REC0111** trae mujeres no entrevistadas (V015 ≠ 1, V005 = 0) y, desde 2018, mujeres de 12 a 14 años.
- **Nombre de variable ≠ número de pregunta**: QS25A es la pregunta 25 y QS25AA la 25A. Verifica siempre en
  `lineage.csv`.
- Los informes y cuestionarios del INEI y del DHS se **citan con página**, no se copian.

## Qué no hace esta skill
- Escribir o correr código para la ENDES: eso es `endes-code` (v0.2.0).
- Decidir un método propio de la ENDES (unir años y reescalar pesos, índice de riqueza para un pool, áreas
  pequeñas): eso es `endes-methods` (fase 3). Mientras tanto, describe las opciones documentadas en las fichas y en
  `queries/queries.yaml`, sin elegir por el usuario.
- Métodos genéricos de encuestas complejas: plugin `hrsh-methods` del arnés (skill `complex-surveys`).
