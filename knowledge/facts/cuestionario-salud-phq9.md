---
id: fact-cuestionario-salud-phq9
title: "Cuestionario de Salud ENDES: sección Salud Mental (bloque 700, tipo PHQ-9) y tratamiento"
status: reviewed
kind: fact
topic: salud-mental
authored: 2026-11-11
authored_by: "sonnet low (borrador); revisado por opus high 2026-11-11"
---

# Cuestionario de Salud (CSALUD01): salud mental

Leyenda: [V] leído en esa página; [C] sin ver en el texto; [P] propuesta. Páginas = marcador `=== PAGINA N ===` del .txt. `derived` = sale de un script del repo (archivo citado), no de un documento INEI.

## 1. Módulo y población

| afirmación | marca | tipo | fuente | pág. |
|---|---|---|---|---|
| Hay un Cuestionario de Salud separado del de hogar y del individual. Su sección 7 "Salud mental" está dirigida a personas de 15 años a más | [V] | literal parcial | endes-2013-CUESTIONARIO_DE_SALUD_2013; endes-2024-CUESTIONARIO_DE_SALUD_ENDES_2024 | 14 / 14 |
| Se aplica a una persona seleccionada del hogar (la portada pide la persona seleccionada según el cuestionario del hogar) | [V] | inferido | endes-2013 (p1); endes-2024 (p1), cuestionarios de salud | 1 |
| Ficha 2024: el informante del cuestionario de salud es la persona de 15+ seleccionada en el hogar; la población objetivo es una persona de 15+ por hogar particular | [V] | inferido | endes-2024-FICHA_TECNICA-ENDES_2024 | 2, 10 |
| Peso del módulo: PESO15_AMAS en CSALUD01 (peso = PESO15_AMAS/1000000, conglomerado `qhcluster`, estrato HV022) | [V] | literal | endes-2024-FICHA_TECNICA-ENDES_2024 | 11 |
| La persona seleccionada se identifica con QSNUMERO y el conglomerado con QHCLUSTER (diccionarios 2014, 2019 y 2024) | [V] | literal | endes-2014-DiccionarioSalud; endes-2019-DiccionarioSalud_-_CSALUD01; endes-2024-Diccionario_-_CSALUD01 | 1 |
| La portada indica amparo del D.L. 604 (secreto estadístico) | [V] | literal parcial | endes-2013 y endes-2024, cuestionarios de salud | 1 |
| Ningún documento de la colección usa los nombres "PHQ" ni "Patient Health Questionnaire" (búsqueda en todos los .txt) | [V] | inferido (ausencia) | todos los .txt de `_txt/` | |
| Que el bloque 700 corresponda al PHQ-9 es conocimiento externo: los nueve ítems A-I y la escala 0-3 coinciden con ese instrumento. La familia "PHQ QS7*" de los perfiles es una etiqueta nuestra, no del INEI | [C] | inferido | externo | |

## 2. Primer año y continuidad

| afirmación | marca | tipo | fuente | pág. |
|---|---|---|---|---|
| El bloque 700 (ítems A-I, ventana de 14 días) ya está en el cuestionario de salud 2013, el más antiguo de la colección | [V] | inferido | endes-2013-CUESTIONARIO_DE_SALUD_2013 | 14 |
| El bloque 700 completo (los nueve ítems A-I, ventana de 14 días) está en todos los cuestionarios de salud de 2014 a 2024 (el ítem I es «sentirse mal consigo mismo»; el de muerte o autolesión es el H, RV-02) | [V] | inferido | 2014 p14; 2015 p17; 2016 p15; 2017 p15; 2018 p15; 2019 p15; 2020 p15; 2021 p15; 2022 p15; 2023 p14; 2024 p14 | ver fuente |
| No hay cuestionario de salud 2012 en la colección; no se sabe si la sección de salud mental existía antes de 2013. Las preguntas de salud de adultos y presión arterial sí existían en 2010-2013, dentro del módulo de hogar (RECH9-RECH11), sin ítems de ánimo ni depresión en las etiquetas (corregido 2026-11-11, ver Actualización) | no hallado (salud mental); derived (RECH9-11) | | `manifests/sources.yaml`; `catalog/variables/` | |
| En los microdatos perfilados, las variables QS700A-I y el resto de QS7* aparecen en CSALUD01 desde 2014; para 2009-2013 el perfil no encuentra variables QS7* | derived | | `profiles/definition_changes_summary.csv` | |

