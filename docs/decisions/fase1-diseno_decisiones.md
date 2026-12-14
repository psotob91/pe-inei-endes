# Registro de decisiones fase1-diseno (fijar el diseño del catálogo ENDES (fase 1) antes de construirlo)

> Generado desde `docs/decisions/decisions.json` (fuente de verdad) por `/decisiones`; no editar a mano.
> Buzón del humano: artefacto https://claude.ai/artifact/8PVxGwRbfRCFVARQVGvumg (colección `decisions`); espejo del agente: colección `agent`.
> Opciones (propuesta / alternativa): docs/fase1/diseno-sesionA.md; config/priority_vars_csmc.csv; profiles/priority_vars_csmc_presence.csv. Texto del humano copiado literal.
> Aprobación formal: La puerta se abre cuando escribas en el chat «/aprobar fase1-diseno». Tus respuestas se copian literal al registro; nada se construye antes..

## Ciclo de vida
- Humano: `open` → `decided` → `reopened` (retiró la fila) / `superseded` (reemplazada).
- Agente: `n/a` → `pending` → `ingested` (copiada aquí con hash de la fila) → `applied` (archivos + commit) → `verified` (gate o prueba). `stale`: el humano cambió algo ya aplicado.

## Estado (último sync: 2026-11-12T18:56:55-05:00)
- Pendientes del humano: ninguna
- Decididas sin consumir: ninguna
- Stale: ninguna

## Tracker
| ID | Decisión | Humano | Opción | Agente | Depende de | Bloquea | Aplicada en |
|---|---|---|---|---|---|---|---|
| F1-1 | Años y módulos que entran al catálogo en la fase 1 | decided | propuesta | verified |  | fase1-B | config/fetch_plan.csv, scripts/build_fetch_plan.R, manifests/data.csv @e5a0b7a |
| F1-2 | Formato y carpeta del catálogo | decided | propuesta | verified |  | fase1-B | catalog/README.md, scripts/catalog_lib.R, scripts/catalog_variables.R, scripts/catalog_modules.R, scripts/catalog_surveys.R, catalog/surveys_facts.yaml, scripts/catalog_check.R @e5a0b7a |
| F1-3 | Alcance de availability: ¿todas las variables o solo las prioritarias? | decided | propuesta | verified | F1-1 | fase1-B | scripts/catalog_availability.R, catalog/availability.csv, catalog/levels.csv @e5a0b7a |
| F1-4 | Cómo se construye lineage (variable → pregunta del cuestionario) | decided | propuesta | verified | F1-2 | fase1-B | scripts/catalog_lineage.R, config/lineage_curated.csv, catalog/lineage.csv, catalog/qs708_codes.csv @b0c8c13 |
| F1-5 | Variables e indicadores prioritarios desde el protocolo A de CSMC | decided | propuesta | verified |  | fase1-B | indicators/, config/priority_vars_csmc.csv @b0c8c13 |
| F1-6 | Primer lote de consultas al INEI: contenido y canal | decided | propuesta | applied |  | fase1-B | queries/lotes/lote-01.md @b0c8c13 |
| F1-7 | Auditoría del código existente: qué se audita y con qué lista | decided | propuesta | verified |  | fase1-B | docs/audit/README.md, docs/audit/p12b_dhs-codeshare.md, docs/audit/p12b_rdhs.md, docs/audit/p12b_endes-paquetes-r.md, docs/audit/p12b_inei-microdatos.md, docs/audit/p12b_survey-srvyr.md @c75612a |
| F1-8 | Inventario interactivo local de bases: dónde y cómo | decided | propuesta | verified | F1-2 | fase1-B | tools/inventario/app.R, tools/inventario/adapter_endes.R, tools/inventario/README.md, manifests/derived.csv @e3db2e2 |
| F1-9 | Plan de sesiones de la fase 1 y modelos | decided | propuesta | verified | F1-1, F1-2, F1-3, F1-4, F1-5, F1-6, F1-7, F1-8 | fase1-B | ESTADO.md, docs/prompts/fase1_revision_esceptica.md @31f741a |

## Texto literal de cada decisión

### F1-1 · Años y módulos que entran al catálogo en la fase 1
- Opción: `propuesta` · decidida 2026-11-12T06:44:21.268Z · hash `ba5d00dae259dc0e` · texto `78b0f4e6b280160b` (page) · ¿vio resultados?: no
- Texto elegido:

```text
2009-2024 con todos los módulos ya descargados, más el módulo de violencia (REC84DV y su equivalente) de 2014-2024 por el exploratorio de CSMC, bajado con scripts/fetch.R desde el portal. 2025 entra cuando el INEI lo publique completo; 1996-2008 queda para después de la fase 1.
```
- Comentario del humano:

```text

```

### F1-2 · Formato y carpeta del catálogo
- Opción: `propuesta` · decidida 2026-11-12T06:45:10.779Z · hash `ba5d00dae259dc0e` · texto `5f11184e27251046` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Carpeta catalog/ con surveys.yaml, surveys_facts.yaml, modules.csv, variables.csv, availability.csv, lineage.csv y concordance.csv (estructura del §2 de docs/fase1/diseno-sesionA.md). CSV UTF-8 versionado; si una tabla pasa de 5 MB se parte por archivo canónico. Un parquet local opcional, fuera de git, para consultas rápidas. profiles/ queda como salida de la fase 0 y se retira cuando catalog/ lo reemplace.
```
- Comentario del humano:

```text

