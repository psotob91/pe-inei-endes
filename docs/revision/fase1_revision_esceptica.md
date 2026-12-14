---
id: fase1-revision-esceptica
status: informe (no corrige nada; las correcciones las decide Percy en la puerta fase1-revision)
authored: 2026-12-08
authored_by: "opus 5.5 high (sesión R, limpia; no construyó lo revisado). Subagentes: Sonnet 5.5 de solo lectura (concordance y P12b)"
encargo: docs/prompts/fase1_revision_esceptica.md (decisión F1-9)
---

# Revisión escéptica de la fase 1 del catálogo ENDES

Marcas: **[V]** leído en la fuente (id de `manifests/sources.yaml` : página del visor), **[C: motivo]** sin verificar,
**[P]** propuesta, `derived` = número de un script de `docs/revision/scripts/` (todos con semilla 20261208 si muestrean).
No se cambió ningún dato, script, ficha ni decisión. Los volcados de texto del INEI usados para leer quedaron en el
scratchpad de la sesión (no van a git, LEGAL.md). Severidad: **bloqueante** (para la fase 2) · **importante** · **menor**.

## 0. Arranque

- `/decisiones sync`: ninguna decisión abierta. F2-1 ya estaba `ingested` (sync de las 02:58 del 2026-12-08), así que
  no hubo filas que consumir. F1-6 y F1-9 siguen `applied`.
- `Rscript scripts/catalog_check.R`: **verde**, R1-R20 (2026-12-08). El verde prueba poco: ver RV-08.

## 1. Resumen (cifras de los scripts)

| punto del encargo | resultado | hallazgos |
|---|---|---|
| 1. lineage `verified` (607) | muestra estratificada de 58 filas: **12 errores = 20,7 % (IC 95 % exacto 11,2-33,4 %)**; ponderada 21,1 %. Once son una sola clase sistemática (paráfrasis de 704), presente en **99 de las 607 filas (16,3 %, censo)**; sin ella, 1/47 (IC 0,1-11,3 %) | RV-01, RV-07 |
| 2. diccionarios 2009-2013 (D-5) | 171 de las 176 prioritarias `candidate` «sin diccionario del año» tienen hoy su nombre en un diccionario registrado del año. Los 21 diccionarios de los zips de 2022 son copias byte a byte de los de 2021 | RV-04, RV-05, RV-06 |
| 3. `modules.csv` y pesos (Q020) | RECH9 2010 está mal clasificado y la diferencia RECH10/RECH11 sí está documentada. HV005 y V005 están normalizados (suma = n con peso > 0) salvo en 2013; el peso de salud 15+ **no** lo está entre 2015 y 2024 | RV-03, RV-04 |
| 4. cinco `spec.yaml` | las 55 páginas citadas contienen la pregunta (rv05). Hay dos errores de contenido y un 2020 anómalo | RV-01, RV-02, RV-09 |
| 5. `surveys_facts.yaml` | **15/15 correctos (0 %, IC 95 % 0,0-21,8 %)**; cabecera desactualizada | RV-11 |
| 6. `concordance.csv` | 30 filas: **1 error = 3,3 % (IC 95 % 0,1-17,2 %)**, un falso `renamed` (Q452 → M69) | RV-14 |
| 7. lote 1 al INEI | 3 de las 7 preguntas tienen respuesta parcial en documentos ya registrados; la 2 trae cifras mal calculadas | RV-10 |
| 8. retiro de `profiles/` | las citas redirigidas siguen siendo ciertas; R18 no prueba la equivalencia, solo cuenta filas | RV-08, RV-12 |
| 9. fichas P12b | confirmadas en la fuente; ningún veredicto cambia | RV-13 |
| 10. inventario | local (127.0.0.1), nada se publica; «Abrir archivo» ejecuta con la asociación del sistema | RV-15 |

## 2. Hallazgos

### RV-01 · importante · La paráfrasis de la batería 704 dice «peor momento»; la pregunta dice «uno de los momentos»
- **Qué se afirma y dónde:** `config/lineage_curated.csv:6` (q_text de QS704[A-I]: «… en el peor momento recordado»),
  copiado a **99 filas `verified`** de `catalog/lineage.csv` (QS704A-I × 11 años), y
  `indicators/csmc-brecha-tratamiento/spec.yaml:36` («se refiere al peor momento recordado de 12 meses … [V]»).
