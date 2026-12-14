---
id: fact-dhs-vs-endes-contraste
title: "Contraste DHS (cuestionario modelo, Recode VI/VII, Guide DHS-7) vs ENDES 2009-2024: qué hay y qué no hay"
status: reviewed
kind: fact
topic: fidelidad-dhs
authored: 2026-11-11
authored_by: "opus high (borrador); revisado por opus high 2026-11-11"
---

# DHS vs ENDES: fidelidad por bloque, preguntas (i)-(viii) e hipótesis de Percy

Leyenda: [V] leído en esa página; [C: motivo] sin verificar; [P] propuesta. Página = marcador `=== PAGINA n ===` del .txt
(página del PDF, no la impresa). `derived` = sale de un script: `scripts/dhs_vs_endes.R` →
`profiles/dhs_vs_endes_variables.csv` (cruce por **nombre** de variable entre los mapas Recode y
`catalog/variables/`; los arreglos ENDES `X_NN` cuentan como el nombre base `X`), salvo que se cite otro .csv.
Alcance: solo los módulos perfilados (64-74, 414 y sus equivalentes 1629-1640). REC51/61/71/75/80-84, violencia y
disciplina infantil **no** están perfilados: allí "ausente" no significa nada.

## 1. Resumen ejecutivo

| afirmación | marca | tipo | fuente | pág. |
|---|---|---|---|---|
| De 1 007 nombres que están en el Recode DHS-VI **y** DHS-VII (registros perfilados), 970 existen en el archivo ENDES esperado al menos un año y 37 no | derived | derived | `profiles/dhs_vs_endes_variables.csv` (consola del script, tabla 1) | |
| De 159 nombres que el mapa solo trae en DHS-VII, 153 no están en ENDES 2009-2024. Los 6 "presentes" (M63, M64, M67-M69, IDXH4) son artefacto del mapa DHS-VI: el **manual** DHS-VI ya describe M62-M73 e IDXH4 | derived + [V] | derived / inferido | csv; dhs-DHSG4-recode6-manual | 26 (IDXH4), 66-67 (M62-M73) |
| Por tanto, ningún nombre exclusivo de DHS-VII aparece en el *recode* ENDES. Las novedades de DHS-VII no se adoptaron con nombre DHS (algunas sí con nombre propio, §2) | [P] | inferido | filas anteriores | |
| Proporción de nombres Recode sobre variables distintas 2009-2024 por archivo: REC43 98.8 %, REC41 98.6 %, REC42 97.0 %, RE223132 96.7 %, RECH5 92.3 %, REC44 90.9 %, RECH6 89.1 %, REC0111 85.3 %, RECH0 73.1 %, RECH1 52.6 %, REC21 51.4 %, RECH23 34.8 %, RECH4 4.8 %; 0 % en CSALUD01, CSALUD08, DIT, REC91, REC94, REC95, RECHM y RECH8-RECH11 | derived | derived | csv (consola, tabla 2) | |
| RECH4 es el registro de variables propias del país del listado del hogar; IDXH4 es su índice. Su 4.8 % no indica infidelidad | [V] | inferido | dhs-DHSG4-recode6-manual | 26 |
| Sesgo residual del conteo: HV130-HV139 (RECH1, 2009-2017), HV248-HV251 (RECH23), HV033/HV043 (RECH0) y V033/V043 (REC0111) caen como "propias" porque no están en los mapas VI ni VII. Sus etiquetas (p. ej. huérfanos y niños vulnerables, selección para el módulo de estatus de la mujer) y su estilo de nombre sugieren nombres de recodes DHS anteriores. Si lo son, los porcentajes de RECH1, RECH23, RECH0 y REC0111 son cotas inferiores | derived la lista; [C: inferido de diccionario; no hay mapa DHS-V en la colección] el origen | derived | csv, `kind = endes_only` | |
| El cruce es por nombre: no prueba que coincidan códigos, universos ni contenido | [P] | | | |
| DHS publica microdatos de Perú hasta 2012 (2009 con archivos `5I`; 2010 `61`, 2011 `6A`, 2012 `6I`). PE2013DHS y PE2014DHS figuran como encuestas completadas (con fecha de publicación) sin archivos de datos, y no hay encuestas de Perú posteriores a 2014. GE (GPS) solo 2009 en el rango 2009+ | [V] (API, no página) | inferido | API DHS (MCP), `list_dhs_surveys` y `list_dhs_datasets`, país PE, consultado y re-consultado 2026-11-11 | |
| Que `5I`/`6x` indique la versión del recode viene de la convención de nombres [CC][DD][VV][FF]; la tabla de códigos es una figura no extraída | [C: no leído en la fuente (figura)] | | dhs-DHSG4-recode7-manual | 12 |

## 2. Fidelidad por bloque (archivo ENDES ← registro DHS)

