---
id: G-003
title: El índice de riqueza de la ENDES no se compara entre años
status: approved
version: 0.1.1
date: 2026-12-14
changes: '0.1.1 (2026-12-14): CWI leído en la fuente (MR9, descarga autorizada por Percy en el chat); suma la excepción de Perú 2004-2008. Recomendaciones sin cambio.'
author: Claude (Opus 5.5) para Percy Soto-Becerra
decision: S4-3 (puerta fase3-s4), decidida por Percy en la página 2026-12-14, «propuesta»
related: [G-001]
---
# G-003 · El índice de riqueza (HV270, HV271) no se compara entre años

> Pauta propia del catálogo no oficial. **No** es la posición del INEI.

## Problema
La ENDES trae en `RECH23` el quintil de riqueza (`HV270`) y el puntaje (`HV271`) en los 16 años 2009-2024 (derived,
`catalog/variables/RECH23.csv`). Es tentador comparar «el quintil más pobre» entre años, unir años y usar el quintil
como si fuera la misma escala, o modelar `HV271` en un análisis de varios años.

## Hechos
- **Método DHS** [V: guía DHS-8, `dhs-Guide_to_DHS_Statistics_DHS-8` p86-87 del visor, 1.62-1.63 impresas]: el índice
  se construye con análisis de componentes principales sobre bienes y vivienda **de la muestra de cada encuesta**,
  estandarizado (media 0, DE 1); los quintiles son quintiles **de personas** de esa muestra.
- **En la ENDES** (derived, `scripts/fase3_riqueza_relativa.R` → `docs/fase3/riqueza/riqueza_por_anio.csv`): con peso
  HV005 × miembros de jure (HV012), cada año deja entre 19,2 % y 20,5 % de las personas en cada quintil (sin 2015, el más
  alejado: entre 19,9 % y 20,1 %; con miembros de facto HV013, entre 19,1 % y 20,6 %),
  es decir, los quintiles se recalculan cada año. La escala de `HV271` cambia entre años: media y DE del orden de 10⁴-10⁵
  de 2009 a 2017 (puntaje × 100 000), del orden de 1 de 2018 a 2024, y 2013 y 2019 atípicos (DE ≈ 10⁶ y ≈ 590).
- **El método del INEI** para construir el índice no está en el informe 2024 [C: no hallado en el texto del
  Informe principal 2024; queda para el lote al INEI].
- **El índice DHS es relativo a cada encuesta** [V: `dhs-MR9-comparative-wealth-index-2014` p11 del visor (ix impresa) y
  p13 (1 impresa)]: cada índice tiene media 0 y DE 1, así que puntajes y quintiles representan niveles distintos según la
  encuesta y no se comparan directamente entre países ni en el tiempo.
- **Excepción de Perú, 2004-2008** [V: mismo informe, nota 1, p14 del visor (2 impresa)]: en los cinco ciclos de la ENDES
  continua 2004-2008 el DHS hizo el índice comparable con el de la DHS 2000 (mismos bienes, misma ecuación: media, DE y
  coeficientes del ACP, y mismos cortes de quintil); por eso en 2008 los «quintiles» ya no tienen 20 % de la población.
  Para 2009-2024 la medición de arriba (≈ 20 % por quintil cada año) indica que el índice volvió a ser relativo al año;
  años anteriores a 2009 no están en el catálogo y no se suponen iguales.
- **Comparative Wealth Index (CWI)** [V: mismo informe, p11 y §2, p19-22 del visor; limitaciones §5.2, p49-50 del
  visor (37-38 impresas)]: método **experimental** que ajusta cada índice de encuesta a una encuesta base por regresión
  sobre puntos de anclaje comunes (ítems de necesidades básicas insatisfechas más cuatro bienes); se calculó para 172
  encuestas DHS de 1990-2012, entre ellas Perú 2000, 2004-08, 2009, 2010 y 2011 (Tabla 3.1, p31 del visor; las cifras
  no se citan porque la extracción de texto desalinea las columnas). Los autores dicen que no reemplaza al índice
  relativo (ambos se asocian a los desenlaces), que los resultados podrían variar con otros anclajes y que deben
  interpretarse con cautela. Celular, computadora e internet sirven para el índice relativo pero no como anclas en el
  tiempo (p21 del visor).

## Opciones
| Opción | Gana | Pierde o arriesga |
|---|---|---|
| **A. Quintil por año como posición relativa** («el 20 % más pobre de ese año») | interpretación correcta y simple | no dice si los pobres de un año son más o menos pobres que los de otro |
| B. Índice propio sobre los años unidos (ACP con los mismos bienes en todos los años) | una sola escala para el pool | los bienes cambian de significado con el tiempo (celular, internet); exige armonizar variables; no coincide con el informe |
| C. Comparative Wealth Index | comparable entre encuestas y años con anclas comunes; el DHS ya lo calculó para Perú hasta 2011 | experimental (los autores piden cautela); exige los ítems de anclaje en cada año de la ENDES (no verificado aquí) y no reemplaza al índice relativo |
| D. Medidas absolutas (bienes concretos, NBI) | comparables si la pregunta no cambia | no son «riqueza»; hay que listar cambios de cuestionario |
| E. Comparar `HV270`/`HV271` tal cual entre años | — | error: cambio de escala y de referencia; no se recomienda |

## Recomendación
1. Usar `HV270` **dentro de cada año** como posición relativa (gradiente de desigualdad en ese año). Para unir años en un
   modelo, el quintil entra como «quintil del año de la encuesta» y se dice así (opción A).
2. **No** comparar niveles del quintil ni de `HV271` entre años, ni modelar `HV271` en datos unidos sin reescalar.
3. Si la pregunta exige riqueza comparable entre años: opción B o C como análisis propio, con la armonización de bienes
   documentada y una decisión del estudio; el catálogo no ofrece aún una función para ello.
4. Para tendencias de desigualdad: comparar medidas relativas (razón o diferencia entre Q5 y Q1, índice de concentración)
   calculadas por año, no los niveles del quintil.

## Qué pasa si el supuesto falla
Si el INEI documentara un índice anclado entre años para 2009-2024 (como hizo el DHS en 2004-2008; no hallado), la
recomendación 2 cambia para esos años; la medición por año de `scripts/fase3_riqueza_relativa.R` lo detectaría (los
quintiles dejarían de tener ≈ 20 %). Si los ítems de anclaje del CWI no están en todos los años de la ENDES, queda la opción B.

## Alcance
`HV270` y `HV271` de `RECH23` (y sus copias en `CSALUD01` y `CSALUD08` de 2015), 2009-2024. No cubre la pobreza monetaria
(ENAHO).
