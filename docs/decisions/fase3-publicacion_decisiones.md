# Registro de decisiones fase3-publicacion (decidir cómo se publica la primera versión pública (v0.3.0): instantánea, qué queda fuera, licencias por carpeta, evals, sitio y DOI (S6 de la fase 3, F3A-12 y F3A-13))

> Generado desde `docs/decisions/decisions.json` (fuente de verdad) por `/decisiones`; no editar a mano.
> Buzón del humano: artefacto https://claude.ai/artifact/RCQTUqFQLv37XdyLkVdNvr (colección `decisions`); espejo del agente: colección `agent`.
> Opciones (propuesta / alternativa): sesión S6 de la fase 3, 2026-12-14 (docs/fase3/publicacion/revision_legal.md; prompt docs/prompts/fase3_sesion6_publicacion.md). Texto del humano copiado literal.
> Aprobación formal: Decide cada fila en la página. Nada se publica hasta que escribas en el chat «/aprobar fase3-publicacion»..

## Ciclo de vida
- Humano: `open` → `decided` → `reopened` (retiró la fila) / `superseded` (reemplazada).
- Agente: `n/a` → `pending` → `ingested` (copiada aquí con hash de la fila) → `applied` (archivos + commit) → `verified` (gate o prueba). `stale`: el humano cambió algo ya aplicado.

## Estado (último sync: 2026-12-14T09:20:43-05:00)
- Pendientes del humano: ninguna
- Decididas sin consumir: ninguna
- Stale: ninguna
- Aprobación: aprobada en el chat 2026-12-14T09:26:28-05:00 («/aprobar fase3-publicacion»)

## Tracker
| ID | Decisión | Humano | Opción | Agente | Depende de | Bloquea | Aplicada en |
|---|---|---|---|---|---|---|---|
| PUB-1 | Repo público desde una instantánea de v0.3.0 | decided | propuesta | verified |  |  | scripts/fase3_instantanea.R, config/instantanea_excluir.txt @8732dd3 |
| PUB-2 | Perfiles de ubigeo con conteos por distrito fuera de la instantánea | decided | otra | verified |  |  | LEGAL.md, docs/fase3/publicacion/revision_legal.md @f6b2858 |
| PUB-3 | Borradores de cartas al INEI fuera de la instantánea | decided | propuesta | verified |  |  | config/instantanea_excluir.txt @f6b2858 |
| PUB-4 | LICENSES.md: asignar las carpetas que faltan sin cambiar licencias | decided | propuesta | verified |  |  | LICENSES.md @a3ac94a |
| PUB-5 | EMP-9: corregir la skill y el prompt del caso 1 de evals y volver a correr | decided | propuesta | verified |  |  | skills/endes-methods/SKILL.md, evals/endes-methods-1-unir-anios/prompt.md, evals/endes-methods-2-upm-stata/prompt.md, evals/endes-methods-3-riqueza/prompt.md @fc98650 |
| PUB-6 | Sitio en GitHub Pages desde learn/ | decided | propuesta | verified |  |  | .github/workflows/pages.yml, learn/pautas.qmd @abaade1 |
| PUB-7 | Versión v0.3.0 y DOI de Zenodo | decided | propuesta | verified |  |  | CITATION.cff, README.md, r/DESCRIPTION, .claude-plugin/plugin.json @fd0623d |

## Texto literal de cada decisión

### PUB-1 · Repo público desde una instantánea de v0.3.0
- Opción: `propuesta` · decidida 2026-12-14T14:10:25.051Z · hash `ba5d00dae259dc0e` · texto `8883fe8fdb32feda` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Renombrar el repo privado actual a psotob91/pe-inei-endes-archivo (privado, con toda la historia) y crear un repo público nuevo psotob91/pe-inei-endes con un solo commit raíz igual al árbol de la etiqueta v0.3.0. El README dice que los SHA citados en decisions.json, ESTADO.md y los registros apuntan al archivo privado. El desarrollo sigue en el público.
```
- Comentario del humano:

```text