| bloque ENDES | qué conserva (derived) | qué falta o cambia (derived salvo marca) | propio de ENDES (derived) |
|---|---|---|---|
| RECH0 ← RECH0 | 33 nombres todos los años: HV001-HV005, HV021-HV026, HV040, HV042 | 14 DHS-VII ausentes (HV008A, HV045A-C, HV046, HV801-HV804, HV807*); **HV006, HV016, HV018, HV019 solo 2009-2017**; HV007 falta en 2018 | UBIGEO 2018-24, NCONGLOME, CODCCPP/NOMCCPP, LATITUDY/LONGITUDX (y LAT_CCPP/LONG_CCPP 2017), HV002A, HV005X (2015), HV033/HV043, ID1 |
| RECH1 ← RECH1 | 29 todos los años (HVIDX, HV101-HV103…) | HV140 (acta de nacimiento) solo 2009-2017 | 16 SH*; HV130-HV139 (2009-2017) |
| RECH23 ← RECH2+RECH3 | 70 todos los años (HV201…, HV270, HV271) | 21 DHS-VI/VII ausentes (lavado de manos HV230A-HV232Y, yodo HV234A, HV252, fumigación HV253*); 6 DHS-VII (HV201A, HV238A, HV243E, HV270A, HV271A, CHL0) | 126 SH* (p. ej. SH61P computadora, SH61Q internet, SHREGION); HV248-HV251 |
| RECH4 ← RECH4 | IDXH4 | — | 19 SH* (registro de variables del país por diseño DHS) |
| RECH5 / RECH6 ← RECH5 / RECH6 | 36 / 39 todos los años (HA*/HC* 1-73) | RECH5: HA70 (VI/VII) y HA21 (VII) ausentes. RECH6: HC17-HC18 (día/mes de medición) solo 2009-2017; DHS-VII HC1A, HC20, HC21, HC32A ausentes | 2024: HA56A/HA57A, HC56A/HC57A; 2020: HV005A |
| REC0111 ← REC01+REC11 | 90 todos los años (CASEID, V001-V005, V021-V026, V190/V191) | V006, V016 solo 2009-2017; V007 falta en 2018; 13 DHS-VII ausentes (V008A, V045A-C, V046, V105A, V169A/B, V170, V171A/B, V190A, V191A) | UBIGEO, NCONGLOME, MUJERES12A49 (2018-24), V005A (2020), HV005X (2015), V033/V043 |
| REC21 ← REC21 | 18 todos los años (BIDX, B0-B16) | DHS-VII B17-B20 ausentes | BD día de nacimiento (2015-24); BDD/BMM/BAA fecha de apertura de la historia (2017-24) |
| RE223132 ← REC22+REC31+REC32 | 117 todos los años, incluidos los arreglos V305_* y V307_* | V304_* solo 2009-2015, V304A_* 2009-2016, V323A 2009-2022, V3A00A-Z 2009-15 y 2017-20; 5 VI/VII ausentes (V302A, V3A08AA-AD) y 3 DHS-VII | ID1, V033, V043 |
| REC41 / REC42 ← REC41 / REC42 | 139 / 163 todos los años | REC41: 16 DHS-VII ausentes (M17A, M55, M74-M78J cuidado del recién nacido) y 3 VI/VII (M39A, M49Y, M55O); M50-M52 (solo mapa VI) ausentes. REC42: 8 DHS-VII (V418A, V463AA/AB, V463H-L) y 6 VI/VII (V412C, V414V, V414W, V469E/F/X) ausentes | REC41: M51A. REC42: V456A/V457A (2024), V414H1/H2 |
| REC43 ← REC43+REC4A (DHS-VII los separa) | 166 todos los años, incluidas H11-H15, H21-H22, H31-H34 | 84 DHS-VII ausentes: vacunas H50-H66, H9A, H80*, H1A, H37AA/AB/DA, HIDXA; H47 (VI/VII) ausente | vacunas en REC95 con nombres S45* (p. ej. S45PV1D pentavalente, S45NM1 neumococo); HIDX1 |
| REC44 ← REC44 | 30 todos los años (HWIDX, HW1-HW73) | — | HW56A/HW57A (2024) |
| CSALUD01/08, DIT, REC91/94/95, RECHM | ninguno con nombre Recode | — | todo propio (QS*, Q*, S*); RECH8-RECH11 (2009/2010-2013): salud de adultos y presión arterial en el módulo de hogar |

Fuente común de la tabla: `profiles/dhs_vs_endes_variables.csv` (columnas `estado`, `years_en_esperado`; páginas del mapa en
`map_page6`/`map_page7`). Que los nombres coincidan no prueba que coincidan códigos ni universos [P].

## 3. Preguntas específicas

**(i) IRA / ARI**

