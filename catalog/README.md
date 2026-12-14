# catalog/ — catálogo ENDES (fase 1, sesión B)

Repo no oficial, sin afiliación al INEI ni a The DHS Program. **Generado por script; nunca se edita a mano**
(salvo `surveys_facts.yaml`, que es curado y lleva fuente y página en cada hecho). Diseño: `docs/fase1/diseno-sesionA.md`
(F1-1 a F1-9, `docs/decisions/fase1-diseno_decisiones.md`). Solo metadatos y marginales: **nada por registro**
(ni UBIGEO por hogar, ni coordenadas, ni identificadores de caso). Marcas: [V] verificado en la fuente,
[C: motivo] sin verificar, [P] propuesta, `derived` = sale de un script.

## Cómo se regenera (en este orden)

```
Rscript scripts/catalog_variables.R      # variables/            (metadatos SPSS; segundos)
Rscript scripts/catalog_availability.R   # availability.csv, levels.csv   (lee todos los .sav; en paralelo)
Rscript scripts/catalog_modules.R        # modules.csv           (config/catalog_units.csv + llaves y pesos)
Rscript scripts/catalog_surveys.R        # surveys.yaml          (surveys_facts.yaml + métricas)
Rscript scripts/catalog_lineage.R        # lineage.csv, qs708_codes.csv (cuestionarios del año + config/lineage_curated.csv)
Rscript scripts/catalog_concordance.R    # concordance.csv       (mapas y manuales Recode DHS-VI/VII)
Rscript scripts/catalog_check.R          # valida claves y referencias cruzadas (sale con estado 1 si falla)
```
`--years=2014,2015` ejecuta solo esos años y los **reemplaza** en la tabla existente. Los zips y los `.sav` están en la
bóveda privada (`paths.local.yaml`); los scripts extraen un archivo a un temporal y lo borran. Nada se escribe en la bóveda.

## Claves y convenciones

- `file` = archivo **canónico**: mayúsculas y sin el sufijo `_AAAA` que el INEI añade desde 2023 (`CSALUD01_2023` →
  `CSALUD01`). `file_physical` guarda el nombre real del `.sav`.
  **Única excepción (RV-D3, Percy 2026-12-08):** `RECH9` de 2010 se llama `RECH9_2010HOG`: es otro módulo (nivel hogar,
  máx. 1 registro por hogar, heridas SH26-SH34; diccionario 2010 p3 y p24) que solo comparte el nombre físico con el
  `RECH9` de 2011-2013 (máx. 10 por hogar). La define `CANON_EXCEPTIONS` en `scripts/catalog_lib.R`; la regla R23 de
  `catalog_check.R` impide otras. `scripts/catalog_apply_canon_exceptions.R` la aplicó sin releer los `.sav`.
- `variable` = nombre en **mayúsculas**; `variable_original` = nombre tal como viene en el `.sav` (hay diferencias de
  mayúsculas entre años, p. ej. `Peso15_amas` 2023).
- `year` es el año de la encuesta (texto). `module_code` es el código de módulo del portal de microdatos
  ([V] `config/portal_modules.csv`): 73 hasta 2019 y 1637 desde 2020 para «Mortalidad Materna - Violencia Familiar»
  (REC83 y REC84DV, F1-1).
- CSV UTF-8. Si una tabla pasa de 5 MB se parte por archivo canónico: `catalog/<tabla>/<ARCHIVO>.csv`
  (`variables/` ya está partida). `read_table()` de `scripts/catalog_lib.R` lee las dos formas.

## Tablas

