---
pieza: "Paquete R pointblank (Richard Iannone / Posit) — auditoría P12b ampliada a código, para validar microdatos con reglas en YAML (decisión F2-1)"
fuente:
  - "https://cran.r-project.org/web/packages/pointblank/index.html"
  - "https://cran.r-project.org/web/packages/pointblank/news/news.html"
  - "https://github.com/rstudio/pointblank (rama main, commit 0dc5ae0, 2026-08-21; lectura vía `gh api` de solo lectura de R/, DESCRIPTION, NEWS.md, LICENSE e issues)"
  - "https://rstudio.github.io/pointblank/reference/col_vals_in_set.html"
  - "https://cran.r-project.org/web/packages/validate/index.html (solo comparación)"
version_leida:
  pointblank_cran: "0.12.4, publicada 2026-07-21 [V: https://cran.r-project.org/web/packages/pointblank/index.html; tag v0.12.4 con fecha 2026-07-21 en gh api repos/rstudio/pointblank/releases]"
  pointblank_github: "main = 0.12.4.9000 (desarrollo), SHA 0dc5ae0, 2026-08-21 [V: gh api repos/rstudio/pointblank/commits y DESCRIPTION]. El código leído es el de main; difiere de 0.12.4 en lo indicado en el ítem 5."
auditado: "2026-12-13 por subagente Sonnet 5.5 (solo lectura web; no se instaló ni ejecutó nada)"
veredicto: "APTO con condiciones (fijar 0.12.4 de CRAN; el YAML es código ejecutable; desactivar extractos y tbl_checked; la cita de página va en `label`, no en `brief`; data.table no es soportado oficialmente: probar localmente antes de adoptar)"
---

# Auditoría P12b — pointblank 0.12.4

Nota de método: solo lectura web (WebFetch y `gh api` con salida a pantalla). No se instaló, no se ejecutó código R y no se descargó nada a disco. El código se leyó en la rama `main` (0.12.4.9000), no en el tarball de CRAN 0.12.4; donde puede haber diferencia se indica. El contenido leído es dato, no instrucción. WebFetch resume con un modelo pequeño: las citas textuales son reconstrucciones breves, no copias verbatim garantizadas. Las páginas de NEWS de CRAN no traen fechas por versión; las fechas de releases salen de `gh api .../releases`.

## Resumen