| afirmación | marca | tipo | fuente | pág. |
|---|---|---|---|---|
| Modelo DHS-6: 527 tos en las últimas 2 semanas; 528 (solo si tos) respiración más rápida o dificultad; 529 pecho / nariz / ambos / otro | [V] | inferido | dhs-DHSQ6-model-questionnaire-phase6 | 59 |
| El manual del entrevistador confirma que 528 se pregunta solo si hubo tos | [V] | inferido | dhs-DHSM1-interviewer-manual-dhs6 | 88 |
| Guide DHS-7: síntomas de ARI = respiración corta y rápida o difícil "chest-related" (h31b = 1 & h31c in 1,3); niños vivos menores de 5 (b5 = 1 & b19 < 60), últimas 2 semanas, archivo KR | [V] | literal parcial | dhs-DHSG1-guide-statistics-dhs7-2020 | 382 |
| Cambio de fase: en DHS-VI (y DHS-V tardías) la definición era tos más h31b = 1 & h31c in 1,3; en DHS-7 ya no incluye la tos. En DHS-V tempranas y DHS-IV era tos con respiración rápida (h31b = 1) | [V] | inferido | idem | 383 |
| Variables: H31, H31B, H31C, H31D, H31E, H32A-Z, H33, H34 están en REC43 en los 16 años 2009-2024 | derived | derived | `catalog/variables/` (consulta R) | |
| H31 solo toma los valores 0, 2 y 8 en el microdato de los 16 años: el código 1 (24 h) etiquetado no se usa | derived | derived | `catalog/levels.csv` | |
| B19 (edad en meses, DHS-VII) no existe en ENDES; la edad se calcula con V008 − B3 o HW1 | derived + [P] | | csv | |
| En ENDES 468A también va condicionada a la tos (ficha ira-eda §2), así que h31b = 1 & h31c ∈ {1,3} reproduce la definición **DHS-VI**. Si el cuestionario DHS-7 pregunta la respiración a todos los niños, no se sabe | [P]; [C: no leído en la fuente (no hay DHSQ7 en la colección)] | inferido | | |
| ENDES publica IRA en menores de 36 meses; DHS en menores de 5. Lo de DHS-8 no se verificó | [V] ENDES (ficha ira-eda §1); [C: no leído en la fuente] DHS-8 | | | |

**(ii) Diarrea**

| afirmación | marca | tipo | fuente | pág. |
|---|---|---|---|---|
| Modelo DHS-6, 514: diarrea en las últimas 2 semanas; 515 sangre en las deposiciones | [V] | inferido | dhs-DHSQ6-model-questionnaire-phase6 | 57 |
| Si la madre duda, el entrevistador DHS define la diarrea como "more than three runny stools per day" (la ficha INEI dice tres o más deposiciones) | [V] | literal | dhs-DHSM1-interviewer-manual-dhs6 | 86 |
| Guide DHS-7: h11 in 1,2 en niños vivos menores de 5 (b19 < 60), ventana de 2 semanas | [V] | literal parcial | dhs-DHSG1-guide-statistics-dhs7-2020 | 390 |
| ENDES: H11, H11B, H12A-Z, H13, H14, H15 en REC43 en 2009-2024 | derived | derived | `catalog/variables/` | |
| En 2009 la **etiqueta de valores** de H11 no trae el código 1 (24 h): solo 0, 2 y 8; 2010-2024 sí lo etiquetan. En el microdato, H11 toma solo 0, 2 y 8 en los 16 años, así que es un cambio de etiquetado, no de datos | derived | derived | `catalog/variables/`; `catalog/levels.csv` | |

**(iii) Hemoglobina y anemia**

| afirmación | marca | tipo | fuente | pág. |
|---|---|---|---|---|
| Niños 6-59 m, de facto (hv103 = 1), en hogares seleccionados (hv042 = 1), medidos (hc55 = 0); anemia si hc57 en 1:3 (<11 g/dl) | [V] | literal parcial | dhs-DHSG1-guide-statistics-dhs7-2020 | 440 |
| DHS ajusta por altitud del conglomerado (no de la vivienda), sin ajuste por debajo de 1 000 m. La fórmula está ilegible en el .txt | [V]; fórmula [C: OCR ilegible] | inferido | idem | 440 (fórmula), 441 (umbral y conglomerado), 445 |
| Mujeres: ajuste por tabaquismo además de altitud; sin dato de tabaco no se ajusta. Antes de febrero de 2019, V457/HA57 de DHS tenían mal las categorías de mujeres no embarazadas (hay que usar V456/HA56 en encuestas anteriores) | [V] | inferido | idem | 445 |
| El mapa DHS-VII etiqueta HA56 "altitude and smoking" y HC56/HW56 "altitude"; el manual DHS-VII describe HA56 solo por altitud | [V] | literal parcial | dhs-DHSG4-recode7-map (27, 32, 169); dhs-DHSG4-recode7-manual (34, 36) | |
| ENDES tiene HC53/55/56/57, HW53/55/56/57, HA53-HA57, V453/V455-V457, HV040 y HV042 en los 16 años. Las etiquetas ENDES de HA56 y V456 dicen solo "ajustado por altitud" | derived; [C: inferido de diccionario] que no haya ajuste por tabaco | derived | `catalog/variables/` | |
| 2024: HC56/HC57, HA56, HW56 y V456 llevan "RM 363-2022-MINSA" en la etiqueta; coexisten con HC56A/HC57A, HA56A/HA57A, HW56A/HW57A y V456A/V457A rotuladas "NUEVA DIRECTRIZ OMS 2024/RM 251-2024-MINSA" | derived (etiquetas SPSS) | derived | idem; [V] HW56A en endes-2024-Diccionario_-_REC44 | 1 (línea 54 del .txt) |

**(iv) Antropometría**

