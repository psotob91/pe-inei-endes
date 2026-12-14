# Registro de decisiones fase3-cierre (cerrar la fase 3 (validación y publicación): dónde sigue el desarrollo, qué se traslada sin verificar, licencias en Zenodo y qué viene después)

> Generado desde `docs/decisions/decisions.json` (fuente de verdad) por `/decisiones`; no editar a mano.
> Buzón del humano: artefacto https://claude.ai/artifact/CE4Ke2DqNCKBqDgTfqxEMc (colección `decisions`); espejo del agente: colección `agent`.
> Opciones (propuesta / alternativa): sesión S6b de la fase 3, 2026-12-14 (docs/fase3/cierre_fase3.md; prompt docs/prompts/fase3_sesion6b_publicar.md). Texto del humano copiado literal.
> Aprobación formal: Decide cada fila en la página. La fase 3 se cierra solo cuando escribas en el chat «/aprobar fase3-cierre»..

## Ciclo de vida
- Humano: `open` → `decided` → `reopened` (retiró la fila) / `superseded` (reemplazada).
- Agente: `n/a` → `pending` → `ingested` (copiada aquí con hash de la fila) → `applied` (archivos + commit) → `verified` (gate o prueba). `stale`: el humano cambió algo ya aplicado.

## Estado (último sync: 2026-12-14T09:54:56-05:00)
- Pendientes del humano: ninguna
- Decididas sin consumir: FC3-4
- Stale: ninguna
- Aprobación: aprobada en el chat 2026-12-14T10:11:43-05:00 («/aprobar fase3-cierre»)

## Tracker
| ID | Decisión | Humano | Opción | Agente | Depende de | Bloquea | Aplicada en |
|---|---|---|---|---|---|---|---|
| FC3-1 | La carpeta de trabajo pasa a ser un clon del repo público | decided | propuesta | verified |  |  | .gitignore @fcb1e6f |
| FC3-2 | Lo aplicado sin verificar pasa a la fase 4 o a la etapa continua, sin bloquear el cierre | decided | propuesta | applied |  |  | docs/fase3/comparacion/ @bb9a52a |
| FC3-3 | Las tres licencias en los metadatos de Zenodo desde v0.3.1 | decided | propuesta | applied |  |  | CITATION.cff, CHANGELOG.md @363d67a |
| FC3-4 | Próximas sesiones: mudanza y v0.3.1, después la apertura de la fase 4 | decided | propuesta | ingested |  |  |  |

## Texto literal de cada decisión

### FC3-1 · La carpeta de trabajo pasa a ser un clon del repo público
- Opción: `propuesta` · decidida 2026-12-14T14:54:13.579Z · hash `d81cc5b7b6e77cca` · texto `354306e8919df9e4` (page) · ¿vio resultados?: no
- Texto elegido:

```text
En una sesión corta antes de abrir la fase 4: renombrar la carpeta local actual a C:\unofficial-pe-inei-catalog\pe-inei-endes-archivo (sigue apuntando al privado, con la historia completa y las cartas sin enviar) y mover C:\unofficial-pe-inei-catalog\publico-pe-inei-endes a C:\unofficial-pe-inei-catalog\pe-inei-endes; copiar paths.local.yaml (no versionado) y añadir queries/lotes/envio/ al .gitignore del público. El archivo privado queda congelado salvo para las cartas al INEI.
```
- Comentario del humano:

```text
porfa dame la instruccion para hacer este cambio a esta carpeta.
```

### FC3-2 · Lo aplicado sin verificar pasa a la fase 4 o a la etapa continua, sin bloquear el cierre
- Opción: `propuesta` · decidida 2026-12-14T14:54:24.611Z · hash `ba5d00dae259dc0e` · texto `5be45b6d97e0af87` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Cerrar la fase 3 con tres traslados: (1) réplicas con discrepancia (S1-1, S1-3, S1-4, S1-5, F2D-9, FC-4): fecundidad, mortalidad y síntomas siguen en E2 y los cuatro de CSMC en E3 parcial; pasan a la fase 4 como pendientes de réplica, sin bloquearla. (2) Lotes al INEI (F1-6, L1-5, FC-5, F3A-2): etapa continua; se verifican con los cargos de envío, que haces tú. (3) Stata (F3A-8, F3A-9): se verifican en la sesión de mudanza volviendo a correr scripts/fase3_comparar_stata.R.
```
- Comentario del humano:

```text

```

### FC3-3 · Las tres licencias en los metadatos de Zenodo desde v0.3.1
- Opción: `propuesta` · decidida 2026-12-14T14:54:30.363Z · hash `ba5d00dae259dc0e` · texto `ff9d55b1637d5bf8` (page) · ¿vio resultados?: no
- Texto elegido:

```text
En la próxima versión (v0.3.1): CITATION.cff con license: [MIT, CC-BY-4.0, ODbL-1.0] y una descripción que remita a LICENSES.md. El registro v0.3.0 de Zenodo dice solo «MIT»; si quieres, editas sus metadatos en Zenodo (lo haces tú).
```
- Comentario del humano:

```text

```

### FC3-4 · Próximas sesiones: mudanza y v0.3.1, después la apertura de la fase 4
- Opción: `propuesta` · decidida 2026-12-14T14:54:35.283Z · hash `ba5d00dae259dc0e` · texto `e895899685eaa320` (page) · ¿vio resultados?: no
- Texto elegido:

```text
Sesión 1 (Sonnet 5.5 · medium): mudanza de FC3-1, verificación de F3A-8 y F3A-9, y v0.3.1 con FC3-3 más dos arreglos menores (la descripción de marketplace.json no nombra endes-methods; LICENSES.md aún dice que la revisión legal está pendiente). Sesión 2 (Opus 5.5 · high): apertura de la fase 4 (MCP, Python y paquetes) con su puerta.
```
- Comentario del humano:

```text

```

## Comentario general

```text
(pendiente)
```
