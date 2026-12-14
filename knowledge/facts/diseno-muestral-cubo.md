---
id: fact-diseno-muestral-cubo
title: "ENDES 2009-2024: diseño muestral por período, muestreo equilibrado («método del cubo») y su huella en los pesos"
status: draft
kind: fact
topic: diseno
authored: 2026-12-08
authored_by: "opus 5.5 (fase 1, revisión del lote 1, pedido de Percy)"
scripts: [docs/revision/scripts/rv16_lote1_evidencia.R]
outputs: [docs/revision/rv16_pesos_conglomerado.csv, docs/revision/rv16_pesos_cubo.csv]
---

# Diseño muestral de la ENDES y «método del cubo»

Leyenda: [V] leído en esa página (página del visor = marcador `=== PAGINA n ===` del .txt en
`<bóveda>/endes/sources/_txt/<id>.txt`); [C: motivo] sin verificar; [P] propuesta o lectura nuestra; `derived` = sale de
`docs/revision/scripts/rv16_lote1_evidencia.R` (solo agregados por año y área).

## 0. Respuesta corta

- Percy supuso que el INEI sigue los manuales DHS salvo en las preguntas nuevas del Cuestionario de Salud. **En el muestreo eso
  vale hasta 2014 y deja de valer en 2015.**
- Desde 2015 el INEI usa su propio diseño: **muestreo equilibrado («método del cubo»)**, tanto para elegir los conglomerados como
  para elegir las viviendas.
- Las viviendas se eligen con **sobremuestreo de las que tienen niños de 0-4 años**: 7 «con niños» y 3 «resto» por conglomerado
  urbano.
- Consecuencias en los microdatos:
  - El peso del hogar deja de ser constante dentro del conglomerado, como lo es en DHS.
  - Los hogares sin niños pesan 2-8 veces más que los hogares con niños del mismo conglomerado.
  - El peso de salud 15+ deja de estar normalizado.
- DHS no usa este método. El manual de muestreo DHS elige un número fijo de hogares por conglomerado con muestreo sistemático de
  probabilidad igual (dhs-DHSM4-sampling-manual-dhs6 p25) [V].

## 1. Qué es el método del cubo

| afirmación | marca | fuente | pág. |
|---|---|---|---|
| Deville y Tillé (2004), «Efficient balanced sampling: the cube method», *Biometrika* 91(4):893-912 | [V] metadatos (RePEc) | https://ideas.repec.org/a/oup/biomet/v91y2004i4p893-912.html | |
| El muestreo equilibrado elige una muestra al azar con probabilidades de inclusión fijadas de antemano. La condición es que los estimadores de Horvitz-Thompson de las variables auxiliares («de equilibrio») reproduzcan sus totales poblacionales conocidos | [V] resumen | idem | |
| El estratificado y el de probabilidades desiguales son casos particulares | [V] resumen | idem | |
| La varianza de los totales baja en la medida en que la variable de interés se correlaciona con las variables de equilibrio | [V] resumen | idem | |
| Ficha INEI: con el método del cubo, los totales estimados se aproximan a las características de la población objetivo y la muestra replica la estructura por edad, sexo y otras variables de equilibrio | [V] | endes-2015-FICHA_TECNICA_2015 | 1 |
| La prueba piloto fue en el segundo semestre de 2014: 437 conglomerados y 5 000 viviendas. En el 92,3 % de 39 indicadores presupuestales no hubo diferencia significativa entre diseños | [V] | endes-2015-FICHA_TECNICA_2015 | 1 |
| El INEI lo adoptó porque los indicadores departamentales variaban demasiado con el diseño 2012-2014 | [V] | endes-2015-FICHA_TECNICA_2015 | 1 |
| El texto del método del cubo se repite en las fichas 2016-2024 | [V] | endes-2017-FichaTecnica p1; endes-2020-FichaTecnica p1; endes-2024-FICHA_TECNICA-ENDES_2024 p2 | |

## 2. Diseño por período

