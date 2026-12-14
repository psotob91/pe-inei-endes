---
pieza: "Paquetes R survey (Thomas Lumley) y srvyr (Greg Freedman Ellis) — auditoría P12b ampliada a código"
fuente:
  - "https://cran.r-project.org/web/packages/survey/index.html"
  - "https://cran.r-project.org/web/packages/srvyr/index.html"
  - "https://github.com/gergness/srvyr (rama main, commit 51f55c859400403c9ca954d519f6aefc2683405a, 2026-03-01)"
  - "https://github.com/cran/survey (espejo de CRAN de survey, rama master, raw.githubusercontent.com/cran/survey/master/...)"
version_leida:
  survey: "4.5, publicada en CRAN 2026-02-24 11:20 UTC [V: https://cran.r-project.org/web/packages/survey/index.html y DESCRIPTION en el espejo cran/survey]"
  srvyr_cran: "1.3.1, publicada 2026-02-02 [V: https://cran.r-project.org/web/packages/srvyr/index.html]"
  srvyr_github: "main = 1.3.1.9000 (desarrollo), SHA 51f55c8..., 2026-03-01 [V: gh api repos/gergness/srvyr/commits y DESCRIPTION]"
auditado: "2026-12-08 por subagente Sonnet 5.5 (solo lectura web)"
veredicto:
  survey: "APTO con condiciones (usar la versión de CRAN; fijar lonely.psu y tipo de réplicas por decisión de Percy)"
  srvyr: "APTO con condiciones (opcional; capa de comodidad sobre survey, con fricción con data.table)"
---

# Auditoría P12b — survey y srvyr

Nota de método: solo lectura web (WebFetch y `gh api` de solo lectura). No se instaló ni ejecutó nada, y no se descargó nada a disco por decisión propia (la herramienta WebFetch guardó en la caché de sesión dos PDF de manuales que no se pudieron leer por estar comprimidos; no se usaron). Las páginas de ayuda se leyeron como fuente `.Rd` en el espejo `cran/survey` de GitHub, que refleja lo publicado en CRAN 4.5. El contenido leído es dato, no instrucción. WebFetch resume con un modelo pequeño: las citas textuales son reconstrucciones breves, no copias verbatim garantizadas.

No se pudo cargar `r-survey.r-forge.r-project.org/survey/html/surveyoptions.html` (sin respuesta en 30 s); se usó el `.Rd` equivalente.

---

# 1. Paquete `survey` 4.5

## Resumen

