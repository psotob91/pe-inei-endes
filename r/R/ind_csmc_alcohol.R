#' Indicador csmc-tratamiento-alcohol: tratamiento por consumo de alcohol en 12 meses
#'
#' **Paso 1 (proposito y firma).** `endes_ind_csmc_tratamiento_alcohol(year, vault, denominator, code8)` devuelve, por
#' año, la proporcion con tratamiento por alcohol en 12 meses (`QS730 == 1`). Denominador (`"all-15plus"` o
#' `"ever-drinkers"`, `QS206 == 1`) y `code8` los fija el estudio (`spec.yaml`). Exploratorio. Taylor. **Cuidado con 2020
#' (57 % de `QS730` perdido de sistema) y 2021**: `n_missing` lo muestra; la causa probable es el modo mixto (sin confirmar, consulta Q037).
#'
#' **Paso 2 (ejemplos).** Boveda de ejemplo, 2019 (`QS730` = 1, 2, NA, 2, 2, NA para pesos 1,1 0,9 1,3 0,7 1,0 1,0;
#' `QS206` = 1, 1, 2, 1, 1, 2): con `ever-drinkers` y `code8 = "no"` es 1,1 / 3,7 = 0,2973. Con `all-15plus` quien nunca bebio
#' (`QS206 == 2`, `QS730` en blanco por el filtro) cuenta como no tratado: 1,1 / 6,0 = 0,1833.
#'
#' **Paso 3 (pseudocodigo).** 1. Leer `QS730` y `QS206`. 2. Codigo 9 a `NA`; en `all-15plus`, `QS206 == 2` con `QS730` vacio
#' pasa a 0 (no tratado, por el filtro del cuestionario). 3. Estimar con `survey`.
#'
#' **Pasos 4 y 5.** `inst/pasoapaso/ind_csmc_alcohol.R` y la prueba de equivalencia.
#'
#' @inheritParams endes_ind_csmc_brecha_tratamiento
#' @param denominator `"all-15plus"` o `"ever-drinkers"`; sin defecto.
#' @inherit endes_ind_csmc_tratamiento_depresion_12m return
#' @export
endes_ind_csmc_tratamiento_alcohol <- function(year, vault = .endes_vault(), denominator = NULL, code8 = NULL) {
  denominator <- .need_arg(denominator, c("all-15plus", "ever-drinkers"), "denominator", "indicators/csmc-tratamiento-alcohol/spec.yaml")
  code8 <- .need_arg(code8, c("no", "exclude"), "code8", "indicators/csmc-tratamiento-alcohol/spec.yaml")
  data.table::rbindlist(lapply(.csmc_years(year), function(y) {
    d <- .ind_health_table(y, vault, c("QS730", "QS206"))
    q <- .na9(d$QS730); s206 <- .na9(d$QS206)
    if (code8 == "exclude") q[q %in% 8] <- NA
    if (denominator == "all-15plus") q[s206 %in% 2 & is.na(q)] <- 2        # filtro 730: quien nunca bebio no responde y cuenta como no tratado
    den <- d$QSRESULT %in% 1L & (denominator == "all-15plus" | s206 %in% 1)
    .ind_estimate(d, y, num = as.numeric(q == 1), den = den, label = paste0("csmc-tratamiento-alcohol[", denominator, ",code8=", code8, "]"))
  }))
}
