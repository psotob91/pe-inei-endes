#' Indicador csmc-brecha-tratamiento: brecha de tratamiento entre personas con sintomas en 12 meses
#'
#' **Paso 1 (proposito y firma).** `endes_ind_csmc_brecha_tratamiento(year, vault, denominator, code8)` devuelve, por
#' año, la proporcion que NO recibio tratamiento (`QS707 != 1`) entre quienes tuvieron sintomas en 12 meses. Es
#' **descriptivo y no causal** (el denominador condiciona a sintomas). Tanto la regla del denominador como `code8` los
#' fija el estudio (`spec.yaml`, `denominator_options`): `"any-item"` (algun `QS704A`-`QS704I` en 1-3), `"score-ge10"`,
#' `"score-ge15"` (suma de 704 >= 10 o 15) o `"q703-yes"` (`QS703 == 1`). Taylor.
#'
#' **Paso 2 (ejemplos).** Boveda de ejemplo, 2019, `code8 = "no"`: `any-item` = 2,9 / 5,3 = 0,5472; `score-ge10` = 2,0 / 3,3
#' = 0,6061; `score-ge15` = 1,0 / 2,3 = 0,4348; `q703-yes` = 0,5472.
#'
#' **Paso 3 (pseudocodigo).** 1. Leer `QS703`, `QS704A`-`I`, `QS707`. 2. Codigo 9 a `NA`; el puntaje de 704 exige los 9 items.
#' 3. Denominador segun la regla; numerador `QS707 != 1` (`QS707 == 8` segun `code8`). 4. Estimar con `survey` sobre
#' `subset()` del diseño.
#'
#' **Pasos 4 y 5.** `inst/pasoapaso/ind_csmc_brecha.R` y la prueba de equivalencia.
#'
#' @inheritParams endes_ind_csmc_tratamiento_depresion_12m
#' @param denominator Regla del denominador (ver arriba); sin defecto.
#' @inherit endes_ind_csmc_tratamiento_depresion_12m return
#' @export
endes_ind_csmc_brecha_tratamiento <- function(year, vault = .endes_vault(), denominator = NULL, code8 = NULL) {
  denominator <- .need_arg(denominator, c("any-item", "score-ge10", "score-ge15", "q703-yes"), "denominator",
                           "indicators/csmc-brecha-tratamiento/spec.yaml, denominator_options")
  code8 <- .need_arg(code8, c("no", "exclude"), "code8", "indicators/csmc-brecha-tratamiento/spec.yaml")
  items <- paste0("QS704", LETTERS[1:9])
  data.table::rbindlist(lapply(.csmc_years(year), function(y) {
    d <- .ind_health_table(y, vault, c("QS703", items, "QS707"))
    m <- sapply(items, function(v) .na9(d[[v]])); if (!is.matrix(m)) m <- matrix(m, nrow = 1, dimnames = list(NULL, items))
    score <- rowSums(m); score[apply(m, 1, anyNA)] <- NA
    anyitem <- rowSums(m >= 1, na.rm = TRUE) > 0
    anyitem[rowSums(!is.na(m)) == 0] <- NA                     # RV2-D7: los 9 items perdidos no es «sin sintomas»
    sym <- switch(denominator, `any-item` = anyitem, `score-ge10` = score >= 10, `score-ge15` = score >= 15, `q703-yes` = .na9(d$QS703) %in% 1)
    q <- .na9(d$QS707); if (code8 == "exclude") q[q %in% 8] <- NA
    n704 <- sum(d$QSRESULT %in% 1L & is.na(sym))                 # en el universo sin poder clasificar sintomas (RV2-D7)
    r <- .ind_estimate(d, y, num = as.numeric(q != 1), den = d$QSRESULT %in% 1L & sym %in% TRUE,
                       label = paste0("csmc-brecha-tratamiento[", denominator, ",code8=", code8, "]"))
    r[, n_missing_704 := n704][]
  }))
}
