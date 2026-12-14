---
id: fact-geografia
title: "ENDES: información geográfica en la base pública, secreto estadístico y GPS DHS"
status: reviewed
kind: fact
topic: geografia
authored: 2026-11-11
authored_by: "sonnet low (borrador); revisado por opus high 2026-11-11"
---

# Geografía, anonimización y política GPS

Leyenda: [V] leído en esa página; [C] sin ver en el texto; [P] propuesta. Páginas = marcador `=== PAGINA N ===` del .txt. `derived` = sale de un script del repo (archivo citado), no de un documento INEI. Esta ficha no reproduce coordenadas ni valores individuales.

## 1. Variables geográficas del módulo de hogar (RECH0) según los diccionarios

| afirmación | marca | tipo | fuente | pág. |
|---|---|---|---|---|
| UBIGEO "Código de Ubicación Ge(o)gráfica", de 6 caracteres (tipo AN en 2019, A en 2024). Que siga la estructura departamento-provincia-distrito no lo dice el diccionario | [V] longitud y tipo; [C] estructura | literal parcial | endes-2024-Diccionario_-_RECH0; endes-2019-DiccionarioHogar_-_RECH0 | 2 / 2 |
| UBIGEO también figura en el diccionario REC0111 de 2019 | [V] | literal | endes-2019-DiccionarioIndividual_-_REC0111 | 7 |
| HV001 conglomerado (rango 1:3175 en 2019 y 2024); HV004 "unidad última de muestreo" | [V] | literal parcial | endes-2024-Diccionario_-_RECH0; endes-2019-DiccionarioHogar_-_RECH0 | 1 |
| HV023 dominio (p1) y HV024 región (p2), ambos con rango 1:25 (ejemplo 13 = La Libertad) | [V] | literal parcial | endes-2024-Diccionario_-_RECH0 | 1-2 |
| HV025 área, rango 1:2; en el .txt solo se lee la etiqueta "2 Rural" | [V] parcial | | idem | 2 |
| HV026 lugar de residencia: capital o gran ciudad, pequeña ciudad, pueblo, campo | [V] | literal parcial | idem | 2 |
| HV040 "Altitud del conglomerado en metros", rango -24:5100 (2019 y 2024); en 2014 "Cluster altitude in meters" | [V] | literal | endes-2024-Diccionario_-_RECH0 (p2); endes-2019-DiccionarioHogar_-_RECH0 (p2); endes-2014-Diccionario_Hogar (p3) | ver fuente |
| NCONGLOME "Número de Conglomerado (proveniente del marco)", alfanumérico de 7 en 2024 | [V] | literal | endes-2024-Diccionario_-_RECH0 | 2 |
| CODCCPP código de centro poblado (4); NOMCCPP nombre del centro poblado (49 en 2024; 80 en 2019) | [V] | literal | idem; endes-2019-DiccionarioHogar_-_RECH0 | 2 |
| LONGITUDX y LATITUDY: "Longitud/Latitud del conglomerado" en 2024 (numéricas de 8); solo "Longitud/Latitud" en 2019 (numéricas de 13) | [V] | literal | endes-2024-Diccionario_-_RECH0; endes-2019-DiccionarioHogar_-_RECH0 | 2 |
| 2014: SHREGION "Región natural", SHPROVIN y SHDISTRI están en el registro "CS household variables" (variables propias del país); que ese registro sea el archivo RECH23 no lo dice el diccionario | [V] el registro; [C] la correspondencia con RECH23 | literal | endes-2014-Diccionario_Hogar | 15 |
| 2019: SHREGION (1:4), SHPROVIN y SHDISTRI están en el diccionario RECH23 | [V] | literal | endes-2019-DiccionarioHogar_-_RECH23 | 4 |
| Los diccionarios 2014 (hogar e individual) no listan UBIGEO, LONGITUDX, LATITUDY ni CCPP (búsqueda sin coincidencias) | [V] | inferido (ausencia) | endes-2014-Diccionario_Hogar; endes-2014-Diccionario_Individual | |
| Los diccionarios RECH0 2019 y 2024 no dicen la precisión de las coordenadas, si se refieren al centroide del centro poblado o al conglomerado, ni si están perturbadas | no hallado | | | |

