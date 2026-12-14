# Registro de decisiones lote1-evidencia (decidir cómo usar la evidencia nueva del lote 1 (PHQ-9, diseño con muestreo equilibrado, coordenadas) y cómo se envía el lote)

> Generado desde `docs/decisions/decisions.json` (fuente de verdad) por `/decisiones`; no editar a mano.
> Buzón del humano: artefacto https://claude.ai/artifact/Vq5216yek9D8hzoscLdLw5 (colección `decisions`); espejo del agente: colección `agent`.
> Opciones (propuesta / alternativa): knowledge/facts/diseno-muestral-cubo.md; knowledge/facts/cuestionario-salud-phq9.md; knowledge/facts/geografia.md; queries/lotes/lote-01.md. Texto del humano copiado literal.
> Aprobación formal: Decide cada fila; no abre ninguna puerta..

## Ciclo de vida
- Humano: `open` → `decided` → `reopened` (retiró la fila) / `superseded` (reemplazada).
- Agente: `n/a` → `pending` → `ingested` (copiada aquí con hash de la fila) → `applied` (archivos + commit) → `verified` (gate o prueba). `stale`: el humano cambió algo ya aplicado.

## Estado (último sync: 2026-12-08T10:08:36-05:00)
- Pendientes del humano: ninguna
- Decididas sin consumir: ninguna
- Stale: ninguna

## Tracker
| ID | Decisión | Humano | Opción | Agente | Depende de | Bloquea | Aplicada en |
|---|---|---|---|---|---|---|---|
| L1-1 | PHQ-9: regla principal del indicador de síntomas depresivos en el catálogo | decided | propuesta | verified |  |  | indicators/csmc-sintomas-depresivos-9items/spec.yaml, knowledge/facts/cuestionario-salud-phq9.md @f8951f4 |
| L1-2 | Estrato y pesos de la ENDES desde 2015 (muestreo equilibrado) | decided | propuesta | verified |  |  | indicators/csmc-brecha-tratamiento/spec.yaml, indicators/csmc-sintomas-depresivos-9items/spec.yaml, indicators/csmc-tratamiento-alcohol/spec.yaml, indicators/csmc-tratamiento-depresion-12m/spec.yaml, indicators/csmc-tratamiento-minsa/spec.yaml, catalog/README.md, knowledge/facts/diseno-muestral-cubo.md, knowledge/facts/diseno-y-pesos.md @f8951f4 |
| L1-3 | Uso de las coordenadas LONGITUDX/LATITUDY | decided | propuesta | verified |  |  | knowledge/facts/geografia.md, catalog/README.md @f8951f4 |
| L1-4 | Baremos del PHQ-9: cómo juntar años | decided | propuesta | verified |  |  | docs/revision/scripts/rv16_lote1_evidencia.R, docs/revision/rv18_phq9_baremos_por_anio.csv, knowledge/facts/cuestionario-salud-phq9.md @f8951f4 |
| L1-5 | Envío del lote 1 en dos piezas | decided | propuesta | applied |  |  | queries/lotes/envio/lote-01_pieza-A.txt, queries/lotes/envio/lote-01_pieza-B.txt @0ce9a1b |

## Texto literal de cada decisión

### L1-1 · PHQ-9: regla principal del indicador de síntomas depresivos en el catálogo
- Opción: `propuesta` · decidida 2026-12-08T15:01:17.520Z · hash `ba5d00dae259dc0e` · texto `ad4f659bcf5af08c` (page) · ¿vio resultados?: sí
- Texto elegido:

```text
Indicador principal: PHQ-9 >= 10 (síntomas depresivos moderados o más; Levis 2019). Sensibilidad: >= 15. Además se publica la regla que reproduce la cifra del INEI (algoritmo diagnóstico PHQ-9 + dificultad en 702) solo como comparación con la serie oficial, rotulada como inferida.
```
- Comentario del humano:

```text

```

### L1-2 · Estrato y pesos de la ENDES desde 2015 (muestreo equilibrado)
- Opción: `propuesta` · decidida 2026-12-08T15:02:11.023Z · hash `ba5d00dae259dc0e` · texto `9095948f78094abd` (page) · ¿vio resultados?: sí
- Texto elegido:

```text
En todo el catálogo y en los spec: estrato = departamento x HV022 (igual al HV022 original salvo en 2015-2017, donde HV022 solo trae el área); conglomerado = HV001 o QHCLUSTER; pesos siempre (también en descripciones), y varianza por linealización de Taylor, anotando que es conservadora con muestreo equilibrado.
```
- Comentario del humano:

```text

```

### L1-3 · Uso de las coordenadas LONGITUDX/LATITUDY
- Opción: `propuesta` · decidida 2026-12-08T15:02:30.823Z · hash `ba5d00dae259dc0e` · texto `5e9d0a05f1c12754` (page) · ¿vio resultados?: sí
- Texto elegido:

```text
Tratarlas como coordenadas de centro poblado publicadas por el INEI, de precisión incierta (posible error o desplazamiento de varios km, sin documento). El distrito se asigna siempre por código (UBIGEO o HV024+SHPROVIN+SHDISTRI), nunca por coordenadas; los usos finos (distancia, ráster) llevan análisis de sensibilidad con buffers de 2 km urbano y 5-10 km rural (guía DHS SAR 8). Nunca se publican.
```
- Comentario del humano:

```text

```

### L1-4 · Baremos del PHQ-9: cómo juntar años
- Opción: `propuesta` · decidida 2026-12-08T15:01:42.351Z · hash `ba5d00dae259dc0e` · texto `89dbf965e6451458` (page) · ¿vio resultados?: sí
- Texto elegido:

```text
Baremos (percentiles por sexo y edad) con 2014-2024 juntos y el peso 15+ renormalizado a media 1 dentro de cada año (cada año pesa según su n entrevistado), más una tabla por año.
```
- Comentario del humano:

```text

```

### L1-5 · Envío del lote 1 en dos piezas
- Opción: `propuesta` · decidida 2026-12-08T15:02:54.207Z · hash `ba5d00dae259dc0e` · texto `3a8ca46fbf4d7b66` (page) · ¿vio resultados?: sí
- Texto elegido:

```text
Enviar el lote 1 como está en queries/lotes/lote-01.md: pieza A por el formulario de acceso a la información (4 documentos existentes) y pieza B por la mesa de partes virtual (7 preguntas). Lo envía Percy.
```
- Comentario del humano:

```text

```

## Comentario general

```text
(pendiente)
```
