---
id: derived-ubigeo-por-anio
title: "ENDES 2009-2024: UBIGEO de distrito por año, cómo reconstruirlo desde columnas DHS y validación"
status: draft
kind: derived
topic: geografia
authored: 2026-11-11
authored_by: "opus high"
script: scripts/ubigeo_recover.R
outputs: [profiles/ubigeo_candidates.csv, profiles/ubigeo_recovery_summary.csv]
---

# UBIGEO por año: reconstrucción y validación

Leyenda: [V] leído en esa página (marcador `=== PAGINA N ===` del .txt en `../pe-inei-vault/endes/sources/_txt/`);
[C: motivo] sin verificar; [P] propuesta. `derived` = número que sale de `scripts/ubigeo_recover.R`
(archivo `profiles/ubigeo_recovery_summary.csv`, columnas year | nivel | metrica | valor). La validación se hizo
registro a registro en memoria; este documento y los CSV solo contienen agregados por año: ningún código por
conglomerado, hogar o persona, ni coordenadas.

## 0. Respuesta corta

Percy tiene razón en lo esencial. El UBIGEO de distrito se reconstruye en **todos** los años 2009-2017 como
`sprintf("%02d%02d%02d", HV024, SHPROVIN, SHDISTRI)` (hogar) o `V024 + SPROVIN + SDISTRI` (mujer). Matiz: no es
un rasgo de los años «DHS» anteriores a 2013. Esas columnas existen en los 16 años, 2009-2024; lo que cambia en
2018 es que el INEI **añade** la columna UBIGEO ya armada. En 2018-2024 la reconstrucción coincide con el UBIGEO
real en el 99,93-100 % de los hogares. Los desacuerdos son de 0 a 2 conglomerados enteros por año.

## 1. Qué columna es qué (documentación)