## 2. Lo que traen los microdatos (contraste documentación vs microdato)

| afirmación | marca | fuente |
|---|---|---|
| RECH0 trae coordenadas en 2010-2024, no en 2009 (corregido 2026-11-11: el perfil previo omitía 2021-2022 por un filtro defectuoso). Los nombres cambian: `longitudx/latitudy` 2010-2016 y 2018-2021; `long_ccpp/lat_ccpp` 2017; `LONGITUDX/LATITUDY` 2022-2024 | derived | `catalog/availability.csv` |
| UBIGEO de distrito en RECH0 y REC0111 solo desde 2018 (no está en 2009-2017) | derived | `catalog/availability.csv` |
| RECH23 trae SHPROVIN y SHDISTRI en todos los años 2009-2024. El número de valores distintos es de unas pocas decenas por año, así que solos no son un ubigeo completo; son códigos relativos al nivel superior (confirmado 2026-11-11, ver Actualización) | derived (+ [P] interpretación) | `catalog/availability.csv` |
| Discrepancia documento vs microdato 1: el diccionario 2014 no lista coordenadas, pero el RECH0 2014 sí las trae | derived vs [V] ausencia | `catalog/availability.csv`; endes-2014-Diccionario_Hogar |
| Discrepancia documento vs microdato 2: el diccionario 2024 dice "del conglomerado", pero en 2010-2016 la etiqueta SPSS del microdato es "Longitud/Latitud centro poblado" y en 2017 las variables se llaman `*_ccpp` | derived vs [V] | `catalog/availability.csv`; endes-2024-Diccionario_-_RECH0 (p2) |
| Discrepancia documento vs microdato 3: en 2012 el número de coordenadas distintas coincide con los 1 426 conglomerados de la ficha (una coordenada por conglomerado). Desde 2018 el número de coordenadas distintas supera los 3 254 conglomerados programados de las fichas 2018-2024, lo que sugiere coordenadas de un nivel más fino (p. ej. centro poblado) y no una por conglomerado [P] | derived + [V] (conglomerados: endes-2012-Ficha_tecnica p2; endes-2024-FICHA_TECNICA-ENDES_2024 p4, cuadro 1; endes-2018-FichaTecnica p3) | `catalog/availability.csv` |

## 3. Dominios e inferencia

| afirmación | marca | tipo | fuente | pág. |
|---|---|---|---|---|
| Niveles de inferencia anual 2024: nacional, urbano, rural, Costa/Sierra/Selva, 24 departamentos y Callao | [V] | inferido | endes-2024-FICHA_TECNICA-ENDES_2024 | 7 |
| 2012: además Lima Metropolitana como dominio; no se menciona el Callao | [V] | inferido | endes-2012-Ficha_tecnica | 5 |
| Áreas muestrales: "sede" (capitales de departamento y los 43 distritos de Lima Metropolitana), resto urbano y rural | [V] | inferido | endes-2024-FICHA_TECNICA-ENDES_2024 | 3 |
| La distrital no es un dominio de diseño; el UBIGEO sirve para asignar covariables o exposiciones, no para inferencia distrital | [P] | inferido | | |

## 4. Secreto estadístico y anonimización

| afirmación | marca | tipo | fuente | pág. |
|---|---|---|---|---|
| Los cuestionarios de salud 2013 y 2024 llevan en la portada el amparo del D.L. N.º 604, secreto estadístico | [V] | literal parcial | endes-2013-CUESTIONARIO_DE_SALUD_2013; endes-2024-CUESTIONARIO_DE_SALUD_ENDES_2024 | 1 |
| La presentación promete que la información es estrictamente confidencial y en absoluta reserva | [V] | inferido | idem | 1 |
| Ni las fichas técnicas 2012-2024 ni los diccionarios de la colección describen qué se suprime, recodifica o perturba en la base pública. Se buscó anonimización, secreto estadístico, coordenadas, GPS, georreferencia y desplazamiento, sin coincidencias pertinentes | no hallado | | fichas y diccionarios en `_txt/` | |
| El repo prohíbe reidentificar y publicar coordenadas (regla interna, no del INEI) | [V] | inferido | CLAUDE.md del repo | |