| afirmación | marca | tipo | fuente | pág. |
|---|---|---|---|---|
| HC70-HC73 se calculan con el patrón OMS de abril de 2006, con dos decimales implícitos (dividir entre 100); 9998 fuera de rango, 9999 faltante | [V] | inferido | dhs-DHSG4-recode7-manual | 37 |
| El mapa DHS-VII añade 9996 (talla), 9997 (edad en días) y 9998 (marcados) | [V] | literal | dhs-DHSG4-recode7-map | 33 |
| Guide: válidos si hc70 < 9990; base: niños vivos de 0-59 m (PR); marcadas como inválidas: HAZ fuera de ±6, WAZ < −6 o > +5, WHZ fuera de ±5 | [V] | inferido | dhs-DHSG1-guide-statistics-dhs7-2020 | 451-452 |
| ENDES: HC70-HC73 y HW70-HW73 (OMS), y HC5/HC8/HC11 y HW5/HW8/HW11 (sin «new WHO» en el mapa; que sean NCHS es [C: memoria del modelo]) en 2009-2024; los códigos 9996-9998 están en las etiquetas SPSS de HC70 en los 16 años | derived | derived | `catalog/variables/` | |
| No hay HC1A (edad en días, DHS-VII) en ENDES; HC1 sí | derived | derived | csv | |

**(v) Ponderación y diseño**

| afirmación | marca | tipo | fuente | pág. |
|---|---|---|---|---|
| HV005/V005: 8 dígitos con 6 decimales implícitos (dividir entre 1 000 000), **normalizados** para que lo ponderado iguale a lo no ponderado | [V] | inferido | dhs-DHSG4-recode7-manual | 21 |
| El manual de muestreo: los pesos normalizados no sirven para totales ni para datos combinados (el factor depende del país y del sexo); la sección 1.13.7 explica cómo desnormalizarlos | [V] | inferido | dhs-DHSM4-sampling-manual-dhs6 | 36 (1.13.5); 38 (1.13.7) |
| HV021 = UPM, HV022 = estrato para errores de muestreo, HV023 = estratificación del diseño | [V] | inferido | dhs-DHSG4-recode7-manual | 22 |
| ENDES: HV005, HV021-HV023 (RECH0) y V005, V021-V023 (REC0111) en los 16 años, con el mismo nombre. Otros: HV005X (2015), HV005A y V005A (2020), PESO15_AJUS (2015), PESO15_AMAS y PESOMEN12 (2016-24), QHCLUSTER (2014-24) | derived | derived | `catalog/variables/` | |
| No se sabe si los pesos INEI están normalizados como los de DHS; los marginales no traen la suma ponderada | [C: no leído en la fuente] | | `catalog/availability.csv` (sin suma) | |

**(vi) Geografía y GPS** (incluye el dato de Percy sobre coordenadas desplazadas)

| afirmación | marca | tipo | fuente | pág. |
|---|---|---|---|---|
| HV024 región (códigos propios del país); HV026 tamaño de localidad, que ya no está en el cuestionario núcleo DHS-VII pero sigue en el recode; HV040 altitud del conglomerado, usada para ajustar la anemia | [V] | inferido | dhs-DHSG4-recode7-manual | 22-23 |
| En DHS las coordenadas no van en el recode: son un archivo aparte (GE), con un registro por conglomerado (latitud, longitud, elevación) | [V] | inferido | dhs-DHSG1-guide-statistics-dhs7-2020 | 38 |
| Muestreo DHS-6: se toma un solo punto GPS por conglomerado, en su centro geográfico, buscando no comprometer la confidencialidad | [V] | inferido | dhs-DHSM4-sampling-manual-dhs6 | 46 |
| En encuestas con VIH, DHS mezcla los códigos de UPM y hogar | [V] | inferido | idem | 13 |
| Ninguno de los 8 documentos DHS ni de las fichas y diccionarios INEI describe un desplazamiento de coordenadas (se buscó displace, jitter, desplaz, aleatoriz, perturb, anonimi, GPS, coordenad; las coincidencias son de otro tema: desplazamiento de fechas de nacimiento, mezcla de códigos con VIH) | [V] (ausencia) | inferido | todos los `_txt/` | |
| La política DHS (hasta 2 km urbano, 5-10 km rural) solo está leída en el blog de DHS; el 1 % rural hasta 10 km sigue sin fuente leída | [V] el blog; [C: HTTP 403] el 1 % | | ficha `geografia.md` §5 | |
| Las coordenadas ENDES fueron desplazadas o aleatorizadas por anonimización, sin saber si eso puede cambiar el distrito | [C: dicho por Percy, no verificado en documento] | | | |
| Coordenadas distintas frente a conglomerados distintos (HV001) en RECH0: 2009 sin coordenadas; 2010-2011 1 132/1 132; 2012 1 426/1 426; 2013 1 421/1 426; 2014 1 447/1 558; 2015-2017 ≈ 1 976-2 026/3 170-3 175; 2018-2020 ≈ 3 862-4 169/3 253-3 254; **2021 3 254/3 254**; 2022-2024 ≈ 4 041-4 055/3 245-3 254 | derived | derived | `catalog/availability.csv`; `catalog/availability.csv` | |
| En 2015-2017 hay menos puntos que conglomerados (puntos compartidos) y en 2018-2020 y 2022-2024 más (varios por conglomerado); solo 2010-2012 y 2021 cuadran con "un punto por conglomerado" al estilo DHS. Cuadra con puntos de centro poblado. Los conteos no dicen nada sobre si hay desplazamiento | [P] | inferido | fila anterior | |

