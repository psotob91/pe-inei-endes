---
id: fact-fecundidad-mortalidad-ninez-dhs
title: "Tasas de fecundidad por edad y mortalidad en la niñez: método del programa DHS y cómo se aplica a la ENDES (REC21 + REC0111)"
status: reviewed
kind: fact
topic: indicadores-demograficos
authored: 2026-12-13
authored_by: "opus 5.5 (lote lateral DHS, traspaso desde pe-bd-demography; docs/decisions/lote-dhs-traspaso_decisiones.md); revisado por subagente opus 5.5 high 2026-12-13 (LD-2)"
sources: [dhs-Guide_to_DHS_Statistics_DHS-8, dhs-DHSG1-guide-statistics-dhs7-2020, dhs-Guide_to_DHS_Statistics_DHS-7,
  dhs-DHSG1-guide-statistics-dhs6-2012, dhs-DHSM4-sampling-manual-dhs6, dhs-AISM5-sampling-manual-dhs3-1996,
  inei-2024-InformePrincipal_ENDES_2024_Lib2016, traspaso-pbd-endes-replica_resumen, traspaso-pbd-endes-replica_variantes,
  traspaso-pbd-endes-extracto-codigo-dhs]
---

# Fecundidad por edad y mortalidad en la niñez: método DHS y su aplicación a la ENDES

Leyenda: [V] leído en esa página; [C: motivo] sin verificar; [P] propuesta o lectura nuestra. Página = marcador
`=== PAGINA n ===` del .txt en `<bóveda>/endes/sources/_txt/<id>.txt` (página del visor del PDF, no la impresa; la
impresa va entre paréntesis cuando ayuda). `derived` = sale de un script de este repo (`catalog/availability.csv`,
generado por `scripts/catalog_availability.R`). `derived externo` = sale de scripts del repo privado
`pe-bd-demography` (commit c11a334), con su digest respaldado en la bóveda (`traspaso-pbd-*` en `sources.yaml`); **no
se re-ejecutó en este repo**. Citas literales en inglés: cortas; el resto es paráfrasis.

Origen: traspaso del 2026-11-12 desde `pe-bd-demography`, cuyos extractos de las guías los escribió un subagente. Aquí
cada página se volvió a leer en el `_txt` de la bóveda; donde el extracto y la fuente difieren, manda la fuente (§6).

## 1. Respuesta corta

- El programa DHS calcula la mortalidad en la niñez como **probabilidades de morir** por tabla de vida de cohorte
  sintética, en 8 segmentos de edad y por periodos de 5 años antes de la entrevista, **sin el mes de la entrevista**; y
  la fecundidad por edad con **nacimientos y años-mujer de los 36 meses previos** (meses 1-36), también sin el mes de
  la entrevista. [V: §2 y §3]
- En la ENDES, la historia de nacimientos está en **REC21** (B3, B5, B6, B7) y los datos de la mujer en **REC0111**
  (V005, V008, V011, V001, V021-V023), en los 16 años 2009-2024 con el nombre DHS. [derived]
- Los pesos V005 de la ENDES están normalizados como los del DHS: entre las filas con peso > 0 suman el número de
  esas filas (media 1), salvo 2013 (media 1,007) [derived: `catalog/modules.csv`; Q020]. El manual de muestreo DHS
  dice que así no sirven para unir encuestas y da la fórmula para desnormalizar [V: §4]. Las cifras de los informes
  del INEI que unen dos años se reproducen mejor **sin** desnormalizar; el INEI no documenta su procedimiento
  [derived externo: §5].
- El INEI calcula el error de muestreo de las tasas de fecundidad y mortalidad con jackknife (un conglomerado menos
  por réplica) y da intervalos de ±2 EE, igual que el DHS [V: §4].

## 2. Mortalidad en la niñez (guía DHS-8, cap. 8)