## 5. Política GPS de The DHS Program (contexto, no INEI)

| afirmación | marca | tipo | fuente | acceso |
|---|---|---|---|---|
| Las coordenadas de los conglomerados se desplazan hasta 2 km en zona urbana y hasta 5-10 km en zona rural | [V] (página leída con WebFetch) | inferido | blog de The DHS Program, "Spatial Anonymization in Household Surveys", 24-02-2021: https://blog.dhsprogram.com/spatial-anonymization-at-the-dhs-program/ | 2026-11-11 |
| Desplazamiento rural hasta 5 km, más un 1 % de conglomerados rurales elegidos al azar hasta 10 km | [C: solo resumen de buscador; PDF y página dieron HTTP 403, no se pudo leer la fuente] | | https://dhsprogram.com/pubs/pdf/SAR14/SAR14.pdf; https://dhsprogram.com/Methodology/Protecting-the-Privacy-of-DHS-Survey-Respondents.cfm; https://dhsprogram.com/pubs/pdf/SAR7/SAR7.pdf | 2026-11-11 |
| El desplazamiento se restringe al país y a la unidad administrativa de la encuesta | [C] (no leído en ninguna página; el blog no lo trata) | | SAR7 (403) | 2026-11-11 |
| Precisión GPS de campo < 15 m | [C] (solo resumen de buscador del borrador) | | GPS-Data.cfm (403) | 2026-11-11 |
| La API de The DHS Program lista encuestas DHS de Perú hasta 2014 (PE2014DHS) y archivos de datos geográficos (GE) solo para 2000, 2004, 2007 y 2009 | [V] (consulta a la API de DHS) | inferido | API DHS: lista de encuestas y datasets de Perú, tipo GE | 2026-11-11 |
| Por tanto, para ENDES 2010-2024 DHS no publica GPS desplazado. La política DHS no se puede atribuir a LONGITUDX/LATITUDY de la base INEI: no consta que el INEI las desplace | [P] | inferido | filas anteriores | |

## Preguntas abiertas

- **Q008** (ubigeo en todos los años): respondida (derived). La columna UBIGEO existe en RECH0 y REC0111 solo desde 2018, pero el UBIGEO de distrito se reconstruye en 2009-2017 (2009 incluido) con HV024 + SHPROVIN + SHDISTRI; SHPROVIN y SHDISTRI son códigos relativos que, con HV024, sí forman el ubigeo completo (corregido 2026-11-11, ver Actualización). Lo que sigue abierto es la política de enlace distrital sin reidentificar (Q032).
- **Q012** (anonimización y coordenadas): ningún documento INEI de la colección explica la anonimización. Siguen abiertos: (a) si LONGITUDX/LATITUDY están desplazadas; (b) su nivel, porque el diccionario 2024 dice conglomerado y el microdato sugiere centro poblado (derived); (d) si publicarlas o derivarlas es compatible con el D.L. 604 (ver LEGAL.md). El 1 % de rurales hasta 10 km de DHS queda [C] hasta leer SAR7 o SAR14 en PDF.
- Nueva (id por asignar, propuesto Q019): conseguir el texto de SAR7 o SAR14 (DHS bloquea la descarga automática con 403). Percy puede bajarlos a mano a `../pe-inei-vault/` para leerlos con página.

## Documentos revisados

endes-2024-Diccionario_-_RECH0 (p1-2); endes-2019-DiccionarioHogar_-_RECH0 (p1-2); endes-2019-DiccionarioHogar_-_RECH23 (p4); endes-2019-DiccionarioIndividual_-_REC0111 (p7); endes-2014-Diccionario_Hogar (p2-3, 15) y endes-2014-Diccionario_Individual (búsqueda); fichas técnicas 2012-2024 y todos los diccionarios (búsqueda de anonimización); cuestionarios de salud 2013 y 2024 (portada); `catalog/availability.csv` (derived); blog de DHS (leído); SAR7, SAR14, Protecting-the-Privacy y GPS-Data.cfm (HTTP 403, solo fragmentos de buscador); API de The DHS Program (encuestas y datasets GE de Perú).

## Revisión (opus high, 2026-11-11)

