#' Indicador csmc-tratamiento-depresion-12m: tratamiento por depresion en los ultimos 12 meses (15+)
#'
#' **Paso 1 (proposito y firma).** `endes_ind_csmc_tratamiento_depresion_12m(year, vault, code8)` devuelve, por año,
#' la proporcion de personas de 15+ con Cuestionario de Salud completo que declaran tratamiento por depresion en los
#' ultimos 12 meses (`QS707 == 1`), con error estandar y IC 95 % (t de los gl del diseño, F2D-3), Taylor
#' (`indicators/csmc-tratamiento-depresion-12m/spec.yaml`). `code8` (no sabe) **lo fija el estudio**: `"no"` lo cuenta
#' como no tratado; `"exclude"` lo saca del denominador. El codigo 9 («perdido de usuario» desde 2015) y `NA` se excluyen
#' y se cuentan en `n_missing`.
#'
#' **Paso 2 (ejemplos, calculables a mano).** Boveda de ejemplo, 2019: seis personas completas con pesos 1,1 0,9 1,3 0,7
#' 1,0 1,0 (suman 6,0) y `QS707` = 1, 2, 1, 8, 2, 2. Con `code8 = "no"` la proporcion es (1,1 + 1,3) / 6,0 = 0,4; con
#' `"exclude"` es 2,4 / 5,3 = 0,4528. La septima persona esta incompleta (`QSRESULT = 2`, peso 2) y no entra.
#'
#' **Paso 3 (pseudocodigo).** 1. Leer CSALUD01 con `QS707` y unir HV022 y HV024 desde RECH0. 2. Universo: `QSRESULT == 1`
#' (sobre el diseño, con `subset`). 3. Numerador `QS707 == 1`; `QS707` = 9 es perdido; `QS707` = 8 segun `code8`.
#' 4. Declarar el diseño de salud 15+ (peso, QHCLUSTER, departamento × HV022) y estimar la media del 0/1 con su EE y el IC.
#'
#' **Pasos 4 y 5.** `inst/pasoapaso/ind_csmc_depresion_12m.R` y la prueba de equivalencia.
#'
#' @param year Uno o varios años (2014-2024); se estima cada año por separado (no se unen años).
#' @param vault Ruta de la boveda (ver [endes_read()]).
#' @param code8 `"no"` o `"exclude"`; sin defecto: lo decide el estudio (spec.yaml, `options_for_the_study`).
#' @return `data.table` con `year`, `indicator`, `est`, `se`, `lcl`, `ucl`, `df`, `n`, `n_psu`, `n_missing`.
#' @export
endes_ind_csmc_tratamiento_depresion_12m <- function(year, vault = .endes_vault(), code8 = NULL) {
  code8 <- .need_arg(code8, c("no", "exclude"), "code8", "indicators/csmc-tratamiento-depresion-12m/spec.yaml")
  data.table::rbindlist(lapply(.csmc_years(year), function(y) {
    d <- .ind_health_table(y, vault, "QS707")
    q <- .na9(d$QS707)
    if (code8 == "exclude") q[q %in% 8] <- NA
    .ind_estimate(d, y, num = as.numeric(q == 1), den = d$QSRESULT %in% 1L, label = paste0("csmc-tratamiento-depresion-12m[code8=", code8, "]"))
  }))
}
