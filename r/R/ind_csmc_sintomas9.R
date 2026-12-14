#' Indicador csmc-sintomas-depresivos-9items: puntaje de 9 items y reglas dicotomicas
#'
#' **Paso 1 (proposito y firma).** `endes_ind_csmc_sintomas_depresivos_9items(year, vault, measure)` devuelve, por año,
#' la media del puntaje (suma de `QS700A`-`QS700I`, 0-27) y/o la proporcion con puntaje >= 10 (`"ge10"`, principal),
#' >= 15 (`"ge15"`, sensibilidad) o la regla inferida que reproduce la cifra del INEI (`"inei"`: >= 5 items en 2-3, con el
#' H contando desde 1, con A o B en 2-3 y `QS702` en 1-2), L1-1. Taylor. Los cortes de cada regla estan en el
#' `spec.yaml`; el estudio declara el suyo.
#'
#' **Paso 2 (ejemplos).** Boveda de ejemplo, 2019: puntajes 13, 3, 15, 0, 9, 27 con pesos 1,1 0,9 1,3 0,7 1,0 1,0: media
#' = 72,5 / 6,0 = 12,083; `ge10` = (1,1 + 1,3 + 1,0) / 6,0 = 0,5667; `ge15` = 2,3 / 6,0 = 0,3833; `inei` = 3,4 / 6,0 = 0,5667.
#'
#' **Paso 3 (pseudocodigo).** 1. Leer CSALUD01 con `QS700A`-`QS700I` y `QS702`; unir HV022 y HV024. 2. Items con codigo 9 pasan
#' a `NA`; el puntaje solo existe si los 9 items estan. 3. Universo `QSRESULT == 1` con `subset()` sobre el diseño.
#' 4. Calcular la medida pedida y estimarla con `survey`.
#'
#' **Pasos 4 y 5.** `inst/pasoapaso/ind_csmc_sintomas9.R` y la prueba de equivalencia.
#'
#' @inheritParams endes_ind_csmc_tratamiento_depresion_12m
#' @param measure Uno o mas de `"mean"`, `"ge10"`, `"ge15"`, `"inei"`. Por defecto las cuatro (no elige ninguna).
#' @inherit endes_ind_csmc_tratamiento_depresion_12m return
#' @export
endes_ind_csmc_sintomas_depresivos_9items <- function(year, vault = .endes_vault(), measure = c("mean", "ge10", "ge15", "inei")) {
  measure <- match.arg(measure, several.ok = TRUE)
  items <- paste0("QS700", LETTERS[1:9])
  data.table::rbindlist(lapply(.csmc_years(year), function(y) {
    d <- .ind_health_table(y, vault, c(items, "QS702"))
    m <- sapply(items, function(v) .na9(d[[v]]))
    if (!is.matrix(m)) m <- matrix(m, nrow = 1, dimnames = list(NULL, items))
    score <- rowSums(m); score[apply(m, 1, anyNA)] <- NA
    thr <- c(2, 2, 2, 2, 2, 2, 2, 1, 2)                       # el H (item 8) cuenta desde 1
    inei <- rowSums(sweep(m, 2, thr, `>=`)) >= 5 & (m[, 1] >= 2 | m[, 2] >= 2) & .na9(d$QS702) %in% c(1, 2)
    inei[apply(m, 1, anyNA)] <- NA
    den <- d$QSRESULT %in% 1L
    out <- list(mean = list(score, TRUE), ge10 = list(as.numeric(score >= 10), FALSE), ge15 = list(as.numeric(score >= 15), FALSE),
                inei = list(as.numeric(inei), FALSE))
    data.table::rbindlist(lapply(measure, function(k) .ind_estimate(d, y, num = out[[k]][[1]], den = den,
                                                                    label = paste0("csmc-sintomas-depresivos-9items[", k, "]"))))
  }))
}