```

### PUB-2 · Perfiles de ubigeo con conteos por distrito fuera de la instantánea
- Opción: `otra` · decidida 2026-12-14T14:11:13.836Z · hash `cec333d368745d12` · texto `25099bacdf5cafb2` (page) · ¿vio resultados?: no
- Texto elegido:

```text
pero los datos son abiertos en endes, no hay ese problema q tienes , ya es politica compartirlos a nivel indivudla para descarga libre sin logue opor parte de nuetro INEI y su ley del secreto estadistco
```
- Comentario del humano:

```text

```

### PUB-3 · Borradores de cartas al INEI fuera de la instantánea
- Opción: `propuesta` · decidida 2026-12-14T14:11:23.748Z · hash `ba5d00dae259dc0e` · texto `248a1b678ffe8bac` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Excluir queries/lotes/envio/ (cartas sin enviar) de la instantánea pública; queries/lotes/lote-01.md y lote-02.md sí se publican como registro de dudas.
```
- Comentario del humano:

```text

```

### PUB-4 · LICENSES.md: asignar las carpetas que faltan sin cambiar licencias
- Opción: `propuesta` · decidida 2026-12-14T14:11:28.035Z · hash `ba5d00dae259dc0e` · texto `8737a7c513d4b5db` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Sin cambiar ninguna licencia de EMP-7, completar la tabla de LICENSES.md: stata/*.do → MIT (código); stata/out/, learn/ y evals/ → CC BY 4.0 (contenido propio); r/ mantiene su LICENSE MIT. Quitar de LICENSES.md y del README el aviso «privado hasta la fase 3».
```
- Comentario del humano:

```text

```

### PUB-5 · EMP-9: corregir la skill y el prompt del caso 1 de evals y volver a correr
- Opción: `propuesta` · decidida 2026-12-14T14:11:32.851Z · hash `ba5d00dae259dc0e` · texto `c4f56e0696b2d906` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Corregir skills/endes-methods/SKILL.md regla 1 para que toda pauta (approved o provisional) se presente con su estado como pauta del catálogo NO OFICIAL, nunca como regla del INEI ni del DHS; quitar del prompt de los tres casos endes-methods la ruta de Windows (usar «el repositorio actual»). La rúbrica no cambia. Volver a disparar evals.yml; EMP-9 se verifica si pasan los 3 casos con plugin.
```
- Comentario del humano:

```text

```

### PUB-6 · Sitio en GitHub Pages desde learn/
- Opción: `propuesta` · decidida 2026-12-14T14:11:42.411Z · hash `ba5d00dae259dc0e` · texto `8cbe503034d0b07d` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Con el repo público, publicar learn/ en GitHub Pages con un workflow de Actions (quarto render + deploy de Pages, solo en push a main), y resolver los enlaces de pautas.qmd a guidance/ con la URL https://github.com/psotob91/pe-inei-endes/blob/main/guidance/<archivo>.
```
- Comentario del humano:

```text

```

### PUB-7 · Versión v0.3.0 y DOI de Zenodo
- Opción: `propuesta` · decidida 2026-12-14T14:11:46.803Z · hash `ba5d00dae259dc0e` · texto `283e473f308d0832` (page) · ¿vio resultados?: no
- Texto elegido:

```text
v0.3.0 sube a la vez el plugin (.claude-plugin), el paquete R (r/DESCRIPTION 0.2.2 → 0.3.0, sin cambio de API) y CITATION.cff (version, date-released). Orden: etiqueta v0.3.0 en el archivo privado → instantánea → repo público → Percy activa el repo en Zenodo → Percy crea el release v0.3.0 en GitHub (Zenodo archiva al crear el release) → el DOI va a CITATION.cff y al README en un commit posterior.
```
- Comentario del humano:

```text

```

## Comentario general

```text
(pendiente)
```