## 3. Ítems (paráfrasis) y escala

Pregunta 700: en los últimos 14 días, ¿ha tenido molestias como...?

| ítem | contenido (parafraseado) | marca | fuente | pág. |
|---|---|---|---|---|
| A | pocas ganas o interés en hacer las cosas | [V] | 2013 p14; 2024 p14 | |
| B | sentirse desanimado, deprimido, triste o sin esperanza | [V] | idem | |
| C | problemas para dormir o dormir demasiado | [V] | idem | |
| D | cansancio o poca energía sin motivo | [V] | idem | |
| E | poco apetito o comer en exceso | [V] | idem | |
| F | dificultad para poner atención o concentrarse | [V] | idem | |
| G | moverse o hablar más lento, o estar más inquieto de lo normal | [V] | idem | |
| H | pensar que sería mejor estar muerto o querer hacerse daño | [V] | idem | |
| I | sentirse mal consigo mismo, fracasado, o haberse fallado a sí mismo o a la familia | [V] | idem | |

| afirmación | marca | tipo | fuente | pág. |
|---|---|---|---|---|
| Códigos de respuesta: 0 = para nada, 1 = varios días (1-6), 2 = la mayoría de días (7-11), 3 = casi todos los días (12 o más). El entrevistador pregunta cuántos días y se le indica no hacer inferencias de causalidad | [V] | inferido | endes-2013 (p14); endes-2024 (p14) | 14 |
| 701: si todos los ítems valen 0, se pasa a 703; si alguno es mayor que 0, se pregunta 702 (cuánto dificultaron el trabajo, la casa o las relaciones: mucho/poco/nada) | [V] | inferido | idem | 14 |
| El cuestionario no imprime una regla de suma, un algoritmo ni un punto de corte | [V] | inferido (ausencia) | idem | 14 |
| Variables: QS700A-QS700I (0:3), QS702 (1:3), QS703 (1:2) | [V] | literal parcial | endes-2024-Diccionario_-_CSALUD01 | 8 |
| Las mismas variables QS700A-I están en los diccionarios 2019 y 2014 | [V] | literal parcial | endes-2019-DiccionarioSalud_-_CSALUD01 (p8); endes-2014-DiccionarioSalud (p30, registro "Salud Mental") | ver fuente |

## 4. Recuerdo de 12 meses y tratamiento

| afirmación | marca | tipo | fuente | pág. |
|---|---|---|---|---|
| 703: si en los últimos 12 meses tuvo molestias similares (sí/no; si no, pasa a 707). 704: se repite la batería A-I para "uno de los momentos" de esos 12 meses. Variables QS704T (cuándo) y QS704A-QS704I (0:3); en el texto del diccionario QS704G y QS704I salen sin etiqueta. 2019 trae además QS704PRV | [V] | inferido | endes-2013 (p14); endes-2024 (p14-15), cuestionarios de salud; endes-2024-Diccionario_-_CSALUD01 (p8-9); endes-2019-DiccionarioSalud_-_CSALUD01 (p8) | ver fuente |
| 705-706: dificultad funcional del episodio de 12 meses | [V] | inferido | idem | 2013 p15; 2024 p15 |
| 707: tratamiento por un profesional de salud en los últimos 12 meses por depresión, tristeza, desánimo, falta de interés o irritabilidad (sí/no/no sabe; si no, pasa a 709) | [V] | inferido | idem | 2013 p15; 2024 p15 |
| 708 (2013): dónde recibió tratamiento (múltiple). Opciones: hospital MINSA, EsSalud, FFAA/PNP; hospital u otro municipal; centro o puesto MINSA; policlínico o posta EsSalud/UBAP; clínica particular; consultorio particular; ONG; hospital u otro de iglesia; otro; no sabe | [V] | inferido | endes-2013-CUESTIONARIO_DE_SALUD_2013 | 15 |
| 707 mide tratamiento recibido; no es búsqueda de atención ni necesidad insatisfecha | [V] | inferido | idem | 15 |

