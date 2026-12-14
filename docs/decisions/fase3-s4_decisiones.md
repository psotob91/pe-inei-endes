# Registro de decisiones fase3-s4 (decidir si las tres primeras pautas de endes-methods (G-001 a G-003) pasan de provisional a approved (S4 de la fase 3, F3A-10))

> Generado desde `docs/decisions/decisions.json` (fuente de verdad) por `/decisiones`; no editar a mano.
> Buzón del humano: artefacto https://claude.ai/artifact/LUUQdmXEHtdGDxKUfavTVd (colección `decisions`); espejo del agente: colección `agent`.
> Opciones (propuesta / alternativa): sesión S4 de la fase 3, 2026-12-14 (guidance/G-001..G-003; prompt docs/prompts/fase3_sesion4_methods.md). Texto del humano copiado literal.
> Aprobación formal: Decide cada fila. S4 no abre ni cierra puertas de fase: solo propone estas tres decisiones..

## Ciclo de vida
- Humano: `open` → `decided` → `reopened` (retiró la fila) / `superseded` (reemplazada).
- Agente: `n/a` → `pending` → `ingested` (copiada aquí con hash de la fila) → `applied` (archivos + commit) → `verified` (gate o prueba). `stale`: el humano cambió algo ya aplicado.

## Estado (último sync: 2026-12-14T01:53:47-05:00)
- Pendientes del humano: ninguna
- Decididas sin consumir: ninguna
- Stale: ninguna

## Tracker
| ID | Decisión | Humano | Opción | Agente | Depende de | Bloquea | Aplicada en |
|---|---|---|---|---|---|---|---|
| S4-1 | G-001: unir años de la ENDES (pesos, estrato y conglomerado año-V001) | decided | propuesta | verified |  |  | guidance/G-001-*.md @0c0c662 |
| S4-2 | G-002: estratos con una sola UPM y UPM únicas en dominios | decided | propuesta | verified |  |  | guidance/G-002-*.md @0c0c662 |
| S4-3 | G-003: el índice de riqueza (HV270, HV271) no se compara entre años | decided | propuesta | verified |  |  | guidance/G-003-*.md @0c0c662 |

## Texto literal de cada decisión

### S4-1 · G-001: unir años de la ENDES (pesos, estrato y conglomerado año-V001)
- Opción: `propuesta` · decidida 2026-12-14T06:47:07.622Z · hash `ba5d00dae259dc0e` · texto `23fcd77be33a4bf9` (page) · ¿vio resultados?: sí
- Texto elegido:

```text
Aprobar G-001 v0.1.0 tal como está: para replicar al INEI, pool_weights = "inei" (pesos tal cual; el EE publicado con años unidos no se reproduce aún, Q053); para modelos propios, pool_weights = "dhs" (desnormalizar por año con población objetivo y casos completados, DHSM4 §1.13.7 p38-39) declarando el estimando; siempre UPM = año-V001 y estrato = año × estrato; V001 sin año solo como sensibilidad. Es tu texto de F2D-9 hecho operativo.
```
- Comentario del humano:

```text

```

### S4-2 · G-002: estratos con una sola UPM y UPM únicas en dominios
- Opción: `propuesta` · decidida 2026-12-14T06:47:12.877Z · hash `ba5d00dae259dc0e` · texto `d53db64c439c4dd6` (page) · ¿vio resultados?: sí
- Texto elegido:

```text
Aprobar G-002 v0.1.0 tal como está: análisis propios con F2D-1 (adjust + adjust.domain.lonely = TRUE, sin cambio); para replicar con Stata u otro software, correr también adjust.domain.lonely = FALSE (coincide con Stata singleunit(centered) a 1e-15, S3) y decirlo; reportar CV y marcar dominios con muchos estratos de una UPM; pasar a certainty en 2021-2024 solo si el INEI responde Q046 que son de inclusión forzosa.
```
- Comentario del humano:

```text

```

### S4-3 · G-003: el índice de riqueza (HV270, HV271) no se compara entre años
- Opción: `propuesta` · decidida 2026-12-14T06:47:20.293Z · hash `ba5d00dae259dc0e` · texto `9c97a0ff9e90f0eb` (page) · ¿vio resultados?: sí
- Texto elegido:

```text
Aprobar G-003 v0.1.0 tal como está: usar HV270 como posición relativa dentro de cada año (los quintiles se recalculan cada año: ≈ 20 % de personas por quintil, derived); no comparar niveles de HV270 ni HV271 entre años ni modelar HV271 en datos unidos sin reescalar; para riqueza comparable, índice propio armonizado o Comparative Wealth Index como análisis del estudio; tendencias de desigualdad con medidas relativas por año.
```
- Comentario del humano:

```text

```

## Comentario general

```text
(pendiente)
```