| afirmación | marca | tipo | fuente | página o archivo |
|---|---|---|---|---|
| HV024 "Region", códigos 1 Amazonas … 7 Callao … 15 Lima … 25 Ucayali (24 departamentos más Callao, en el orden alfabético del código INEI de departamento) | [V] | literal | endes-2014-Diccionario_Hogar | p3 |
| HV024 y HV023 tienen las mismas 25 etiquetas en todos los años 2009-2024 del diccionario SPSS | derived | derived | catalog/variables/ | columna codes |
| HV024 = HV023 en el 100 % de los hogares de cada año (dominio de la muestra = departamento) | derived | derived | ubigeo_recovery_summary.csv | pct_hv023_igual_hv024 |
| Que el código HV024 sea idéntico a los 2 primeros dígitos del UBIGEO INEI | derived | derived | ubigeo_recovery_summary.csv | pct_coincide_dep = 100 % en 2018-2024 |
| HV024 no separa Lima Metropolitana de Lima Provincias: 15 = departamento de Lima completo. Lima Metropolitana solo aparece en SHREGION (región natural, código 1) | [V] etiquetas; [P] lectura | inferido | endes-2014-Diccionario_Hogar | p3 (HV024), p15 (SHREGION) |
| DHS: HV024 "Region of residence … Codes are country-specific"; HV023 es la estratificación del diseño | [V] | literal parcial | dhs-DHSG4-recode6-manual | p16 |
| DHS: V024 es copia de V101 (región de facto); V139 es región de jure | [V] | inferido | dhs-DHSG4-recode6-manual | p41, p42, p44 |
| DHS: RECH3 = "All single occurrence country-specific variables relating to the household"; REC91 = idem para la entrevistada | [V] | literal | dhs-DHSG4-recode6-manual | p26 (RECH3), p122 (REC91); recode7: p32, p135 |
| El archivo ENDES RECH23 junta la sección estándar RECH2 (p. ej. HV235) y la propia del país RECH3 (SH*) | [C: inferido de diccionario] | inferido | profiles/ubigeo_candidates.csv (HV235 y SHPROVIN en RECH23) | |
| SHPROVIN "Province" y SHDISTRI "District", numéricas de 2 dígitos, sin etiquetas de valor, en el registro de variables propias del país (hogar) | [V] | literal | endes-2014-Diccionario_Hogar | p15 |
| SPROVIN y SDISTRI, iguales, en el archivo individual | [V] | literal | endes-2014-Diccionario_Individual | p120 |
| 2019: SPROVIN rango 1:20; SDISTRI rango 1:43 (máximos coherentes con códigos relativos: 20 provincias en Áncash y 43 distritos en la provincia de Lima) | [V] rangos; [C: memoria del modelo] los máximos INEI | literal parcial | endes-2019-Diccionarioindividual_-_REC91 | p1 |
| 2019: SHPROVIN y SHDISTRI en el diccionario RECH23 (sin rango impreso) | [V] | literal | endes-2019-DiccionarioHogar_-_RECH23 | p4 |
| Ningún diccionario INEI de la colección dice que SHPROVIN/SHDISTRI sean el código INEI de provincia o de distrito; es una inferencia que valida §3 | no hallado | | diccionarios 2014, 2019 y 2024 | |
| Los únicos diccionarios INEI de 2009-2017 en la colección son los de 2014; los demás años se leen del diccionario SPSS embebido en los .sav | [V] | inferido | manifests/sources.yaml (ids endes-2014-Diccionario*) | |
| UBIGEO aparece como columna en RECH0 y REC0111 solo desde 2018 | derived | derived | profiles/ubigeo_candidates.csv | rol «ubigeo de distrito» |
| CODCCPP (código de centro poblado, 4 caracteres) y NOMCCPP existen en RECH0 desde 2016 | derived; [V] 2019 y 2024 | literal | ubigeo_candidates.csv; endes-2019-DiccionarioHogar_-_RECH0 | p2 |
| El código 99 de SHDISTRI aparece en Junín, provincia 06, y coincide con el UBIGEO real 120699. Parece el código INEI de un área en controversia de límites (Mazamari-Pangoa) | derived la coincidencia; [C: memoria del modelo] el significado | | ubigeo_recovery_summary.csv | |
| DHS estándar: los archivos finales no traen información geográfica por debajo de región o dominio. Que ENDES traiga provincia y distrito es una decisión del INEI | [V] la regla DHS; [P] la lectura | inferido | dhs-DHSM4-sampling-manual-dhs6 | p41 |
| DHS: un solo punto GPS por conglomerado, tomado en su centro geográfico, "greatly reduces the chance of compromising confidentiality" | [V] | literal parcial | dhs-DHSM4-sampling-manual-dhs6 | p46 |
| Nomenclatura DHS: el cuestionario modelo solo identifica nombre del lugar y número de conglomerado ("This section should be adapted for country-specific survey design") | [V] | literal parcial | dhs-DHSQ6-model-questionnaire-phase6 | p5, p29 |
| Ningún diccionario INEI ni manual DHS de la colección menciona desplazamiento, aleatorización o perturbación de coordenadas. Se buscaron desplaz, aleatoriz, perturb, displace, jitter, offset, GPS y georref | no hallado | | todos los `_txt/` | |
| Marco muestral: CPV 2007 + SISFOH 2012-2013 hasta 2019; desde 2020-2021, CPV 2017 | [V] | inferido | endes-2017-FichaTecnica, endes-2019-FichaTecnica, endes-2020-FichaTecnica, endes-2021-FICHA_TECNICA_ENDES_2021 | p2 |

## 2. Columnas por año (inventario completo en `profiles/ubigeo_candidates.csv`)

| años | departamento | provincia | distrito | centro poblado | UBIGEO armado | coordenadas |
|---|---|---|---|---|---|---|
| 2009 | HV024 (RECH0), V024 (REC0111) | SHPROVIN (RECH23), SPROVIN (REC91) | SHDISTRI (RECH23), SDISTRI (REC91) | no | no | no |
| 2010-2015 | idem | idem | idem | no | no | longitudx/latitudy (RECH0) |
| 2016 | idem | idem | idem | CODCCPP, NOMCCPP | no | longitudx/latitudy |
| 2017 | idem | idem | idem | CODCCPP, NOMCCPP | no | long_ccpp/lat_ccpp |
| 2018-2024 | idem | idem | idem | CODCCPP, NOMCCPP | UBIGEO (RECH0, REC0111) | longitudx/latitudy o LONGITUDX/LATITUDY, **también en 2021 y 2022** |

