#' Indicador csmc-tratamiento-minsa: tratamiento por depresion en un establecimiento del MINSA
#'
#' **Paso 1 (proposito y firma).** `endes_ind_csmc_tratamiento_minsa(year, vault, rule, denominator, code8)` devuelve, por
#' año, la proporcion con tratamiento por depresion (`QS707 == 1`) **y** lugar en el MINSA (pregunta 708, respuesta
#' multiple). La regla de armonizacion (`rule`), el denominador (`"all-15plus"` o `"treated"`) y `code8` los fija el
#' estudio. `rule`: `"minsa-amplio"` (A, E; + EA desde 2022; + AA y AB desde 2023), `"minsa-primer-nivel"` (E; + EA
#' desde 2022) o `"csmc-solo"` (EA, solo 2023-2024). 2014-2021: `QS708` es un texto de letras; 2023-2024: una variable 0/1
#' por lugar (`QS708_<codigo>`, `catalog/qs708_codes.csv`). **2022 se detiene**: el texto `"EA"` es ambiguo (CSMC o E + A,
#' Q036 sin resolver). Taylor.
#'
#' **Paso 2 (ejemplos).** 2019 (`QS707` = 1, 2, 1, 8, 2, 2; `QS708` = "A", "", "E"): `minsa-amplio` y `code8 = "no"` da
#' 2,4 / 6,0 = 0,4; `minsa-primer-nivel` da 1,3 / 6,0 = 0,2167; con `treated`, 1,0 y 0,5417. 2023 (cuatro personas, peso 1; E, EA y AA
#' en los tres tratados): `amplio` = 3/4, `primer-nivel` = 2/4, `csmc-solo` = 1/4.
#'
#' **Paso 3 (pseudocodigo).** 1. Leer `QS707` y `QS708` (o las `QS708_*`). 2. `lugar_minsa` segun la regla y el año. 3. Numerador
#' `QS707 == 1 & lugar_minsa`; denominador segun `denominator`. 4. Estimar con `survey`.
#'
#' **Pasos 4 y 5.** `inst/pasoapaso/ind_csmc_minsa.R` y la prueba de equivalencia.
#'
#' @inheritParams endes_ind_csmc_brecha_tratamiento
#' @param rule Regla de armonizacion de la pregunta 708; sin defecto.
#' @param denominator `"all-15plus"` o `"treated"`; sin defecto.
#' @inherit endes_ind_csmc_tratamiento_depresion_12m return
#' @export
endes_ind_csmc_tratamiento_minsa <- function(year, vault = .endes_vault(), rule = NULL, denominator = NULL, code8 = NULL) {
  rule <- .need_arg(rule, c("minsa-amplio", "minsa-primer-nivel", "csmc-solo"), "rule", "indicators/csmc-tratamiento-minsa/spec.yaml, harmonization_options")
  denominator <- .need_arg(denominator, c("all-15plus", "treated"), "denominator", "indicators/csmc-tratamiento-minsa/spec.yaml")
  code8 <- .need_arg(code8, c("no", "exclude"), "code8", "indicators/csmc-tratamiento-minsa/spec.yaml")
  data.table::rbindlist(lapply(.csmc_years(year), function(y) {
    if (y == 2022L) stop("2022: QS708 es un texto y \"EA\" es ambiguo (CSMC o E + A): Q036 sin resolver; no se estima.", call. = FALSE)
    if (rule == "csmc-solo" && y < 2023L) stop("`csmc-solo` solo existe desde 2023 (QS708_EA); 2022 es ambiguo (Q036).", call. = FALSE)
    cols <- if (y >= 2023L) paste0("QS708_", c("A", "AA", "AB", "E", "EA")) else "QS708"
    d <- .ind_health_table(y, vault, c("QS707", cols))
    place <- if (y >= 2023L) {
      has <- function(cc) .na9(d[[paste0("QS708_", cc)]]) %in% 1
      switch(rule, `minsa-amplio` = has("A") | has("E") | has("EA") | has("AA") | has("AB"), `minsa-primer-nivel` = has("E") | has("EA"), `csmc-solo` = has("EA"))
    } else {
      ch <- strsplit(ifelse(is.na(d$QS708), "", toupper(trimws(as.character(d$QS708)))), "")
      switch(rule, `minsa-amplio` = sapply(ch, function(z) any(z %in% c("A", "E"))), `minsa-primer-nivel` = sapply(ch, function(z) "E" %in% z))
    }
    q <- .na9(d$QS707); if (code8 == "exclude") q[q %in% 8] <- NA
    num <- ifelse(is.na(q), NA_real_, as.numeric(q == 1 & place))   # NA & FALSE = FALSE dejaba a los «8» con lugar no MINSA dentro del denominador (S3)
    den <- d$QSRESULT %in% 1L & (denominator == "all-15plus" | q %in% 1)
    .ind_estimate(d, y, num = num, den = den, label = paste0("csmc-tratamiento-minsa[", rule, ",", denominator, ",code8=", code8, "]"))
  }))
}