| tabla | clave | columnas | script |
|---|---|---|---|
| `variables` | `year, file, variable` | `module_code, file_physical, pos, variable_original, label, type, codes, na_spss` (códigos como `valor=etiqueta; …`; `na_spss` = valores o rango de perdidos de usuario definidos en SPSS) | `catalog_variables.R` |
| `availability` | `year, file, variable` | `n, n_sysmiss, n_usermiss, pct_sysmiss, pct_usermiss, n_distinct` (de valores válidos), `all_missing, constant, min, max` (min/max solo en numéricas no temporales y sin coordenadas) | `catalog_availability.R` |
| `levels` | `year, file, variable, value` | `label, n, is_spss_na`; solo variables numéricas con ≤ 30 valores distintos válidos y sin identificadores; celdas con n < 10 aparecen como `"<10"`; el texto libre no recibe niveles | `catalog_availability.R` |
| `modules` | `year, file` | `survey_code, module_code, module_name, file_physical, n_vars, n_rows, unit, key_vars, key_present, key_unique, n_dup_keys, cluster_var, cluster_in_file, strata_var, strata_in_file, weight_var, weight_vars_in_file, weight_default_file, weight_n, weight_n_pos, weight_sum_div1e6, weight_mean_pos, unit_mark, unit_source` | `catalog_modules.R` |
| `surveys.yaml` | año | `survey_code`, `derived` (métricas por script), `facts` (de `surveys_facts.yaml`), `facts_status` | `catalog_surveys.R` |
| `surveys_facts.yaml` | año | `field, value, mark, source, page` (fuente = id de `manifests/sources.yaml`) | **curado** |
| `priority_presence_csmc.csv` | `id, variable` | años con la variable, años del archivo sin ella | `priority_vars_presence.R` |
| `concordance` | `file, variable` | `years, endes_label, dhs_name, dhs_record6, dhs_record7, match, rename_basis, rename_page7, file_vs_record, map_page6, map_page7, manual_page6, manual_page7, endes_code_values, dhs_code_values6, dhs_code_values7, codes_compare, codes_note, state, mark` (ver sección siguiente) | `catalog_concordance.R` (+ `dhs_map_lib.R`) |

| `lineage` | `year, file, variable` | `q_number, q_text` (paráfrasis propia, solo en curadas), `source_id, page, kind` (direct \| derived \| frame \| unknown), `method` (curated \| qs-number \| recode-name \| label-search \| none), `state` (candidate \| verified), `priority, check, dict_source, dict_page, label_score, note` | `catalog_lineage.R` |
| `qs708_codes.csv` | `year, question, code` | `storage` (letters-string hasta 2022 \| binary-per-place desde 2023), `variable, dict_label, in_questionnaire, in_dictionary, note` | `catalog_lineage.R` |

Indicadores a E1 (F1-5): `indicators/<id>/spec.yaml` (definición, códigos, fuente y página por año, opciones sin elegir).

## Lo que `lineage.csv` afirma y lo que no (F1-4)

- Una fila por variable × año (todas). `verified` = variable de la lista prioritaria (`config/priority_vars_csmc.csv`)
  revisada en `config/lineage_curated.csv` **y** cuya pregunta el script encuentra en el cuestionario del año con la
  expresión de control dentro del bloque (`check` = «ok: …»). Para variables de diseño o marco (`kind` derived/frame),
  `verified` = figura en el diccionario del año (solo hay diccionarios 2014, 2019 y 2024); desde RV-D6 R22 exige además que el
  diccionario citado sea del mismo archivo, que la variable figure en la página citada y que el documento no sea heredado.
  **Criterio estricto (RV-D4 y RV-D5, aún sin correr completo; va al inicio de la fase 2):** `scripts/catalog_lineage.R` verificará
  diseño y marco solo con (a) diccionario del mismo archivo (en 2009-2013, el único general del año), (b) documento propio del
  año (un documento heredado, `inherited_by` en `manifests/sources.yaml`, se cita con su id original y `dict_inherited = TRUE`,
  y no basta) y (c) etiqueta SPSS compatible con la expresión de control curada (`check_regex` en `config/lineage_curated.csv`).
  Probado en una muestra (`--years=… --files=… --out=…`, sin tocar `catalog/`): 2009-2014 y 2019 verifican con diccionario
  propio y sin regresión sobre los verified actuales; 2022 queda `candidate` por heredado.
- `candidate` = pista automática, **no** prueba: número de pregunta (QSnnn), página del manual Recode DHS-VI (no da la
  pregunta ENDES; `kind` unknown) o búsqueda de la etiqueta en el cuestionario (`label_score` = proporción de palabras
  halladas, ≥ 0,6). El nombre no siempre es el número de pregunta (QS25A = preg. 25; QS25AA = preg. 25A).
- La página es la del visor PDF del documento citado (`source_id` de `manifests/sources.yaml`). No se copia texto del INEI.
- Violencia (REC84DV, D1xx): `candidate` hasta que el estudio defina el indicador (decisión C-3).

## Lo que `concordance.csv` afirma y lo que no (Q026, F1-2)