## 5. Cambios entre años

| cambio | marca | fuente | pág. |
|---|---|---|---|
| La redacción de los 9 ítems y la escala son idénticas en 2013 y 2024 (verificado ítem por ítem) | [V] | 2013 p14; 2024 p14 | |
| 2022: se añade a 708 la opción "Centro de Salud Mental Comunitaria" (EA) | [V] | endes-2022-CUESTIONARIO_DE_SALUD_ENDES_2022 | 17 |
| 2023: se añaden "hospital psiquiátrico" (AA) e "Instituto Nacional de Salud Mental" (AB), y la opción A pasa a decir hospital general (MINSA/Gobierno Regional). Se mantiene en 2024 | [V] | endes-2023-CUESTIONARIO_DE_SALUD_ENDES_2023 (p16); endes-2024 (p16) | ver fuente |
| 2019-2021: los cuestionarios no traen EA, AA ni AB (búsqueda sin coincidencias) | [V] (ausencia) | cuestionarios de salud 2019, 2020, 2021 | |
| 2024: QS708 se desagrega en variables QS708_A ... QS708_Y (0/1) por ser pregunta múltiple; lo mismo pasa con QS731 | [V] | endes-2024-Diccionario_-_CSALUD01 | 9, 11 |
| 2014 y 2019: QS708 es una sola variable alfanumérica de 12 caracteres; 2014 tiene además QS708X ("otro lugar sector público", texto) | [V] | endes-2014-DiccionarioSalud (p33-34); endes-2019-DiccionarioSalud_-_CSALUD01 (p9) | ver fuente |
| Microdato: en 2019 desaparecen QS708X y QS731X (texto "otro"); en 2023 desaparecen QS708 y QS731, lo que cuadra con la desagregación vista en el diccionario 2024. El diccionario 2023 no está en la colección | derived | `profiles/definition_changes_summary.csv`; `profiles/definition_changes.csv` | |
| Microdato: en 2015 cambian los valores perdidos SPSS de 27 variables de la familia QS7* (se añade 9). Afecta a QS700A-I, QS703, QS704A-I, QS706 y QS707, pero también a variables de violencia y alcohol (QS709-711, QS728, QS730), porque el perfil agrupa todo QS7* | derived | `profiles/definition_changes.csv` | |
| Nombre del peso de salud 15+: PESO15_AJUS en la ficha 2015; PESO15_AMAS desde 2016 (fichas) y en los diccionarios 2019 y 2024 | [V] | endes-2015-FICHA_TECNICA_2015 (p8); endes-2016-FICHA_TECNICA_2016 (p8); endes-2019-DiccionarioSalud_-_CSALUD01 (p11); endes-2024-Diccionario_-_CSALUD01 (p11) | ver fuente |

## Preguntas abiertas

- **Q009** (cambios de definición del PHQ-9 en CSALUD01): ítems y escala sin cambios entre 2013 y 2024. Cambian las opciones de 708 (2022, 2023), la estructura de QS708 (desagregada desde 2023, derived) y los perdidos SPSS en 2015 (derived). Sigue abierto verificar en el microdato que el código 9 de 2015 no se confunda con una respuesta válida al sumar.
- Nueva (id por asignar, propuesto Q017): punto de corte y nombre del instrumento. No hay en la colección ningún documento INEI con punto de corte, algoritmo ni nombre "PHQ-9". Buscar en los informes principales ENDES (fuera de la colección) antes de fijar una definición. Queda abierto, no se afirma.
- Nueva (propuesto Q018): ¿existe CSALUD01 con QS7* en el microdato 2013? El cuestionario 2013 trae la sección 7, pero el perfil no ve variables QS7* antes de 2014 (derived).

## Documentos revisados