**(vii) PHQ-9 y salud mental**

| afirmación | marca | tipo | fuente | pág. |
|---|---|---|---|---|
| "depress", "PHQ" y "little interest" tienen 0 coincidencias en los 8 documentos DHS (modelo DHS-6, Recode VI/VII, Guide DHS-7, manuales) | [V] (ausencia) | inferido | `_txt/dhs-*.txt` | |
| Módulos opcionales DHS-7: accidentes, mortalidad, discapacidad, violencia, ablación, fístula, circuncisión, recién nacido, **enfermedades no transmisibles**, gasto de bolsillo. Salud mental no figura. Disciplina infantil y desarrollo infantil temprano son módulos MICS | [V] | inferido | dhs-DHSG1-guide-statistics-dhs7-2020 | 26 |
| Cuestionario de Salud 2013 y 2024: secciones 1-9 (hipertensión y diabetes, factores de riesgo de ENT, salud ocular y bucal de adultos, cáncer, TB, VIH, salud mental, salud bucal, ocular y mental de niños, antropometría y presión) | [V] | inferido | endes-2013-CUESTIONARIO_DE_SALUD_2013 (p4-30); endes-2024-CUESTIONARIO_DE_SALUD_ENDES_2024 (p4-31) | |
| Ninguna variable de CSALUD01, CSALUD08 ni DIT tiene nombre Recode (0 de 337, 109 y 60) | derived | derived | csv | |
| 2010-2013: RECH9 (diabetes, colesterol, hipertensión, lesiones, tabaco, alcohol…), RECH10 y RECH11 (presión arterial) en el módulo de hogar, sin ítems de ánimo ni depresión en las etiquetas. La edad de la población de RECH9 no se verificó | derived; [C: no leído en la fuente] la edad | derived | `catalog/variables/` | |

**(viii) Claves de unión y relación mujer/niño**

| afirmación | marca | tipo | fuente | pág. |
|---|---|---|---|---|
| DHS: HHID suele ser conglomerado + hogar y CASEID, conglomerado + hogar + línea; puede ser el número de cuestionario | [V] | inferido | dhs-DHSG4-recode7-manual | 21, 45 |
| BIDX numera la historia de nacimientos (1 = el último); B16 es la línea del niño en el hogar (solo vivos); HC0 indexa el listado del hogar; HWIDX indexa la historia de nacimientos (0-59 m) | [V] | inferido | idem | 35, 52, 54, 97 |
| ENDES conserva HHID, CASEID, HVIDX, BIDX, MIDX, HIDX, HWIDX, HC0, HA0, B16, IDXH4, V001-V003 y HV001-HV003 en los 16 años; QSNUMERO y QHCLUSTER en CSALUD (2014-24); ID1 (año) desde 2019 | derived | derived | `catalog/variables/` | |
| Cómo construye el INEI HHID y CASEID (largo, componentes) | [C: no leído en la fuente] | | | |

## 4. Veredicto sobre las hipótesis de Percy

| hipótesis | veredicto y evidencia | certeza | fuente y marca |
|---|---|---|---|
| (a1) "desde 2013 ENDES ya no reporta a DHS" | Coincide en parte con el catálogo DHS: microdatos de Perú solo hasta 2012; PE2013DHS y PE2014DHS figuran como completadas, sin archivos; nada después de 2014. Por qué y en qué términos se dejó de reportar no consta en ningún documento leído (Q025) | el catálogo: alta. El motivo y la fecha exacta: sin evidencia | [C: dicho por Percy, no verificado en documento]; [V] API DHS |
| (a2) el *recode* ENDES sigue la estructura de nombres de **DHS-VI**, no la de DHS-VII | **Sostenida.** 970/1 007 nombres comunes VI/VII presentes; 0 de los 159 nombres exclusivos del mapa VII, salvo 6 que el manual DHS-VI ya describe. Desviaciones de nombre: día/mes de entrevista y de medición suprimidos desde 2018, HV007/V007 faltan en 2018, arreglos con sufijo `_NN`, variables 2024 con sufijo A | alta para los módulos perfilados y para el nombre; no dice nada de códigos ni contenido | derived; [V] manual VI p26, 66-67 |
| (a3) el **contenido** (cuestionario) es fiel a DHS-VI y no a DHS-7, "salvo los módulos peruanos" | **Plausible, no demostrada.** Los cuestionarios individuales 2012 y 2024 tienen las mismas 10 secciones y las 1-8 siguen el orden de las 1-9 de DHS-6; pero ese orden no discrimina entre DHS-6 y DHS-7, porque no se leyó ningún cuestionario DHS-7 ni DHS-8. La IRA de ENDES reproduce la definición DHS-VI. Las desviaciones no son solo los módulos añadidos: mujeres de 12-49 (2024), indicadores en <36 m, "14 días", anemia MINSA 2022 y OMS 2024 (no DHS), vacunas en REC95 con nombres propios | moderada-baja: falta el término de comparación (DHSQ7/DHSQ8, Q024) | [V] secciones: endes-2012 (p5-60), endes-2024 (p5-72), dhs-DHSQ6 (p32-86); [V] "12 A 49 AÑOS" endes-2024 cuestionario individual p3 frente a "15 A 49" endes-2012 p2; [C: memoria del modelo] que DHS-7 conserve el orden de secciones de DHS-6; veredicto [P] |
| (b) el Cuestionario de Salud (CSALUD01/08) es un añadido peruano, no DHS | **Sostenida para la salud mental y para la forma del archivo:** no hay contenido de depresión ni PHQ en ningún documento DHS leído, la lista de módulos opcionales DHS-7 no trae salud mental, y ninguna variable usa nombres Recode. **Matiz:** DHS-7 ofrece un módulo opcional de enfermedades no transmisibles (temática parecida a las secciones 1-2; no se leyó, y no hay nombres DHS en ENDES), y las preguntas de salud de adultos y de presión arterial ya estaban en 2010-2013, dentro del hogar (RECH9-RECH11). DHS-8 no se revisó | alta para salud mental en DHS-6/7; moderada para "nada del módulo viene de DHS" (módulo ENT DHS-7 y DHS-8 sin leer) | [V] Guide p26 y búsqueda en `dhs-*.txt`; derived; veredicto [P] |