Una fila por variable ENDES (`file` × `variable`, mismas claves que `variables/`; RE212232 se deja aparte de RE223132).
`Rscript scripts/catalog_concordance.R` (lee `variables/` y, de la bóveda y solo en lectura, el texto del mapa y del manual
Recode DHS-VI y DHS-VII; no lee microdatos; no copia etiquetas DHS: solo páginas y, en `dhs_code_values*`, los valores
numéricos de los códigos que el manual lista). Los conteos por `match` y `codes_compare` los imprime el script.

- `match`: `same-name` = el nombre ENDES es un nombre del mapa o del manual Recode de **hogar o mujer** (los hombres se
  excluyen); `renamed` = `rename_basis` `array-suffix` (arreglo `_NN` cuya base está en el Recode: V304_01 → V304; la página
  de la base está en `map_page*`) o `questionnaire-name` (nombre de cuestionario DHS-VII que el apéndice del manual DHS-VII,
  pp. 167-184, iguala a un Recode: QHNUMBER = HV002; `rename_page7` = página de esa línea). **Desde RV-14 (2026-12-08)** solo vale si el archivo ENDES es el del cuestionario correspondiente y la etiqueta es compatible, revisados uno a uno (`QN_REVIEWED` en `catalog_concordance.R`: QHNUMBER en CSALUD01 y CSALUD08, QRESULT en CSALUD01); lo demás es `endes-only` (p. ej. REC95 Q452, que coincidía por nombre con M69 pero es el número de orden en la historia de nacimiento); `endes-only` = no está en el mapa ni
  en el manual DHS-VI/VII.
- Los nombres de recodes antiguos de Q026 (HV130-HV139, HV248-HV251, HV033/HV043, V033/V043) **no son `renamed`**: conservan el
  nombre. El mapa DHS-VI/VII no los lista, pero el manual DHS-VI sí los define (HV033/HV043 p17, HV130-HV139 p20, HV248-HV251
  p23, V033/V043 p41; M51A p65): quedan `same-name`, `file_vs_record = manual-only`, `map_page*` vacío, `manual_page6` lleno.
  No están en el manual DHS-VII.
- `file_vs_record`: `expected` (el archivo ENDES corresponde al registro Recode de esa variable), `other-record` (el
  archivo corresponde a otro registro; típico de CASEID/HHID, llaves, y de AWFACT* y ML101 en RE223132), `unmapped-file` (CSALUD01/08,
  DIT, REC91, RECH8-RECH11, RECHM no tienen registro asignado), `manual-only`. La asignación archivo → registro (RECH23 = RECH2+RECH3,
  REC0111 = REC01+REC11, RE223132 = REC22+REC31+REC32, REC43 = REC43+REC4A) viene de `dhs_vs_endes.R`; REC83 ← REC83, REC84DV ← REC84+RECDV,
  REC94 ← REC94 y REC95 ← REC95 se añadieron por nombre de archivo y solapamiento de nombres: [C: inferido; el INEI no la documenta en lo leído].
- `codes_compare`: compara los **valores** del diccionario ENDES del año más reciente con la lista de códigos del manual
  cuando el manual la trae en una columna con ≥ 2 códigos sin repetir (unas 15 variables de ~3 300; el manual describe casi todo en
  prosa). El resto es `not-compared` con su razón en `codes_note`. `differ` no es error: V3A07, M72 y M73 listan categorías
  mayores (10, 20, 30…) y ENDES usa subcódigos de 2 dígitos del esquema DHS (la nota lo dice).
- `state`/`mark`: todo es `candidate` con `[C: motivo]` salvo las filas `verified` (`[V]`), donde se abrió la página del manual
  DHS-VI (`manual_page6`) y se confirmó que el nombre y la etiqueta ENDES equivalen a la definición del manual
  (HV130-HV138, HV248-HV251, HV033, HV043, V033, V043, M51A y los elementos `_01` de V304, V304A, V305, V307). `verified` **no**
  verifica códigos ni universos (BASE).
- **No afirma** que el contenido, el universo, el filtro o la pregunta coincidan por tener el mismo nombre; la comparación de
  códigos cubre muy pocas variables; las variables ENDES propias (S*, QS*, QI*…) quedan `endes-only` aunque midan lo mismo que
  una del Recode con otro nombre: no se buscó equivalencia semántica (eso sería `commentary` firmado, no un cruce por script).
  Tampoco usa DHS-V ni anteriores (no hay mapa en la colección).