| afirmación | marca | fuente | pág. |
|---|---|---|---|
| Cinco tasas: neonatal (antes de 1 mes), posneonatal (= infantil − neonatal), infantil (antes de 1 año), de la niñez 1-4 años, menores de 5 años. Son probabilidades por 1000 | [V] | dhs-Guide_to_DHS_Statistics_DHS-8 | 347 (8.5) |
| Base: nacidos vivos de las entrevistadas (archivo BR); periodo de 5 o 10 años antes de la encuesta, de `v008-1` a `v008-60` o `v008-120`, excluyendo el mes de la entrevista | [V] literal («excluding the month of interview») | dhs-Guide_to_DHS_Statistics_DHS-8 | 347 (8.5) |
| Numerador neonatal: muertes a 0-30 días, incluidas las declaradas a «cero meses». Denominador: sobrevivientes al inicio del segmento de edad en el periodo | [V] | dhs-Guide_to_DHS_Statistics_DHS-8 | 347 (8.5) |
| Variables: `b3` fecha de nacimiento (CMC), `b5` vivo, `b7` edad al morir en meses (imputada), `v008` fecha de entrevista (CMC), `v005` peso. La lista no incluye `b6` | [V] | dhs-Guide_to_DHS_Statistics_DHS-8 | 347 (8.5) |
| Probabilidades componentes en 8 segmentos de edad cumplida: 0, 1-2, 3-5, 6-11, 12-23, 24-35, 36-47 y 48-59 meses; en forma [a1, a2): [0,1), [1,3), [3,6), [6,12), [12,24), [24,36), [36,48), [48,60) | [V] | dhs-Guide_to_DHS_Statistics_DHS-8 | 348-349 (8.6-8.7) |
| Tres cohortes por segmento y periodo [t1, t2): A nacidos en [t1−a2, t1−a1), B en [t1−a1, t2−a2), C en [t2−a2, t2−a1). B entra entera; A y C, parcialmente, representadas con la mitad de la exposición y la mitad de las muertes | [V] | dhs-Guide_to_DHS_Statistics_DHS-8 | 348 (8.6) |
| Numerador = ½ muertes de A + todas las de B + ½ de C, con muerte en el segmento = `a1 <= b7 < a2`. Denominador = ½ sobrevivientes a la edad a1 de A + todos los de B + ½ de C, con sobreviviente = (`b5 = 1` o `a1 <= b7`) | [V] | dhs-Guide_to_DHS_Statistics_DHS-8 | 349 (8.7) |
| **Excepción**: en el periodo que termina en la fecha de la encuesta, el numerador cuenta **todas** las muertes de C (lo observado de C ya equivale a la mitad de lo que le ocurrirá). El texto solo cambia el numerador; el código Stata del DHS además cuenta como expuesto entero al niño de esa cohorte que muere (variante «código Stata» de pe-bd-demography) | [V] la guía; derived externo el código | dhs-Guide_to_DHS_Statistics_DHS-8; traspaso-pbd-endes-replica_variantes | 349 (8.7) |
| Periodos: 0-4 años t1 = v008−60, t2 = v008; 5-9 t1 = v008−120, t2 = v008−60; 10-14 impreso como t1 = v008−120, t2 = v008−180 (errata, §6) | [V] | dhs-Guide_to_DHS_Statistics_DHS-8 | 349 (8.7) |
| Neonatal = probabilidad del segmento 0 × 1000. Infantil = 1 − Π(1 − q) de 0, 1-2, 3-5, 6-11. Niñez = 1 − Π de 12-23 a 48-59. Menores de 5 = 1 − Π de los 8. Posneonatal = infantil − neonatal | [V] | dhs-Guide_to_DHS_Statistics_DHS-8 | 349-350 (8.7-8.8) |
| Faltantes: fecha de entrevista y supervivencia no pueden faltar; fecha de nacimiento y edad al morir se imputan antes de crear el recode (Croft 1991). Edad al morir: «hot deck» con el niño precedente de igual orden de nacimiento y unidad de reporte | [V] | dhs-Guide_to_DHS_Statistics_DHS-8 | 346 (8.4), 350 (8.8) |
| Periodo de 5 años para cifras nacionales y de 10 años para subgrupos pequeños; el de 10 años suma numeradores y denominadores de los dos quinquenios antes de dividir | [V] | dhs-Guide_to_DHS_Statistics_DHS-8 | 350 (8.8) |
| Apilamiento de la edad al morir a los 12 meses: no se corrige; como la edad va en meses cumplidos, esas muertes cuentan como de la niñez (sesgo negativo en la infantil y positivo en la de 1-4; la guía estima que no llega al 5 %) | [V] | dhs-Guide_to_DHS_Statistics_DHS-8 | 345 (8.3), 350-351 (8.8-8.9) |
| Desde DHS-7 también se usan periodos de 5 años para las tasas por sexo y por área urbana/rural | [V] | dhs-Guide_to_DHS_Statistics_DHS-8 | 351 (8.9) |
| Mortalidad entre paréntesis si algún componente se basa en 250-499 niños expuestos; asterisco con < 250 | [V] | dhs-Guide_to_DHS_Statistics_DHS-8 | 93 (1.69) |
| Mismo método en la guía 2012 (DHS-6; pasos D a H y regla de 10 años), que no menciona el mes de entrevista ni los periodos 5-9 y 10-14 | [V] | dhs-DHSG1-guide-statistics-dhs6-2012 | 100 (93), 101 (94) |