- §1: SHREGION de 2014 está en el registro «CS household variables» (p15); su correspondencia con RECH23 queda en [C]. Se añaden RECH23 2019 (p4) y UBIGEO en REC0111 2019 (p7). Se anota el tipo de UBIGEO (AN en 2019, A en 2024).
- §2 (nueva): la fila [C] «pista del script» se reemplaza por un contraste derived con `catalog/availability.csv`, que registra tres discrepancias entre documentación y microdato (coordenadas de 2014 no documentadas; «conglomerado» frente a «centro poblado»; más coordenadas distintas que conglomerados desde 2018).
- §5: el borrador marcaba [V] cuatro afirmaciones DHS sacadas de un resumen de buscador. Solo «urbano hasta 2 km, rural hasta 5-10 km» pasa a [V], con el blog de DHS leído como fuente. El 1 %, la restricción administrativa y los 15 m bajan a [C] con su URL. Se añade que la API de DHS solo publica GPS de Perú para 2000-2009.
- Preguntas abiertas: se remapean a los ids reales de queries.yaml (Q008, Q012). La lectura del PDF de DHS queda como nueva propuesta.

## Actualización 2026-11-11 (post-contraste DHS y ubigeo)

Fuentes: `knowledge/derived/ubigeo-por-anio.md` (derived, `scripts/ubigeo_recover.R` →
`profiles/ubigeo_recovery_summary.csv`) y `knowledge/facts/dhs-vs-endes-contraste.md` (reviewed, §3-vi). Esta sección
no reproduce coordenadas ni códigos por conglomerado.

| afirmación | marca | fuente | pág. |
|---|---|---|---|
| **UBIGEO reconstruible.** `sprintf("%02d%02d%02d", HV024, SHPROVIN, SHDISTRI)` (hogar) o V024 + SPROVIN + SDISTRI (mujer) da el UBIGEO de distrito en el 100 % de los hogares de 2009-2017. En 2018-2024 coincide con la columna UBIGEO en el 99,93-100 % de los hogares (99,93-100 % de las mujeres); las discrepancias son 0-2 conglomerados enteros por año (Q029) | derived | `profiles/ubigeo_recovery_summary.csv` (`pct_ubigeo_reconstruible`, `pct_coincide_ubigeo_real`) | |
| HV024 coincide con los dos primeros dígitos del UBIGEO en el 100 % de los hogares de 2018-2024, lo que confirma la estructura departamento-provincia-distrito del UBIGEO (§1, que la dejaba en [C]) | derived | idem (`pct_coincide_dep`) | |
| SHPROVIN/SHDISTRI: "Province"/"District", 2 dígitos, sin etiquetas de valor, en el registro de variables propias del país; ningún diccionario dice que sean el código INEI, lo prueba la validación | [V] el diccionario; derived la validación | endes-2014-Diccionario_Hogar | 15 |
| Coordenadas de centro poblado en RECH0 en **2010-2024**, incluidos 2021 y 2022; no en 2009. Ninguna fila de esta ficha debe leerse como "faltan coordenadas en 2021-2022" | derived | `catalog/availability.csv`; `profiles/ubigeo_candidates.csv` | |
| Coordenadas distintas frente a conglomerados: 2010-2012 y 2021 cuadran con "un punto por conglomerado"; 2015-2017 tienen menos puntos y 2018-2020 y 2022-2024 más. Cuadra con puntos de centro poblado [P]; los conteos no dicen nada sobre desplazamiento | derived + [P] | contraste §3-vi; `catalog/availability.csv` | |
| Las coordenadas de ENDES están desplazadas o aleatorizadas por anonimización | [C: dicho por Percy, no verificado en documento] | | |
| Ninguno de los 8 documentos DHS ni de las fichas y diccionarios INEI de la colección describe un desplazamiento de coordenadas | [V] (ausencia) | todos los `_txt/` (contraste §3-vi; ubigeo-por-anio §1) | |
| Asignar el distrito por el centroide más cercano acierta en el 77,01-82,42 % de los hogares de 2018-2024 (95,46-96,71 % la provincia, 97,84-98,39 % el departamento). Mezcla posible desplazamiento con error del método, así que no mide el desplazamiento, pero descarta las coordenadas como fuente del distrito | derived | `profiles/ubigeo_recovery_summary.csv` (`pct_coord_centroide_cercano_*`) | |
| Las coordenadas de 2010-2017 casi nunca coinciden con las de 2018-2024 (≤ 1,6 % de hogares) y 2021 tiene una longitud máxima de -43,09, fuera del Perú (Q031) | derived | ubigeo-por-anio §3b, §4 | |
| DHS no pone coordenadas en el recode (archivo GE aparte); un solo punto GPS por conglomerado en su centro geográfico | [V] | dhs-DHSG1-guide-statistics-dhs7-2020 (p38); dhs-DHSM4-sampling-manual-dhs6 (p46) | |
| DHS estándar no trae geografía por debajo de región o dominio en los archivos finales; que ENDES traiga provincia y distrito es decisión del INEI | [V] la regla; [P] la lectura | dhs-DHSM4-sampling-manual-dhs6 | 41 |
| Riesgo: en 2009-2014 el 63-69 % de los distritos de la muestra tiene un solo conglomerado (46-49 % en 2015-2024); enlazar por distrito equivale ahí a enlazar por conglomerado. Política de enlace: decisión de Percy (Q032) | derived; [P] | ubigeo-por-anio §6 | |

