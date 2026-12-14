---
id: fact-ira-eda
title: "ENDES: IRA, EDA, fiebre, hemoglobina/anemia y antropometría infantil"
status: reviewed
kind: fact
topic: salud-infantil
authored: 2026-11-11
authored_by: "sonnet low (borrador); revisado por opus high 2026-11-11"
---

# IRA, EDA, anemia y antropometría en niños

Leyenda: [V] leído en esa página; [C] sin ver en el texto; [P] propuesta. Páginas = marcador `=== PAGINA N ===` del .txt.

## 1. Población y ventana de referencia

| afirmación | marca | tipo | fuente | pág. |
|---|---|---|---|---|
| Las preguntas de fiebre (467), tos (468) y diarrea (472) están en la sección 4B "Inmunización y salud" del cuestionario individual (mujer), con columnas para el último, penúltimo y antepenúltimo nacido vivo | [V] | inferido | endes-2024-CUESTIONARIO_INDIVIDUAL_ENDES_2024 | 31 (inicio de la sección), 38, 40 |
| 2024: la sección 4B registra los nacidos vivos desde enero de 2019 y pregunta por cada uno, empezando por el último (si hay más de tres, se usa el formulario adicional) | [V] | inferido | idem | 31 |
| La ventana literal del cuestionario es "en los últimos 14 días" para fiebre, tos y diarrea, no "dos semanas". Leída en 2012, 2013, 2014, 2016, 2018, 2019, 2020, 2022 y 2024 | [V] | literal parcial ("En los últimos 14 dias") | 2012 (p35, 37); 2013 (p35, 37); 2014 (p36, 38); 2016 (p34, 37); 2018 (p37, 40); 2019 (p38, 41); 2020 (p38, 40); 2022 (p38, 40); 2024 (p38, 40), cuestionarios individuales | ver fuente |
| Los diccionarios REC43 de 2019 y 2024 rotulan H22 (fiebre) y H31 (tos) como "últimas dos semanas" y H11 (diarrea) como "últimos 14 días" | [V] | literal parcial | endes-2024-Diccionario_-_REC43 (p2 H11, p4 H22/H31); endes-2019-DiccionarioIndividual_-_REC43 (p2, p4) | ver fuente |
| La informante es la madre (mujer elegible del cuestionario individual); el niño aparece como "(NOMBRE)" | [V] | inferido | endes-2024-CUESTIONARIO_INDIVIDUAL_ENDES_2024 (p38); endes-2024-FICHA_TECNICA-ENDES_2024 (p10) | ver fuente |
| Los indicadores de las fichas son IRA y EDA en menores de 36 meses en las dos semanas anteriores (no en <5 años). Igual en las fichas 2016-2024; las fichas 2012 y 2015 no definen estos indicadores | [V] | inferido | fichas 2016 (p12), 2017 (p12), 2018 (p13), 2019 (p15-16), 2020 (p17-18), 2021 (p15-16), 2022 (p16), 2023 (p16), 2024 (p17) | ver fuente |
| La pregunta 453 registra si el niño está vivo o muerto. En la columna aparece una instrucción de pase a la siguiente columna (o a 480); por la disposición del texto parece aplicarse a MUERTO, pero hay que confirmarlo en el PDF | [V] el registro; [C] a qué casilla corresponde el pase | | endes-2024-CUESTIONARIO_INDIVIDUAL_ENDES_2024 | 31 |
| Como las preguntas cubren a nacidos desde enero del año t-5, la población de 467-472 puede incluir niños de 60 meses o más, según la fecha de entrevista. El denominador del indicador INEI (<36 m) es un subconjunto | [P] | inferido | p31 + fichas | |

## 2. Preguntas (parafraseadas) y variables

| pregunta (cuestionario 2024) | variable REC43 | marca | fuente | pág. |
|---|---|---|---|---|
| 467 fiebre en los últimos 14 días (sí/no/no sabe) | H22 (0:1, 8) | [V] | cuestionario 2024 p38; dic. REC43 2024 p4 | |
| 468 tos en los últimos 14 días; si no, pase a 469 | H31: rango 0:2, 8; etiquetas 1 = "Sí, las últimas 24 horas", 2 = "Sí, las últimas dos semanas" (ambos son "sí") | [V] | idem | |
| 468A, si hubo tos: respiraba más rápido de lo habitual, con respiraciones cortas | H31B (0:1, 8) | [V] | cuestionario 2024 p38; dic. 2024 p4 | |
| 468B: la respiración rápida o difícil era por el pecho o por la nariz tupida | H31C (0:3, 6, 8; 1 = solo pecho, 2 = solo nariz, 3 = ambos, 6 = otro) | [V] | cuestionario 2024 p38; dic. 2024 p5 | |
| 469 verifica fiebre o tos; 469A bebidas y 469B comida durante la enfermedad | H31D (bebidas, 0, 2:5, 8) y H31E (comida, 0:5, 8), con etiquetas completas | [V] | cuestionario 2024 p38; dic. 2024 p5 | |
| 472 diarrea en los últimos 14 días; 472A síntomas; 472B deposiciones en el peor día; 472C sangre; 474-474A consejo/tratamiento | H11; H11B sangre en las deposiciones; H12A-H12Z lugar de búsqueda de tratamiento (0/1) | [V] | cuestionario 2024 p40-41; dic. REC43 2024 p2-3 | |
| Incoherencia del diccionario: H11 declara rango 0:1, 8 pero tiene etiquetas 1 = "últimas 24 horas" y 2 = "últimas dos semanas", igual en 2019 y 2024. Hay que ver en el microdato qué valores trae | [V] el texto del diccionario | | endes-2024-Diccionario_-_REC43 (p2); endes-2019-DiccionarioIndividual_-_REC43 (p2) | 2 |

