#' Ejecuta las reglas de validacion (pointblank) de un indicador y devuelve solo conteos
#'
#' **Paso 1 (proposito y firma).** `endes_validate(indicator, year, vault, rules_dir)` arma la tabla de entrada del
#' indicador, lee `<rules_dir>/<indicator>/validation.yaml` (reglas del propio repo: el YAML de `pointblank` es codigo R
#' y **nunca se lee de otro origen**, P12b) y lo interroga con `extract_failed = FALSE` y `extract_tbl_checked = FALSE`.
#' Devuelve una fila por regla con la cita de pagina (`label`), `n`, `n_failed`, `warn`, `stop` y `eval_error`.
#' **No** devuelve ni guarda filas que fallan, ni informe HTML, ni el objeto del agente (P12b; LEGAL.md).
#'
#' **Paso 2 (ejemplos).** En la boveda de ejemplo, 2019, `endes_validate("csmc-tratamiento-depresion-12m", 2019, vault, rules_dir)`
#' da 7 reglas sin fallas. Con `V015 == 1` y `V005 = 0` (2018) la regla F2D-6 de `tgf` falla en 0 filas porque `endes_women()` aun
#' no filtro: la tabla es REC0111 **crudo**, y la mujer no entrevistada (`V015` distinto de 1) no entra a la regla `V005 > 0`.
#'
#' **Paso 3 (pseudocodigo).** 1. Construir la tabla del indicador (salud 15+; mujeres crudas; hijos unidos a la madre cruda).
#' 2. Guardarla en `options(peineiendes.validation_table)` (el YAML la pide ahi). 3. `yaml_read_agent()` e `interrogate()` sin
#' extractos. 4. Resumir cada regla en una fila de conteos; quitar la opcion al terminar.
#'
#' **Pasos 4 y 5.** Prueba en `test-validate.R` (sobre la boveda de ejemplo y con una falla inyectada).
#'
#' @param indicator Id del indicador (carpeta de `rules_dir`).
#' @param year Año.
#' @param vault Boveda.
#' @param rules_dir Carpeta `indicators/` del repo.
#' @return `data.table` con `step`, `assertion`, `column`, `label`, `n`, `n_failed`, `warn`, `stop`, `eval_error`.
#' @export
endes_validate <- function(indicator, year, vault = .endes_vault(), rules_dir = "indicators") {
  if (!requireNamespace("pointblank", quietly = TRUE)) stop("Falta el paquete pointblank (0.12.4).", call. = FALSE)
  f <- file.path(rules_dir, indicator, "validation.yaml")
  if (!file.exists(f)) stop("No existe ", f, ".", call. = FALSE)
  tab <- .validation_table(indicator, year, vault)
  old <- options(peineiendes.validation_table = as.data.frame(tab)); on.exit(options(old), add = TRUE)
  ag <- pointblank::yaml_read_agent(f)
  ag <- suppressWarnings(pointblank::interrogate(ag, extract_failed = FALSE, extract_tbl_checked = FALSE))
  s <- ag$validation_set
  data.table::data.table(step = s$i, assertion = s$assertion_type, column = vapply(s$column, function(x) paste(unlist(x), collapse = ","), ""),
                         label = s$label, n = s$n, n_failed = s$n_failed, warn = s$warn, stop = s$stop, eval_error = s$eval_error)
}

.validation_table <- function(indicator, year, vault) {
  if (grepl("^csmc-", indicator)) {
    items <- c(paste0("QS700", LETTERS[1:9]), paste0("QS704", LETTERS[1:9]), "QS702", "QS703", "QS707", "QS206", "QS730")
    d <- .ind_health_table(year, vault, c(items, if (year <= 2021L) "QS708"))
    if (!"QS708" %in% names(d)) d[, QS708 := NA_character_]     # 2022-2024: la regla de letras no aplica
    map <- .endes_table("endes_design_map.csv")
    d[, YEAR := as.integer(year)]                               # RV2-D8: reglas de QSRESULT por año
    d[, PESO15 := get(map$weight[map$year == as.integer(year) & map$questionnaire == "health15"]) / 1e6]
    d[]
  } else {
    w <- endes_read(year, "REC0111", c("CASEID", "V001", "V005", "V008", "V011", "V012", "V015"), vault)
    if (indicator == "tgf") return(w)
    k <- endes_read(year, "REC21", c("CASEID", "BIDX", "B3", "B5", "B7"), vault)[, YEAR := NULL]
    suppressMessages(endes_merge(k, w, by = "CASEID", card = "m:1", how = "left"))
  }
}