- **Qué dice la fuente [V]:** la pregunta 704 pide recordar, en los últimos 12 meses, *uno de los momentos* en que tuvo
  las molestias (endes-2019-CuestionarioSalud:16; igual en los 12 cuestionarios 2013-2024). La palabra «peor» no
  aparece en ningún bloque 704. Su única aparición en los cuestionarios es «empeorado», en la sección de alcohol.
- **Por qué importa:** «peor episodio» es la convención de instrumentos tipo CIDI. Si alguien lee el catálogo así,
  interpreta la batería 704 como gravedad máxima del año, cuando es la de un episodio cualquiera que elige quien
  responde. Eso cambia la lectura de la brecha de tratamiento (indicador 3): con un episodio cualquiera, la
  prevalencia de «síntomas en 12 meses» por corte de puntaje se **subestima** respecto del peor episodio.
- **Script:** `rv01_muestra_lineage.R` (muestra), `rv03_tasa_error_lineage.R` (tasa y censo); búsqueda de «peor» en
  los 12 cuestionarios (registrada en este informe).
- **[P] Corrección:** cambiar la paráfrasis («frecuencia de cada molestia en un momento de los últimos 12 meses que la
  persona elige y fecha») y la nota del spec, y regenerar `lineage.csv`. Sin cambio de códigos.

### RV-02 · importante · El spec de 9 ítems cambia de lugar el ítem de muerte: es el **H**, no el I
- **Dónde:** `indicators/csmc-sintomas-depresivos-9items/spec.yaml:37` («El ítem I (pensamientos de morir o hacerse
  daño) …»).
- **Fuente [V]:** en los cuestionarios 2013-2024, H = pensamientos de que sería mejor estar muerto o de hacerse daño, e
  I = sentirse mal consigo mismo o fracasado (endes-2019-CuestionarioSalud:15). Las etiquetas SPSS lo confirman en los
  11 años: QS700H «Morir» o «…buscando morir» y QS700I «Sentirse mal» (`catalog/variables/CSALUD01.csv`).
- **Por qué importa:** el orden de ENDES **no** es el del PHQ-9 original, donde el ítem 9 es el de ideación suicida.
  Quien traduzca «ítem 9 del PHQ-9» a QS700I medirá otra cosa. Lo mismo vale para QS704H/I.
- **[P] Corrección:** corregir la nota y añadir al spec un mapa explícito de cada ítem ENDES (A-I) a su ítem del PHQ-9
  [C: la equivalencia con el PHQ-9 no la declara el INEI; Q017].

### RV-03 · bloqueante para la fase 2 · Pesos: la «media cercana a 1» mezcla ceros, y el peso de salud 15+ no está normalizado desde 2015
- **Dónde:** `catalog/modules.csv` (`weight_mean_div1e6`, calculada sobre todas las filas, ceros incluidos:
  `scripts/catalog_modules.R`), `queries/queries.yaml` (Q020, resolución 2026-11-12: «pesos de media cercana a 1
  (consistente con normalización tipo DHS)»), `ESTADO.md` (sesión B) y `queries/lotes/lote-01.md:44-46`.
- **Qué dicen los datos [V: derived, `rv04_pesos.R` → `docs/revision/rv04_pesos.csv`]:**
  - HV005 (RECH0) y V005 (REC0111): entre las filas con peso > 0, la suma/10⁶ es **exactamente** el número de esas
    filas en 14 de 16 años (media 1,0000). Son pesos normalizados tipo DHS. **Excepción 2013:** media 1,0136 (HV005) y
    1,0070 (V005). En 2009, 2010 y 2012 la diferencia es menor de 1,1 unidades (redondeo).
  - Peso de salud 15+ (CSALUD01): solo **2014** está normalizado (media 1,0000 entre los positivos). De 2015 a 2024 la
    media entre los positivos es 1,025, 1,107, 1,081, 1,039, 1,061, 1,067, 1,112, 1,142, 1,138 y 1,155. La suma
    supera al número de entrevistados con peso en 834-4 853 unidades y la brecha **crece** con los años. Además, de 2017
    a 2024 el peso tiene entre 1 027 y 2 714 valores perdidos de sistema.
