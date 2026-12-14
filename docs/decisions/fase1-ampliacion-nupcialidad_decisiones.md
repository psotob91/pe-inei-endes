# Registro de decisiones fase1-ampliacion-nupcialidad (ampliar el plan de descarga con el módulo de nupcialidad (RE516171) 2016-2022)

> Generado desde `docs/decisions/decisions.json` (fuente de verdad) por `/decisiones`; no editar a mano.
> Buzón del humano: artefacto https://claude.ai/artifact/93ezgbAJ938usADDQ5BL7n (colección `decisions`); espejo del agente: colección `agent`.
> Opciones (propuesta / alternativa): config/portal_modules.csv; docs/decisions/decisions.json F1-1. Texto del humano copiado literal.
> Aprobación formal: Decide la fila; no hay puerta que aprobar: al decidir 'propuesta' se descargan los 7 zips con scripts/fetch.R..

## Ciclo de vida
- Humano: `open` → `decided` → `reopened` (retiró la fila) / `superseded` (reemplazada).
- Agente: `n/a` → `pending` → `ingested` (copiada aquí con hash de la fila) → `applied` (archivos + commit) → `verified` (gate o prueba). `stale`: el humano cambió algo ya aplicado.

## Estado (último sync: 2026-11-30T21:18:12-05:00)
- Pendientes del humano: ninguna
- Decididas sin consumir: ninguna
- Stale: ninguna

## Tracker
| ID | Decisión | Humano | Opción | Agente | Depende de | Bloquea | Aplicada en |
|---|---|---|---|---|---|---|---|
| F1-10 | Descargar el módulo de nupcialidad (RE516171) 2016-2022 a la bóveda central | decided | propuesta | verified | F1-1 |  | config/fetch_plan.csv, manifests/data.csv, scripts/build_fetch_plan.R @8de7c0e |

## Texto literal de cada decisión

### F1-10 · Descargar el módulo de nupcialidad (RE516171) 2016-2022 a la bóveda central
- Opción: `propuesta` · decidida 2026-11-30T17:07:07.032Z · hash `ba5d00dae259dc0e` · texto `68043060ad5e20f3` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Añadir 7 filas a build_fetch_plan.R (módulo 'nupcialidad', portal 71 hasta 2019 y 1635 desde 2020, estudio 'compartido-bóveda') y bajar 548-Modulo71, 605-Modulo71, 638-Modulo71, 691-Modulo71, 739-Modulo1635, 760-Modulo1635 y 786-Modulo1635 con scripts/fetch.R, con pausas entre pedidos. Se verifica el contenido sin extraer y se compara el sha256 con las copias de sis-mortalidad-infantil (solo lectura). Solo se descarga y se registra: no entra al catálogo (variables, lineage) en esta fase.
```
- Comentario del humano:

```text

```

## Comentario general

```text
(pendiente)
```
