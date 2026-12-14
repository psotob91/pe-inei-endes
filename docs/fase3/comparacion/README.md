# Comparación R contra Stata (fase 3, S3)

Sesión S3, 2026-12-14 (Sonnet 5.5). Marcas: **derived** sale de un script; **[C: motivo]** sin verificar; **[P]** propuesta.
Script: `scripts/fase3_comparar_stata.R` (modos `default` y `nodomain`); salidas `comparacion_<modo>.csv` (una fila por cifra, solo agregados
nacionales) y `resumen_<modo>.csv`. Entradas: `stata/out/<id>.csv` (S2, cadena independiente) y el paquete `peineiendes` v0.2.2.
Criterio fijado en el plan antes de comparar: estimación puntual |Δ| ≤ 1e-8 y EE |Δ| ≤ 1e-8 bajo el mismo método.

## Mapeo de opciones (derived)
CSMC: `code8 = no_tratado/excluir` ↔ `"no"/"exclude"`; `den` ↔ `denominator`; `rule` ↔ `rule`. Tasas: `jk1` con `b3_missing = "exclude"`; años unidos con
`pool_weights = "inei"`; conglomerado de años unidos = **año-V001** en R (`endes_design`, `.psu = paste(año, V001)`) = variante principal de Stata (`cluster=year_V001`).
La variante de Stata `cluster=V001` (sin año) queda como sensibilidad: R y Stata no difieren en la elección, así que no hay decisión nueva.

## Resultado
| Indicador | Filas | Puntual ≤ 1e-8 | EE ≤ 1e-8, R de F2D-1 | EE ≤ 1e-8, `adjust.domain.lonely = FALSE` |
|---|---|---|---|---|
| csmc-tratamiento-depresion-12m | 20 | 20 | 18 | 20 |
| csmc-brecha-tratamiento | 80 | 80 | 24 | 80 |
| csmc-tratamiento-alcohol | 40 | 40 | 40 | 40 |
| csmc-tratamiento-minsa | 60 | 60 | 36 | 60 |
| csmc-sintomas-depresivos-9items | 40 | 40 | 36 | 40 |
| tgf | 31 | 31 | 6 (31 con réplicas en float32, ≤ 2e-8 rel.) | no aplica |
| mortalidad-infantil | 186 | 186 | 13 (186 con réplicas en float32, ≤ 5e-8 rel.) | no aplica |

Las estimaciones puntuales coinciden a precisión de máquina (≤ 1e-13) en las 457 cifras. El EE depende de dos hechos de software.

## Hechos de software (derived; no son error de método)
1. **UPM únicas en el dominio (CSMC).** Con la opción de F2D-1 (`survey.lonely.psu = "adjust"` y `survey.adjust.domain.lonely = TRUE`), R ajusta los estratos
   que quedan con una sola UPM *dentro del dominio*; Stata (`svy, subpop()` con `singleunit(centered)`) calcula sobre el diseño completo y no ajusta el dominio. Con
   `survey.adjust.domain.lonely = FALSE` R coincide con Stata a 1e-15 en las 240 filas (modo `nodomain`), tanto en 2014-2020 (sin estratos con una UPM) como en 2021-2024 (17 estratos
   con una UPM): `adjust` de `survey` equivale a `centered` de Stata para el diseño completo [derived]. Las diferencias del R de F2D-1 son mayores en dominios pequeños
   (brecha con puntaje ≥ 15: hasta 7e-5, 0,5 % del EE). Los gl de la t también difieren (R: UPM con datos en el dominio; Stata: diseño completo). F2D-1 se mantiene; no se sembró decisión.
2. **Réplicas del jackknife en float (Stata).** `svy jackknife` de Stata deja las réplicas en precisión simple. Al redondear a float32 las réplicas de R, el EE de TGF 2013 sale
   0,0491783566 frente a 0,0491783575 de Stata (en doble precisión: 0,0491782315); con ese redondeo las 217 cifras de tasas coinciden en ≤ 5e-8 relativo
   (`scripts/fase3_diag_float_stata.R`, `d_se_f32_rel` en el CSV). El criterio literal de 1e-8 absoluto no se cumple en EE de tasas y se anota así.

## Hallazgo de código corregido (v0.2.2)
`endes_ind_csmc_tratamiento_minsa(code8 = "exclude")` dejaba en el denominador a quien respondió 8 y no iba al MINSA (`NA & FALSE = FALSE`): diferencia hasta 2e-5 frente a Stata
en las 20 celdas `all-15plus × excluir`. El spec pide excluirlos; se corrigió (CHANGELOG, prueba nueva) y la comparación de arriba ya usa el código corregido.
También S1-2 (`rbindlist(use.names = TRUE)`): prueba nueva que falla sin el parche; las réplicas de S1 se re-corrieron: el veredicto no cambia (51 de 75 coinciden); solo mortalidad neonatal 2014-2015 pasó de 10,25 a 9,89 por mil (ambas coinciden con el 10 publicado).

## Lecturas propias de Stata [P] (stata/README.md) frente a R
- Puntaje con 9 ítems completos; salto de 703 en la brecha (sin síntomas); `QS730` ausente con `QS206 = 2` cuenta como no tratado: **R y Stata coinciden** (puntual ≤ 1e-14 en síntomas, brecha y alcohol).
- Lugar vacío en MINSA y «Y» (no sabe): coinciden (≤ 2e-15 con `code8 = no_tratado` y `den = tratados`); la única diferencia fue el defecto de `code8` de arriba.
- `QS702` en `inei`: coincide.
Ninguna lectura [P] difiere de R, así que no se propone regla nueva.

## Sensibilidad: conglomerado de años unidos
Stata con `cluster=V001` frente a R (año-V001): TGF hasta 0,003 de EE (mediana 5 % relativa en pares); mortalidad hasta 0,066 (mediana 0,5 %). El spec no fija el conglomerado; la
documentación no dice que un código repetido entre años sea la misma UPM (hecho de S2: V001 se repite, 6500 conglomerados por año frente a 4335 códigos en 2023-2024).