## 3. Fecundidad por edad (guía DHS-8, cap. 5)

| afirmación | marca | fuente | pág. |
|---|---|---|---|
| Base: mujeres de 15-49 en 7 grupos quinquenales (IR); periodo: 3 años antes de la encuesta | [V] | dhs-Guide_to_DHS_Statistics_DHS-8 | 210 (5.2) |
| Numerador: nacimientos con `v008 − b3` entre 1 y 36 (BR), por grupo de edad de la madre **al nacimiento**: `int((b3 − v011)/60)`; el grupo 15-19 es el 3 | [V] | dhs-Guide_to_DHS_Statistics_DHS-8 | 210 (5.2) |
| Denominador: años-mujer de exposición en los mismos 36 meses (meses expuestos en el grupo ÷ 12). Variables: `b3`, `v011`, `v008`, `v005`, `awfactt` (solo en muestras de alguna vez unidas) | [V] | dhs-Guide_to_DHS_Statistics_DHS-8 | 210 (5.2), 211 (5.3) |
| Tasa = nacimientos ÷ años-mujer × 1000: promedio de 36 meses expresado como tasa anual | [V] | dhs-Guide_to_DHS_Statistics_DHS-8 | 210 (5.2) |
| Exposición: grupo alto = `int((v008 − 1 − v011)/60)`; meses en él = `v008 − v011 − grupo×60`, truncado a 36; el resto (36 − esos meses) va al grupo anterior. Cada mujer se cuenta dos veces | [V] | dhs-Guide_to_DHS_Statistics_DHS-8 | 211 (5.3) |
| Se excluyen los nacimientos del mes de la entrevista, porque ese mes está censurado por la fecha de entrevista | [V] | dhs-Guide_to_DHS_Statistics_DHS-8 | 212 (5.4) |
| Sin ajuste por truncamiento por edad, por omisión de nacimientos ni por mala declaración de fechas. Los nacimientos antes de los 15 o después de los 49 no entran (los de 10-14 tienen su propia tasa) | [V] | dhs-Guide_to_DHS_Statistics_DHS-8 | 212 (5.4) |
| En muestras de alguna vez unidas solo se ajusta el denominador (factor de todas las mujeres) | [V] | dhs-Guide_to_DHS_Statistics_DHS-8 | 211-212 (5.3-5.4) |
| Tasa global de fecundidad = suma de las tasas por edad × 5 | [V] | dhs-Guide_to_DHS_Statistics_DHS-8 | 222 (5.14) |
| Tasas de fecundidad entre paréntesis con 125-249 años-persona de exposición y no se muestran con < 125 | [V] | dhs-Guide_to_DHS_Statistics_DHS-8 | 93 (1.69) |

## 4. Pesos, unión de encuestas y error de muestreo