Todo derived (`profiles/ubigeo_candidates.csv`, que parte de `catalog/variables/`). Corrección a
`knowledge/facts/geografia.md` §2: RECH0 sí trae coordenadas en 2021 y 2022 ("Longitud/Latitud del conglomerado",
según `dictionary_long.csv` y `marginals.csv`, hoy `catalog/variables/` y `catalog/availability.csv`). El antiguo
`profiles/geo_presence.csv` (retirado en D-4) las omitía porque `scripts/profile.R`
filtra con `grepl("^Q008", group)`, y en esas filas el grupo empieza por `D0-1:…;Q008:…`. Es un fallo del filtro, no
de los datos [P: corregir profile.R en otra tarea].

## 3. Resultados (derived, `profiles/ubigeo_recovery_summary.csv`)

### 3a. Validación donde existe UBIGEO real (2018-2024)

| año | % hogares que coinciden | conglomerados discrepantes | % mujeres que coinciden (REC0111) | % provincia y % distrito |
|---|---|---|---|---|
| 2018 | 99,97 | 1 | 99,98 | 100 / 99,97 |
| 2019 | 100,00 | 0 | 100,00 | 100 / 100 |
| 2020 | 100,00 | 0 | 100,00 | 100 / 100 |
| 2021 | 99,93 | 2 | 99,94 | 99,96 / 99,93 |
| 2022 | 99,93 | 2 | 99,93 | 99,96 / 99,93 |
| 2023 | 99,96 | 1 | 99,97 | 100 / 99,96 |
| 2024 | 100,00 | 0 | 100,00 | 100 / 100 |

El departamento coincide en el 100 % de los hogares todos los años. Las discrepancias abarcan siempre conglomerados
enteros (de 10 a 15 hogares), no hogares sueltos. De los 6 conglomerados discrepantes, 2 cambian de provincia
(uno en 2021 y otro en 2022) dentro del mismo departamento, y 4 solo cambian de distrito. Ninguno cambia de
departamento (`n_conglomerados_discrepantes_otra_provincia`, `_otro_departamento`). No sabemos cuál de las dos
fuentes acierta (Q029).

### 3b. Reconstrucción 2009-2017

| año | hogares | % UBIGEO completo reconstruible | % solo dep. + prov. | distritos distintos | % hogares cuyo código existe como UBIGEO real en 2018-2024 |
|---|---|---|---|---|---|
| 2009 | 27 709 | 100 | 0 | 611 | 94,45 |
| 2010 | 27 756 | 100 | 0 | 595 | 95,44 |
| 2011 | 27 709 | 100 | 0 | 582 | 95,75 |
| 2012 | 28 376 | 100 (1 hogar con una pieza fuera de rango, `n_no_reconstruible`) | 0 | 649 | 94,78 |
| 2013 | 28 324 | 100 | 0 | 628 | 95,16 |
| 2014 | 30 361 | 100 | 0 | 661 | 95,08 |
| 2015 | 36 692 | 100 | 0 | 878 | 96,30 |
| 2016 | 36 647 | 100 | 0 | 877 | 96,25 |
| 2017 | 36 595 | 100 | 0 | 876 | 96,25 |

- Coherencia interna: un solo distrito por conglomerado en el 100 % de los conglomerados (99,91 % en 2009).
  La reconstrucción de la mujer (V024 + SPROVIN + SDISTRI) coincide al 100 % con la del hogar al unir por HHID.