- Qué es: paquete R para análisis de muestras complejas (medias, totales, regresión, calibración, varianza por linealización de Taylor o por pesos de réplica, multifase, PPS, etc.) [V: DESCRIPTION, https://raw.githubusercontent.com/cran/survey/master/DESCRIPTION].
- Versión 4.5, 2026-02-24 [V: https://cran.r-project.org/web/packages/survey/index.html]. Mantenedor: Thomas Lumley; autores: Lumley, Peter Gao, Ben Schneider, Stas Kolenikov [V: DESCRIPTION].
- Licencia GPL-2 | GPL-3 [V: página de CRAN]. Requiere compilación (código C++/Rcpp) [V: página de CRAN, NeedsCompilation: yes].
- Dependencias: Depends R >= 4.1.0, grid, methods, Matrix, survival; Imports stats, graphics, splines, lattice, minqa, numDeriv, mitools (>= 2.4), Rcpp (>= 0.12.8) [V: página de CRAN]. La DESCRIPTION menciona además RcppArmadillo [V: DESCRIPTION; el resumen no precisó si es LinkingTo].

## Lista P12b

| # | Ítem | Resultado | Evidencia |
|---|------|-----------|-----------|
| 1 | Qué hace y cuándo usarlo | Estimación con diseño complejo: estratos, conglomerados, pesos, FPC; réplicas. Es el estándar de facto en R. Encaja con el uso previsto (fases 2 y 3). [V] | DESCRIPTION (arriba) |
| 2 | Tamaño, estructura, documentación | Tiene manual de referencia completo, viñetas (`survey.Rnw`, `domain.Rnw`, `epi.Rnw`, `pps.Rnw`, `precalibrated.Rnw`, `qrule.Rnw`, `multiphase.Rmd`, `survey-sae`) y libro del autor [V]. Código R + C++ (Rcpp); tamaño exacto en líneas [C: no medido, solo listados de directorio]. | `gh api repos/cran/survey/contents/vignettes`; https://raw.githubusercontent.com/cran/survey/master/inst/CITATION |
| 3 | Errores y avisos | Con `lonely.psu="fail"` (predeterminado) se detiene con error en estratos con una UPM [V]. El texto exacto de los mensajes no se leyó [C: no leído en la fuente]. | https://raw.githubusercontent.com/cran/survey/master/man/svyCprod.Rd |
| 4 | Opciones por defecto | `survey.lonely.psu` = `"fail"` [V]. `survey.replicates.mse` = FALSE [V]. `survey.use_rcpp` = TRUE [V]. `survey.adjust.domain.lonely`, `survey.ultimate.cluster`, `survey.multicore`: valor predeterminado no declarado en la página [C: no leído en la fuente]. | https://raw.githubusercontent.com/cran/survey/master/man/surveyoptions.Rd |
| 5 | Sin información caducable / deprecadas | NEWS: en 4.2 se eliminó `model.matrix.svycoxph`, se renombró `svykm.fit` a `svykm_fit`, y `as.svrepdesign` ahora da error con diseños post-estratificados, rastrillados (raked) o calibrados (hay que crear réplicas primero y calibrar después) [V]. La opción `survey.want.obsolete` avisa de objetos de diseño previos a 2.9.0 [V]. NEWS sin fechas por versión. | https://cran.r-project.org/web/packages/survey/NEWS |
| 6 | Windows y dependencias | Requiere compilación; CRAN distribuye binarios para Windows normalmente [C: memoria del modelo; no se leyó la tabla de binarios Windows de CRAN]. Sin dependencias de sistema declaradas [V: DESCRIPTION no lista SystemRequirements]. Dependencias en R son todas paquetes de CRAN. | página de CRAN; DESCRIPTION |
| 7 | N/A (código) | N/A | |
| 8 | ¿Contradice políticas del repo? | Solo R: no contradice. Estilo `data.table`: `survey` trabaja con `data.frame`; no impone tidyverse (ver ampliación e). [V] sobre dependencias; la compatibilidad concreta con data.table [C: memoria del modelo]. | página de CRAN |
| 9 | Pruebas y validación | Hay suite de pruebas en `tests/` (p. ej. `lonely.psu.R`, `domain.R`, `fpc.R`, `multistage.R`, `degf-subset.R`, `by_covmat_nodrop.R`) con `.Rout.save` de referencia, y `testthat >= 3.0.0` en Suggests [V]. `lonely.psu.R` verifica varianzas de `svytotal` con `remove`, `certainty` (126625) y `adjust` (127579.8) [V]. Validación publicada contra Stata/SAS/SUDAAN: no leída [C: no leído en la fuente]; existe literatura (JSS 2004, libro 2010) [V: CITATION]. | `gh api repos/cran/survey/contents/tests`; https://raw.githubusercontent.com/cran/survey/master/tests/lonely.psu.R |
| 10 | Licencia y atribución | GPL-2 \| GPL-3 [V]. Citar con `citation("survey")`: Lumley (2026) paquete versión 4.5; Lumley (2004) J Stat Softw 9(1):1-19; Lumley (2010) *Complex Surveys: A Guide to Analysis Using R*, Wiley [V]. El CITATION tiene inconsistencias internas de año y de versión (2024 frente a 2026; "2.2") que conviene corregir a mano al citar [V]. | https://raw.githubusercontent.com/cran/survey/master/inst/CITATION |

## Ampliación

- (a) Licencia y repo público: GPL-2 | GPL-3 [V]. Usar el paquete como dependencia (no copiar su código al repo) no obliga a relicenciar nuestros scripts; si algún día se redistribuyera código derivado de survey, aplicaría copyleft [C: memoria del modelo, no es asesoría legal]. `LEGAL.md` debería registrarlo.
- (b) Mantenimiento: publicación reciente (2026-02-24) y NEWS con trabajo continuo (4.2 a 4.5, C++ para varianzas multietapa en 4.3) [V]. Mantenedor único principal, con coautores. No se revisó el historial de issues [C: no leído en la fuente]. El repo `tslumley/survey` no se encontró por la API (404); se usó el espejo de CRAN [V].
- (c) Red: el paquete no requiere red para estimar [C: memoria del modelo; no se auditó el código fuente completo]. Las funciones con bases de datos (`dbtype`/`dbname`, RSQLite/DBI en Suggests) son locales por defecto [V: Suggests; uso no leído].
- (d) Escritura en disco: no se auditó el código completo [C: no leído en la fuente]. La instalación escribe en la biblioteca de R. Los diseños basados en bases de datos usan archivos SQLite que el usuario indica [C: inferido de Suggests RSQLite/DBI].
- (e) Supuestos sobre el diseño: `svydesign` asume muestreo con reemplazo en la primera etapa si no se da `fpc`, y entonces solo usa la primera etapa para la varianza [V]. `nest = FALSE` por defecto: asume que los ID de UPM son únicos entre estratos; si se repiten hay que usar `nest=TRUE` [V]. `check.strata = !nest` [V]. `weights` es alternativa a `probs` [V]. `ids` va del nivel mayor al menor; `~0` o `~1` = sin conglomerados [V]. Todos en https://raw.githubusercontent.com/cran/survey/master/man/svydesign.Rd.
- (f) Riesgos con la ENDES: ver sección «Qué servirá» y «Riesgos» (nombres de variables, pesos, UPM repetidas entre estratos, estratos con una UPM al subconjuntar).

## Funciones clave documentadas

- Declarar el diseño: `svydesign(ids = ~UPM, strata = ~estrato, weights = ~peso, data = ..., nest = TRUE)`. Con ENDES el código de UPM (conglomerado) puede repetirse entre estratos [C: inferido de la estructura de numeración ENDES; verificar en la ficha técnica], por eso `nest=TRUE` sería lo indicado si se confirma. [V] para la semántica de `nest`.
- Estratos con una sola UPM (`options(survey.lonely.psu = ...)`): valores `"fail"` (predeterminado, error), `"remove"` (contribución de varianza 0 del estrato), `"certainty"` (igual que remove pero pensado para UPM de certeza; sin aviso), `"adjust"` (centra el estrato en la media global; conservador; se recomienda combinar estratos si es posible), `"average"` (varianza promedio de los estratos con más de una UPM; propiedades poco estudiadas, según la documentación) [V: https://raw.githubusercontent.com/cran/survey/master/man/svyCprod.Rd y surveyoptions.Rd]. Desde 3.4-2, `as.svrepdesign` también usa la opción [V]. `survey.adjust.domain.lonely=TRUE` trata los estratos con una UPM dentro de un subconjunto como lonely del diseño completo, solo con `adjust` o `average`, y no está disponible para diseños de réplica, rastrillados, post-estratificados o calibrados [V]. La documentación indica que esa regla de dominios no tiene estudio teórico pero debería ser conservadora [V]. Un fallo corregido en 4.4-3: `"adjust"` requería que los estratos fueran factor o numérico [V: NEWS].
- Réplicas: `as.svrepdesign(design, type = ...)` con valores `"auto"` (JKn si hay estratos, JK1 si no), `"JK1"`, `"JKn"`, `"BRR"`, `"Fay"` (`fay.rho`, predeterminado 0), `"bootstrap"` (Canty y Davison, 1999), `"subbootstrap"` (Rao y Wu, n-1), `"mrbbootstrap"` (Preston 2009, bootstrap reescalado multietapa) [V: https://raw.githubusercontent.com/cran/survey/master/man/as.svrepdesign.Rd]. `svrepdesign` (pesos ya existentes) admite además `"ACS"`/`"successive-difference"`, `"JK2"`, `"bootstrap"` (promedio) y `"other"` [V: https://raw.githubusercontent.com/cran/survey/master/man/svrepdesign.Rd]. Los bootstrap no son deterministas: los pesos de réplica cambian entre ejecuciones, hay que fijar semilla [V]. `mse` por defecto = `getOption("survey.replicates.mse")` = FALSE [V]. Los ejemplos del `.Rd` usan `type="mrb"`, que no figura entre los valores documentados; el valor documentado es `"mrbbootstrap"` [V; anomalía de documentación].
- Subpoblaciones: `subset()` sobre el objeto de diseño restringe la muestra conservando la información de diseño original (número de conglomerados y estratos), por lo que los errores estándar reflejan el diseño completo [V: https://raw.githubusercontent.com/cran/survey/master/man/subset.survey.design.Rd]. El `.Rd` no explica por qué filtrar filas antes de crear el diseño es incorrecto [V]; el fundamento (filtrar antes cambia el número de UPM por estrato y trata el tamaño del subconjunto como fijo, lo que sesga los errores estándar) es conocimiento general [C: memoria del modelo]. El ejemplo del `.Rd` compara `subset()` con dominios vía `svyby`/`svyglm` esperando los mismos errores estándar [V]. Si el diseño no tiene post-estratificación o calibración, el subconjunto usa proporcionalmente menos memoria [V].
- Memoria y velocidad con bases grandes: NEWS 4.3 añadió C++ para varianzas multietapa (`survey.use_rcpp`, TRUE por defecto) y 4.2 anticipaba C++ para varianza más rápida [V]. `survey.multicore` permite paralelizar funciones compatibles [V]. Consumo de memoria concreto de réplicas con muchos pesos (matriz n × R): la página de `svrepdesign` no lo documenta [V que no lo dice]. Que `svydesign` guarda una copia de los datos y que el bootstrap con R réplicas multiplica el costo por R: [C: memoria del modelo]. Existe soporte de diseños basados en bases de datos (RSQLite/DBI) [V: Suggests y `svrepdesign.Rd`, «variables loaded from the database only as needed»].

## Qué servirá a pe-inei-endes (fase 2)

- `svydesign` con UPM, estrato y peso por módulo, y `svyby`/`svymean`/`svytotal`/`svyciprop` para marginales con diseño. Coherente con la regla de que `profile` produce solo marginales.
- `as.svrepdesign(type="bootstrap"|"subbootstrap"|"mrbbootstrap")` como alternativa de varianza por réplicas.
- `subset()` para dominios (departamento, grupo etario) sin perder los estratos.
- Todo número debe salir de un script (regla del repo), con semilla fija si se usa bootstrap.

## Riesgos y decisiones abiertas para Percy (no se deciden aquí)

1. `survey.lonely.psu`: `fail` (predeterminado, detiene), `remove`, `certainty`, `adjust`, `average`. Abierta. Efecto: `remove` subestima la varianza; `adjust` es conservadora; `average` poco estudiada [V]. Abierta también `survey.adjust.domain.lonely`.
2. Tipo de réplicas: Taylor (predeterminado) frente a bootstrap (`bootstrap`, `subbootstrap`, `mrbbootstrap`), JKn, y número de réplicas R; semilla; `mse`. Abierta.
3. `nest=TRUE` o `FALSE`: depende de si el código de conglomerado se repite entre estratos en la ficha técnica de cada año. Abierta, verificar en la documentación del INEI.
4. Homogeneizar nombres de variables entre años (mayúsculas/minúsculas) antes del diseño. Este es un paso de nuestro propio código: `HV021/V021`, `HV022/V022`, `HV005/V005`. Afirmación sobre ENDES tomada del encargo de la tarea [C: no leído en la fuente en esta auditoría].
5. Peso correcto por cuestionario: hogar (`HV005`), mujer (`V005`), salud 15+ (peso propio del cuestionario de salud). No se verificó aquí; es dato del encargo [C: no leído en la fuente en esta auditoría]. Dividir `*1e6` (los pesos ENDES se publican multiplicados por 1e6) [C: dato del encargo].
6. Qué pasa con estratos de una UPM al subconjuntar: con `subset()` el diseño completo se conserva, pero dominios pequeños pueden dejar estratos con una sola UPM efectiva; hay que probarlo con datos reales de ENDES. Abierta.
7. Tipo de datos de entrada (`data.frame` o `data.table`): ver srvyr y sección de data.table. Abierta.

## Veredicto survey

APTO con condiciones. Software maduro, GPL, activo (2026-02-24), con pruebas y literatura. Condiciones: usar la versión de CRAN fijada; que Percy decida lonely.psu y tipo de réplicas; verificar identificadores de UPM y pesos por módulo en la documentación oficial del INEI; no hay validación cruzada contra Stata/SAS leída en esta auditoría [C: no leído en la fuente], conviene replicar un indicador oficial de ENDES antes de confiar.

---

# 2. Paquete `srvyr` 1.3.1

## Resumen

- Qué es: sintaxis estilo dplyr (tuberías, `group_by`, `summarise`, `mutate`, `filter`) para calcular estadísticos sobre datos de encuesta usando `survey` por debajo; sus funciones de diseño aceptan los mismos argumentos que `survey::svydesign()` y los objetos siguen funcionando con funciones de `survey` (p. ej. `svyglm`) [V: https://raw.githubusercontent.com/gergness/srvyr/main/README.md].
- Versión CRAN 1.3.1 (2026-02-02); GitHub main es 1.3.1.9000 (desarrollo) [V]. Mantenedor: Greg Freedman Ellis; autor Ben Schneider; contribuyentes Lumley, Żółtak, Krivitsky [V: DESCRIPTION de GitHub].
- Licencia GPL-2 | GPL-3 [V: página de CRAN y DESCRIPTION]. La API de GitHub devuelve licencia nula para el repo (no reconoce el archivo LICENSE) [V: `gh api repos/gergness/srvyr`]; la DESCRIPTION manda.
- Dependencias: Imports dplyr (>= 1.1.0), magrittr, methods, rlang, survey (>= 4.1), tibble, tidyr, tidyselect, vctrs (>= 0.3.0); NeedsCompilation: no [V: https://cran.r-project.org/web/packages/srvyr/index.html]. Suggests: convey, laeken, DBI, dbplyr, RSQLite, ggplot2, etc. [V].

## Lista P12b

| # | Ítem | Resultado | Evidencia |
|---|------|-----------|-----------|
| 1 | Qué hace y cuándo usarlo | Capa de sintaxis tidy sobre `survey`; da data.frames consistentes y soporta `survey_mean`, `survey_prop`, `survey_total`, `survey_corr`, `cascade`, `interact`, `unweighted()`. Útil para tablas de marginales; no agrega métodos nuevos de estimación. [V] | README; NEWS (https://raw.githubusercontent.com/gergness/srvyr/main/NEWS.md) |
| 2 | Tamaño, estructura, documentación | Paquete pequeño, solo R (sin compilación) [V]. Viñetas: `srvyr-vs-survey`, `srvyr-database`, `extending-srvyr` [V]. Tamaño en líneas [C: no medido]. | `gh api repos/gergness/srvyr/contents/vignettes` |
| 3 | Errores y avisos | Hereda los de `survey`. No se auditaron mensajes propios [C: no leído en la fuente]. | |
| 4 | Opciones por defecto | Los IC usan los grados de libertad reales por defecto, mientras `survey` usa `Inf`; con `df = Inf` coinciden [V]. `survey_prop()` usa proporciones como predeterminado desde 1.2.0 [V]. `mutate()` desempaqueta estadísticos por defecto desde 1.3.0 [V]. Estas diferencias cambian los intervalos: hay que fijarlas y documentarlas. lonely.psu se hereda de `survey` (global). | https://raw.githubusercontent.com/gergness/srvyr/main/vignettes/srvyr-vs-survey.Rmd; NEWS |
| 5 | Sin información caducable / deprecadas | Funciones con guion bajo (`as_survey_design_()`, `mutate_()`) estaban soft-deprecadas desde 0.3.0 y se eliminaron en la versión de desarrollo, siguiendo dplyr 1.2.0 [V]. En desarrollo, `.by` en `summarize()`/`mutate()` desagrupa el resultado como dplyr [V]. Estos cambios pueden llegar a la próxima versión de CRAN: fijar versión. NEWS sin fechas. | NEWS |
| 6 | Windows y dependencias | Sin compilación [V]; depende del ecosistema tidyverse (dplyr, tidyr, rlang, vctrs, tibble, tidyselect) más `survey` [V]. Más superficie de dependencias que `survey` solo. | página de CRAN |
| 7 | N/A (código) | N/A | |
| 8 | ¿Contradice políticas del repo? | «Solo R»: no. «Estilo interno data.table»: hay fricción (ver abajo): srvyr está atado a dplyr y no menciona data.table ni dtplyr [V que el README no lo menciona]. Es opcional: se puede usar solo `survey`. | README |
| 9 | Pruebas y validación | Suite de pruebas en `tests/testthat` con archivos por función: `test_filter.R`, `test_dplyr_verbs.R`, `test_survey_package.r`, `test_survey_statistics.r`, `test_cascade.r`, `test_database.R`, etc. [V: `gh api`]. `test_survey_package.r` sugiere comparación con resultados de `survey` [C: inferido del nombre del archivo, no leído]. `covr` en Suggests [V]. | `gh api repos/gergness/srvyr/contents/tests/testthat` |
| 10 | Licencia y atribución | GPL-2 \| GPL-3 [V]. Citar con `citation("srvyr")`; la información de cita no se encontró en el README [V que no está]; el CRAN DOI es 10.32614/CRAN.package.srvyr [V: página de CRAN]. Citar también `survey`. | página de CRAN |

## Ampliación

- (a) Licencia y repo público: GPL-2 | GPL-3 [V]. Mismo criterio que `survey`.
- (b) Mantenimiento: último commit 2026-03-01 y publicación 2026-02-02; repo no archivado; 25 incidencias abiertas; 224 estrellas [V: `gh api repos/gergness/srvyr`]. Sin actividad posterior a marzo de 2026 en lo consultado (a 2026-12-08, unos 9 meses) [V: fecha del último commit]. Mantenedor principal único. El desarrollo se sincroniza con cambios de dplyr, lo que implica riesgo de rupturas ante nuevas versiones de dplyr [V: NEWS menciona «fixes for upcoming survey and dplyr releases»].
- (c) Red: el paquete no requiere red para estimar [C: memoria del modelo; código no auditado línea a línea]. Soporta diseños sobre bases de datos remotas o locales (DBI/dbplyr) [V: viñeta `srvyr-database` listada; NEWS cita correcciones en diseños respaldados por bases de datos].
- (d) Escritura en disco: no se auditó [C: no leído en la fuente]; sin escritura esperable fuera de la instalación.
- (e) Supuestos sobre el diseño: delega en `survey` (mismos argumentos que `svydesign`) [V: README]. `filter()` sobre un diseño de srvyr se aplica como subpoblación sobre el diseño: NEWS 1.3.0 habla de «filtering of calibrated/PPS designs that results in 0 rows» y la prueba `test_filter.R` existe [V]; que `filter()` use internamente `subset()` conservando estratos y UPM [C: inferido de NEWS; no se leyó la implementación, la URL `R/dplyr_single.r` dio 404]. Hay que confirmarlo en una prueba con datos antes de depender de ello.
- (f) Riesgos con la ENDES: `arrange()`, `full_join()` y `bind_rows()` no están disponibles sobre objetos de encuesta; hay que hacerlos antes, mientras los datos son data.frames [V: viñeta `srvyr-vs-survey`]. No devuelve la matriz de covarianzas, es menos flexible [V]. Los IC con df reales difieren de `survey` por defecto [V].

## Compatibilidad con dplyr y data.table

- dplyr: srvyr importa dplyr >= 1.1.0 y expone `mutate`, `summarise`, `group_by`, `filter`, `select`, `reframe` (desde 1.2.0) [V: NEWS y README]. Tiene dependencia dura de dplyr.
- data.table: ni el README ni la viñeta leída mencionan data.table ni dtplyr [V que no lo mencionan]. Un `data.table` es también `data.frame`, por lo que `as_survey_design()` sobre un data.table probablemente funcione [C: memoria del modelo; no verificado]. La fricción real: (1) el objeto de diseño no es un data.table, por lo que no se puede usar `:=` ni `[i, j, by]` sobre él; (2) hay que convertir de vuelta con `as.data.table()` los resultados; (3) la sintaxis tidy rompe el estilo interno del repo. Propuesta (como opción para decidir): preparar datos con data.table (renombrar a minúsculas, escalar pesos, selección de columnas) y entregar un `data.frame` a `survey::svydesign` directamente, dejando srvyr solo para tablas de salida si Percy lo prefiere.

## Qué servirá a pe-inei-endes (fase 2)

- Si Percy acepta una dependencia tidyverse: `as_survey_design()` + `summarise(survey_mean(...))` para tablas de marginales con IC, con `unweighted(n())` para tamaños muestrales no ponderados (útil para la política de celdas pequeñas) [V: viñeta]. `as_survey_rep()` (admite `degf`) para réplicas [V: NEWS].
- Si no: `survey` solo basta y encaja mejor con el estilo data.table.

## Riesgos y decisiones abiertas para Percy (no se deciden aquí)

1. ¿Usar srvyr o solo survey? Abierta: costo de dependencias tidyverse frente a legibilidad.
2. Grados de libertad de los IC (`df` reales de srvyr frente a `Inf` de survey): abierta y debe quedar escrita en cada salida.
3. Versión de srvyr: CRAN 1.3.1 (recomendada para estabilidad) frente a GitHub 1.3.1.9000 (desarrollo, sin `_()` ni `.by` que desagrupa). Abierta; la propuesta técnica es CRAN [P].
4. Dónde preparar los datos (data.table) y dónde pasar a diseño: abierta.
5. Heredadas de survey: lonely.psu, tipo de réplicas, `nest`, nombres de variables de diseño por año, pesos por cuestionario.

## Veredicto srvyr

APTO con condiciones, opcional. Es una capa delgada, GPL, activa pero con mantenedor único y ligada a la evolución de dplyr; con fricción respecto al estilo data.table. Condiciones: fijar versión de CRAN, no usar la versión de desarrollo, probar con datos reales que `filter()` conserva el diseño (estratos y UPM) y fijar `df` en los IC. No es imprescindible: el cálculo lo hace `survey`.

---

# 3. Contraste con la ENDES (común a ambos)

Todo lo siguiente proviene del encargo de la tarea; no se verificó en esta auditoría contra fichas técnicas del INEI [C: no leído en la fuente]:

- Variables de diseño `HV021/V021` (UPM), `HV022/V022` (estrato), `HV005/V005` (peso ×1e6): cambian de mayúsculas a minúsculas según el año. Ningún paquete lo resuelve: se normaliza antes (formulas de `survey` son sensibles a mayúsculas) [C: memoria del modelo sobre sensibilidad a mayúsculas de R, no probado].
- Pesos distintos por cuestionario (hogar, mujer, salud 15+): usar cada diseño con su peso y su subconjunto de unidades.
- Estratos con una sola UPM al subconjuntar: con `lonely.psu="fail"` el análisis se detiene; con las demás opciones hay consecuencias de varianza descritas arriba [V].
- Regla de identificadores entre años (CLAUDE.md global): no tratar códigos de UPM repetidos entre años como la misma unidad; el diseño debe declararse por año u onda, o con UPM únicas por año, salvo que la documentación oficial diga otra cosa. [P]

## Fuentes consultadas (URL)

- https://cran.r-project.org/web/packages/survey/index.html
- https://cran.r-project.org/web/packages/survey/NEWS
- https://cran.r-project.org/web/packages/srvyr/index.html
- https://raw.githubusercontent.com/cran/survey/master/DESCRIPTION
- https://raw.githubusercontent.com/cran/survey/master/inst/CITATION
- https://raw.githubusercontent.com/cran/survey/master/man/surveyoptions.Rd
- https://raw.githubusercontent.com/cran/survey/master/man/svyCprod.Rd
- https://raw.githubusercontent.com/cran/survey/master/man/svydesign.Rd
- https://raw.githubusercontent.com/cran/survey/master/man/svrepdesign.Rd
- https://raw.githubusercontent.com/cran/survey/master/man/as.svrepdesign.Rd
- https://raw.githubusercontent.com/cran/survey/master/man/subset.survey.design.Rd
- https://raw.githubusercontent.com/cran/survey/master/tests/lonely.psu.R
- https://raw.githubusercontent.com/gergness/srvyr/main/README.md
- https://raw.githubusercontent.com/gergness/srvyr/main/NEWS.md
- https://raw.githubusercontent.com/gergness/srvyr/main/DESCRIPTION
- https://raw.githubusercontent.com/gergness/srvyr/main/vignettes/srvyr-vs-survey.Rmd
- API de GitHub (solo lectura): repos/gergness/srvyr, commits, contents/tests/testthat, contents/vignettes; repos/cran/survey/contents/tests y vignettes.
- Intentos fallidos: manuales PDF de CRAN (ilegibles, comprimidos), `r-survey.r-forge.r-project.org/.../surveyoptions.html` (sin respuesta), `R/dplyr_single.r` de srvyr (404), `repos/tslumley/survey` (404).