- **Qué dicen las fichas técnicas [V]:** describen los factores como «recomponer la estructura poblacional», ajustados
  por no respuesta, con peso = factor/1 000 000 (endes-2024-FICHA_TECNICA-ENDES_2024:11; endes-2015-FICHA_TECNICA_2015:7-8;
  endes-2020-FichaTecnica:11-12). **No dicen** si están normalizados ni a qué total.
- **Por qué es bloqueante:** si la fase 2 junta años 2014-2024 (el DiD de CSMC), el peso de salud tal como viene da a
  2024 un ≈ 15 % más de masa relativa que a 2014 y cambia la contribución de cada año. Eso sesga cualquier estimación
  combinada que no renormalice por año. La dirección depende de la tendencia del desenlace: si el tratamiento crece en
  el tiempo, sobreestima. Para los indicadores anuales con diseño (`svydesign` por año), la escala del peso no cambia
  las proporciones, pero sí los totales.
- **[P] Corrección:** en `modules.csv`, informar `weight_n_pos`, `weight_sum` y `weight_mean_pos`, además de la media
  actual o en su lugar. Reescribir la resolución de Q020 con estas cifras y llevar la pregunta del peso 15+ al INEI
  (Q038). Decisión de Percy en RV-D2.

### RV-04 · importante · RECH9 2010 es otro módulo (nivel hogar), y la diferencia RECH10/RECH11 sí está documentada
- **Dónde:** `config/catalog_units.csv:28` (RECH9 = «persona del hogar (lesiones y enfermedades crónicas SH101-SH1xx)»,
  llave HHID;SLINE03, años 2010-2013, «[C: … no hay diccionario de esos años en la bóveda]») y `:25-26` (RECH10 y RECH11:
  «diferencia con RECH10 sin documentar»). Se repite en `catalog/modules.csv`, y R5c' muestra «llave ausente» en RECH9
  2010 como «hallazgo de los datos».
- **Fuente [V]:**
  - Diccionario 2010 (endes-2010-dicc-Diccionario_ENDES_2010:3): en la tabla de registros, RECH9 «Módulo de Salud» tiene
    **máximo 1 registro por hogar** y longitud 2010; en 2011-2013 tiene máximo 10 (endes-2011-dicc-Diccionario2011:3;
    endes-2012-dicc-Diccionario_2012:1; endes-2013-dicc-Diccionario:1). En la página 24 del diccionario 2010, el archivo
    «Modulo de salud» es de «Nivel: Hogar», con preguntas sobre heridas en miembros del hogar (SH26, SH26O$n, SH26T$n…).
  - Derived (`catalog/variables`, `catalog/modules.csv`): RECH9 2010 tiene 133 variables SH26-SH34 en arreglos `$n` y
    26 605 filas, del orden de los hogares de RECH0 2010 (27 756). En 2011, RECH9 tiene 51 variables SLINE03/SH101-SH1xx.
    **Comparten el nombre de archivo, pero no el contenido ni la unidad.**
  - RECH10 = «Presión arterial en mujeres de 15-49 años» y RECH11 = «Presión arterial en personas mayores», con máximo
    20 registros por hogar (diccionario 2010 p3; 2011 p3; 2012 y 2013 p1). Las variables de línea SLNWP y SLNPM están en
    las p30-31 del diccionario 2010.
  - RECH8 = «Módulo ambiental», 1 registro por hogar (mismas páginas; el diccionario 2009 lo trae en la p48): coincide
    con la unidad curada.
- **[P] Corrección:** RECH9 2010 debe tratarse como un archivo canónico distinto (p. ej. `RECH9_2010HOG`) o, al menos,
  tener su propia fila en `catalog_units.csv` con unidad hogar, llave HHID y la marca [V] con la página. La unidad de
  RECH10 y RECH11 pasa a [V] con su población. Decisión en RV-D3.

### RV-05 · importante · Los diccionarios de 2022 son los de 2021 (copias idénticas); citarlos como «del año 2022» es engañoso
- **Dónde:** `manifests/sources.yaml`. Con la deduplicación por sha256 de `scripts/register_dictionary_sources.R`
  (D-5), 21 PDF de los zips de 2022 quedaron con id `endes-2021-dicc-…` y 2022 en `also_in`. Lo mismo ocurre con REC95
  (2020 = 2021 = 2022).