- Entre el 4 y el 6 % de los hogares de 2009-2017 tiene un código que no aparece como UBIGEO real en 2018-2024
  (44-86 códigos distintos por año). En todos ellos el par departamento + provincia sí existe. Lo más probable
  es que sean distritos que la muestra 2018-2024 no visitó, aunque no se descartan códigos que cambiaron. Sin el
  catálogo oficial del INEI no se puede cerrar (Q028, Q030).
- Las coordenadas son una pista débil. Solo entre el 0 y el 1,6 % de los hogares de 2010-2017 tiene una coordenada
  idéntica (4 decimales) a una de 2018-2024, frente al 54-97 % entre los años 2018-2024. Las coordenadas cambiaron
  de una época a otra, incluso en 2018-2019, que comparten el marco CPV 2007 con 2017 [P: otra fuente o un
  desplazamiento distinto]. Entre los pocos hogares emparejados, la reconstrucción coincide en el 88-100 %.

### 3c. Unión con otros archivos

| afirmación | marca | fuente |
|---|---|---|
| RECH0 y RECH23 se unen por HHID al 100 % todos los años; RECH23 tiene una fila por hogar (0 HHID duplicados) | derived | pct_rech0_con_rech23, n_hhid_duplicados_rech23 |
| CASEID = HHID (15 caracteres) + línea (3); al quitar los 3 últimos caracteres, el 100 % de las mujeres encuentra su hogar en RECH0 | derived; [V] etiqueta "HHID + V003" en el SPSS de 2012 | pct_hhid_desde_caseid_en_rech0 |
| REC43, REC44 y REC21 se unen a REC0111 por CASEID al 100 %; CSALUD01 (2014+), RECH1 y RECH6 se unen a RECH0 por HHID al 100 % | derived | métricas `union pct_*_enlazable` |
| En 2018 y 2019, REC91 cubre solo el 97,56 % y el 96,31 % de REC0111. Para esas mujeres el UBIGEO sale del hogar (HHID) o de la columna UBIGEO | derived | pct_rec0111_con_rec91 |
| HV001 no numera 1..n en todos los años: en 2010, 2011, 2013-2015, 2019, 2020 y 2022-2024 su máximo supera el número de conglomerados del año. No hay que tratar el mismo HV001 en años distintos como la misma unidad | derived; regla del CLAUDE.md global | `max_hv001` frente a `n_conglomerados` |

**Regla de reconstrucción [P]:** el UBIGEO se construye en el hogar
(`RECH0[HHID, HV024] ⋈ RECH23[HHID, SHPROVIN, SHDISTRI]`) y se lleva a la mujer y a los niños por
`HHID = substr(CASEID, 1, nchar(CASEID) - 3)` (CASEID sin espacios de relleno), y a CSALUD01 y RECH* por HHID.
En 2018-2024 se usa la columna UBIGEO cuando existe y la reconstrucción sirve de control.

## 4. Coordenadas como fuente del UBIGEO: no usarlas

Percy indica que las coordenadas de ENDES fueron desplazadas por anonimización [C: dicho por Percy, no hallado en
ningún documento de la colección]. Prueba sin polígonos: en 2018-2024, cada coordenada se asignó al centroide
(media de coordenadas) más cercano entre los UBIGEO reales de los otros años.

| año | % mismo distrito | % misma provincia | % mismo departamento |
|---|---|---|---|
| 2018 | 82,15 | 96,41 | 97,84 |
| 2019 | 82,42 | 96,71 | 98,01 |
| 2020 | 81,29 | 96,38 | 97,99 |
| 2021 | 77,01 | 95,46 | 97,86 |
| 2022 | 81,71 | 96,67 | 98,29 |
| 2023 | 81,83 | 96,69 | 98,32 |
| 2024 | 79,30 | 96,16 | 98,39 |

Aproximadamente 1 de cada 5 hogares quedaría en otro distrito, y alrededor del 2 % en otro departamento. Esta prueba
mezcla el posible desplazamiento con el error del método del centroide (distritos de forma irregular o grandes),
así que no mide el desplazamiento. Sí basta para descartar las coordenadas como fuente primaria del distrito.
`marginals.csv` muestra además una longitud máxima de -43,09 en 2021, fuera del rango del Perú [P: valor anómalo].