Efecto sobre la [P] de §5 ("no consta que el INEI las desplace"): sigue sin documento; el dato de Percy queda con su
etiqueta. Q012 absorbe Q021 (ver `queries.yaml`). Catálogo oficial de ubigeos y equivalencias entre años: Q028 y Q030,
en coordinación con el repo hermano `pe-inei-ubigeos` (local, sin remoto).

## Actualización 2026-12-08 (fase 1 sesión D, decisión D-4)

Se retiraron de `profiles/` los archivos que `catalog/` reemplaza. Las 10 citas a esos archivos ahora apuntan a su equivalente en `catalog/` (`dictionary_long.csv` → `catalog/variables/`; `marginals.csv` y `geo_presence.csv` → `catalog/availability.csv`; `levels.csv` → `catalog/levels.csv`). La regla R18 de `scripts/catalog_check.R` comprobó que los valores citados son idénticos: mismas filas, etiquetas, códigos, n y perdidos. No cambia ninguna afirmación de esta ficha.

## Actualización 2026-12-08: coordenadas LONGITUDX/LATITUDY frente al estándar DHS (pedido de Percy, lote 1)

Percy sostiene que, como el INEI sigue los manuales DHS, las coordenadas traen el desplazamiento DHS. La evidencia no lo
confirma ni lo descarta, pero muestra que estas coordenadas **no son el producto GPS de DHS**.