## 5. Discrepancias con las fichas previas (no se reescriben)

- `ira-eda.md` §5: lo que dice "fórmula de HC56/HC57 en 2024: no hallado" queda superado por evidencia derived. HC56/HC57 llevan la etiqueta "RM 363-2022-MINSA" y la variante OMS 2024 está en HC56A/HC57A (§3-iii). Sigue sin verificarse qué fórmula fija la RM 363-2022.
- `ira-eda.md` §6: lo de "Z × 100" y "9999" pasa a [V] para DHS (manual DHS-VII p37). Para ENDES sigue siendo inferido, porque el diccionario no lo declara.
- `diseno-y-pesos.md`, propuesta Q013 (combinar HV005): DHS normaliza los pesos y advierte que así no sirven para combinar años (DHSM4 p36). Hay que averiguar si el INEI hace lo mismo (Q020).
- `cuestionario-salud-phq9.md` §2 dice "no se sabe si el módulo existía antes de 2013". Lo de salud de adultos y presión sí existía en 2010-2013 (RECH9-11, derived); la salud mental no aparece.
- `geografia.md` §5: coincide (GE solo hasta 2009). Se añade [V] que DHS no pone las coordenadas en el recode (Guide p38).
- Ver además la sección «Revisión» (discrepancias halladas por el revisor).

## 6. Preguntas abiertas (ya registradas en `queries.yaml` como Q020-Q027)

- **Q020**: ¿HV005, V005 y PESO15_AMAS del INEI están normalizados (suma = n, como en DHS) o son factores de expansión? Prueba: suma ponderada por año con un script de marginales. Decide cómo combinar años (Q013).
- **Q021**: ¿LONGITUDX/LATITUDY están desplazadas? Prueba agregada sin publicar puntos: % de hogares cuyo punto cae fuera de su distrito UBIGEO (2018-2024), por área urbana o rural. Además, pedir al INEI el documento de anonimización. 2021 (un punto por conglomerado) merece una mirada aparte.
- **Q022**: desde 2018 faltan el día y el mes de entrevista (HV006, HV016, V006, V016) y de medición (HC17, HC18); solo queda el CMC. ¿Sirven BDD/BMM/BAA (apertura de la historia de nacimientos, 2017-24) como fecha de entrevista? Afecta a alinear la ventana de 14 días con exposiciones diarias.
- **Q023**: ¿HA56/V456 del INEI ajustan por tabaquismo? ¿Qué fórmula y qué puntos de corte fijan la RM 363-2022 y la RM 251-2024?
- **Q024**: conseguir los cuestionarios modelo DHS-7 y DHS-8 (DHSQ7, DHSQ8) para ver si la respiración rápida se pregunta a todos los niños, qué población usa DHS-8 para ARI y si el orden de secciones discrimina entre DHS-6 y DHS-7 (lo que falta para (a3)).
- **Q025**: ¿por qué PE2013DHS y PE2014DHS no tienen microdatos en DHS? ¿Cuál es su fase?
- **Q026**: parte resuelta en esta revisión (arreglos `_NN`, ítems "Sub", contenedor `_GROUP`, CASEID). Queda: nombres de recodes anteriores (HV130-HV139, HV248-HV251, HV033/HV043, V033/V043) y comparar códigos además de nombres.
- **Q027**: resuelta con evidencia derived: H11 (y H31) toman solo 0, 2 y 8 en el microdato de 2009-2024; lo de 2009 es solo la etiqueta de valores (§3-ii). Propuesta [P]: cerrarla en `queries.yaml`.

## 7. Documentos revisados