- **Fuente [V: derived]:** los sha256 son idénticos y el texto del PDF no tiene año (p. ej. la cabecera de
  endes-2021-dicc-Diccionario_-_CSALUD01:1). De 2022 solo hay un diccionario propio (violencia REC84DV). Las 245
  variables de CSALUD01 2022 son las mismas que las de 2021 y todas están en ese PDF, así que el diccionario «sirve»
  por nombres. Pero el cuestionario 2022 añadió la opción EA en la pregunta 708, que ni el PDF ni las etiquetas SPSS
  recogen (Q036). Es coherente con que el INEI no rehízo la documentación de 2022 [C: inferido; no lo declara el INEI].
- **Respuesta a la pregunta del encargo:** la deduplicación **no** cita un año equivocado en lo que hoy está
  `verified`, porque el lineage aún no usa los diccionarios de D-5. Si el lineage se vuelve a correr, una variable de
  2022 se «verificaría» con un documento que el INEI publicó para 2021 y que no se actualizó. El id con año 2021 es
  honesto; el problema es contar eso como «diccionario del año». Decisión en RV-D4.
- **[P] Corrección:** campo `same_as`/`inherited_by` explícito por año en `sources.yaml`, y una regla del lineage: un
  documento heredado se cita con su id original y marca «heredado», y no basta solo para `verified`.

### RV-06 · importante · Lo que «verified» significa para diseño y marco es débil, y D-5 lo multiplicaría
- **Dónde:** `scripts/catalog_lineage.R` (bloque «derived / frame»). `verified` = el nombre de la variable aparece en
  algún renglón de un diccionario del año. `catalog/README.md` lo dice («figura en el diccionario del año»), pero
  `verified` en el resto del repo significa «comprobado en la fuente».
- **Datos [V: derived, `rv02_lineage_diccionarios.R`]:** de las 176 prioritarias `candidate` «sin diccionario del año»,
  **171** tienen hoy su nombre en un diccionario registrado de ese año. Si se vuelve a correr el lineage, pasan a
  `verified` sin que nadie mire la etiqueta. Las 5 que faltan son PESO15_AJUS 2015, PESO_MAY15AÑOS 2014 (con Ñ, el
  tokenizador no la lee), dos PESO15_AMAS y UBIGEO 2018.
- **Contradicciones con lo que ya está escrito:** las de RV-04, para 2010-2013. No hallé otras en `lineage.csv`
  2009-2013, porque esas filas son `candidate` sin afirmación de contenido.
- **[P]:** antes de volver a correr, endurecer el criterio. Pedir diccionario del mismo archivo (o del único
  diccionario del año en 2009-2013), una etiqueta compatible con lo curado (expresión de control, como en las
  directas) y excluir los heredados (RV-05). Decisión en RV-D5.

### RV-07 · menor · HV022 de RECH0 2014 cita el diccionario de Salud
- **Dónde:** `catalog/lineage.csv`, 2014 RECH0 HV022 → `endes-2014-DiccionarioSalud:49`.
- **[V: derived, rv02]:** es 1 de las 41 filas `verified` de diseño o marco. Sucede porque el script, en 2014, cae a
  cualquier diccionario del año sin «_-_». HV022 sí figura en el diccionario de Hogar 2014 (el texto lo lista), pero la
  cita apunta a otro archivo.
- **[P]:** queda resuelto con el criterio de RV-06 (diccionario del mismo archivo).

### RV-08 · importante · Varias reglas de `catalog_check.R` son tautológicas o miden menos de lo que dicen
- R13 (`scripts/catalog_check.R:116-120`) exige `method = curated` y `check` que empiece por «ok:» para `verified`. Pero
  esos campos los escribe el mismo script que asigna `verified`, así que la regla no puede fallar salvo que se edite a
  mano. No comprueba que la página contenga la pregunta ni que la paráfrasis sea fiel (RV-01 pasó en verde).
- R13 afirma «prioritarias no verificadas con motivo visible», pero solo marca las que tienen `method == "none"`.
  Las **1 859** filas prioritarias de REC84DV (violencia, C-3) tienen `check` y `note` vacíos.