| afirmación | marca | fuente | pág. |
|---|---|---|---|
| Desplazamiento DHS: urbano 0-2 km; rural 0-5 km, y 1 % de los puntos rurales hasta 10 km; dirección y distancia aleatorias; restringido al país y a la región de la encuesta (en algunas encuestas, a Admin2) | [V] | dhs-SAR7 | 9 |
| DHS asigna **un punto por conglomerado** (centro de la EA) y luego lo desplaza; el procedimiento lo aplica DHS | [V: según el informe del subagente] | dhs-SAR7 | 6-9 |
| Perú DHS 2000: restricción a nivel «DHS Region»; desplazamiento medio 1,03 km urbano y 2,52 km rural | [V] | dhs-SAR7 | 25 |
| The DHS Program publica GPS de Perú solo para 2000, 2004-06, 2007-08 y 2009 (PEGE…). En 2010-2012 figura «Not Collected» y en 2013-2014 los datos los distribuye el INEI | [V página de DHS; C: solo resumen de buscador para los códigos PEGE] | https://dhsprogram.com/what-we-do/survey/survey-display-434.cfm | |
| **Una coordenada por centro poblado, no por conglomerado.** En 2016-2024 cada conglomerado tiene tantas coordenadas como centros poblados (`CODCCPP`), y cada centro poblado tiene una. Urbano: 1 por conglomerado. Rural: 1,74-2,09 en promedio, hasta 13 | derived | docs/revision/rv17_coordenadas_ccpp.csv | |
| Excepción 2021: una coordenada por conglomerado también en lo rural (36,5 % de los rurales tiene igual número de coordenadas que de centros poblados) | derived | idem | |
| Etiquetas: «Longitud/Latitud centro poblado» en la etiqueta SPSS de 2010-2016; «Longitud/Latitud» en 2018-2020; «… del conglomerado» en la etiqueta SPSS de 2021-2022 y en los diccionarios PDF de 2019, 2021, 2023 y 2024. La etiqueta «del conglomerado» contradice los datos de 2022-2024 (una coordenada por centro poblado) | derived (etiquetas); [V] diccionarios | catalog/variables/RECH0.csv; endes-2021-dicc-Diccionario_-_RECH0; endes-2024-Diccionario_-_RECH0 | |
| No hay coordenadas en 2009 ni en 2017. La precisión es de 8-11 decimales | derived | docs/revision/rv17_coordenadas.csv | |
| Frente a los límites distritales INEI (DISTRITO.gpkg de la bóveda del arnés), cada año cae en el distrito declarado el 95,7-99,4 % de los conglomerados urbanos y el 93,8-98,8 % de los rurales; en la provincia, ~99,3-100 % | derived | rv17_coordenadas.csv | |
| Los puntos urbanos fuera de su distrito están a una mediana de 0,3-0,9 km del polígono declarado, con un P95 de 1,9-2,6 km en la mayoría de años. Es compatible con un desplazamiento de ≤ 2 km, pero también con errores de límite o de GPS | derived | idem | |
| Los puntos rurales fuera de su distrito están a una mediana de 2-7,5 km. Cada año hay 1-11 a más de 10 km, más allá del tope DHS. Además hay outliers de cientos de km, probablemente errores de codificación | derived | idem | |
| Ningún documento INEI de la colección dice el nivel de las coordenadas, el sistema de referencia ni si se desplazan | [V ausencia] | diccionarios RECH0 2019-2024; fichas; Apéndices A | |

**Lectura [P]:**
- Las coordenadas de la ENDES las produce y publica el INEI, una por centro poblado (salvo 2021).
- El desplazamiento DHS está definido para un punto por conglomerado que publica DHS, y para Perú DHS no publica GPS desde 2010.
- La prueba con límites distritales no puede distinguir «sin desplazar» de «desplazado ≤ 2 km urbano». Lo rural no encaja con el
  tope DHS de 10 km.
- Tratar las coordenadas como «desplazadas según DHS» es un supuesto sin respaldo. Se pregunta al INEI (lote 1, pregunta 5).
- Mientras tanto, cualquier uso a escala fina (distancia a un establecimiento, ráster) se trata como si pudiera tener error de
  hasta varios km.
- Nunca se publican coordenadas (CLAUDE.md).

**Distrito 99 de Satipo (Q033):** ya está trabajado en el repo hermano `C:\unofficial-pe-inei-catalog\pe-inei-ubigeos`
(`R/14_areas_especiales.R`, tabla `ubigeo_areas_especiales`):
- 120699 es un «área especial de marco» que no existe en el Directorio INEI 2025.
- En 2013 se codificó como 120609.
- Puente por defecto a Pangoa (120606) [C], con sensibilidad a Mazamari o a la provincia 1206.
- Hipótesis: un ámbito sin delimitar Mazamari-Pangoa, con parte en el actual Vizcatán del Ene [C: no está en ninguna norma ni
  documento INEI].
- La pregunta al INEI se reduce a confirmar esa hipótesis.

### Decisión L1-3 (Percy, 2026-12-08, puerta `lote1-evidencia`)

Regla del catálogo para `LONGITUDX`/`LATITUDY` (`docs/decisions/lote1-evidencia_decisiones.md`):
- Son coordenadas de centro poblado publicadas por el INEI, de precisión incierta: pueden tener error o desplazamiento de
  varios km, y ningún documento lo describe.
- El distrito se asigna **siempre por código** (`UBIGEO`, o `HV024` + `SHPROVIN` + `SHDISTRI`), nunca por coordenadas.
- Los usos finos (distancia a un establecimiento, ráster) llevan análisis de sensibilidad con buffers de 2 km en lo urbano y
  de 5-10 km en lo rural (guía DHS SAR 8).
- Nunca se publican (tampoco min/max ni coordenadas agregadas en celdas pequeñas).
