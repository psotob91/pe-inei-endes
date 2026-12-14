# Registro de decisiones fase1-revision (decidir qué se corrige de la revisión escéptica de la fase 1 antes de cerrarla)

> Generado desde `docs/decisions/decisions.json` (fuente de verdad) por `/decisiones`; no editar a mano.
> Buzón del humano: artefacto https://claude.ai/artifact/QrusPcnwuqNLgHcc8pYTEC (colección `decisions`); espejo del agente: colección `agent`.
> Opciones (propuesta / alternativa): docs/revision/fase1_revision_esceptica.md (RV-01 a RV-15). Texto del humano copiado literal.
> Aprobación formal: Decide cada fila; no es la puerta de la fase 2 (esa se aprueba en el chat)..

## Ciclo de vida
- Humano: `open` → `decided` → `reopened` (retiró la fila) / `superseded` (reemplazada).
- Agente: `n/a` → `pending` → `ingested` (copiada aquí con hash de la fila) → `applied` (archivos + commit) → `verified` (gate o prueba). `stale`: el humano cambió algo ya aplicado.

## Estado (último sync: 2026-12-08T03:33:43-05:00)
- Pendientes del humano: ninguna
- Decididas sin consumir: ninguna
- Stale: ninguna

## Tracker
| ID | Decisión | Humano | Opción | Agente | Depende de | Bloquea | Aplicada en |
|---|---|---|---|---|---|---|---|
| RV-D1 | Corregir los errores de texto del lineage y de los specs (RV-01, RV-02, RV-07, RV-09, RV-11, RV-12, RV-14) | decided | propuesta | verified |  |  | config/lineage_curated.csv, catalog/lineage.csv, indicators/*/spec.yaml, catalog/surveys_facts.yaml, catalog/surveys.yaml, knowledge/facts/diseno-y-pesos.md, knowledge/facts/dhs-vs-endes-contraste.md, scripts/catalog_concordance.R, catalog/concordance.csv, scripts/catalog_check.R @1660d84 |
| RV-D2 | Cómo registra el catálogo los pesos y qué hace el spec con el peso de salud 15+ no normalizado (RV-03) | decided | propuesta | verified |  |  | scripts/catalog_modules.R, scripts/catalog_surveys.R, catalog/modules.csv, catalog/surveys.yaml, queries/queries.yaml, indicators/*/spec.yaml, scripts/catalog_check.R @c4bf514 |
| RV-D3 | RECH9 de 2010 (módulo distinto, nivel hogar) y unidades de RECH10/RECH11 (RV-04) | decided | propuesta | verified |  |  | scripts/catalog_lib.R, scripts/catalog_apply_canon_exceptions.R, scripts/catalog_check.R, config/catalog_units.csv, catalog/README.md @eb97386 |
| RV-D4 | Documentos idénticos entre años (diccionarios 2022 = 2021) (RV-05) | decided | propuesta | verified |  |  | manifests/sources.yaml, scripts/register_inherited_sources.R, scripts/catalog_check.R @5facde8 |
| RV-D5 | Volver a correr el lineage con los diccionarios de D-5 y con un criterio más estricto para diseño y marco (RV-06) | decided | propuesta | verified |  |  | scripts/catalog_lineage.R, scripts/catalog_lib.R, config/lineage_curated.csv, scripts/catalog_check.R @5facde8 |
| RV-D6 | Reglas de catalog_check que lean la fuente (RV-08) | decided | propuesta | verified |  |  | scripts/catalog_check.R, scripts/catalog_lineage.R, scripts/catalog_patch_lineage_rvd6.R, catalog/lineage.csv, config/dictionary_long.sha256, tools/inventario/app.R, tools/inventario/adapter_endes.R @0df60dc |
| RV-D7 | Reescribir el lote 1 antes de enviarlo (RV-10) | decided | propuesta | verified |  |  | queries/lotes/lote-01.md, scripts/catalog_check.R @74fa6e8 |

## Texto literal de cada decisión

### RV-D1 · Corregir los errores de texto del lineage y de los specs (RV-01, RV-02, RV-07, RV-09, RV-11, RV-12, RV-14)
- Opción: `propuesta` · decidida 2026-12-08T08:32:04.324Z · hash `ba5d00dae259dc0e` · texto `08c8c9f775ef2e7a` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Una sesión de correcciones (Sonnet 5.5 · high) aplica, regenera y verifica con catalog_check: (1) paráfrasis de QS704A-I «uno de los momentos de 12 meses que la persona elige» en config/lineage_curated.csv y nota del spec de brecha; (2) spec de 9 ítems: H = muerte/autolesión, I = sentirse mal, con mapa ítem ENDES → ítem PHQ-9 marcado [C: equivalencia no declarada por el INEI]; (3) HV022 RECH0 2014 citado al diccionario de Hogar; (4) spec de alcohol: perdido de QS730 bien explicado y 2020-2021 anotados como modo mixto en los specs de 707, 700 y 730; (5) cabecera de surveys_facts.yaml y hechos de 2014 desde la ficha del zip de violencia; (6) nota fechada en diseno-y-pesos.md y dhs-vs-endes-contraste.md sobre la suma de los pesos; (7) concordance: Q452 de REC95 pasa a endes-only y questionnaire-name exige etiqueta compatible.
```
- Comentario del humano:

```text