- R12 y R17 comprueban que el `source_id` exista y que la página sea un número, no que la página exista en el
  documento ni que contenga lo citado. `rv05_specs.R` hace esa prueba para los specs: 55/55 bien.
- R18 (`:180`) dice comprobar el retiro de D-4. Para la equivalencia solo compara el **número de filas** (33 107) del
  diccionario regenerado. La comparación celda a celda de D-4 («0 diferencias») no quedó como regla. Además excluye
  cualquier línea que diga «D-4» o «retirad», un escape amplio.
- R7 dice «ninguna columna de catalog/ lleva identificadores», pero solo revisa `levels`.
- **[P]:** sumar reglas que lean la fuente: R21, página citada que contiene el número de pregunta (como rv05) para
  lineage `verified` y specs; R22, diccionario citado del mismo archivo; R18b, hash del diccionario largo regenerado
  frente al último validado; R13b, motivo no vacío en toda prioritaria no verificada. Decisión en RV-D6.

### RV-09 · importante · 2020: salud mental y alcohol por teléfono con cuestionario reducido; el spec de alcohol explica mal el perdido
- **Dónde:** `indicators/csmc-tratamiento-alcohol/spec.yaml:15-18` atribuye el perdido de QS730 al filtro de la 206
  «(99.8 % de perdido en QS731)». En los specs de 707 y 9 ítems, 2020 aparece como un año más.
- **Datos [V: derived, `rv05_specs.R` sobre `catalog/availability.csv`]:** QS730 tiene 11,5-15,1 % de perdido de
  sistema en todos los años **salvo 2020 (57,2 %)** y 2021 (20,5 %). QS707, QS700A, QS206 y QS23 tienen 2,6-7,5 % en
  todos los años. El 99,8 % es de QS731 (lugar), no de QS730.
- **Fuente [V]:** el filtro de la 730 es el mismo en 2019, 2020 y 2021 (pregunta 206; cuestionarios de esos años,
  bloque 730), así que el salto de 2020 no sale del flujo. La ficha 2020 (endes-2020-FichaTecnica:8-9) trae una
  tabla de preguntas por sección y modo. **Salud mental: 28 preguntas presenciales y 8 en el cuestionario telefónico
  modificado.** Factores de riesgo de ENT: 21 y 15. La ficha 2021 (endes-2021-FICHA_TECNICA_ENDES_2021:9) declara
  entrevista directa y telefónica.
- **Qué falta [C: no está en los documentos registrados]:** cuáles son las 8 preguntas de salud mental del cuestionario
  telefónico (¿entran 700 y 707?) y si ese cuestionario está publicado. Que QS707 tenga poco perdido en 2020 sugiere que
  sí se preguntó, pero el texto y el orden por teléfono pueden diferir (efecto de modo).
- **[P]:** corregir la explicación del spec de alcohol. Anotar 2020 (y 2021) como años con modo mixto y cuestionario
  reducido en los specs de 707, 700 y 730. Consulta nueva al INEI (Q037). Si se excluye 2020 o se hace una
  sensibilidad, lo decide el estudio (nivel B), no el catálogo.

### RV-10 · importante · El borrador del lote 1 tiene una cifra mal calculada y tres preguntas ya respondidas en parte
- **Pregunta 2** (`queries/lotes/lote-01.md:42-50`): las medias 0,90-1,01 y 0,92-1,01 incluyen los hogares y mujeres con
  peso 0. La conclusión «sugiere una normalización cercana a 1» es cierta para HV005 y V005, pero **falsa para el peso
  15+** (RV-03). Conviene preguntar lo que no se sabe: a qué se normaliza el peso 15+, por qué su suma supera al n
  entrevistado desde 2015 y por qué 2013 no está normalizado.
- **Pregunta 1** (`:37-40`): la ficha 2020 ya da el número de preguntas por sección y modo, y la ficha 2021 declara el
  modo mixto (RV-09). Conviene preguntar por las 8 preguntas de salud mental, por el cuestionario telefónico publicado y
  por la variable de modo.
- **Pregunta 5** (`:59-62`): habla de «coordenadas del centro poblado», pero los diccionarios de RECH0 etiquetan
  LONGITUDX y LATITUDY como «Longitud/Latitud **del conglomerado**» (endes-2019-DiccionarioHogar_-_RECH0:2;
  endes-2024-Diccionario_-_RECH0:2). La pregunta debe partir de eso. Lo del desplazamiento sigue abierto.
