# Registro de decisiones fase2-validaciones (elegir la herramienta de validación de microdatos para la fase 2)

> Generado desde `docs/decisions/decisions.json` (fuente de verdad) por `/decisiones`; no editar a mano.
> Buzón del humano: artefacto https://claude.ai/artifact/Wk5MxLpUAEnLAUW76iU2PD (colección `decisions`); espejo del agente: colección `agent`.
> Opciones (propuesta / alternativa): chat 2026-12-08 (pregunta de Percy sobre pointblank); docs/audit/README.md (P12b). Texto del humano copiado literal.
> Aprobación formal: Decide la fila; no es la puerta de la fase 2 (esa se aprueba en el chat)..

## Ciclo de vida
- Humano: `open` → `decided` → `reopened` (retiró la fila) / `superseded` (reemplazada).
- Agente: `n/a` → `pending` → `ingested` (copiada aquí con hash de la fila) → `applied` (archivos + commit) → `verified` (gate o prueba). `stale`: el humano cambió algo ya aplicado.

## Estado (último sync: 2026-12-08T02:58:25-05:00)
- Pendientes del humano: ninguna
- Decididas sin consumir: ninguna
- Stale: ninguna

## Tracker
| ID | Decisión | Humano | Opción | Agente | Depende de | Bloquea | Aplicada en |
|---|---|---|---|---|---|---|---|
| F2-1 | Herramienta de validación de microdatos en la fase 2: pointblank | decided | propuesta | verified |  |  | docs/audit/p12b_pointblank.md, scripts/f2_1_prueba_pointblank.R, docs/audit/p12b_pointblank_prueba.csv @dc5bf6e |

## Texto literal de cada decisión

### F2-1 · Herramienta de validación de microdatos en la fase 2: pointblank
- Opción: `propuesta` · decidida 2026-12-08T07:58:08.621Z · hash `ba5d00dae259dc0e` · texto `57e01d26a4df8fe5` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Usar pointblank en la fase 2: reglas en YAML junto al spec.yaml de cada indicador, con umbrales warn/fail y la página del cuestionario citada en cada regla; dudas a queries.yaml. Antes de adoptarlo, auditoría P12b de pointblank y prueba de compatibilidad con data.table. Tablero público solo en la fase 3, integrado al de cobertura y después de resolver Q011. catalog_check.R no cambia.
```
- Comentario del humano:

```text

```

## Comentario general

```text
(pendiente)
```