Cuestionarios de salud 2013 (p1, 14-15) y 2024 (p1, 14-16), leídos a fondo; 2014-2023, páginas de la sección 7 localizadas y 708 de 2021-2023 leído; endes-2014-DiccionarioSalud (p1, 30, 33-34, 37); endes-2019-DiccionarioSalud_-_CSALUD01 (p1, 8-9, 11); endes-2024-Diccionario_-_CSALUD01 (p1, 8-11); fichas técnicas 2015-2024 (peso de salud) y 2024 (p2, 10-11); `profiles/definition_changes.csv` y `profiles/definition_changes_summary.csv` (derived).

## Revisión (opus high, 2026-11-11)

- §2: páginas fijadas por año (antes «no fijadas»). Se añade la presencia en el microdato desde 2014 (derived).
- §1: QHCLUSTER/QSNUMERO verificados también en 2024. Aclarado que «PHQ QS7*» es una etiqueta del perfil.
- §4: corregida la fila de 704. El borrador decía «ítems G, H, I y QS704T»; son QS704A-I más QS704T, y G e I salen sin etiqueta en el .txt. Se añade la opción «municipal» que faltaba en la lista de 708 de 2013.
- §5: corregido el momento de las nuevas opciones de 708: EA entra en 2022 y AA/AB en 2023, no «2024 vs 2013». Resuelta la duda sobre 2019 (no las trae). La página del diccionario 2019 para QS708 queda fijada (p9). Se añaden como derived los cambios del perfil (2015, 2019, 2023) y el nombre del peso por año (PESO15_AJUS en 2015; PESO15_AMAS en el diccionario 2019 p11, no «p9 aprox.»).
- Preguntas abiertas: se remapean a los ids reales de queries.yaml (Q009); las nuevas quedan como propuestas. El punto de corte sigue abierto y no se afirma.

## Actualización 2026-11-11 (post-contraste DHS y ubigeo)

Fuente: `knowledge/facts/dhs-vs-endes-contraste.md` (reviewed), §2, §3-vii y §4 (b).

| afirmación | marca | fuente | pág. |
|---|---|---|---|
| "depress", "PHQ" y "little interest" tienen 0 coincidencias en los 8 documentos DHS de la colección (cuestionario modelo DHS-6, Recode VI/VII, Guide DHS-7, manuales) | [V] (ausencia) | `_txt/dhs-*.txt` | |
| Módulos opcionales DHS-7: accidentes, mortalidad, discapacidad, violencia, ablación, fístula, circuncisión, recién nacido, enfermedades no transmisibles, gasto de bolsillo. Salud mental no figura | [V] | dhs-DHSG1-guide-statistics-dhs7-2020 | 26 |
| Ninguna variable de CSALUD01, CSALUD08 ni DIT tiene nombre Recode DHS (0 de 337, 109 y 60) | derived | `profiles/dhs_vs_endes_variables.csv` | |
| **Veredicto:** CSALUD es un añadido peruano, no DHS. Certeza **alta** para la salud mental (bloque 700) y para la forma del archivo; **moderada** para "nada del módulo viene de DHS", porque DHS-7 ofrece un módulo opcional de enfermedades no transmisibles (temática parecida a las secciones 1-2, no leído) y DHS-8 no se revisó (Q024) | [P] el veredicto; evidencia [V] y derived | contraste §4 (b) | |
| 2010-2013: RECH9 (diabetes, colesterol, hipertensión, lesiones, tabaco, alcohol…), RECH10 y RECH11 (presión arterial) en el módulo de hogar, sin ítems de ánimo ni depresión en las etiquetas; la edad de la población de RECH9 no se verificó. Refuerza Q018: la sección 7 de 2013 no aparece en el microdato perfilado | derived; [C: no leído en la fuente] la edad | `catalog/variables/` (contraste §3-vii y Revisión) | |
| Que el bloque 700 sea el PHQ-9 (§1) sigue siendo conocimiento externo: ningún documento INEI ni DHS de la colección lo nombra | [C: memoria del modelo] | §1; contraste §3-vii | |

## Actualización 2026-12-08 (fase 1 sesión D, decisión D-4)

