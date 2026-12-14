---
id: G-001
title: Unir años de la ENDES - pesos, estratos y conglomerado
status: approved
version: 0.1.0
date: 2026-12-14
author: Claude (Opus 5.5) para Percy Soto-Becerra; texto de Percy en F2D-9
decision: S4-1 (puerta fase3-s4), decidida por Percy en la página 2026-12-14, «propuesta»
related: [F2D-4, F2D-9, SB-4, RV2-D3, FC-4, S1-5, Q013, Q020, Q038, Q047, Q053]
---
# G-001 · Unir años de la ENDES: pesos, estratos y conglomerado

> Pauta propia del catálogo no oficial. **No** es la posición del INEI ni del DHS.

## Problema
Un estudio une dos o más años de la ENDES (p. ej. para tener más casos en un dominio). Hay que decidir (a) qué hacer con
los pesos, (b) cómo identificar estratos y conglomerados entre años y (c) qué estimando se reporta. La ENDES **no es
panel**: un mismo código de conglomerado (V001/HV001) en dos años no es la misma UPM.

## Hechos
- **Pesos normalizados.** Entre las filas con peso > 0, HV005 y V005 suman el número de filas en cada año (media 1,0000),
  salvo 2013 (media 1,0136 en HV005; 1,0070 en V005); el peso de salud 15+ (CSALUD01) solo está normalizado en 2014 y de
  2015 a 2024 su media pasa de 1,025 a 1,155 (derived: `catalog/modules.csv`, Q020; el total al que se escala sigue en Q038).
- **Regla DHS** [V]: los pesos normalizados no sirven para datos unidos (dhs-DHSM4-sampling-manual-dhs6 p36, §1.13.5);
  para unir se **desnormaliza** por encuesta: V005 × población objetivo del país a la fecha de la encuesta ÷ casos
  completados de esa encuesta (mujeres 15-49 entrevistadas; análogo con hogares para HV005); renormalizar después es
  opcional (mismo manual p38-39, §1.13.7; páginas del visor revisadas en esta sesión sobre `_txt/dhs-DHSM4-…`).
- **El DHS diseñó la ENDES continua para combinar ciclos**: cada ciclo se ponderaba solo con sus conglomerados para que
  cualquier combinación fuera representativa (dhs-OP8 p10 impresa [V], citado en `knowledge/facts/diseno-muestral-cubo.md`).
- **Práctica del INEI** (derived externo, pe-bd-demography@c11a334): en las celdas nacionales de informes que unen dos
  años, los pesos tal como vienen reproducen 54 de 85 y los desnormalizados 12 de 85 (Q013 parte 2). Es decir, el INEI
  une casi siempre **sin** desnormalizar. Con el paquete, las estimaciones puntuales de mortalidad 2023-2024 coinciden
  con el informe 2024 (7; 6; 13 por mil), pero el **EE publicado con dos años unidos no se reproduce** (1,620 en
  B.2.34-B.2.36 frente a 1,00; 0,93 y 1,37 del paquete; Q053; S1-5). F2D-9 y FC-4 siguen `applied`, no `verified`.
- **Conglomerado al unir años** (derived, S2-S3): V001 se repite entre años (2023-2024: 6500 conglomerados-año frente a
  4335 códigos). R (`endes_design`, `.psu = paste(año, V001)`) y la variante principal de Stata (`cluster=year_V001`)
  coinciden en la estimación puntual en 457 de 457 cifras; la variante V001 sin año mueve el EE hasta 0,003 en TGF y
  0,066 en mortalidad (`docs/fase3/comparacion/README.md`, sensibilidad).
- **Estratos**: año × estrato (F2D-4). En 2015-2017 el estrato es departamento × HV022, porque HV022 solo trae el área
  (L1-2; `knowledge/facts/diseno-muestral-cubo.md`).

## Opciones
| Opción | Qué hace | Estimando implícito | Gana | Pierde o arriesga |
|---|---|---|---|---|
| **A. `pool_weights = "inei"`** | pesos tal como vienen | cada año pesa según su tamaño de muestra (los pesos normalizados suman n) | reproduce la práctica del INEI (54/85 celdas) | no representa a la población del periodo si el n por año no es proporcional a la población; con CSALUD 15+ (no normalizado) cada año pesa según una suma que crece con los años [C: total de escalado no documentado, Q038] |
| **B. `pool_weights = "dhs"`** | desnormaliza por año (§1.13.7) | población del periodo (personas-año) | es la regla escrita del DHS; el estimando es explícito | exige la población objetivo por año (`target_pop`, Boletín Especial 24, RV2-D10) y los casos completados de esa población (`base_n`); Q047 sigue abierta sobre la fuente oficial |
| C. Igual peso por año | reescalar para que cada año sume lo mismo | promedio simple de las prevalencias anuales | estimando fácil de explicar | no es población ni muestra; no es regla del INEI ni del DHS |
| D. No unir | un resultado por año (`pool_weights = "none"`) | prevalencia anual | sin supuestos de unión | menos precisión en dominios pequeños |

Dirección del sesgo entre A y B [P]: si el indicador tiene tendencia y el n por año no sigue a la población, A pondera de
más los años con más muestra relativa. La magnitud en ENDES no se ha medido [C: sin script; propuesta para un estudio].

## Recomendación (texto de Percy en F2D-9, hecho operativo)
1. **Para replicar o validar cifras del INEI**: opción A (`pool_weights = "inei"`). Decir que el EE publicado con años
   unidos no se reproduce todavía (Q053).
2. **Para modelos propios (artículos originales)**: opción B (`pool_weights = "dhs"`), con `target_pop` y `base_n`
   citados por año. Declarar el estimando (población del periodo). Si la población objetivo de un año no tiene fuente
   oficial, decirlo y usar A como sensibilidad.
3. **Siempre**: conglomerado = año-V001 y estrato = año × estrato (lo hace `endes_design`). La variante V001 sin año
   solo como sensibilidad, nunca como principal: la documentación no dice que un código repetido sea la misma UPM.
4. **Antes de unir**: listar cambios de cuestionario, marco y modo entre los años (rupturas 2015, 2020 y 2021;
   `knowledge/facts/diseno-muestral-cubo.md`) y de peso (CSALUD 15+ desde 2015).
5. **Varianza**: Taylor para proporciones (el diseño unido es un diseño estratificado más); jackknife por conglomerado-año
   para tasas (como hace el paquete).

## Qué pasa si el supuesto falla
- Si el INEI responde Q013/Q038 con otra regla de escalado del peso 15+, la opción A cambia de significado para CSALUD:
  se revisa la pauta.
- Si Q053 muestra que el INEI calcula el EE de años unidos con otra unidad (p. ej. conglomerado sin año), la
  replicación del EE pide esa variante, pero la recomendación 3 no cambia para análisis propios.

## Alcance
Unión de años de la ENDES 2009-2024 con el paquete `peineiendes` (`endes_design(pool_weights = )`). No cubre unir la
ENDES con otras encuestas ni el índice de riqueza entre años (G-003).