```

### RV-D2 · Cómo registra el catálogo los pesos y qué hace el spec con el peso de salud 15+ no normalizado (RV-03)
- Opción: `propuesta` · decidida 2026-12-08T08:32:34.971Z · hash `ba5d00dae259dc0e` · texto `4787a12dae3fa826` (page) · ¿vio resultados?: no
- Texto elegido:

```text
catalog/modules.csv reporta weight_n_pos, weight_sum_div1e6 y weight_mean_pos (media entre pesos > 0) en lugar de la media con ceros; Q020 se reescribe: HV005 y V005 normalizados tipo DHS en 14 de 16 años (2013 no), peso 15+ normalizado solo en 2014. Los spec.yaml de CSMC documentan dos opciones para análisis que juntan años, sin elegir: (a) renormalizar el peso 15+ por año a media 1 entre entrevistados; (b) usarlo tal cual. La elección es del estudio (nivel B). Q038 al INEI.
```
- Comentario del humano:

```text

```

### RV-D3 · RECH9 de 2010 (módulo distinto, nivel hogar) y unidades de RECH10/RECH11 (RV-04)
- Opción: `propuesta` · decidida 2026-12-08T08:32:21.571Z · hash `ba5d00dae259dc0e` · texto `a9bf8ae7a835e5f0` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Tratar RECH9 2010 como archivo canónico distinto (RECH9_2010HOG, «módulo de salud del hogar: heridas SH26-SH34», unidad hogar, llave HHID) con marca [V] endes-2010-dicc-Diccionario_ENDES_2010 p3 y p24; RECH10 = presión arterial en mujeres de 15-49 y RECH11 = en personas mayores, [V] diccionarios 2010-2013 (2010 p3; 2011 p3; 2012-2013 p1). Regenerar variables, availability, modules, lineage y concordance.
```
- Comentario del humano:

```text

```

### RV-D4 · Documentos idénticos entre años (diccionarios 2022 = 2021) (RV-05)
- Opción: `propuesta` · decidida 2026-12-08T08:32:50.067Z · hash `ba5d00dae259dc0e` · texto `b1c15d0b3eb00194` (page) · ¿vio resultados?: no
- Texto elegido:

```text
sources.yaml marca por año los documentos heredados (campo inherited_by con los años que lo traen sin cambio); el lineage cita el id original con la marca «heredado» y un documento heredado no basta para verified (hace falta además la etiqueta SPSS del año). Q039 al INEI.
```
- Comentario del humano:

```text

```

### RV-D5 · Volver a correr el lineage con los diccionarios de D-5 y con un criterio más estricto para diseño y marco (RV-06)
- Opción: `propuesta` · decidida 2026-12-08T08:33:02.699Z · hash `ba5d00dae259dc0e` · texto `a6aa31414e051076` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Antes de volver a correr: verified de diseño/marco exige diccionario del mismo archivo (o el único diccionario del año en 2009-2013), etiqueta compatible con una expresión de control curada y documento no heredado (RV-D4). Luego se corre en la fase 2, al inicio, con catalog_check ampliado (RV-D6). Hoy 171 de 176 candidatas pasarían solo por nombre.
```
- Comentario del humano:

```text

```

### RV-D6 · Reglas de catalog_check que lean la fuente (RV-08)
- Opción: `propuesta` · decidida 2026-12-08T08:33:10.979Z · hash `ba5d00dae259dc0e` · texto `1634d98920fc61fb` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Sumar a scripts/catalog_check.R: R21 (toda fila verified directa y todo spec: la página citada contiene el número de pregunta, como docs/revision/scripts/rv05_specs.R); R22 (diccionario citado del mismo archivo); R18b (hash del diccionario largo regenerado igual al validado en D-4); R13b (motivo no vacío en toda prioritaria no verificada, incluida violencia); R7 sobre todas las tablas de catalog/. Lo aplica la sesión de correcciones.
```
- Comentario del humano:

```text

```

### RV-D7 · Reescribir el lote 1 antes de enviarlo (RV-10)
- Opción: `propuesta` · decidida 2026-12-08T08:33:20.619Z · hash `ba5d00dae259dc0e` · texto `248de51e6e70b03c` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Antes del envío: pregunta 1 → qué 8 preguntas de salud mental se aplicaron por teléfono, si el cuestionario telefónico está publicado, variable de modo, y QS730 2020 (Q037); pregunta 2 → cifras corregidas (HV005/V005 normalizados salvo 2013; peso 15+ no normalizado desde 2015; Q038); pregunta 5 → partir de que el diccionario etiqueta LONGITUDX/LATITUDY «del conglomerado»; pregunta 6 → quitar «desde qué año CPV 2017» (ya en las fichas) y dejar el ajuste recomendado. F1-6 sigue applied hasta el envío.
```
- Comentario del humano:

```text

```

## Comentario general

```text
(pendiente)
```