## Lo que `modules.csv` afirma y cómo se sabe

- `module_name`: nombre del módulo en el portal [V] (años 2013-2025). Para 2009-2012 viene del plan de descarga
  (`(plan de descarga) …`), que se escribió a partir del portal.
- `unit`, `key_vars`, `cluster_var`, `strata_var` y las candidatas de peso vienen de `config/catalog_units.csv`, **curado**,
  con su marca por fila (`unit_mark`) y fuente (`unit_source`). Son [V] solo donde la ficha técnica 2024 p11 (o 2015-2016
  p8, 2020 p11-12) lo dice; el resto es [C: inferido de nombres de variable y convención DHS Recode] hasta el lineage
  de la sesión C.
- `key_present`, `key_unique` y `n_dup_keys` son **derived**: se leen solo las columnas de llave y se cuentan duplicados.
  Una llave curada que no es única es un hallazgo (la llave propuesta es incompleta), no un error del catálogo.
- `weight_var` es la primera candidata presente en ese archivo y año. `weight_n` es el n con peso no perdido; `weight_n_pos`,
  `weight_sum_div1e6` y `weight_mean_pos` son el n con peso > 0, la suma del peso dividido entre 1 000 000 (fórmula de la
  ficha 2024 p11) y su media **entre los pesos > 0** (RV-D2, 2026-12-08: la media sobre todas las filas, ceros incluidos,
  se retiró porque los ceros son personas u hogares no entrevistados y hacía parecer normalizado lo que no lo está). Es un
  marginal del propio peso (no se cruza con nada) y el insumo de **Q020** y **Q013**: si la suma es el n con peso > 0 (media 1),
  el peso está normalizado como en DHS. Hoy: HV005 y V005 sí (salvo 2013); el peso de salud 15+ solo en 2014. El catálogo
  registra el número; la interpretación es de Percy y del INEI (Q038).
- `cluster_in_file`/`strata_in_file` indican si la variable existe en ese archivo; si no (p. ej. `HV022` en `CSALUD01`),
  se trae de `weight_default_file` por `HHID`.
- **Convención de diseño para analizar (L1-2, Percy 2026-12-08):** `strata_var` guarda la variable del INEI (`HV022`), pero el
  estrato de análisis es **departamento × `HV022`** (`HV024` + `HV022`). Es igual al `HV022` original salvo en 2015-2017,
  donde `HV022` solo trae el área (3 códigos). Conglomerado: `HV001` o `QHCLUSTER`. Los pesos se usan siempre, también en
  descripciones. Varianza por linealización de Taylor, anotada como conservadora con el muestreo equilibrado
  (`knowledge/facts/diseno-muestral-cubo.md` §5).
- **Coordenadas (L1-3):** `LONGITUDX`/`LATITUDY` son de centro poblado y de precisión incierta. El distrito se asigna por
  código, nunca por coordenadas; los usos finos llevan sensibilidad con buffers (`knowledge/facts/geografia.md`).

## Reglas de privacidad y de publicación

- `levels` oculta celdas < 10, no tiene identificadores ni texto libre; las coordenadas nunca entran (ni min/max).
- Las etiquetas y códigos del INEI son documentación de un tercero (`LEGAL.md`): se citan, no se republican en bloque.
  `variables.csv` se versiona por D0-7 (decisión de Percy, fase 0); la revisión legal de fase 3 puede cambiarlo.
- `profiles/` era la salida de la fase 0. En la sesión D (D-4, 2026-12-08) se retiró lo que `catalog/` reemplaza:
  `dictionary_long` (→ `variables/`, también con `scripts/dictionary_from_catalog.R`), `marginals` y `geo_presence`
  (→ `availability.csv`), `levels` (→ `levels.csv`; las 321 filas que no pasan son QS708/QS731/QS731X, en
  `qs708_codes.csv`, y SH34O$/SH34T$ de RECH9 2010) y la presencia CSMC (→ `priority_presence_csmc.csv`). Lo que
  sigue en `profiles/` no tiene reemplazo (ver `profiles/README.md`). R18 de `scripts/catalog_check.R` lo vigila.