| período | marco | conglomerados (derived) | estratos (derived) | selección | fuente |
|---|---|---|---|---|---|
| 2009-2011 | [C: no leído en la fuente] | 1 132 | 49 (`HV022`) | | rv16_pesos_conglomerado.csv |
| 2012-2014 | CPV 2007 [V] | 1 426 (2012-2013); 1 558 (2014) | 49 | Sistemática con PPT de UPM [V] | inei-2014-ApendiceA_Lib1318 p5-6; inei-2013-ApendiceA_Lib1223 |
| 2015-2017 | CPV 2007 + SISFOH 2012-2013 [V] | ~3 170 | 73 = departamento × `HV022`; **`HV022` solo trae el área** (1 sede capital, 2 resto urbano, 3 rural) | PPT sistemática de UPM; viviendas con muestreo equilibrado; sistema SISEME [V] | endes-2015-FICHA_TECNICA_2015 p2; inei-2015-ApendiceA_Lib1356 p7 |
| 2018-2019 | CPV 2007 + SISFOH [V] | ~3 254 | 248 | UPM: 50 muestras equilibradas en cada uno de 250 estratos (26 departamentos × 3 dominios × 6 estratos sociodemográficos). Viviendas: dos grupos, «con niños» y «resto» [V] | inei-2019-ApendiceA_Endes2019 p6-7 |
| 2020 | Mixto: 83,4 % de conglomerados del marco SISFOH (panel 2018-2019) y 16,6 % de CPV 2017. [V] p4. Entrevistas telefónicas desde la emergencia [C: no releído por mí] | 3 253 | 248 | | inei-2020-ApendiceA_Lib1795_ENDES2020 p4 |
| 2021-2024 | CPV 2017; muestra maestra de 6 submuestras con rotación de un tercio por año [V] | ~3 254 | 240 | Panel de conglomerados con rotación | inei-2021-ApendiceA_Lib1838 p3-4; inei-2024-InformePrincipal_ENDES_2024_Lib2016 p304 |

- **Panel 2021-2022 [V]:** la ficha 2022 dice que los conglomerados con igual `HV001` en 2021 y 2022 son paneles
  (inei-2022-FICHA_TECNICA_ENDES_2022 p4, p8).
- **Fuera de ese caso [C: no documentado]:** en los demás pares de años un `HV001` repetido no prueba que sea el mismo
  conglomerado (regla de `~/.claude/CLAUDE.md`).

## 3. Selección de viviendas desde 2015 [V]

- **Urbano (sede y resto urbano):** 10 viviendas por conglomerado, elegidas en forma equilibrada: 7 «con niños» (al menos un
  niño de 0-4 años según el registro de viviendas) y 3 «resto». Las probabilidades de inclusión se calculan con el total de
  viviendas con niños y se conserva la distribución 7-3, 6-4, 5-5… (inei-2015-ApendiceA_Lib1356 p7;
  inei-2019-ApendiceA_Endes2019 p7).
- **Rural:** 15 viviendas en 3 segmentos de 5, elegidos en forma equilibrada. El texto dice que los segmentos tienen
  **probabilidad igual**, con o sin niños (mismas páginas).
- **Factores:**
  - El factor básico es la inversa de la probabilidad de selección de la vivienda.
  - El ajuste por no respuesta se hace por departamento.
  - Desde 2015 existe un **factor niño `HV005X`** que usa el registro de viviendas como información auxiliar
    (inei-2015-ApendiceA_Lib1356 p7-8).

## 4. Huella en los microdatos (derived)