| afirmación | marca | fuente | pág. |
|---|---|---|---|
| `v005` se guarda con 6 decimales implícitos: se divide entre 1 000 000 antes de usarlo | [V] | dhs-Guide_to_DHS_Statistics_DHS-8 | 59 (1.35), 61 (1.37) |
| La suma de pesos iguala el número de casos solo en la muestra total, no en subgrupos. El estrato suele ser `v023`, o región × área (`v024` × `v025`); hay que verificarlo en el apéndice A de cada informe | [V] | dhs-Guide_to_DHS_Statistics_DHS-8 | 61 (1.37), 63 (1.39) |
| Normalización: cada peso inicial ÷ promedio de los pesos iniciales, para que la suma iguale el número de casos de toda la muestra; por separado para cada peso | [V] | dhs-Guide_to_DHS_Statistics_DHS-8 | 59 (1.35) |
| Comparar entre encuestas solo es válido si los pesos corrigen el diseño de cada encuesta. La guía (4 ediciones) no trae fórmula para unir encuestas | [V] la frase; [C: búsqueda del subagente en las 4 ediciones, no repetida aquí] la ausencia | dhs-Guide_to_DHS_Statistics_DHS-8 | 63 (1.39) |
| Manual de muestreo 2012 §1.13.5: el factor de normalización se cancela en medias, proporciones, tasas y razones, y por eso debe ser nacional; los pesos normalizados no sirven para totales ni para datos unidos | [V] | dhs-DHSM4-sampling-manual-dhs6 | 36 (26) |
| §1.13.7: para unir encuestas se desnormaliza **por encuesta**: peso estándar × población objetivo del país ÷ casos completados en la encuesta. Para mujeres: V005* = V005 × mujeres 15-49 del país ÷ mujeres 15-49 entrevistadas. Hace falta la población a la fecha de la encuesta | [V] | dhs-DHSM4-sampling-manual-dhs6 | 38 (28) |
| Renormalizar después de unir es opcional («if normalized weights are preferred»). Para indicadores de niños (sin peso propio) se desnormaliza el peso del hogar o de la madre de cada encuesta | [V] | dhs-DHSM4-sampling-manual-dhs6 | 39 (29) |
| El manual DHS-III (1996) recomienda estandarizar los pesos y dice que solo importan sus valores relativos | [V] el contenido (OCR sucio; las fórmulas no se leen); [C: página impresa ilegible en el OCR] | dhs-AISM5-sampling-manual-dhs3-1996 | 19, 21 |
| El manual de 1996 no trata la unión de encuestas | [C: búsqueda en OCR sucio, puede fallar] | dhs-AISM5-sampling-manual-dhs3-1996 | |
| Error de muestreo: Taylor (Woodruff 1971) para medias y proporciones, por estrato; **jackknife** para estadísticos complejos como las tasas de fecundidad y mortalidad: cada réplica quita un conglomerado de **toda** la muestra (k = total de conglomerados, pseudovalores, varianza con k(k−1), sin estratos) | [V] | dhs-DHSM4-sampling-manual-dhs6 | 88-89 (78-79) |
| Intervalo de los informes DHS: ±2 EE, no ±1,96 EE | [V] | dhs-DHSM4-sampling-manual-dhs6 | 19 (9), 88 (78) |
| El manual de 1996 ya usa jackknife o réplicas balanceadas para tasas | [V] (OCR); [C: página impresa ilegible en el OCR] | dhs-AISM5-sampling-manual-dhs3-1996 | 42 |
| **INEI (ENDES 2024)**: Taylor para promedios y porcentajes; para las tasas de fecundidad y mortalidad (cuadros B.2.33 a B.2.38), jackknife con tantas réplicas como conglomerados, cada una sin un conglomerado (3254 conglomerados en 2024). Intervalo de 95 % = estimación ± 2 EE. Lo llama «Jackknife de replicaciones balanceadas» | [V] | inei-2024-InformePrincipal_ENDES_2024_Lib2016 | 318-319 |
| Las tasas de mortalidad del informe 2024 son de la muestra 2023-2024, pero el apéndice cita los 3254 conglomerados de 2024: no queda claro con cuántas réplicas se calcularon | [C: no aclarado en el apéndice] | inei-2024-InformePrincipal_ENDES_2024_Lib2016 | 318-319, 354 |

## 5. Cómo se hace con la ENDES