## 3. Definiciones operativas INEI

| afirmación | marca | tipo | fuente | pág. |
|---|---|---|---|---|
| IRA: grupo de infecciones del aparato respiratorio; no complicadas (resfrío, sinusitis, faringitis/amigdalitis, bronquitis, otitis media) y complicada (neumonía = respiración rápida; grave = tiraje subcostal; muy grave = estridor en reposo) | [V] | inferido | endes-2024-FICHA_TECNICA-ENDES_2024 | 17 |
| Diarrea: tres o más deposiciones sueltas o líquidas en 24 horas; aguda si dura menos de 14 días, persistente si dura 14 o más | [V] | inferido | idem | 17 |
| La ficha no da la regla con que INEI convierte H31, H31B y H31C en "IRA" ni en "síntomas de neumonía" | no hallado en la ficha 2024 | | | |
| 481A (2024) pregunta a la madre qué síntomas la harían llevar al niño al establecimiento de inmediato (incluye respiraciones rápidas, tos o dificultad para respirar). Mide conocimiento de signos de alarma, no morbilidad | [V] | inferido | endes-2024-CUESTIONARIO_INDIVIDUAL_ENDES_2024 | 53 |

## 4. Cambios entre años

| afirmación | marca | fuente | pág. |
|---|---|---|---|
| La redacción "En los últimos 14 dias" de 467, 468 y 472 se mantiene en todos los años leídos de 2012 a 2024 (ver §1) | [V] | cuestionarios individuales | ver §1 |
| El año de referencia de la sección 4B se desplaza con el año de encuesta: 2012 desde enero de 2007, 2014 desde 2009, 2018 desde 2013, 2024 desde 2019 | [V] | 2012 (p29); 2014 (p29); 2018 (p31); 2024 (p31) | ver fuente |
| Desde 2018 la sección 4A también admite "algún nacimiento antes de enero de [t-5] y sea menor de 6 años" (pregunta 401); no aparece en la sección 4A de 2014 ni de 2016 | [V] 2018, 2019, 2020, 2022, 2024 (p22); [C] su efecto en la sección 4B | cuestionarios individuales 2014, 2016, 2018-2024 | 22 (2018+) |
| Los filtros de 2014 y 2018 ya están revisados en lo que toca a 467-472 (misma ventana); no se compararon las opciones de respuesta ni los pases | [V] parcial | 2014 (p36, 38); 2018 (p37, 40) | |

## 5. Hemoglobina y anemia

