#' Declara el diseño muestral de la ENDES con la convencion L1-2 y entrega un objeto de `survey`
#'
#' **Paso 1 (proposito y firma).** `endes_design(dt, questionnaire, year = NULL, variance = "taylor",
#' pool_weights = "none", target_pop = NULL)` recibe una tabla ya leida y devuelve un diseño de `survey`
#' (`survey.design2`, o `svyrep.design` si `variance = "jk1"` o `"jk1_mean"`: jackknife de un conglomerado menos sobre toda la muestra, sin estratos, como el DHS y el INEI). No filtra filas: los universos se
#' declaran con `subset()` sobre el diseño, nunca antes (decision L1-2). No estima nada.
#'
#' **Paso 2 (ejemplos, calculables a mano).** En la boveda de ejemplo, RECH0 2019 (8 hogares, 2 estratos,
#' 2 UPM cada uno): el diseño tiene 4 UPM y 2 estratos y `survey::degf()` da 4 - 2 = 2. RECH0 2021
#' (5 UPM; un estrato con una sola UPM): `endes_design` avisa "1 estrato con una sola UPM" y el diseño
#' se puede usar porque fija `survey.lonely.psu = "adjust"` (F2D-1); sin eso `survey` se detiene. Con dos
#' años hay que elegir `pool_weights` (F2D-9) y los estratos y UPM se hacen de año × estrato y año × conglomerado (F2D-4).
#'
#' **Paso 3 (pseudocodigo).**
#' 1. Tomar el año de la columna `YEAR` (o de `year` si hay uno solo) y buscar en la tabla de diseño las
#'    variables de peso, conglomerado, departamento y estrato de ese cuestionario y año.
#' 2. Comprobar que esas columnas existen y que ningun peso es `NA` (si faltan, decir que archivo unir antes).
#' 3. Peso = valor del archivo ÷ 1 000 000. Con varios años: `"inei"` usa los pesos tal como vienen;
#'    `"dhs"` los desnormaliza por año: peso × poblacion objetivo ÷ casos completados del año (`base_n`, p. ej. mujeres
#'    15-49 entrevistadas), regla DHS §1.13.7 \[V: DHSM4 p38-39\]; RV2-D3: el divisor no sale de las filas que recibe la funcion.
#' 4. Estrato = año × departamento × estrato del archivo; UPM = año × conglomerado.
#' 5. Fijar `survey.lonely.psu = "adjust"` y `survey.adjust.domain.lonely = TRUE` (F2D-1), declarar el diseño con
#'    `nest = TRUE` (F2D-4), y avisar cuantos estratos tienen una sola UPM.
#' 6. Si `variance = "jk1"`, declarar el diseño sin estratos y convertirlo a replicas jackknife de un conglomerado menos con `mse = TRUE`
#'    (F2D-2, RV2-D1: es la formula publicada por el DHS, DHSM4 p89, y el INEI 2024 p319); `survey` no admite JK1 con estratos.
#'
#' **Pasos 4 y 5.** `inst/pasoapaso/design.R` y la prueba de equivalencia.
#'
#' @param dt Tabla con las variables de diseño del cuestionario (MAYUSCULAS) y, si hay varios años, `YEAR`.
#'   `household`: HV001, HV005, HV022, HV024; `women`: V001, V005, V022, V024; `health15`/`health12`: QHCLUSTER, el peso
#'   de salud y HV022 y HV024 (se unen desde RECH0 con [endes_merge()], porque los archivos de salud no los traen).
#' @param questionnaire `"household"`, `"women"`, `"health15"` o `"health12"`.
#' @param year Año, si `dt` no trae `YEAR` y es de un solo año.
#' @param variance `"taylor"` (proporciones y medias); `"jk1"` (tasas de fecundidad y mortalidad, F2D-2, `mse = TRUE`: centrado en la
#'   estimacion de la muestra completa, la formula del DHS (DHSM4 p89) y del INEI 2024 (p319); para analisis y para replicar, RV2-D1);
#'   `"jk1_mean"` (`mse = FALSE`, centrado en la media de las replicas: opcion tecnica, no es la formula publicada). `"jk1_dhs"` ya no existe:
#'   estaba rotulado al reves (RV2-01) y se renombro `"jk1_mean"`.
#' @param pool_weights Con mas de un año: `"inei"` (pesos tal como vienen, replica al INEI) o `"dhs"` (desnormalizados;
#'   pide `target_pop`). Con un año no se usa (F2D-9).
#' @param target_pop Vector con nombre (los años) de la poblacion objetivo de cada año; solo para `"dhs"`.
#' @param base_n Vector con nombre (los años) de los casos completados de cada año en la misma poblacion que `target_pop` (p. ej.
#'   mujeres 15-49 con entrevista completa); solo para `"dhs"` (RV2-D3). Las tasas lo calculan solas con [endes_women()].
#' @return Un objeto de `survey`. El atributo `endes` guarda año(s), cuestionario y estratos con una UPM.
#' @export
endes_design <- function(dt, questionnaire = c("household", "women", "health15", "health12"), year = NULL,
                         variance = c("taylor", "jk1", "jk1_mean"), pool_weights = c("none", "inei", "dhs"), target_pop = NULL,
                         base_n = NULL) {
  questionnaire <- match.arg(questionnaire); variance <- .check_variance(variance, c("taylor", "jk1", "jk1_mean"))
  pool_weights <- match.arg(pool_weights)
  v <- .design_1_vars(dt, questionnaire, year)
  .design_2_check(v)
  dd <- .design_3_weights(v, pool_weights, target_pop, base_n)
  dd <- .design_4_ids(dd, v)
  .design_5_declare(dd, v, variance)
}

