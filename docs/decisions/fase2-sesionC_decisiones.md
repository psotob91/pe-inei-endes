# Decisiones de la sesión C de la fase 2 (consultadas en el chat con botones, 2026-12-13)

Respuestas de Percy copiadas tal cual. Contexto: al implementar la tasa de mortalidad y los indicadores con denominador abierto se
necesitaron dos reglas que no estaban en el tracker. Nada de esto reemplaza una decisión del tracker: las precisa.

## SC-1 · Mortalidad, periodo que termina en la entrevista (0-4 años): cohorte C
- Propuesta: texto de la guía DHS-8 p349 [V]: las muertes de la cohorte C cuentan completas en el numerador; el denominador de C
  sigue en 1/2 (igual en las cuatro ediciones leídas).
- Alternativa: variante del código Stata del DHS (el niño de C que muere cuenta además como expuesto entero); viene de código sin licencia
  leído como especificación (derived externo, no re-ejecutado aquí).
- Respuesta: «Texto de la guía DHS (Recomendada)».
- Aplicado en `endes_ind_mortalidad()` (`r/R/ind_mortalidad.R`, función `.mort_children`) y en `indicators/mortalidad-infantil/spec.yaml` (`last_period_rule`).

## SC-2 · Perdidos del desenlace (código 9 «perdido de usuario» desde 2015, o NA dentro del universo)
- Propuesta: excluirlos del denominador e informarlos en la columna `n_missing` de la salida (caso completo en el desenlace).
- Alternativa: contarlos como «no» (sesga hacia abajo si algunos perdidos sí se trataron).
- Respuesta: «Excluir e informar n_missing (Recomendada)».
- Aplicado en los cinco indicadores de CSMC (`.ind_estimate`, `r/R/ind_common.R`) y en los bloques `universe.missing` de los `spec.yaml`.
  El código 8 («no sabe») sigue siendo argumento del estudio (`code8`, sin defecto).

## Aclaraciones de diseño (no son decisiones nuevas)
- Las opciones que los `spec.yaml` E1 dejaban «para el estudio» (`code8`, `denominator`, `rule`) son argumentos **sin defecto**: la función se
  detiene y las pide. Así el código no decide por el estudio.
- `pool_weights` queda en `"none"` por defecto en las tasas (un resultado por año; no une años); `"inei"` y `"dhs"` unen (F2D-9, SB-4).
- Poblaciones objetivo por año (F2D-9): no están en las fichas técnicas ni en los 219 textos de la bóveda; consultas Q047 y Q048 (lote 2).