Se retiraron de `profiles/` los archivos que `catalog/` reemplaza. Las 2 citas a esos archivos ahora apuntan a su equivalente en `catalog/` (`dictionary_long.csv` → `catalog/variables/`; `marginals.csv` y `geo_presence.csv` → `catalog/availability.csv`; `levels.csv` → `catalog/levels.csv`). La regla R18 de `scripts/catalog_check.R` comprobó que los valores citados son idénticos: mismas filas, etiquetas, códigos, n y perdidos. No cambia ninguna afirmación de esta ficha.

## Actualización 2026-12-08: regla del INEI, puntos de corte y baremos (pedido de Percy, lote 1)

Percy afirma que el bloque 700 es el PHQ-9. Esa sigue siendo la lectura del contenido: los nueve ítems y la escala coinciden
con el PHQ-9. Pero ningún documento del INEI lo nombra, y se buscó «PHQ» y «Salud del Paciente» en los informes ENT 2018-2025,
el Informe Principal 2024, los Apéndices A, las fichas y el diccionario de salud 2020 [V ausencia, según el informe del
subagente sobre `inei-*`].

Orden de los ítems en ENDES frente al PHQ-9 original (Kroenke 2001) [C: memoria del modelo; mismo mapa que `item_map_phq9` de los spec]:

| ítem PHQ-9 | contenido | ítem ENDES |
|---|---|---|
| 1 | interés | A |
| 2 | ánimo | B |
| 3 | sueño | C |
| 4 | energía | D |
| 5 | apetito | E |
| 6 | sentirse mal consigo mismo | **I** |
| 7 | concentración | **F** |
| 8 | psicomotor | **G** |
| 9 | muerte/autolesión | **H** |

| afirmación | marca | fuente | pág. |
|---|---|---|---|
| El INEI publica «personas de 15 y más años con episodio depresivo en los últimos 14 días» (cuadro 1.40) y «en los últimos 12 meses» (cuadro 1.41). La serie de 14 días 2014-2024 es 2,9 3,6 3,7 3,0 2,8 3,2 3,2 3,3 4,0 3,8 4,0 % | [V] | inei-2025-ENT_2025 | 20, 24 |
| El indicador aparece en el informe ENT desde la edición 2023, con la serie desde 2014. Las ediciones 2018-2022 no lo traen | [V: según el informe del subagente] | inei-2023-ENT_2024; inei-2022-ENT_2022 | |
| El informe no declara instrumento, regla ni punto de corte | [V ausencia] | inei-2025-ENT_2025 | |
| **La regla que reproduce la cifra del INEI es el algoritmo diagnóstico del PHQ-9 («síndrome depresivo mayor») más deterioro funcional** (detalle debajo de esta tabla). Error absoluto medio frente a la serie publicada: 0,02 puntos. Correlación: 0,998. Redondeada a un decimal coincide en 10 de 11 años; en 2024 da 4,05 frente a 4,0 publicado | derived | docs/revision/rv18_phq9_reglas_vs_inei.csv; rv18_phq9_reglas_resumen.csv | |
| Ninguna otra regla probada se acerca. PHQ-9 ≥ 14: error 0,09. Algoritmo sin la pregunta 702: error 0,39 y sesgo +0,39. ≥ 15: sesgo −0,59. ≥ 10: sesgo +3,75. CIE-10 leve: +1,27. CIE-10 moderado: −1,12 | derived | rv18_phq9_reglas_resumen.csv | |
| Que el INEI use esa regla es una inferencia por reproducción numérica, no un documento | [C: inferido de la reproducción; se pregunta al INEI en el lote 1] | | |
| El indicador de 12 meses usa el bloque QS704A-I, con otra regla no declarada. No se reprodujo todavía | [C: no probado] | | |
| Validez del corte ≥ 10 frente a entrevista semiestructurada (metaanálisis IPD, 29 estudios, 6 725 participantes): maximiza sensibilidad + especificidad (0,88 y 0,85) y sirve en cualquier edad | [V] resumen PubMed | Levis et al. 2019, BMJ 365:l1476, https://doi.org/10.1136/bmj.l1476 | |
| La literatura con ENDES usa PHQ-9 ≥ 10. Ejemplo: 6,97 % en 2019-2021 en personas con obesidad | [V] resumen PubMed | Vera-Ponce et al. 2023, IJERPH 20:1816, https://doi.org/10.3390/ijerph20031816 | |