.design_1_vars <- function(dt, questionnaire, year) {
  dt <- data.table::as.data.table(dt)
  if (any(c(".w", ".strata", ".psu") %in% names(dt)))
    stop("La tabla ya trae columnas .w, .strata o .psu (las usa endes_design): quitalas antes.", call. = FALSE)
  if (!"YEAR" %in% names(dt)) {
    if (is.null(year) || length(year) != 1L) stop("La tabla no trae `YEAR`: pasa `year =` con un solo ano.", call. = FALSE)
    dt <- data.table::copy(dt)[, YEAR := as.integer(year)]
  }
  map <- .endes_table("endes_design_map.csv")
  q <- questionnaire
  ok <- map$questionnaire == q
  map <- map[ok]
  yrs <- sort(unique(dt$YEAR))
  bad <- setdiff(yrs, map$year)
  if (length(bad)) stop("No hay convencion de diseno de '", questionnaire, "' para ", paste(bad, collapse = ", "), call. = FALSE)
  dt <- dt[order(dt$YEAR)]   # orden estable por año: las columnas de diseño se pegan fila a fila
  list(dt = dt, map = map[which(map$year %in% yrs)], years = yrs, questionnaire = questionnaire)
}

.design_2_check <- function(v) {
  need <- unique(unlist(v$map[, .(weight, cluster, dept, stratum)]))
  miss <- setdiff(need, names(v$dt))
  if (length(miss)) stop("Faltan columnas de diseno: ", paste(miss, collapse = ", "),
                         if (v$questionnaire %in% c("health15", "health12")) ". Los archivos de salud no traen HV022 ni HV024: une antes RECH0 con endes_merge()." else ".",
                         call. = FALSE)
}

.design_3_weights <- function(v, pool_weights, target_pop, base_n = NULL) {
  if (length(v$years) > 1L && pool_weights == "none")
    stop("Con varios anos elige `pool_weights = \"inei\"` (pesos tal como vienen) o \"dhs\" (desnormalizados): decision F2D-9.", call. = FALSE)
  dd <- data.table::rbindlist(lapply(v$years, function(y) {
    m <- v$map[v$map$year == y]; d <- v$dt[v$dt$YEAR == y]
    w <- as.numeric(d[[m$weight]]) / 1e6
    if (anyNA(w)) stop("Hay ", sum(is.na(w)), " pesos NA en ", y, ". Restringe antes el universo (p. ej. endes_women()).", call. = FALSE)
    data.table::data.table(.w = w, .strata = paste(y, d[[m$dept]], d[[m$stratum]], sep = "-"),
                           .psu = paste(y, d[[m$cluster]], sep = "-"), YEAR = y)
  }))
  if (length(v$years) > 1L && pool_weights == "dhs") {
    yrs <- as.character(v$years)
    if (is.null(target_pop) || !all(yrs %in% names(target_pop)))
      stop("`pool_weights = \"dhs\"` pide `target_pop` con nombre para cada ano.", call. = FALSE)
    if (is.null(base_n) || !all(yrs %in% names(base_n)))
      stop("`pool_weights = \"dhs\"` pide `base_n` con nombre para cada ano: los casos completados de la misma poblacion que ",
           "`target_pop` (p. ej. mujeres 15-49 entrevistadas). No se usa la suma de pesos de las filas recibidas (RV2-D3).", call. = FALSE)
    # DHSM4 §1.13.7 p38-39 [V]: V005* = V005 × poblacion objetivo del pais ÷ casos completados de la encuesta (por año)
    fac <- as.numeric(target_pop[yrs]) / as.numeric(base_n[yrs]); names(fac) <- yrs
    dd[, .w := .w * fac[[as.character(YEAR[1L])]], by = YEAR]
  }
  dd
}