## 5. Límites

- Centro poblado: CODCCPP solo desde 2016. Antes de 2016 no hay código de centro poblado, solo coordenadas
  (2010-2015), que no sirven para esto (§4).
- Cambios de ubigeo: los códigos reconstruidos son los que el INEI asignó ese año. Las creaciones de provincias y
  distritos (p. ej. la provincia de Putumayo, separada de Maynas en 2014 [C: memoria del modelo]) hacen que un mismo
  territorio tenga códigos distintos según el año. Para series se necesita una tabla de equivalencias a una base
  fija (Q030).
- 2009 no trae coordenadas, así que no tiene la validación por coordenadas. La reconstrucción por códigos sí está
  completa.
- 2009-2014 tienen muestras más chicas (1 132-1 558 conglomerados y 582-661 distritos). No hay inferencia
  distrital: el distrito sirve para asignar covariables o exposiciones, no como dominio (ver geografia.md §3).

## 6. Riesgo de reidentificación al enlazar por distrito (LEGAL.md)

| afirmación | marca | fuente |
|---|---|---|
| En 2009-2014, entre el 63 y el 69 % de los distritos de la muestra tiene un solo conglomerado (33-39 % de los hogares); en 2015-2024, entre el 46 y el 49 % (15-17 % de los hogares). Allí, enlazar por distrito equivale a enlazar por conglomerado | derived | `riesgo pct_distritos_con_un_conglomerado`, `pct_hogares_en_distritos_un_conglomerado` |
| Ningún distrito tiene menos de 10 hogares en la muestra, pero sí lo tendrán los cruces de distrito por subgrupo (edad, desenlace) | derived; [P] | `riesgo pct_distritos_menos_de_10_hogares` = 0 |
| Unir ENDES con otras fuentes a nivel de distrito aumenta el riesgo de reidentificación; solo con agregados y sin celdas pequeñas | [V] norma interna | LEGAL.md (fila Ley 29733) |

Qué hacer [P, a decidir por Percy (Q032)]: (1) el UBIGEO reconstruido vive solo en la bóveda o en memoria, nunca
en un CSV del repo; (2) el enlace distrital se usa para **traer** covariables al hogar (clima, pobreza, oferta
de servicios), no para publicar resultados por distrito; (3) toda tabla publicada se agrega a provincia,
departamento o estrato, o suprime celdas con n < 10 (o un umbral más alto en distritos de un solo conglomerado);
(4) no se publican CODCCPP, NOMCCPP ni coordenadas, ni derivados que las reconstruyan.

## 7. Preguntas abiertas propuestas (no se editó queries.yaml)

> Nota 2026-11-11: los ids de esta sección se renumeraron para no chocar con Q020-Q027 (DHS): sus Q020-Q024 son ahora Q028-Q032 en `queries/queries.yaml`. Además, el error de `profile.R` que omitía las coordenadas de 2021-2022 ya está corregido (coordenadas existen en 2010-2024).
- **Q028**: Validar los UBIGEO reconstruidos 2009-2017 contra el catálogo oficial de ubigeos del INEI vigente cada
  año. Hace falta autorización para descargarlo y su URL oficial [C: no buscada]. Medir el % de códigos válidos y
  cuáles de los 44-86 códigos por año no vistos en 2018-2024 existen.
- **Q029**: En 2018 (1 conglomerado), 2021 (2), 2022 (2) y 2023 (1), la columna UBIGEO no coincide con
  HV024 + SHPROVIN + SHDISTRI. ¿Cuál es la correcta? Consultar al INEI, o desempatar con CODCCPP + NOMCCPP frente al
  directorio de centros poblados.
- **Q030**: ¿Qué tabla de equivalencias usar para llevar los ubigeos de 2009-2024 a una base territorial fija
  (creación de distritos y provincias, p. ej. Putumayo 2014, y códigos de áreas en controversia como 120699)?