```

### F1-3 · Alcance de availability: ¿todas las variables o solo las prioritarias?
- Opción: `propuesta` · decidida 2026-11-12T06:45:31.147Z · hash `ba5d00dae259dc0e` · texto `aa527453c2181ca3` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Todas las variables de todos los archivos catalogados: n, % perdido de sistema y de usuario, n de valores distintos y las marcas all-missing y constant. Niveles (valor, etiqueta, n) solo para variables con 30 valores o menos y celdas < 10 ocultas, como en la fase 0. Texto libre: solo n y % perdido.
```
- Comentario del humano:

```text

```

### F1-4 · Cómo se construye lineage (variable → pregunta del cuestionario)
- Opción: `propuesta` · decidida 2026-11-12T06:45:42.172Z · hash `ba5d00dae259dc0e` · texto `1a640dd728ed5ce8` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Semiautomático: un script propone el candidato (QSnnn → pregunta nnn; nombre Recode → manual DHS-VI; búsqueda de la etiqueta en el texto del cuestionario del año) con estado candidate. Solo las variables prioritarias (config/priority_vars_*.csv) se revisan con página y pasan a verified (sesión C). Lo demás queda candidate o unknown, visible como tal.
```
- Comentario del humano:

```text

```

### F1-5 · Variables e indicadores prioritarios desde el protocolo A de CSMC
- Opción: `propuesta` · decidida 2026-11-12T06:44:42.779Z · hash `ba5d00dae259dc0e` · texto `f0f60e1c006a42cd` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Adoptar config/priority_vars_csmc.csv (28 ids) como lista prioritaria de la fase 1, con el seguro marcado covariable-en-disputa (lo decide el estudio, no el catálogo). Llevar a E1 cinco indicadores: tratamiento por depresión 12 m (707); puntaje de 9 ítems y síntomas con corte ≥ 10 y ≥ 15 (ambas definiciones documentadas, sin elegir); brecha de tratamiento; tratamiento en MINSA (mapa de códigos de 708 por año); tratamiento por alcohol (730).
```
- Comentario del humano:

```text

```

### F1-6 · Primer lote de consultas al INEI: contenido y canal
- Opción: `propuesta` · decidida 2026-11-12T06:45:54.732Z · hash `ba5d00dae259dc0e` · texto `65ce1cc9144aeaca` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Lote 1 con 7 preguntas: (1) modo de entrevista 2020-2021 (Q016 + nueva Q034); (2) pesos: normalizados o de expansión, calibración y nombres por año (Q014, Q020 + nueva Q035); (3) nombre y corte del PHQ-9 (Q017); (4) distrito 120699 (Q033); (5) anonimización y coordenadas (Q012); (6) comparabilidad entre marcos (Q007); (7) licencias (Q001, Q003, Q004). El agente redacta en la sesión C; Percy envía por la mesa de partes virtual del INEI y usa la Ley 27806 solo para documentos existentes. Cargo y respuesta van a la bóveda.
```
- Comentario del humano:

```text

```

### F1-7 · Auditoría del código existente: qué se audita y con qué lista
- Opción: `propuesta` · decidida 2026-11-12T06:46:14.140Z · hash `ba5d00dae259dc0e` · texto `e04a2cc5924f2416` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Auditar por lectura, con subagentes Sonnet 5.5 de solo lectura: DHS Code Share (indicadores en R y Stata), rdhs, paquetes ENDES de CRAN o GitHub que existan, inei-microdatos (Python: se lee, no se adopta antes de la fase 4), y survey/srvyr. Ampliar la P12b con ítems de código (licencia, mantenimiento, red, escritura en disco, pruebas, variables que asume) y proponer esa ampliación al arnés como pieza común. Una ficha por pieza en docs/audit/ con veredicto usar, adaptar o descartar.
```
- Comentario del humano:

```text

```

### F1-8 · Inventario interactivo local de bases: dónde y cómo
- Opción: `propuesta` · decidida 2026-11-12T06:46:50.371Z · hash `ba5d00dae259dc0e` · texto `4e9b9437f0120b8d` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Shiny local en R en tools/inventario/ (no se publica), que lee solo los manifiestos y catalog/, con una capa de adaptador para promoverlo luego a hrsh-core. Vista año × módulo, panel de detalle (ruta, codebook, cuestionario, enlace oficial, cita, licencia, sha256), árbol crudo → intermedio (manifests/derived.csv) y botón «abrir carpeta». Se construye en la sesión D, después del catálogo.
```
- Comentario del humano:

```text

```

### F1-9 · Plan de sesiones de la fase 1 y modelos
- Opción: `propuesta` · decidida 2026-11-12T06:47:07.364Z · hash `ba5d00dae259dc0e` · texto `1d2af34f569c0067` (page) · ¿vio resultados?: no
- Texto elegido:

```text
B: scripts del catálogo y, si F1-1, descarga de violencia (Sonnet 5.5 · high). C: lineage de las prioritarias con página, spec.yaml E1, borrador del lote 1 y concordance (Opus 5.5 · high). D: auditoría con subagentes Sonnet, inventario Shiny, revisión escéptica en sesión limpia y cierre de la fase (Opus 5.5 · medium; revisor Opus 5.5 · high).
```
- Comentario del humano:

```text

```

## Comentario general

```text
(pendiente)
```