Detalle del algoritmo (fila en negrita de la tabla):
- ≥ 5 de los 9 ítems en 2 o 3 («la mayoría de días» o «casi todos los días»), con A o B entre ellos.
- El ítem H (muerte/autolesión) cuenta desde 1 («varios días»).
- Además, la pregunta 702 vale «mucho» o «poco» (dificultad en el trabajo, la casa o las relaciones).

### Prevalencias ponderadas por regla (derived, `docs/revision/rv18_phq9.csv`; peso 15+, persona con 9 ítems completos)

| regla | 2014-2024 | lectura |
|---|---|---|
| ≥ 10 (moderado o más) | 6,2-8,4 % | tamizaje; corte de Levis 2019 |
| ≥ 15 (moderadamente severo o más) | 2,4-3,4 % | más específico |
| algoritmo + deterioro | 2,8-4,1 % | comparable con la cifra oficial del INEI |
| alfa de Cronbach | 0,861-0,879 | consistencia interna estable entre años |
| ítems incompletos | 0-0,03 % | sin problema de perdidos dentro del bloque |

Error estándar con conglomerado `QHCLUSTER` y estrato (departamento × `HV022`): 0,22-0,29 puntos para ≥ 10.

### Baremos (derived, `docs/revision/rv18_phq9_baremos.csv` y `rv18_phq9_percentil_por_puntaje.csv`)

- **Cómo se calcularon:**
  - Percentiles ponderados del puntaje 0-27 por sexo y grupo de edad, juntando 2014-2024 (n = 353 533).
  - El peso se renormalizó a media 1 dentro de cada año (decisión L1-4). Así cada año pesa según su n entrevistado y ninguno
    pesa más por la falta de normalización del peso 15+ (RV-D2, Q038).
  - Además hay una tabla por año, con las mismas filas por sexo y edad: `docs/revision/rv18_phq9_baremos_por_anio.csv`
    (165 filas; la celda más chica tiene n = 1 886).
- **La distribución está muy cargada en 0:**
  - 47 % puntúa 0 y la mediana es 1.
  - ≥ 10 equivale al percentil ~93.
  - ≥ 15 equivale al percentil ~97,2.
- **Por grupos:**
  - Mujeres: ≥ 10 en 9,8 %, P90 = 9.
  - Hombres: 4,3 %, P90 = 6.
  - El gradiente con la edad es fuerte: 60+ en 12,4 %; mujeres 60+ en 15,7 %.
  - Esto es un marginal por sexo y edad de la población, no un cruce con exposición.
- **[P] Uso:**
  - Para reportar severidad: las categorías de Kroenke (0-4, 5-9, 10-14, 15-19, 20-27).
  - Para ubicar a una persona respecto de la población peruana de 15+: el rango percentil.
  - Los baremos por año están en `rv18_phq9_baremos_por_anio.csv`; el resumen por año, en `rv18_phq9.csv`.

### Decisiones de Percy (2026-12-08, puerta `lote1-evidencia`, `docs/decisions/lote1-evidencia_decisiones.md`)

- **L1-1, regla del indicador en el catálogo:**
  - Principal: PHQ-9 ≥ 10 (síntomas depresivos moderados o más; Levis 2019).
  - Sensibilidad: ≥ 15.
  - La regla que reproduce la cifra del INEI (algoritmo diagnóstico + dificultad en 702) se publica solo como comparación con
    la serie oficial, rotulada como inferida.
  - Vive en `indicators/csmc-sintomas-depresivos-9items/spec.yaml` (`cutoffs`, con `role`). Un estudio que use otro corte lo
    declara en su protocolo antes de ver desenlaces.
- **L1-4, baremos:** 2014-2024 juntos con el peso 15+ renormalizado a media 1 dentro de cada año, más una tabla por año
  (`docs/revision/scripts/rv16_lote1_evidencia.R --parts=C`).