| afirmación | marca | tipo | fuente | pág. |
|---|---|---|---|---|
| 2012: se mide peso, talla y hemoglobina en menores de 5 y en MEF (15-49) | [V] | inferido | endes-2012-Ficha_tecnica | 5 |
| 2024: hemoglobina en niños de 4 meses a menores de 6 años y en mujeres de 12-49; antropometría en <6 años y en mujeres de 12-49 | [V] | inferido | endes-2024-FICHA_TECNICA-ENDES_2024 | 9 |
| Niños (cuestionario del hogar, RECH6): HC53 hemoglobina (g/dl, 1 decimal), HC56 ajustada por altitud, HC57 nivel de anemia (1:4) | [V] | literal parcial | endes-2019-DiccionarioIndividual_-_RECH6 (p1); endes-2014-Diccionario_Hogar | 1 |
| Mujeres (RECH5): HA53, HA56, HA57. Las variables HW* de RECH44 son de niños (HWIDX = orden en la historia de nacimientos; HW1 = edad 0:59 meses), no de mujeres | [V] | literal parcial | endes-2019-DiccionarioIndividual_-_RECH5 (p1); endes-2019-DiccionarioIndividual_-_RECH44 (p1) | 1 |
| Criterio usado por INEI desde 1996 (niños de 6-59 m): anemia si <11.0 g/dl; severa <7.0, moderada 7.0-9.9, leve 10.0-10.9; ajuste por altitud desde 1000 m | [V] | inferido | endes-2024-FICHA_TECNICA-ENDES_2024 | 16 |
| Nueva directriz OMS 2024 / RM 251-2024-MINSA: para 6-23 m, <7.0 severa, 7.0-9.4 moderada, 9.5-10.4 leve, ≥10.5 sin anemia; para 24-59 m igual que el criterio clásico; ajuste de altitud desde 500 m con otra fórmula | [V] | inferido | idem | 16 |
| Qué fórmula usan HC56 y HC57 en la base 2024 (clásica u OMS 2024): las etiquetas SPSS de 2024 rotulan HC56/HC57 "RM 363-2022-MINSA" y ponen la variante OMS 2024 en HC56A/HC57A ("NUEVA DIRECTRIZ OMS 2024/RM 251-2024-MINSA"). Qué fórmula fija la RM 363-2022 sigue sin hallarse (Q023); el diccionario RECH6 2024 no está en la colección (corregido 2026-11-11, ver Actualización) | derived (etiquetas); fórmula no hallada | | `catalog/variables/` | |
| La fórmula de corrección está truncada en el .txt (OCR); no reproducir coeficientes sin ver el PDF | [V] el defecto | | idem | 16 |

## 6. Antropometría

| afirmación | marca | tipo | fuente | pág. |
|---|---|---|---|---|
| Desde ENDES 2005 la clasificación nutricional usa el patrón de crecimiento OMS difundido en 2006 (antes, NCHS 1971) | [V] | inferido | endes-2024-FICHA_TECNICA-ENDES_2024 | 15 |
| Desnutrición crónica = talla para la edad dos desviaciones estándar por debajo de la mediana del patrón | [V] | inferido | idem | 15 |
| Puntajes Z (según OMS): HC70 talla/edad, HC71 peso/edad, HC72 peso/talla, HC73 IMC; rango -450:500. Códigos especiales: 9996 altura fuera de límites plausibles, 9997 edad en días fuera de límites plausibles, 9998 casos marcados. Las variables equivalentes HW70-HW73 de RECH44 también son de niños | [V] | literal parcial | endes-2019-DiccionarioIndividual_-_RECH6 (p2); endes-2019-DiccionarioIndividual_-_RECH44 (p1) | ver fuente |
| Que el valor sea Z x 100 se deduce del rango -450:500, pero el diccionario no lo dice. El código 9999 no aparece | [C] | inferido | convención DHS | |

## Preguntas abiertas

- **Q009** (cambios de definición en H31*, HC56/HC57): sigue abierta solo en (a) y en la fórmula de (c). (a) La regla INEI para pasar de H31/H31B/H31C a IRA o a sospecha de neumonía no está en las fichas. (b) Resuelta: H11 y H31 solo toman 0, 2 y 8 en el microdato de los 16 años. (c) En parte: HC56/HC57 2024 = RM 363-2022-MINSA y HC56A/HC57A = OMS 2024; la fórmula pasa a Q023 (corregido 2026-11-11, ver Actualización).
- Nueva (id por asignar, propuesto Q015): población exacta de 467-472 (edad máxima, vivos) y cómo INEI restringe a <36 meses. ¿Cambia algo la pregunta 401 de 2018 sobre menores de 6 años nacidos antes del año de referencia?
- Nueva (propuesto Q016): ¿el cuestionario telefónico de 2020 conservó 467-472 sin cambios? La versión presencial 2020 los trae (p38, 40), pero no se leyó el cuestionario telefónico.

## Documentos revisados

Cuestionarios individuales 2012 (p29, 35, 37, 40), 2013 (p35, 37), 2014 (p29, 36, 38), 2016 (p34, 37), 2018 (p22, 31, 37, 40), 2019 (p38, 41), 2020 (p38, 40), 2022 (p38, 40), 2024 (p22, 31, 38-41, 53); endes-2024-Diccionario_-_REC43 (p2-5); endes-2019-DiccionarioIndividual_-_REC43 (p2, 4); endes-2019 RECH5, RECH6 y RECH44 (p1-2); endes-2014-Diccionario_Hogar (grep HC*); fichas técnicas 2012 y 2016-2024 (páginas de los indicadores); endes-2024-FICHA_TECNICA-ENDES_2024 (p9-10, 15-17).

## Revisión (opus high, 2026-11-11)