- **Q031**: ¿Por qué las coordenadas de 2010-2017 casi nunca coinciden con las de 2018-2024 (≤ 1,6 % frente al
  54-97 % entre años 2018-2024), si 2017-2019 comparten el marco CPV 2007? ¿Hubo desplazamiento distinto por
  periodo? (Complementa Q012.) ¿Qué es la longitud de -43,09 de 2021?
- **Q032** (decisión de Percy): política de enlace distrital. Dónde vive el UBIGEO reconstruido, qué nivel mínimo
  de agregación se publica y qué umbral de celda se aplica, en especial en distritos de un solo conglomerado.

## Documentos revisados

endes-2014-Diccionario_Hogar (p3, p15); endes-2014-Diccionario_Individual (p2, p120); endes-2019-DiccionarioHogar_-_RECH0
(p1-2), _-_RECH23 (p4); endes-2019-Diccionarioindividual_-_REC91 (p1); endes-2024-Diccionario_-_RECH0 (p1-2);
dhs-DHSG4-recode6-manual (p14, p16, p26, p38, p41-44, p122); dhs-DHSG4-recode7-manual (p20, p22, p32, p44, p135);
dhs-DHSQ6-model-questionnaire-phase6 (p5, p29); dhs-DHSM4-sampling-manual-dhs6 (p41, p46);
dhs-DHSG1-guide-statistics-dhs7-2020 (p38); fichas técnicas 2017-2021 (p2, marco muestral); búsqueda de
desplazamiento de coordenadas en todos los `_txt/`.

## Validación contra el catálogo oficial (Q028, 2026-11-11)

`scripts/ubigeo_validar_catalogo.R` valida el UBIGEO reconstruido contra el catálogo de `pe-inei-ubigeos`
(repo hermano local, solo lectura; función `validar_reconstruccion()`). Resultado `derived`
(`profiles/ubigeo_validacion_catalogo.csv`, `profiles/ubigeo_validacion_codigos.csv`):

| Hallazgo | Marca | Tipo | Fuente |
|---|---|---|---|
| El código existe en el catálogo en 99,68-100 % de hogares y mujeres cada año 2009-2024 | [V] | derived | `profiles/ubigeo_validacion_catalogo.csv` |
| Código `120699` (SDISTRI = 99): no existe en el catálogo; todos los casos están en el departamento 12 (provincia 06), 15-120 registros por año, casi todos con peso positivo; NO coincide con peso 0 (ver `profiles/ubigeo_distrito99_vs_peso.csv`). Naturaleza: Q033 | [V] los hechos; [C: sin verificar] qué es | derived | `profiles/ubigeo_validacion_codigos.csv` |
| Códigos legados reemplazados `160109` y `160114` (Loreto), <0,1 % en 2009, 2012 y 2014 | [V] | derived | idem |
| `120609` aparece en 2013 (25 hogares, 1 conglomerado), antes de su ley de creación (2015-10-02), 0,09 %; ver pruebas del 99 (Q033) | [V] | derived | idem |
| El catálogo de `pe-inei-ubigeos` aún no tiene remoto ni auditoría externa | [C: repo local sin remoto] | | |

Conclusión: la reconstrucción de 2009-2017 es consistente con el catálogo salvo un código residual (99) y
tres casos legados o anteriores a su ley (el 120609 es de 2013). Q028 queda respondida.

## Actualización 2026-12-08 (fase 1 sesión D, decisión D-4)

Se retiraron de `profiles/` los archivos que `catalog/` reemplaza. Las 3 citas a esos archivos ahora apuntan a su equivalente en `catalog/` (`dictionary_long.csv` → `catalog/variables/`; `marginals.csv` y `geo_presence.csv` → `catalog/availability.csv`; `levels.csv` → `catalog/levels.csv`). La regla R18 de `scripts/catalog_check.R` comprobó que los valores citados son idénticos: mismas filas, etiquetas, códigos, n y perdidos. No cambia ninguna afirmación de esta ficha.