- **Pregunta 6** (`:64-66`): «¿desde qué año se usa el marco del Censo 2017?» ya está en `catalog/surveys_facts.yaml`
  [V]: 2020 mixto (83,4 % SISFOH y 16,6 % CPV 2017; endes-2020-FichaTecnica), 2021 en adelante 100 % CPV 2017
  (endes-2021-FICHA_TECNICA_ENDES_2021). Se puede quitar esa subpregunta y dejar la del ajuste recomendado.
- Preguntas 3, 4 y 7: no encontré respuesta en los documentos registrados. Q017: no hay «PHQ» en ningún texto del
  INEI de la bóveda; solo aparece en el protocolo de Percy.
- **[P]:** reescribir las preguntas 1, 2, 5 y 6 y sumar el punto de QS730 2020 antes de que Percy lo envíe. Decisión
  en RV-D7.

### RV-11 · menor · `surveys_facts.yaml`: 15/15 correctos, cabecera desactualizada
- **Muestra [V]:** 15 hechos al azar (`rv07_muestra_surveys_facts.R`), cada uno leído en su página: los 15 coinciden
  (0/15, IC 95 % exacto 0,0-21,8 %; `rv08_ic_muestras.R`). Incluye cifras de muestra (2012, 2016, 2018, 2020), marco,
  población objetivo, panel y modo.
- **Cabecera** (`catalog/surveys_facts.yaml:6-8`): dice que 2014 no tiene ficha y que la del zip de violencia 2014
  «no estaba» en `sources.yaml`. Desde la sesión C está registrada (`endes-2014-violencia-Ficha_Tecnica`), pero 2014
  sigue sin hechos curados.
- **[P]:** actualizar la cabecera y curar los hechos de 2014 desde esa ficha.

### RV-12 · menor · Fichas con citas redirigidas: ciertas, pero una afirmación quedó vieja
- Las citas redirigidas por D-4 siguen siendo ciertas donde se probó. Por ejemplo, H11 y H31 toman solo 0, 2 y 8 en
  2009-2024 según `catalog/levels.csv` (el código 1 no aparece, ni siquiera como «<10»).
- `knowledge/facts/diseno-y-pesos.md:131` y su par en `dhs-vs-endes-contraste.md` siguen diciendo que «no se sabe si
  los pesos están normalizados» y que «los marginales no traen la suma». Desde la sesión B, `modules.csv` sí trae la
  suma, y RV-03 resuelve HV005 y V005.
- Cosmético: `dhs-vs-endes-contraste.md` lista `catalog/availability.csv` dos veces en sus fuentes.
- **[P]:** nota de actualización fechada en ambas fichas cuando Percy decida RV-D2.

### RV-13 · menor · Fichas P12b: confirmadas en la fuente
- Verificador Sonnet 5.5, solo lectura, consulta del 2026-12-08:
  - **Confirmado:** DHS-Indicators-R y DHS-Indicators-Stata sin licencia (`license: null`, sin archivo LICENSE).
  - **Confirmado:** último commit `fe6659a` del 2025-01-09 y `807ddaa` del 2024-10-17.
  - **Confirmado:** la API de DHS devuelve 10 encuestas de Perú, la última PE2012DHS.
  - **Confirmado:** rdhs 0.8.1 (CRAN, 2023-11-21, MIT).
  - **Confirmado:** el valor por defecto de `survey.lonely.psu` es `"fail"` (ayuda `surveyoptions`).
  - **Confirmado:** survey 4.5, enaho 0.2.5 (GPL), ENDES.PE GPL-3 e inei-microdatos MIT (PyPI 0.2.3).
- No verificado: la opción `certainty` de `lonely.psu` (la ayuda devuelta lista fail, remove, adjust y average)
  [C: puede estar en otra sección de la ayuda]. ENDES.PE «último commit 2022-05-16» frente a `pushed_at` 2025-10-20
  [C: no se listaron los commits de master]. Las credenciales en texto plano de rdhs [C: no leído].
- Ningún veredicto cambia.
- **[P]:** al aplicar `survey` en la fase 2, leer la ayuda completa antes de elegir `lonely.psu` (decisión abierta de
  la fase 2).