| afirmación | marca | fuente | pág. |
|---|---|---|---|
| REC21 trae B3, B5, B6 y B7 en los 16 años 2009-2024; REC0111 trae V001, V005, V008, V011, V021, V022 y V023 en los 16 años | derived | `catalog/availability.csv` | |
| BR del DHS ≈ REC21 unido a REC0111 por CASEID (REC21 identifica cada nacimiento por CASEID + BIDX). En el DHS lo da el archivo BR ya armado | derived (llaves, `catalog/modules.csv`); [C: equivalencia BR = REC21 + REC0111 inferida de nombres DHS] | `catalog/modules.csv` | |
| `AWFACTT` existe en REC0111 todos los años y vale 100 siempre (perdidos de 0 % en 2011 a 7,7 % en 2024, que son las mujeres no entrevistadas del archivo). Por tanto el ajuste de alguna vez unidas no aplica: la ENDES entrevista a todas las mujeres [P: inferido del factor constante] | derived | `catalog/availability.csv` | |
| V022 tiene solo 3 valores en 2015-2017 (área); el estrato del catálogo ese periodo es departamento × V022/HV022 (decisión L1-2) | derived | `catalog/availability.csv`; `knowledge/facts/diseno-muestral-cubo.md` | |
| La edad V012 va de 15 a 49 en 2009-2017 y de **12 a 49 desde 2018**: para las tasas 15-49 la exposición se cuenta solo en los grupos 15-19 a 45-49, como en la guía | derived | `catalog/availability.csv` | |
| REC0111 incluye mujeres sin entrevista completa: V015 (resultado) toma 6-7 valores y V005 vale 0 (o falta en 2015-2016) en esas filas. Para las tasas hay que quedarse con V005 > 0 o V015 = 1 [P: elegir el filtro en la fase 2] | derived | `catalog/availability.csv` | |
| B3 tiene unos pocos perdidos sin imputar (3 en 2015, 2 en 2020, 3 en 2024), aunque la guía supone la fecha de nacimiento imputada | derived; [V] el supuesto | `catalog/availability.csv`; dhs-Guide_to_DHS_Statistics_DHS-8 | 350 |
| En 2020 REC0111 trae además un peso alternativo V005A; cuál usar no está decidido | derived; [C: no leída la ficha técnica 2020 para este punto] | `catalog/availability.csv` | |
| B6 (edad al morir con unidad: el código 100-106 son 0-6 días) y su apilamiento en el día 7 importan para la neonatal temprana (perinatal), no para las 5 tasas | [V] la regla `b6` en 100:106 = muerte a 0-6 días; [C: apilamiento en el día 7 de la ENDES, dato del traspaso (índice 2,3 en 1996), no recalculado aquí] | dhs-Guide_to_DHS_Statistics_DHS-8 | 354 |
| El informe 2024 da la mortalidad en la niñez para el periodo de cinco años antes de muestras de dos años: 2009-2011, 2011-2012, 2012-2013 … 2023-2024 (nota 4/ del cuadro resumen); los errores de muestreo se rotulan «ENDES 2023-2024» | [V] | inei-2024-InformePrincipal_ENDES_2024_Lib2016 | 34, 354 |
| Réplica: el código de pe-bd-demography reproduce 503 de 535 tasas nacionales de mortalidad en la niñez de los informes del INEI 1996-2024 y 127 de 133 tasas de fecundidad por edad. Es réplica (misma encuesta en los dos lados): prueba el cálculo, no el dato | derived externo | traspaso-pbd-endes-replica_resumen | |
| Unión de dos años: en las celdas nacionales publicadas con dos decimales, los pesos **tal como vienen** reproducen 54 de 85 y los desnormalizados 12 de 85; el resumen concluye que el INEI une sin desnormalizar. El INEI no documenta su procedimiento, y ninguna de las dos variantes reproduce todas las celdas [C: no se sabe si las 54 y las 12 son disjuntas]. En la lista general de celdas no replicadas, 4 de mortalidad y 2 de fecundidad solo salen desnormalizando | derived externo | traspaso-pbd-endes-replica_resumen | |
| Variantes de construcción: la regla de la guía (meses 1-36, sin el mes de entrevista, redondeo de cada tasa) es la que más celdas reproduce (fecundidad: 377 de 399 del INEI y 149 de 168 del DHS) frente a meses 0-35, 0-36 o 1-35; en mortalidad la construcción actual reproduce 944 de 1085 celdas del INEI y 221 de 240 del DHS | derived externo | traspaso-pbd-endes-replica_variantes | |
| El código público del DHS no da una sola implementación de la mortalidad en la niñez: el estrato cambia entre Stata DHS-7 (`group(v024 v025)`), Stata DHS-8 (`v023`) y R con `DHS.rates` (`v022`); el error de muestreo es logit + delta (Stata DHS-7), jackknife sin estratos (R, opcional) o ninguno (Stata DHS-8, SPSS); SPSS usa otro algoritmo. El reparto 0,5/1 es el mismo en Stata y R. Los repos de Stata, R y SPSS no traen licencia (se leen como especificación, no se copian); `DHS.rates` es GPL-2 | [C: lectura de un subagente de ST@807ddaa, R@fe6659a, SP@29fa939 y DHS.rates 0.9.2; no repetida aquí] | traspaso-pbd-endes-extracto-codigo-dhs | |