DHS: dhs-DHSQ6-model-questionnaire-phase6 (p32-86 secciones; p57, 59); dhs-DHSM1-interviewer-manual-dhs6 (p86, 88);
dhs-DHSM4-sampling-manual-dhs6 (p13, 36, 38, 46); dhs-DHSG4-recode6-manual (p26, 66-67); dhs-DHSG4-recode7-manual (p12, 21-23,
34-37, 45, 52, 54, 97); dhs-DHSG4-recode6-map y dhs-DHSG4-recode7-map (completos, vía script; p27, 32-33, 169); dhs-DHSG1-guide-statistics-dhs7-2020
(p26, 38, 382-383, 390, 440-441, 445, 451-452); búsqueda de depress/PHQ/displace en los 8. API DHS (MCP): encuestas y
datasets de PE. INEI: cuestionarios individuales 2012 (p2, 5-60) y 2024 (p3, 5-72); cuestionarios de salud 2013 y 2024
(secciones); endes-2024-Diccionario_-_REC44 (HW56A); búsqueda de anonimización en fichas y diccionarios. Derived:
`profiles/dhs_vs_endes_variables.csv`, `catalog/variables/`, `catalog/levels.csv`, `catalog/availability.csv`. Fichas contrastadas: diseno-y-pesos, cuestionario-salud-phq9, ira-eda, geografia.

## Revisión (opus high, 2026-11-11)

**Script y CSV (error real, corregido).** `scripts/dhs_vs_endes.R` leía el tipo de ítem del mapa con `[A-Z]+` y dejaba fuera
los 12 ítems de tipo "Sub" de cada mapa: V304A, V304, V305 y V307 (grupo repetido de anticoncepción) no entraban como
nombres Recode, y sus arreglos ENDES (V304_01…V307_17, 68 variables) caían como "propias". Además contaba el contenedor
REC31_GROUP como variable y asignaba CASEID al registro de hogar RECH0 (y lo daba por ausente). Cambios: tipo `[A-Za-z]+`;
se descartan los nombres `_GROUP`; CASEID se toma de los registros de mujer; los nombres ENDES `X_NN` cuentan como `X` si
`X` está en el Recode. Se re-ejecutó (la salida previa era reproducible byte a byte antes del cambio). Efecto: comunes
VI/VII 1 004 → 1 007, presentes 965 → 970, ausentes 39 → 37; RE223132 66.0 % → 96.7 %, REC0111 85.2 % → 85.3 %; RE223132
"todos los años" 115 → 117, ausentes 6 → 5; REC0111 89 → 90. Los "153 de 159" no cambian.

**Afirmaciones [V] revisadas: todas las filas con [V] (incluidas las mixtas), abriendo la página citada.** El resto se
confirmó tal cual. Corregidas:
- §1: los 6 nombres DHS-VII "presentes": el manual DHS-VI describe M62-M73 (p66-67) e IDXH4 (p26), no solo M63 y M64 (p66).
  Se añade que RECH4 es por diseño el registro de variables del país (p26).
- (i) p383: "antes de DHS-VI solo h31b = 1" era inexacto; DHS-V tardías ya usaban h31b & h31c, y solo las anteriores h31b.
- (iii) la altitud del conglomerado y el umbral de 1 000 m están en p441 y p445, no en p440; mapa: p27 (no 26-27).
  Se precisa "antes de febrero de 2019" y que afecta a mujeres no embarazadas.
- (v) la sección de desnormalización (1.13.7) está en p38, no solo en el índice; se añade el motivo (factor por país y sexo).
- (vii) la sección 8 del Cuestionario de Salud es salud bucal, ocular y mental de niños, no "salud infantil".
- (ii) H11 2009: la ausencia del código 1 es solo de la etiqueta; `catalog/levels.csv` muestra 0, 2 y 8 en todos los años.
- API DHS: re-consultada; se añade que 2013-2014 constan como completadas con fecha de publicación y nada posterior a 2014.
Ninguna [V] se bajó a [C]; se añadió [V] para "12 A 49 AÑOS" (2024 p3) frente a "15 A 49" (2012 p2).

**Números comprobados con `catalog/variables/`:** HV006, HV016, V006, V016, HC17, HC18 (y HV018, HV019, HV140)
existen en 2009-2017 y faltan en 2018-2024, en sus archivos esperados (RECH0, REC0111, RECH6, RECH1); HV007/V007 faltan solo
en 2018. En 2024 coexisten HC56/HC57 y HC56A/HC57A con las RM citadas (también HA56/HA56A/HA57A, HW56/HW56A, V456/V456A/V457A).

**Datos de Percy:** "coordenadas aleatorizadas" y "no reporta a DHS desde 2013" quedan en [C: dicho por Percy, no verificado
en documento]; no se halló documento que los respalde.

**Veredicto reescrito (§4):** se separa (a) en catálogo (a1), nombres del recode (a2, alta certeza) y contenido del
cuestionario (a3, moderada-baja: el orden de secciones no discrimina DHS-6 de DHS-7 y no se leyó DHSQ7/DHSQ8). (b) se
mantiene con certeza alta para salud mental y moderada en general.