- §1: se añaden 2014, 2018 y 2019 a la ventana de 14 días y se fijan las páginas (antes «grep»). El indicador <36 m se confirma en todas las fichas 2016-2024. Se añade la propuesta [P] sobre la población de 467-472.
- §2: H31C, H31D y H31E están en p5 del diccionario 2024, no en p4, y sí tienen etiquetas (H31D = bebidas, H31E = comida). Se añaden las etiquetas de H31 (1/2 = sí) y la incoherencia de rango y etiquetas de H11.
- §3: la fila de p53 se corrige: es la pregunta 481A, sobre el conocimiento materno de signos de alarma, y no son «tarjetas».
- §4: la fila de 2012 se reescribe (la sección 4B de 2012 cubre desde enero de 2007, p29). «2014 y 2018 no abiertos» queda resuelto.
- §5 y §6: error corregido. HW53/56/57 y HW70-73 no son de mujeres: RECH44 es de niños, y las mujeres son HA* (RECH5). Los códigos 9996, 9997 y 9998 pasan a [V] (diccionario RECH6 p2). El 9999 y el «x100» quedan en [C].
- Preguntas abiertas: se remapean a los ids reales de queries.yaml (Q009); las nuevas quedan como propuestas.

## Actualización 2026-11-11 (post-contraste DHS y ubigeo)

Fuente principal: `knowledge/facts/dhs-vs-endes-contraste.md` (status: reviewed), §3-i a §3-iv y §5. Solo lo que
cambia o completa esta ficha.

| afirmación | marca | fuente | pág. |
|---|---|---|---|
| **Q009(b) cerrada.** H11 y H31 solo toman 0, 2 y 8 en el microdato de 2009-2024; el código 1 (24 h) etiquetado nunca se usa. La incoherencia rango/etiqueta de §2 no afecta a los datos | derived | `catalog/levels.csv` | |
| En 2009 la etiqueta de valores de H11 no trae el código 1; 2010-2024 sí. Es el único `cambio_codigos` de H11 en `definition_changes.csv` (2010) y es de etiqueta, no de datos. El otro cambio de códigos de la familia EDA es H11B en 2019 | derived | `catalog/variables/`; `profiles/definition_changes.csv` | |
| **Fórmula de HC56 2024 (§5), cerrada en parte.** HC56/HC57 2024 = "RM 363-2022-MINSA"; HC56A/HC57A = "NUEVA DIRECTRIZ OMS 2024/RM 251-2024-MINSA" (las dos coexisten en RECH6 2024). Qué fórmula y qué puntos de corte fija la RM 363-2022, y si hay ajuste por tabaco en mujeres, sigue abierto (Q023) | derived; fórmula [C: no leído en la fuente] | `catalog/variables/`; contraste §3-iii | |
| DHS-VI define síntomas de ARI como tos + h31b = 1 & h31c ∈ {1,3}; la Guide DHS-7 ya no exige la tos y usa niños vivos < 5 años | [V] | dhs-DHSG1-guide-statistics-dhs7-2020 | 382-383 |
| En ENDES 468A solo se pregunta si hubo tos (§2), así que con ENDES se reproduce la definición DHS-VI. La DHS-7 solo sería equivalente si DHS-7 también condiciona la respiración a la tos, lo que no se sabe | [P]; [C: no leído en la fuente (no hay DHSQ7 en la colección, Q024)] | contraste §3-i | |
| B19 (edad en meses, DHS-VII) no existe en ENDES; la edad sale de V008 − B3 o de HW1 | derived + [P] | contraste §3-i | |
| Si la madre duda, el entrevistador DHS define diarrea como "more than three runny stools per day"; la ficha INEI dice tres o más (§3) | [V] | dhs-DHSM1-interviewer-manual-dhs6 | 86 |
| HC70-HC73: Z con dos decimales implícitos (÷ 100), 9998 fuera de rango y 9999 faltante. Pasa a [V] **para DHS**; para ENDES sigue inferido (el diccionario no lo declara) | [V] DHS; [C: inferido de diccionario] ENDES | dhs-DHSG4-recode7-manual | 37 |
| Desde 2018 faltan día y mes de medición (HC17, HC18) y de entrevista; solo queda el CMC. Afecta alinear la ventana de 14 días con exposiciones diarias (Q022) | derived | `catalog/variables/`; contraste §4 (a2) | |
| ENDES publica IRA/EDA en < 36 meses; DHS en < 5 años (§1) | [V] | contraste §3-i | |

## Actualización 2026-12-08 (fase 1 sesión D, decisión D-4)

Se retiraron de `profiles/` los archivos que `catalog/` reemplaza. Las 5 citas a esos archivos ahora apuntan a su equivalente en `catalog/` (`dictionary_long.csv` → `catalog/variables/`; `marginals.csv` y `geo_presence.csv` → `catalog/availability.csv`; `levels.csv` → `catalog/levels.csv`). La regla R18 de `scripts/catalog_check.R` comprobó que los valores citados son idénticos: mismas filas, etiquetas, códigos, n y perdidos. No cambia ninguna afirmación de esta ficha.