[P] Para un indicador del catálogo (fase 2): declarar en el `spec.yaml` el estimador de punto (regla de la guía,
con la excepción del último periodo), la ventana en meses relativos a `v008` y no en años calendario, el diseño
(estrato de la convención L1-2) y el método de varianza (jackknife por conglomerado como el DHS, o Taylor como el resto
del catálogo). Es una decisión de la fase 2; no se toma aquí.

## 6. Diferencias entre ediciones y erratas (verificadas)

| afirmación | marca | fuente | pág. |
|---|---|---|---|
| Errata de la DHS-8: en el denominador de la cohorte C imprime «one-half of the **deaths** between ages a1 and a2»; la DHS-7 v2 y la guía 2012 dicen sobrevivientes («survivors»). Se usa sobrevivientes | [V] | dhs-Guide_to_DHS_Statistics_DHS-8; dhs-DHSG1-guide-statistics-dhs7-2020; dhs-DHSG1-guide-statistics-dhs6-2012 | 349; 317; 100 |
| Errata de los límites de 10-14 años (impresos t1 = v008−120 y t2 = v008−180): está en la DHS-8, **la DHS-7 v2 y la DHS-7 de 2018** (el extracto la daba solo para la DHS-8). Se lee [v008−180, v008−120) | [V] | dhs-Guide_to_DHS_Statistics_DHS-8; dhs-DHSG1-guide-statistics-dhs7-2020; dhs-Guide_to_DHS_Statistics_DHS-7 | 349; 317; 300 |
| La excepción del último periodo (todas las muertes de C en el numerador) está en las cuatro ediciones leídas; la DHS-7 de 2018 dice «survivors» en el denominador de C | [V] | DHS-8; DHS-7 v2; DHS-7; 2012 | 349; 317; 300; 100 |
| DHS-7 en adelante añade b17-b19 y v008a (fechas en días), pero las tablas de fecundidad y mortalidad siguen en meses CMC sin el mes de entrevista; la ENDES no tiene B17-B20 ni V008A, aunque REC21 trae el día de nacimiento con nombre propio (BD, 2015-2024) | [V] la guía; derived la ausencia en la ENDES (`knowledge/facts/dhs-vs-endes-contraste.md` §2) | dhs-Guide_to_DHS_Statistics_DHS-8; contraste | 65-66 |

## 7. Preguntas abiertas (en `queries/queries.yaml`)
- Q013 (cómo unir años): resolución parcial con §1.13.7 y el hallazgo derivado externo.
- Q043-Q045 (nuevas): qué años de campo une cada informe; fichero de la ENDES continua 2007-2008 del INEI incompleto
  frente al del DHS; definición de «Departamento de Lima» desde el informe 2020.
- Q025 (DHS sin archivos 2013-2014) sigue abierta.

## Revisión (subagente Opus 5.5 · high, 2026-12-13, decisión LD-2)

Revisión escéptica de solo lectura contra los `_txt` de la bóveda, `catalog/` y el digest respaldado. Confirmó el
método de §2-§3 y las dos erratas de §6. El agente comprobó sus hallazgos principales en las fuentes antes de
aplicarlos. Correcciones aplicadas:
- §1: la normalización de V005 en la ENDES pasa de [V] a derived (con la excepción de 2013); la conclusión sobre el
  INEI se atribuye al resumen de pe-bd-demography.
- §4: se añade el apéndice del INEI 2024 (p318-319): jackknife de un conglomerado menos para las tasas y ± 2 EE.
  También se añaden los umbrales de supresión de la mortalidad (p93), los periodos por sexo y área (p351), el estrato
  típico (p61) y la desnormalización del peso de la madre (DHSM4 p39). Las páginas impresas del manual de 1996 pasan
  a [C] porque el OCR no las deja leer.
- §5: AWFACTT con 0 % de perdidos en 2011. V012 de 12 a 49 solo desde 2018 (derived, antes [C]). Mujeres sin
  entrevista completa en REC0111. B3 con perdidos sin imputar. V005A en 2020. Nota 4/ del informe 2024 (p34).
  Mortalidad en las variantes. Código DHS descrito por implementación, con la licencia GPL-2 de `DHS.rates`.
- §6: las erratas también están en la DHS-7 de 2018 (p300); BD como día de nacimiento propio de la ENDES.

Queda sin resolver: si las 54 y las 12 celdas son disjuntas, con cuántas réplicas calcula el INEI las tasas de la
muestra unida y cuál peso usar en 2020 (V005 o V005A).