**Discrepancias con otras fichas (para quien las mantenga; no se editaron):**
- `geografia.md` §2 dice que RECH0 no trae coordenadas en 2021 ni 2022; `catalog/availability.csv` sí las trae
  (2021: 3 254 puntos distintos, igual que los conglomerados; 2022: 4 041). Debe ajustarse §2 y la pregunta Q012(c).
  Este borrador también decía "2018-2024 ≈ 3 860-4 170" y omitía 2013 y 2021; corregido en (vi).
- `ira-eda.md` §2 y Q009(b): la incoherencia de rango y etiquetas de H11 se resuelve en el microdato: H11 y H31 solo toman
  0, 2 y 8 en 2009-2024 (`catalog/levels.csv`); el código 1 (24 h) nunca se usa.
- `ira-eda.md` §5: el diccionario RECH6 2024 no está en la colección, pero las etiquetas SPSS 2024 sí identifican HC56/HC57
  (RM 363-2022) y HC56A/HC57A (OMS 2024) (ya anotado en §5 de esta ficha).
- `cuestionario-salud-phq9.md` Q018: el perfil 2013 trae RECH9-RECH11 (salud de adultos y presión) pero ninguna etiqueta de
  ánimo o depresión; refuerza que la sección 7 de 2013 no está en el microdato perfilado como CSALUD.
- `diseno-y-pesos.md`: sin discrepancias; la fila [C] sobre reescalar pesos al combinar años tiene ahora el contraste DHS
  (DHSM4 p36, p38).

## Actualización 2026-12-08 (fase 1 sesión D, decisión D-4)

Se retiraron de `profiles/` los archivos que `catalog/` reemplaza. Las 22 citas a esos archivos ahora apuntan a su equivalente en `catalog/` (`dictionary_long.csv` → `catalog/variables/`; `marginals.csv` y `geo_presence.csv` → `catalog/availability.csv`; `levels.csv` → `catalog/levels.csv`). La regla R18 de `scripts/catalog_check.R` comprobó que los valores citados son idénticos: mismas filas, etiquetas, códigos, n y perdidos. No cambia ninguna afirmación de esta ficha.

## Actualización 2026-12-08 (fase 1 sesión E, RV-03 y RV-D2): los pesos del INEI sí traen suma

La afirmación «no se sabe si los pesos del INEI están normalizados; los marginales no traen la suma ponderada» quedó vieja. Desde la sesión B, `catalog/modules.csv` trae la suma, y desde RV-D2 informa `weight_n_pos`, `weight_sum_div1e6` y `weight_mean_pos` (media entre los pesos > 0; la media con ceros se retiró). [V: derived, `catalog/modules.csv`; `docs/revision/rv04_pesos.csv`]
- HV005 (RECH0) y V005 (REC0111): entre las filas con peso > 0 suman el número de esas filas (media 1,0000) en todos los años salvo 2013 (1,0136 y 1,0070); en 2009 y 2010 la diferencia es de 1,1 unidades o menos. Es decir, están normalizados tipo DHS.
- Peso de salud 15+ (CSALUD01): solo 2014 está normalizado; de 2015 a 2024 la media entre los pesos > 0 va de 1,025 a 1,155 y crece. Las fichas técnicas no dicen a qué total se normaliza (endes-2024-FICHA_TECNICA-ENDES_2024 p11): consulta Q038 al INEI.
- Consecuencia para juntar años: ver `weight_pooling_options` en los `spec.yaml` de `indicators/` (renormalizar por año o usar el peso tal cual, con la dirección del sesgo; lo decide el estudio). Resolución completa en Q020.

No cambia el texto revisado de arriba (salvo quitar la fuente `catalog/availability.csv` repetida en la lista de fuentes, RV-12); la fila afectada queda superada por esta nota.


## Actualización 2026-12-13 (lote lateral DHS, traspaso desde pe-bd-demography): archivos del INEI frente a los del DHS

Derived externo (pe-bd-demography@c11a334; digest respaldado como `traspaso-pbd-endes-replica_dhs_microdatos`; solo
agregados, los microdatos del DHS tienen licencia de usuario y no entran aquí). Con el mismo código, las 10 tasas
nacionales de mortalidad en la niñez por encuesta (5 tasas × periodos 0-4 y 0-9) calculadas con REC0111 + REC21 del
INEI y con IR/BR del DHS son **idénticas** en 1996, 2000, 2009, 2010, 2011 y 2012 (mismas mujeres: 28 951, 27 843,
24 212, 22 947, 22 517 y 23 888). En 2004-2006 hay las mismas 19 090 mujeres pero difieren hasta 0,16 por mil; en
2007-2008 el archivo del INEI trae 18 367 mujeres frente a 22 558 del DHS (Q044).
- Es evidencia de que, para B3, B5, B7, V005 y V008, REC0111 + REC21 equivalen a IR/BR en esos años. No prueba la
  equivalencia del resto de variables ni de la fecundidad. [P]
- Nota sobre Q024: el paquete de traspaso llama «Q024» a esta equivalencia; en este repo Q024 es otra consulta
  (cuestionarios modelo DHS-7 y DHS-8). Se anota aquí y no se mezcla.
- Método DHS para fecundidad por edad y mortalidad en la niñez, y su aplicación a la ENDES:
  `knowledge/facts/fecundidad-mortalidad-ninez-dhs.md`.