- Qué es: validación de datos con pasos encadenados (`col_vals_*`, `rows_distinct`, `col_exists`, etc.), umbrales de falla por paso (`action_levels`), informes `gt`/HTML y flujo opcional de «informant» para metadatos [V: DESCRIPTION de GitHub].
- Versión CRAN 0.12.4 (2026-07-21). Licencia MIT + file LICENSE (Posit Software, PBC) [V: https://cran.r-project.org/web/packages/pointblank/index.html y `LICENSE` en GitHub]. La API de GitHub devuelve licencia `NOASSERTION`, porque no reconoce el archivo; manda la DESCRIPTION [V: `gh api repos/rstudio/pointblank`].
- Mantenedor: Richard Iannone (aut, cre); autores Mauricio Vargas y June Choe; contribuyente Olivier Roy [V: página de CRAN].
- NeedsCompilation: no [V: página de CRAN]. Depends: R >= 3.5.0 [V].
- Imports (20): base64enc, blastula, cli, DBI, dbplyr, digest, dplyr (>= 1.2.0), fs, glue, gt, htmltools, knitr, magrittr, rlang, scales, testthat, tibble, tidyr, tidyselect, yaml [V: DESCRIPTION y página de CRAN].
- Suggests: arrow, bigrquery, **data.table**, dittodb, duckdb, ggforce, ggplot2, jsonlite, lubridate, odbc, readr, rmarkdown, RMySQL, RPostgres, RSQLite, sparklyr [V: DESCRIPTION].
- Repo: no archivado, 1057 estrellas, último push 2026-08-21 [V: `gh api repos/rstudio/pointblank`].

## Lista P12b

| # | Ítem | Resultado | Evidencia |
|---|------|-----------|-----------|
| 1 | Qué hace y cuándo usarlo | Declara reglas de calidad por columna/fila (`col_vals_in_set`, `col_vals_between`, `col_vals_not_null`, `rows_distinct`, `col_exists`, `col_is_numeric`, `conjointly`, `specially`, etc.) con umbrales warn/error/notify, informe HTML y extractos de filas que fallan. Encaja con F2-1 (validar microdatos con reglas YAML). [V] | DESCRIPTION; lista de `R/` en GitHub (`col_vals_in_set.R`, `col_vals_between.R`, `col_vals_not_null.R`, `rows_distinct.R`, `col_exists.R`, `col_is_numeric.R`, `conjointly.R`, `specially.R`, `action_levels.R`, `all_passed.R`, `get_data_extracts.R`, `get_agent_report.R`) |
| 2 | Tamaño, estructura, documentación | Paquete solo R, sin compilación [V]. `yaml_write.R` ya tiene 1697 líneas [V]. Documentación pkgdown con una página por función y viñetas [V: https://rstudio.github.io/pointblank/]. Tamaño total en líneas [C: no medido]. | `gh api repos/rstudio/pointblank/contents/R` |
| 3 | Errores y avisos | Si el paso falla por error de evaluación (p. ej. columna inexistente en `col_vals_expr`), `pointblank_try_catch()` registra `eval_error = TRUE` con conteos `NA` y **ningún umbral se dispara**, ni con `stop_at = 1`: la regla puede pasar en silencio. Issue abierta #668 (2026-02-11) [V]. `col_vals_expr` con `NA` desde 0.12.3 los cuenta como falla con `na_pass = FALSE` y avisa [V: NEWS 0.12.3]. Otros pasos (`col_vals_gt` con columna inexistente) sí dan error inmediato [V: texto de #668]. Mensajes exactos del resto [C: no leído en la fuente]. | https://github.com/rstudio/pointblank/issues/668 ; NEWS |
| 4 | Opciones por defecto | `interrogate(extract_failed = TRUE, extract_tbl_checked = TRUE, get_first_n = NULL, sample_n = NULL, sample_frac = NULL, sample_limit = 5000)`; por defecto recoge hasta 5000 filas que fallan por paso, con todas las columnas [V: `R/interrogate.R` líneas 154-158 y `add_table_extract`, rama final `head(5000)`]. `embed_report = FALSE` por defecto en `create_agent` [V]. `x_write_disk(keep_tbl = FALSE, keep_extracts = FALSE)` [V: `R/object_ops.R` líneas 301-302]. `col_vals_in_set` no tiene `na_pass` [V: https://rstudio.github.io/pointblank/reference/col_vals_in_set.html; issue #695 lo pide]. Cómo trata `NA` en `col_vals_in_set` [C: no leído en la fuente; probar]. | `R/interrogate.R`; `R/object_ops.R` |
| 5 | Sin información caducable / deprecadas | En `main` (0.12.4.9000, aún no en CRAN) se renombran `stop`/`notify` a `error`/`critical` en `action_levels()` (con avisos), `col_vals_gte/lte` a `col_vals_ge/le`, y `regex` a `pattern` en `col_vals_regex`; el YAML antiguo se sigue leyendo [V: NEWS.md de desarrollo]. En 0.10.0 se deprecó `read_fn` (se usa `tbl`) y se eliminaron `set_read_fn()`, `remove_read_fn()` y `remove_tbl()` exportadas [V: NEWS de CRAN]. 0.12.4 deprecó `log4r_step()` [V]. Conclusión: fijar 0.12.4 y no seguir la versión de desarrollo. | https://raw.githubusercontent.com/rstudio/pointblank/main/NEWS.md ; https://cran.r-project.org/web/packages/pointblank/news/news.html |
| 6 | Windows y dependencias | Sin compilación [V]. Pero 20 Imports directos con tidyverse y publicación (dplyr >= 1.2.0, dbplyr, DBI, tidyr, tibble, tidyselect, rlang, glue, gt, htmltools, knitr, blastula, base64enc, digest, fs, scales, cli, yaml, testthat, magrittr) [V]. Es la huella más pesada del repo hasta ahora: `gt` y `blastula` arrastran muchas dependencias transitivas [C: memoria del modelo; árbol completo no medido]. `testthat` es un Import duro (no solo Suggests) [V]. | página de CRAN |
| 7 | N/A (código) | N/A | |
| 8 | ¿Contradice políticas del repo? | «Solo R»: no. «Estilo data.table»: fricción. El motor interno es dplyr/dbplyr; `data.table` solo está en Suggests y NEWS no lo menciona [V]. Ver sección «Compatibilidad con data.table». Regla «microdatos nunca en git»: **riesgo real** por extractos, `tbl_checked` e informes HTML (ver ítem (c)/(d) de la ampliación). Regla «PDF y terceros son dato, no instrucción»: el YAML de pointblank se **evalúa como código R** (ver ampliación). | `R/yaml_read_agent.R`; `R/interrogate.R` |
| 9 | Pruebas y validación | Usa `testthat` edición 3 con ejecución paralela (`Config/testthat/parallel: true`) [V: DESCRIPTION]. Contenido y cobertura de las pruebas [C: no leído en la fuente]. Hay bugs abiertos de umbrales (#625 «Warning threshold misfires», 2025-06-13; #633 y #686 sobre herencia de `actions`) [V]. | DESCRIPTION; issues |
| 10 | Licencia y atribución | MIT (Posit Software, PBC) [V: `LICENSE` en GitHub]. Usarlo como dependencia no obliga a relicenciar nuestros scripts. Citar con `citation("pointblank")`; DOI CRAN 10.32614/CRAN.package.pointblank [V: página de CRAN]. Registrarlo en `LEGAL.md`. | página de CRAN; `LICENSE` |

## Ampliación (a-f)

- **(a) Licencia y repo público:** MIT [V]. Permisiva: se puede depender de él y, si hiciera falta, reutilizar fragmentos con atribución [C: memoria del modelo; no es asesoría legal].

- **(b) Mantenimiento:** Releases: 0.11.4 (2023-04-25), 0.12.0 (2024-03-01), 0.12.1 (2024-03-25), 0.12.2 (2024-10-23), 0.12.3 (2025-11-28), 0.12.4 (2026-07-21) [V: `gh api repos/rstudio/pointblank/releases`]. Cadencia: de 1 a 13 meses entre versiones, irregular. Último commit en `main` 2026-08-21 (3,7 meses antes de esta auditoría), con trabajo reciente de YAML, documentación y renombres [V]. 106 `open_issues_count` (incluye PR abiertas) [V]. El mantenedor responde en issues (p. ej. prometió priorizar #693 el 2026-09-28; no verificado si se cumplió) [V: comentarios de #693]. Mantenedor principal único (Iannone) con contribuyentes [V]. En 0.12.4 hay varios arreglos hechos por contribuyentes externos [V: NEWS]. Riesgo de continuidad: medio.

- **(c) Red:**
  - `interrogate()` y el cálculo de reglas sobre un data.frame no hacen llamadas de red [C: no se leyó todo `interrogate.R`; solo se buscaron cadenas de red, sin coincidencias de `http`, `download` ni `curl` fuera de las citadas].
  - `email_blast()` usa `blastula::smtp_send()`; solo actúa si se asigna como acción (`notify`) y exige credenciales SMTP [V: `R/emailing.R` línea 234]. No usarlo.
  - `tbl_from_file`/`file_tbl` con URL descarga con `utils::download.file` (curl/libcurl) [V: `R/tbl_from_file.R` líneas 299-614]. No se usa en nuestro flujo.
  - **Informes HTML de `get_agent_report()`/print del agente:** cargan IBM Plex Sans desde Google Fonts (`gt::google_font`) y `@import` de `balloon-css` desde `unpkg.com` al abrir el HTML. No hay opción para desactivarlo; issue #693 (abierta, 2026-09-28) lo pide por RGPD, y dice que con HTML autocontenido (Quarto `embed-resources`) se descarga la fuente al renderizar y suma unos 10 MB [V: `R/get_agent_report.R` líneas 1978-1982; issue #693]. Efecto: abrir el informe en un navegador envía IP a Google y a unpkg; renderizar autocontenido hace red en la máquina del agente. Para el catálogo: no generar el informe HTML; leer el resultado con `get_agent_x_list`/tabla de `validation_set` en consola [P].

- **(d) Escritura en disco:**
  - `yaml_write()` escribe el YAML donde se indique [V: `R/yaml_write.R`]. Probablemente sobrescribe sin aviso [C: no verificada la lógica de sobrescritura].
  - `x_write_disk()` guarda el agente con `saveRDS`; por defecto sin tabla y sin extractos (`keep_tbl=FALSE`, `keep_extracts=FALSE`) [V]. Si alguien pone `keep_tbl=TRUE`/`keep_extracts=TRUE`, el RDS contiene microdatos.
  - El informe HTML incrusta **las filas que fallan** como CSV en base64 dentro de un enlace `data:text/csv;base64,...` por paso (botón «CSV»), hasta 5000 filas con **todas** las columnas del paso [V: `R/get_agent_report.R` líneas ~1490-1530; `add_table_extract`; NEWS 0.12.3: «Data extracts for `rows_distinct()`/`rows_complete()` now preserve all columns, not just the ones tested»]. Un informe HTML guardado dentro del repo puede contener registros individuales: riesgo directo frente a la regla «prohibido publicar registros individuales».
  - `yaml_read_agent()` y `yaml_agent_interrogate()` hacen `setwd()` temporal a la carpeta del YAML (con `on.exit`) [V: `R/yaml_read_agent.R` líneas 133-146].
  - El informe usa `tempfile()` para el CSV intermedio y lo borra [V].

- **(e) Supuestos sobre los datos / diseño:**
  - Tabla de entrada oficialmente soportada: `data.frame`, `tibble`, `tbl_spark` y `tbl_dbi` (PostgreSQL, MySQL, SQL Server, BigQuery, DuckDB, SQLite) [V: documentación de `create_agent`, sección «Supported Input Tables» en `R/create_agent.R`]. **`data.table` no figura en la lista**, `arrow` solo en Suggests sin soporte declarado [V].
  - `lang`/`locale` afectan las autodescripciones («autobrief») [V].
  - **Umbrales:** `action_levels(warn_at, stop_at, notify_at)` en 0.12.4 (en `main` se renombran `error`/`critical`) [V]. Un número < 1 se interpreta como fracción de filas que fallan; un entero >= 1 como conteo absoluto [C: memoria del modelo; no verificado en esta lectura; probar]. Si un paso define `actions` propios, **reemplaza** al conjunto del agente en bloque (no se fusionan niveles sueltos) [V: issues #633 y #686, ambas abiertas].
  - Cada regla de la ENDES debe leerse con los códigos oficiales; pointblank no sabe nada del cuestionario (la cita de página es nuestra).

- **(f) Riesgos frente a la ENDES (ver sección propia más abajo).**

## Respuestas a las siete preguntas del encargo

### 1. Tipos de tabla y data.table

- Soportadas oficialmente: data.frame, tibble, Spark, y bases vía DBI (PostgreSQL, MySQL, SQL Server, BigQuery, DuckDB, SQLite) [V: `R/create_agent.R`].
- La validación interna `is_a_table_object()` es `inherits(x, c("data.frame","tbl_df","tbl_dbi","tbl_spark"))`, así que un `data.table` (que hereda de `data.frame`) pasa [V: `R/utils.R` líneas 55-57]. El mensaje de error enumera «data frames, tibbles, or data.table objects» [V: `R/utils.R` línea 547].
- No hay manejo propio de data.table: la cadena `data.table` aparece una sola vez en el código (ese mensaje) y no en NEWS [V: búsqueda en todos los `R/*.R` y en NEWS de CRAN].
- Issues relacionadas: #303 «`data.table` syntax in preconditions» (abierta desde 2021; `preconditions` con sintaxis data.table falló con «could not find function "."»; el mantenedor dijo que probablemente no funciona y quería probarlo) y #353 «Accomodate data.table sources including iDate type» (abierta desde 2021; `draft_validation` falla con `IDate`; el mantenedor admitió: «no hacemos mucha prueba de pointblank + data.table») [V: issues 303 y 353].
- Conclusión: [P] no confiar en data.table como entrada. Entregar un `data.frame`/tibble plano (convertir con `as.data.frame()` o `setDF` sobre una copia). Las `preconditions` deben usar sintaxis dplyr, no data.table. Probar los casos 1 y 2 al final.

### 2. YAML: label/brief, actions por paso, lectura sin tbl

- `label` por paso: se guarda en el YAML [V: `R/yaml_write.R` pasa `label = step_list$label`; ejemplo de #586 muestra `label: a label` en el YAML].
- `brief` por paso: **no se guarda** en el YAML escrito (se selecciona del `validation_set` pero no se escribe) [V: issue #586 abierta, 2025-01-23, y el mantenedor confirma que «debería ser parte de la especificación»; `R/yaml_write.R` solo escribe `label` en cada rama de paso]. La rama de desarrollo de agosto 2026 (commits de YAML) no lo cambió [V: lista de commits; sin mención de brief en NEWS de desarrollo]. Conclusión: **la cita de la página del cuestionario debe ir en `label`**, no en `brief`. En 0.12.0 `label` admite variables `{glue}`; por tanto evitar llaves `{}` en las citas [V: NEWS 0.12.0; efecto exacto con llaves literales [C: no probado]].
- `actions` por paso: sí se escriben y se leen (`as_action_levels(step_list$actions[[1]])` al escribir; `make_action_levels_str` al leer) [V: `R/yaml_write.R`, `R/yaml_read_agent.R` líneas 475-531 y 647]. Un paso con `actions` sustituye al global.
- `tbl` en YAML: para escribir, `tbl` debe ser una fórmula de preparación (`~ ...`), «la preparación de la tabla debe ser autocontenida»; escribir un agente con una tabla directa falla con error informativo desde 0.12.3 [V: documentación de `yaml_write` en `R/yaml_write.R` líneas 120-125; NEWS 0.12.3].
- Lectura: `yaml_read_agent(filename, path)` y `yaml_agent_interrogate(filename, path)` **no tienen argumento para inyectar la tabla**; ejecutan la fórmula `tbl` guardada en el YAML [V: `R/yaml_read_agent.R` líneas 124-153 y 253-267]. `set_tbl()` existe en `R/object_ops.R` (línea 933) [V]; su uso sobre un agente leído y su firma exacta [C: no leído en la fuente]. Un YAML sin clave `tbl` o con `tbl` vacía [C: no verificado; el código arma `"  tbl = " + y$tbl`, puede dar error de parseo]. Probar en el caso 3.

### 3. ¿Se guardan filas de los datos?

Sí, en cuatro lugares (todos **evitables**):
1. `agent$extracts`: hasta 5000 filas que fallan por paso, **todas las columnas** [V: `interrogate.R`, `add_table_extract`; doc de `get_data_extracts`]. Desactivar: `interrogate(extract_failed = FALSE)`. Alternativa de contención: `get_first_n = 0`? [C: no verificado; mejor `extract_failed = FALSE`].
2. `agent$validation_set$tbl_checked`: la tabla procesada por cada paso (puede ser muy grande) con `extract_tbl_checked = TRUE` por defecto [V: `interrogate.R`]. Desactivar: `extract_tbl_checked = FALSE`. Consecuencia: `get_sundered_data()` deja de funcionar [V: doc del argumento].
3. Informe HTML (`get_agent_report()`, print, `export_report`): botón CSV con las filas de `extracts` en base64 [V: `get_agent_report.R`]. Sin extractos, el botón no aparece [C: inferido del código, que condiciona al contenido de `extracts`].
4. `x_write_disk()`: por defecto sin tabla ni extractos [V], pero con `keep_*` en TRUE los guardaría.
- Con `yaml_write()` nunca se guardan datos: el YAML contiene solo especificación [V: `yaml_write.R` selecciona columnas de especificación: `assertion_type, columns_expr, column, values, na_pass, preconditions, seg_expr, actions, label, brief, active`].
- Además el agente guarda `tbl` completo cuando se pasa una tabla directa a `create_agent()` [V: `create_agent.R` línea 562]. Con `x_write_disk(keep_tbl = FALSE)` se elimina al guardar.
- Política propuesta [P]: `interrogate(extract_failed = FALSE, extract_tbl_checked = FALSE)` siempre; no guardar ni versionar informes HTML ni RDS de agentes; versionar solo el YAML y un resumen numérico (conteos y proporciones por paso, derivado por script).

### 4. Red y disco

Resumido en la ampliación (c) y (d). Puntos clave: cero red en el cálculo; red al **ver** el HTML (Google Fonts, unpkg) y en `email_blast`/descargas remotas si se usan; `blastula` es Import duro pero no envía nada sin `email_blast`.

### 5. Dependencias

20 Imports directos [V]. Tidyverse completo (dplyr >= 1.2.0, tidyr, tibble, tidyselect, rlang, glue, dbplyr, DBI), más `gt`, `htmltools`, `knitr`, `blastula`, `base64enc`, `digest`, `fs`, `scales`, `cli`, `yaml`, `testthat`, `magrittr`. Exige dplyr >= 1.2.0 (reciente). Desproporcionado para un uso que solo necesita reglas y conteos: el repo tendría que aceptar esta huella o la fase 2 debe valorar `validate` (abajo).

### 6. Mantenimiento

Ver (b): releases irregulares (la más reciente 2026-07-21), repo activo (último commit 2026-08-21), no archivado, mantenedor único con apoyo, ~100 issues abiertas con bugs de umbrales sin cerrar desde 2025.

### 7. Alternativa `validate` (Mark van der Loo)

`validate` 1.1.7, publicada 2025-12-10, licencia GPL-3, Imports stats/graphics/grid/settings/yaml, requiere compilación; reglas en YAML; la página de CRAN no menciona data.table [V: https://cran.r-project.org/web/packages/validate/index.html]. Que acepte data.table al validar [C: no verificado; es data.frame en la práctica]. No auditado más allá de esta línea.

## Compatibilidad con data.table

- Verificado en código: pasa los chequeos de tipo, porque hereda de `data.frame` [V].
- No verificado: que los verbos dplyr que usa pointblank internamente (`mutate`, `filter`, `slice_sample`, `select`) devuelvan resultados correctos y sin efectos secundarios sobre el `data.table` original (por la semántica por referencia de data.table) [C: memoria del modelo; sin lectura de issues que lo confirmen ni lo descarten].
- Propuesta [P]: preparar con data.table y entregar a pointblank una copia plana `as.data.frame(dt)`, sin `setDT`/`:=` sobre el objeto que se entrega.

## Riesgos y decisiones abiertas para Percy (no se deciden aquí)

1. **El YAML es código.** `yaml_read_agent`/`yaml_agent_interrogate` arman una cadena de código R y la ejecutan con `rlang::eval_tidy(rlang::parse_expr(...))`; `tbl`, `preconditions`, `expr` y `specially` son expresiones R libres [V: `R/yaml_read_agent.R` líneas 150-153, 262-266, 398-472]. Un YAML de origen ajeno es ejecución de código arbitrario. Regla propuesta [P]: solo se leen YAML del propio repo, revisados en git; nunca YAML descargados.
2. **`brief` no sobrevive al YAML.** La página del cuestionario va en `label` (texto libre). Alternativa: guardar la referencia en el `spec.yaml` del indicador y no en el YAML de pointblank. Abierta.
3. **Silencio en errores de evaluación (#668) y umbrales dudosos (#625).** Una regla con un typo en una columna puede «pasar» sin disparar nada. Mitigación [P]: cada YAML empieza con `col_exists` de todas las columnas usadas y una comprobación de que ningún paso tenga `eval_error`; `all_passed()` no basta por sí solo.
4. **Semántica de umbrales:** fracción frente a conteo, y `actions` por paso que reemplaza al global. Decidir y fijar la convención del repo (todos los pasos con `actions` explícito, o ninguno).
5. **Extractos y HTML:** decidir si se prohíbe del todo `get_agent_report()` (propuesta [P]) y si el resumen se produce por script.
6. **Huella de dependencias (20 Imports):** aceptar o preferir `validate` o reglas propias en data.table con `testthat` (ya Import duro de pointblank pero no del repo).
7. **Versión:** CRAN 0.12.4 frente a `main` (renombres `stop`/`notify` → `error`/`critical`; `col_vals_ge/le`). Propuesta [P]: 0.12.4 y revisar al actualizar.
8. **Manejo de `NA` en `col_vals_in_set`** (sin `na_pass`): decidir con datos reales (ENDES usa códigos 8/9/99 para «no sabe» y `NA` para no aplica) [C: no leído en esta auditoría].

## Veredicto

**APTO con condiciones.**
Condiciones:
1. Fijar pointblank 0.12.4 de CRAN (no `main`).
2. `interrogate(extract_failed = FALSE, extract_tbl_checked = FALSE)` siempre; no generar ni versionar HTML ni RDS de agentes.
3. Solo leer YAML del propio repo (el YAML se evalúa como código R).
4. La cita de página va en `label` sin llaves; `brief` no persiste en YAML.
5. Entregar a pointblank un `data.frame`/tibble, no un `data.table`, hasta pasar los casos de prueba locales.
6. Registrar MIT en `LEGAL.md` y el costo de dependencias en `ESTADO.md`.

## Fuentes consultadas (URL)

- https://cran.r-project.org/web/packages/pointblank/index.html
- https://cran.r-project.org/web/packages/pointblank/news/news.html
- https://cran.r-project.org/web/packages/validate/index.html
- https://rstudio.github.io/pointblank/reference/col_vals_in_set.html
- https://raw.githubusercontent.com/rstudio/pointblank/main/DESCRIPTION , NEWS.md , LICENSE
- GitHub `rstudio/pointblank` (rama main, commit 0dc5ae0), archivos `R/create_agent.R`, `R/interrogate.R`, `R/yaml_write.R`, `R/yaml_read_agent.R`, `R/get_agent_report.R`, `R/get_data_extracts.R`, `R/object_ops.R`, `R/emailing.R`, `R/tbl_from_file.R`, `R/utils.R`
- Issues leídas: #303, #353, #586, #625, #633, #641, #668, #686, #693
- API de GitHub (solo lectura): repos/rstudio/pointblank, commits, releases, issues, contents/R
- No leídos [C: no leído en la fuente]: manual PDF completo, viñetas, `col_vals_between.R`, `conjointly.R`, `specially.R`, `rows_distinct.R`, `all_passed.R`, tests del repo, `R/action_levels.R` (la semántica fracción/conteo se supone).

## Prueba local que debe hacer el agente

Ejecutar solo después de instalar 0.12.4 desde CRAN en una biblioteca aislada del proyecto, con datos sintéticos (no microdatos reales de ENDES). Usar `data.table` como estilo del repo.

1. **data.table como entrada y efectos laterales.** Crear `dt <- data.table(id = 1:10, edad = c(15:23, NA), sexo = c(1,2,1,2,1,2,1,2,1,9))` y validar con `create_agent(~ dt)` (o con `tbl = dt`) un `col_vals_between(edad, 15, 49, na_pass = FALSE)` y un `col_vals_in_set(sexo, 1:2)`. Esperado: corre sin error; falla 1 fila en sexo (el 9) y 1 en edad (NA) o 0 según el tratamiento de `NA` (anotar cuál); y `dt` no cambia (comparar `identical(dt, copia_previa)` y que no aparezcan columnas nuevas como `pb_is_good_`). Repetir con `as.data.frame(dt)`; los conteos deben ser idénticos.
2. **IDate y preconditions.** Añadir una columna `IDate` y una columna entera con `setDT`; correr `col_exists`, `col_is_numeric` y un paso con `preconditions = ~ . |> dplyr::filter(sexo == 1)`. Esperado: sin error con dplyr; documentar si `col_is_numeric` acepta `integer`/`IDate`, y que una `preconditions` con sintaxis data.table (`~ .[sexo == 1]`) falla o se comporta distinto (confirma #303).
3. **Ciclo YAML completo sin datos en el archivo.** Escribir con `yaml_write(agente, filename = "prueba.yml")` un agente con `tbl = ~ dt` (fórmula), `label` con cita («ENDES 2023, cuestionario individual, p. 45, P.501», sin llaves) y `actions` por paso con `action_levels(warn_at = 0.05, stop_at = 0.2)`. Leer el archivo como texto y comprobar: contiene `label` y `actions`; **no contiene** `brief` aunque se haya dado; no contiene ninguna fila ni valor de `dt` (buscar valores centinela como `9999` puestos en una columna). Luego `yaml_read_agent("prueba.yml")` y `yaml_agent_interrogate("prueba.yml")`: esperado, reconstruye pasos, etiquetas y acciones; documentar de dónde resuelve `~ dt` (entorno global) y qué pasa si `dt` no existe, si el YAML no tiene `tbl`, o si se usa `set_tbl()` sobre el agente leído.
4. **Extractos y objeto del agente.** Interrogar con los argumentos por defecto y comprobar `get_data_extracts()` (esperado: filas completas, todas las columnas, con el valor centinela). Interrogar con `extract_failed = FALSE, extract_tbl_checked = FALSE` y comprobar: `get_data_extracts()` vacío/NULL, `agente$extracts` vacío, `agente$validation_set$tbl_checked` ausente o `NULL`; `object.size(agente)` mucho menor; y que los conteos `n_failed`/`f_failed` siguen disponibles en `agente$validation_set`.
5. **Fallos silenciosos y umbrales.** (a) `col_vals_expr(~ edad - sexo > columna_inexistente)` con `stop_at = 1` y verificar si `all_passed()` da TRUE o si `eval_error` queda registrado (confirma #668); (b) un paso con 1 falla de 13 filas y `warn_at = 0.1` para ver si dispara `warn` (confirma o refuta #625); (c) `warn_at = 1` frente a `warn_at = 0.05` con 20 filas y 1 falla para confirmar la regla fracción/conteo; (d) agente con `stop_at` y paso con solo `warn_at`: comprobar que el paso no hereda `stop_at` (#633). Esperado: documentar el comportamiento real y fijar convención.
6. **Red y escritura en disco en una sesión aislada.** Ejecutar el ciclo anterior con la red desactivada o bajo un monitor de conexiones (p. ej. `netstat` de procesos R) y con un directorio de trabajo vacío. Esperado: `interrogate()` y `yaml_*` sin conexiones salientes; únicos archivos creados: el YAML. Luego, solo en un directorio desechable, `get_agent_report()` con extractos activados: comprobar que genera un objeto `gt` con `data:text/csv;base64` (decodificar y confirmar que contiene filas) y que referencia `fonts.googleapis.com` y `unpkg.com` en el HTML; esto confirma por qué el informe queda prohibido en el flujo del repo.

Modelo: Claude Sonnet 5.5 (`claude-sonnet-5-5`).

---

# Prueba local (agente principal, Opus 5.5 · high, 2026-12-13)

`scripts/f2_1_prueba_pointblank.R` sobre datos sintéticos, con pointblank 0.12.4 de CRAN ya instalado (la misma
versión auditada), en una carpeta temporal. Resultado por caso en `docs/audit/p12b_pointblank_prueba.csv`
(29 comprobaciones, derived).

| Caso | Resultado | Consecuencia para el repo |
|---|---|---|
| 1. data.table como entrada | Corre; mismos conteos que con data.frame; el data.table original no cambia (ni valores ni columnas). `col_vals_in_set` cuenta `NA` como falla salvo que `NA` esté en el conjunto | Se entrega el data.table tal cual; no hace falta `validate`. Los códigos de perdido se listan explícitos en cada regla |
| 2. IDate, integer, preconditions | `col_exists` con IDate funciona; **`col_is_numeric` da FALSE sobre integer**; las preconditions solo funcionan con `%>%` de magrittr: el pipe nativo `|>` y la sintaxis data.table fallan («objeto '.' no encontrado», issue #303) | Preconditions con `%>%` y verbos dplyr; para enteros, `col_is_integer` |
| 3. Ciclo YAML | Guarda `label` (con la cita de la página) y `actions` por paso; **no guarda `brief`** (#586); ningún valor de los datos; si falta la tabla de la fórmula, error (no pasa en silencio) | La cita de página va en `label` |
| 4. Extractos | Por defecto guarda filas completas (todas las columnas); con `extract_failed = FALSE, extract_tbl_checked = FALSE` no guarda nada y los conteos siguen | Siempre con los dos en FALSE |
| 5. Umbrales | Columna inexistente: `eval_error = TRUE` y `all_passed() = FALSE`. **Umbral fraccional mal disparado: 1/13 = 0,077 con `warn_at = 0.1` da warn** (#625 confirmado). Conteo entero: correcto. Un paso con `actions` propios no hereda `stop_at` del agente (#633) | Umbrales solo como **conteos enteros**; cada paso declara sus `actions`; la verificación usa `all_passed()` y revisa `eval_error` |
| 6. Informe HTML | Incrusta las filas que fallan como CSV en base64 y referencia fuentes y CSS externos | **Prohibido** generar o guardar el informe HTML y el RDS del agente |

**Veredicto de F2-1: se adopta pointblank 0.12.4** con estas condiciones (las de la ficha más las de la prueba):
versión fijada; `interrogate(extract_failed = FALSE, extract_tbl_checked = FALSE)`; sin informe HTML ni RDS; solo YAML
del propio repo (el YAML es código R); cita de página en `label`; umbrales enteros y `actions` en cada paso;
preconditions con `%>%`; `eval_error` revisado. Licencia MIT, como dependencia (sin copiar código).