| hallazgo | dato | archivo |
|---|---|---|
| `HV005` y `V005` son constantes dentro del conglomerado en 2009-2014 (100 % de los conglomerados), como en DHS | 100 % | rv16_pesos_conglomerado.csv |
| Desde 2015 casi ningún conglomerado tiene peso constante: 0,3-1 % (4,3 % en 2020) | | rv16_pesos_conglomerado.csv |
| Desde 2015 hay como máximo 2 valores de `HV005` por conglomerado | | idem |
| Los hogares **sin** niños de 0-5 (`HV014` = 0) de un conglomerado con dos pesos tienen **siempre** el peso alto (100 %, todos los años y áreas). Los hogares con niños tienen el peso bajo en el 92-95 % de los casos | | rv16_pesos_cubo.csv |
| Cociente peso alto / peso bajo (mediana): urbano 3,4-7,7; rural 2,1-3,6; crece de 2019 a 2024 | | rv16_pesos_cubo.csv |
| **Lo rural también tiene dos pesos por conglomerado**, aunque el Apéndice A dice probabilidad igual en lo rural. No está resuelto | | rv16_pesos_cubo.csv; contrastar con §3 |
| El peso de salud 15+ varía dentro del conglomerado (hasta 15 valores): mezcla el peso de la vivienda y la selección de una persona por hogar [C: inferido] | | rv16_pesos_conglomerado.csv |
| El peso 15+ está normalizado solo en 2014, el año antes del diseño nuevo (RV-D2, Q038). La coincidencia con el cambio de diseño es [P]: no hay documento que lo explique | | catalog/modules.csv |

## 5. Implicaciones para el análisis

Pesos, estrato y varianza ya son convención del catálogo: **decisión L1-2** (Percy, 2026-12-08,
`docs/decisions/lote1-evidencia_decisiones.md`). Se aplica en el bloque `design` de cada `indicators/*/spec.yaml` y en
`catalog/README.md`. El pooling de años y las rupturas de serie siguen siendo [P] y se consultan en cada estudio.

- **Los pesos son obligatorios desde 2015, aun para descripciones simples.** La muestra sin ponderar sobrerrepresenta los
  hogares con niños pequeños en un factor de ~3-8 en lo urbano. Cualquier indicador asociado a tener niños queda sesgado sin
  pesos: edad, fecundidad, tamaño del hogar, salud mental de adultos en esos hogares.
- **Estrato:**
  - 2015-2017: departamento × `HV022`.
  - Los demás años: `HV022` tal cual (ya anida el departamento). Esto se verificó: pegar el departamento no cambia el número de
    estratos.
- **Varianza:** la linealización de Taylor con conglomerado y estrato no conoce la ganancia del equilibrio. Sale **conservadora**
  (sobrestima el error) si las variables de equilibrio predicen el indicador [C: lectura general del método; Deville y Tillé
  2004].
- **Pooling de años:**
  - Antes de 2015, normalizados tipo DHS. Para juntar encuestas, DHS recomienda desnormalizar con la población del país y no
    sumar pesos normalizados (dhs-DHSM4-sampling-manual-dhs6 §1.13.7, p38 [V]).
  - El documento DHS sobre la ENDES continua dice que normalizar sobre el archivo completo habría dejado no representativas las
    combinaciones de años (dhs-OP8, p10 impresa [V]: cada ciclo se ponderaba solo con sus conglomerados y su respuesta para que cualquier combinación de ciclos fuera representativa).
  - Las opciones del catálogo siguen en los `spec.yaml` (RV-D2).
- **Rupturas de serie:** 2015 (diseño y tamaño), 2020 (marco mixto y teléfono) y 2021 (CPV 2017, panel). El INEI no publica una
  recomendación de ajuste para comparar entre ellas [no hallado en fichas ni apéndices].

## 6. Fuentes (respaldadas en la bóveda; `manifests/sources.yaml`)
- endes-2015-FICHA_TECNICA_2015
- inei-2014-ApendiceA_Lib1318
- inei-2015-ApendiceA_Lib1356
- inei-2016-ApendiceA_Lib1433
- inei-2019-ApendiceA_Endes2019
- inei-2020-ApendiceA_Lib1795_ENDES2020
- inei-2021-ApendiceA_Lib1838
- inei-2022-FICHA_TECNICA_ENDES_2022
- inei-2024-InformePrincipal_ENDES_2024_Lib2016
- dhs-DHSM4-sampling-manual-dhs6
- dhs-Guide_to_DHS_Statistics_DHS-8
- dhs-OP8