### RV-15 · menor · Inventario: local y sin publicación; «Abrir archivo» delega en la asociación del sistema
- `tools/inventario/app.R:142` sirve en 127.0.0.1. No hay `rsconnect`, `deployApp` ni URLs externas en `tools/inventario/`.
- `inside_roots()` (`:17-20`) normaliza la ruta (resuelve `..`) y exige el prefijo de la bóveda o del repo con «/».
  Las rutas vienen de los manifiestos, no de texto libre. Correcto.
- `open_path(folder = FALSE)` (`:21-26`) hace `shell.exec()` sobre cualquier archivo dentro de esas raíces. Hoy los
  manifiestos solo apuntan a zip, pdf, csv, yaml, docx y png. Si un manifiesto listara un `.R`, `.bat` o `.exe`, el
  clic lo **ejecutaría**. [C: no probado si `normalizePath` sigue *junctions* de Windows hacia fuera de la raíz].
- **[P]:** lista blanca de extensiones para «Abrir archivo» (pdf, csv, txt, md, png, docx, zip); para lo demás, solo
  la carpeta.

### RV-14 · menor · Concordance: un falso `renamed` por nombre de cuestionario (Q452 → M69)
- **Muestra:** 30 filas (`rv06_muestra_concordance.R`), sobremuestreando `renamed` y `same-name` en archivos no
  esperados. No es autoponderada, así que la tasa se da por estrato. El verificador (Sonnet 5.5, solo lectura) abrió
  cada página citada de los mapas y manuales Recode DHS-VI/VII. Revisé yo el error.
- **Resultado [V: derived, `rv08_ic_muestras.R`]:** 1/30 = 3,3 % (IC 95 % exacto 0,1-17,2 %). Por estrato:
  `renamed` 1/10 (0,3-44,5 %); `same-name` en otro registro o sin mapa 0/10 (0-30,8 %); `same-name` esperado 0/5; y
  `endes-only` 0/5 (ninguno de los nombres aparece en los cuatro textos DHS).
- **El error:** `catalog/concordance.csv`, REC95 Q452 → M69 (`rename_basis = questionnaire-name`, rename_page7 = 174).
  El apéndice del manual DHS-VII p174 iguala Q452 con M69 (lugar del control posnatal), pero en ENDES Q452 es el
  «Número de orden en la historia de nacimiento» (`catalog/variables/REC95.csv`, 2015-2018). Coinciden en el nombre,
  no en el contenido. Hay solo 4 filas `questionnaire-name` y esta es 1 de ellas (25 %, IC 0,6-80,6 %). QHNUMBER = HV002
  («vivienda seleccionada» frente a «household number») es compatible en sentido laxo.
- **[P]:** el método `questionnaire-name` debe exigir el archivo del cuestionario correspondiente (Hogar/Individual) y
  una etiqueta compatible. Q452 pasa a `endes-only`. Las páginas de M69 son correctas; falla la equivalencia.

## 3. Concordance (punto 6)

Ver RV-14. Fuera de ese caso, en las 30 filas las páginas citadas contienen el nombre DHS y las etiquetas son
compatibles. `file_vs_record` es coherente con la asignación de archivos a registros que declara el README (la de REC95
sigue `[C: inferido]`).

## 4. Decisiones sembradas para Percy (puerta `fase1-revision`)

RV-D1 a RV-D7 en `docs/decisions/decisions.json`, registro `docs/decisions/fase1-revision_decisiones.md`, artefacto
privado (URL en la puerta). No están decididas. Las consultas que solo puede responder el INEI van a
`queries/queries.yaml` (Q037-Q039).

## 5. Lo que esta revisión no cubrió

- La muestra del lineage cubre CSALUD01, RECH0 y RECH23 `verified`; no revisa las 34 956 `candidate`, que el catálogo
  ya marca como pista.
- Violencia (REC84DV) y la regla de armonización de 708 se dejaron fuera por decisión C-3 y por el nivel B.
- No se abrieron todos los PDF: el texto extraído bastó, salvo los saltos de flujo 701-707, que se miraron en la
  página renderizada del cuestionario 2019 (p15-16; se confirmó que 707 se pregunta a todos).