.design_4_ids <- function(dd, v) {
  dd[, `:=`(.strata = factor(.strata), .psu = factor(.psu))]
  cbind(v$dt, dd[, .(.w, .strata, .psu)])
}

.design_5_declare <- function(dd, v, variance = "taylor") {
  options(survey.lonely.psu = "adjust", survey.adjust.domain.lonely = TRUE)
  if (variance == "jk1") {
    # survey no admite JK1 sobre un diseño estratificado ("Can't use JK1 for a stratified design"). El jackknife del
    # DHS y del INEI tampoco usa estratos: cada replica quita un conglomerado de TODA la muestra. Se declara entonces
    # el diseño sin estratos (UPM unicas por año) y se pasa a replicas JK1 con mse = TRUE (F2D-2, ajuste de la sesion B).
    # mse = TRUE centra en la estimacion completa: es la formula del DHS (DHSM4 p89) y del INEI 2024 (p319), RV2-D1.
    base <- survey::svydesign(ids = ~.psu, weights = ~.w, data = dd)
    des <- survey::as.svrepdesign(base, type = "JK1", mse = TRUE)
  } else if (variance == "jk1_mean") {
    # Opcion tecnica (RV2-D1): mse = FALSE centra en la media de las replicas. NO es la formula publicada (antes "jk1_dhs").
    base <- survey::svydesign(ids = ~.psu, weights = ~.w, data = dd)
    des <- survey::as.svrepdesign(base, type = "JK1", mse = FALSE)
  } else {
    des <- survey::svydesign(ids = ~.psu, strata = ~.strata, weights = ~.w, data = dd, nest = TRUE)
  }
  lone <- .lonely_overall(dd)
  if (lone > 0L) message(lone, " estrato(s) con una sola UPM en el diseno; se usa survey.lonely.psu = \"adjust\" (F2D-1).")
  attr(des, "endes") <- list(years = v$years, questionnaire = v$questionnaire, lonely_strata = lone)
  des
}

.lonely_overall <- function(dd) {
  n <- dd[, .(n = data.table::uniqueN(.psu)), by = .strata]
  sum(n$n == 1L)
}

#' Informe de estratos con una sola UPM, en todo el diseño y por dominio
#'
#' Complemento de [endes_design()] (F2D-1): cuenta los estratos con una sola UPM en el diseño y, si se da
#' `domain` (un vector con un valor por fila del diseño), dentro de cada dominio.
#' @param design Diseño de [endes_design()] (`survey.design2`).
#' @param domain Vector (factor o texto) con un valor por fila; `NULL` solo da el total.
#' @return `data.table` con `domain`, `n_strata`, `n_lonely` (estratos con una UPM dentro del dominio).
#' @export
endes_lonely_report <- function(design, domain = NULL) {
  d <- data.table::data.table(stratum = as.character(design$strata[, 1]), psu = as.character(design$cluster[, 1]),
                              domain = if (is.null(domain)) "todo" else as.character(domain))
  d[, .(n_strata = data.table::uniqueN(stratum),
        n_lonely = sum(sapply(split(psu, stratum), function(p) data.table::uniqueN(p) == 1L))), by = domain]
}

#' Intervalo de confianza con la t de los grados de libertad del diseño
#'
#' Decision F2D-3: el IC 95 % usa `survey::degf()` (UPM − estratos), no la normal. Es una envoltura de
#' `confint(x, df = degf(design))`; la estimacion y el EE los entrega `survey`.
#' @param est Resultado de `survey::svymean()`, `svyratio()` o similar.
#' @param design Diseño con el que se estimo.
#' @param level Nivel (0,95 por defecto).
#' @return Matriz con los limites.
#' @export
endes_ci <- function(est, design, level = 0.95) {
  confint(est, df = survey::degf(design), level = level)
}

# RV2-D1: "jk1_dhs" se renombro "jk1_mean"; se avisa con un error claro en vez del mensaje generico de match.arg.
.check_variance <- function(variance, choices) {
  if (identical(variance, "jk1_dhs"))
    stop("`variance = \"jk1_dhs\"` ya no existe (RV2-D1): la formula del DHS (DHSM4 p89) y del INEI 2024 (p319) es \"jk1\" ",
         "(mse = TRUE); la variante centrada en la media de las replicas se llama ahora \"jk1_mean\".", call. = FALSE)
  match.arg(variance, choices)
}
