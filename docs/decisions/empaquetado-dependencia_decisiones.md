# Registro de decisiones empaquetado-dependencia (decidir cómo se empaqueta pe-inei-endes para que el arnés, el template y los estudios lo instalen como dependencia)

> Generado desde `docs/decisions/decisions.json` (fuente de verdad) por `/decisiones`; no editar a mano.
> Buzón del humano: artefacto https://claude.ai/artifact/PgE8HSfvswZe16GcsVrkzP (colección `decisions`); espejo del agente: colección `agent`.
> Opciones (propuesta / alternativa): docs/empaquetado/diagnostico-2026-12-13.md. Texto del humano copiado literal.
> Aprobación formal: Decide cada fila; no abre ninguna puerta ni la fase 2..

## Ciclo de vida
- Humano: `open` → `decided` → `reopened` (retiró la fila) / `superseded` (reemplazada).
- Agente: `n/a` → `pending` → `ingested` (copiada aquí con hash de la fila) → `applied` (archivos + commit) → `verified` (gate o prueba). `stale`: el humano cambió algo ya aplicado.

## Estado (último sync: 2026-12-13T12:14:33-05:00)
- Pendientes del humano: ninguna
- Decididas sin consumir: ninguna
- Stale: ninguna

## Tracker
| ID | Decisión | Humano | Opción | Agente | Depende de | Bloquea | Aplicada en |
|---|---|---|---|---|---|---|---|
| EMP-1 | Canal de instalación: el repo es su propio marketplace | decided | propuesta | verified |  |  | .claude-plugin/marketplace.json, .claude-plugin/plugin.json @afc5aac |
| EMP-2 | Qué se copia al instalar: el repo entero | decided | propuesta | verified |  |  | .claude-plugin/marketplace.json, skills/endes-reference/SKILL.md @afc5aac |
| EMP-3 | Los hooks guardianes no viajan con el plugin | decided | propuesta | verified |  |  | INTERFAZ.md @117fc7c |
| EMP-4 | Primera versión instalable: solo consulta (v0.1.0) | decided | propuesta | verified |  |  | skills/endes-reference/SKILL.md, evals, docs/evals/2026-12-13-endes-reference.md @afc5aac |
| EMP-5 | Versionado: semver 0.x con tags, CHANGELOG e INTERFAZ.md | decided | propuesta | verified |  |  | .claude-plugin/plugin.json, CHANGELOG.md, INTERFAZ.md @afc5aac |
| EMP-6 | Funciones R como paquete en una subcarpeta del repo | decided | propuesta | verified |  |  | r/DESCRIPTION @aa5828a |
| EMP-7 | Licencias del código, del contenido y del catálogo derivado | decided | propuesta | verified |  |  | LICENSE, LICENSES.md, CITATION.cff, LEGAL.md, README.md @117fc7c |
| EMP-8 | Visibilidad: privado hasta la fase 3, con acceso por colaborador | decided | propuesta | verified |  |  | README.md, LICENSES.md @117fc7c |
| EMP-9 | Pruebas sin microdatos y CI ligera | decided | propuesta | verified |  |  | .github/workflows/r-ci.yml @b78f130 |
| EMP-10 | Cambios del lado del arnés y del template: propuesta al arnés | decided | propuesta | verified |  |  | health-research-study-harness/docs/proposals/pe-inei-endes-como-dependencia.md @fe66209 |

## Texto literal de cada decisión

### EMP-1 · Canal de instalación: el repo es su propio marketplace
- Opción: `propuesta` · decidida 2026-12-13T17:06:08.852Z · hash `ba5d00dae259dc0e` · texto `ac350b54449d91cf` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Añadir .claude-plugin/marketplace.json y .claude-plugin/plugin.json en pe-inei-endes: el repo es a la vez marketplace y plugin (source "./"). Los estudios lo declaran en extraKnownMarketplaces con ref fijo a un tag. Un hub de varios catálogos (pe-inei-catalog-hub) se crea solo cuando exista una segunda encuesta.
```
- Comentario del humano:

```text

```

### EMP-2 · Qué se copia al instalar: el repo entero
- Opción: `propuesta` · decidida 2026-12-13T17:09:00.876Z · hash `ba5d00dae259dc0e` · texto `724b6d630b143fa1` (page) · ¿vio resultados?: no
- Texto elegido:

```text
La raíz del plugin es la raíz del repo: al instalar se copia todo (catalog/ 17 MB, knowledge/, queries/, guidance/, scripts/) a la caché de plugins, y las skills leen el catálogo y las fichas con ${CLAUDE_PLUGIN_ROOT}. Los microdatos siguen fuera, en la bóveda.
```
- Comentario del humano:

```text

```

### EMP-3 · Los hooks guardianes no viajan con el plugin
- Opción: `propuesta` · decidida 2026-12-13T17:09:11.404Z · hash `ba5d00dae259dc0e` · texto `329897cc74ebe7e3` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Los tres hooks (bóveda, secretos, publicación) siguen registrados solo en .claude/settings.json de este repo, para quien trabaja aquí. El plugin no trae hooks/hooks.json. En los estudios, la protección de la bóveda la da hrsh-core (guard_paths y hrsh.config.yaml, que ya lista pe-inei-vault).
```
- Comentario del humano:

```text

```

### EMP-4 · Primera versión instalable: solo consulta (v0.1.0)
- Opción: `propuesta` · decidida 2026-12-13T17:09:21.508Z · hash `ba5d00dae259dc0e` · texto `f42da6fc383984ce` (page) · ¿vio resultados?: no
- Texto elegido:

```text
La primera versión instalable es v0.1.0 «solo consulta»: plugin.json, marketplace.json y la skill endes-reference (variables, años, módulos, diseño y pesos desde catalog/ y knowledge/), con sus evals. Se construye al inicio de la fase 2, después de RV-D5 y F2-1, y antes que las funciones R. endes-code (v0.2.0) y endes-methods (fase 3) vienen después. Percy abre la fase 2 con esta prioridad.
```
- Comentario del humano:

```text

```

### EMP-5 · Versionado: semver 0.x con tags, CHANGELOG e INTERFAZ.md
- Opción: `propuesta` · decidida 2026-12-13T17:09:31.220Z · hash `ba5d00dae259dc0e` · texto `1d77cac009ee2434` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Versión semver en plugin.json (solo ahí, no en marketplace.json), tag git vX.Y.Z por versión, CHANGELOG.md, e INTERFAZ.md que lista lo estable para consumidores (tablas y columnas de catalog/, rutas de knowledge/, nombres de skills, claves de paths.local.yaml). Mientras sea 0.x: quitar o renombrar algo de INTERFAZ.md sube el menor; añadir sube el parche.
```
- Comentario del humano:

```text

```

### EMP-6 · Funciones R como paquete en una subcarpeta del repo
- Opción: `propuesta` · decidida 2026-12-13T17:09:38.708Z · hash `ba5d00dae259dc0e` · texto `b78f64157fcd4062` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Las funciones read/merge/design (fase 2) viven como paquete R en una subcarpeta (r/, con DESCRIPTION, NAMESPACE por roxygen2 y testthat), estilo data.table, instalable con pak o remotes desde GitHub (subdir) y fijable con renv al mismo tag del plugin. La skill endes-code enseña a usarlo. CRAN o r-universe, solo en la fase 4.
```
- Comentario del humano:

```text

```

### EMP-7 · Licencias del código, del contenido y del catálogo derivado
- Opción: `propuesta` · decidida 2026-12-13T17:09:46.732Z · hash `ba5d00dae259dc0e` · texto `8433c5c88a4c811a` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Tres licencias declaradas en LICENSE y en LEGAL.md: código (scripts/, tools/, paquete R, skills) con MIT; contenido propio (knowledge/, guidance/, queries/, docs/) con CC BY 4.0; catálogo derivado (catalog/) con ODbL 1.0 mientras no se resuelva la pregunta del compartir-igual (LEGAL.md, duda 2). Más CITATION.cff. Revisión legal antes de hacerlo público (fase 3).
```
- Comentario del humano:

```text

```

### EMP-8 · Visibilidad: privado hasta la fase 3, con acceso por colaborador
- Opción: `propuesta` · decidida 2026-12-13T17:09:53.572Z · hash `ba5d00dae259dc0e` · texto `2327277325d19219` (page) · ¿vio resultados?: no
- Texto elegido:

```text
El repo sigue privado en GitHub hasta la fase 3 (como dice el plan). Quien instale el plugin necesita acceso de lectura al repo y credenciales git (gh auth setup-git); Percy da acceso por persona. El README pide no redistribuir fuera del equipo mientras sea privado.
```
- Comentario del humano:

```text

```

### EMP-9 · Pruebas sin microdatos y CI ligera
- Opción: `propuesta` · decidida 2026-12-13T17:09:42.484Z · hash `ba5d00dae259dc0e` · texto `8885d75fa2572705` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Separar catalog_check.R en reglas que no leen la bóveda (claves, referencias cruzadas, citas con página, celdas pequeñas) y reglas que sí. Las primeras, más testthat sobre datos sintéticos y los evals de las skills (tres casos por skill, como pide P12b), corren en GitHub Actions en cada push y antes de cada tag. Las que leen la bóveda corren en local antes de cada tag.
```
- Comentario del humano:

```text

```

### EMP-10 · Cambios del lado del arnés y del template: propuesta al arnés
- Opción: `propuesta` · decidida 2026-12-13T17:10:04.908Z · hash `ba5d00dae259dc0e` · texto `1c1f07f258f3f25a` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Escribir una propuesta en health-research-study-harness/docs/proposals/ (no editar el arnés desde aquí) con: clave catalog_endes en template/paths.example.yaml; marketplace y plugin pe-inei-endes en template/.claude/settings.json.jinja cuando data_sources incluya endes; versión ^0.1 en tooling.md.jinja; bootstrap_check.py y startup_check.py que comprueben también las filas de origen externo; registry.yaml de planned a active con origen y licencia al salir v0.1.0. La aplica una sesión del arnés.
```
- Comentario del humano:

```text

```

## Comentario general

```text
(pendiente)
```
