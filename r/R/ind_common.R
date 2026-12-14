# Piezas comunes de los indicadores (sesion C de la fase 2). Ninguna decide por el estudio: lo que el spec.yaml
# deja abierto (codigo 8, denominador, regla de armonizacion) es un argumento SIN defecto.

.need_arg <- function(x, choices, name, spec) {
  if (is.null(x)) stop("Falta `", name, "`: lo fija el estudio (", spec, "); opciones: ", paste(choices, collapse = ", "), ".", call. = FALSE)
  match.arg(x, choices)
}

# Lee CSALUD01 (variables pedidas + las de diseño) y une HV022 y HV024 desde RECH0 (los archivos de salud no los traen).
# Devuelve la tabla con YEAR y la columna de peso del cuestionario de salud 15+. Los codigos 9 («perdido de usuario»
# SPSS desde 2015, catalog/variables/CSALUD01.csv) los convierte cada indicador en NA en su paso 3.
.ind_health_table <- function(year, vault, vars) {
  map <- .endes_table("endes_design_map.csv")
  ok <- map$year == as.integer(year) & map$questionnaire == "health15"   # fuera de `[`: ahi `year` seria la columna
  w <- map$weight[ok]
  if (length(w) != 1L) stop("No hay peso de salud 15+ para ", year, " en la tabla de diseno.", call. = FALSE)
  h <- endes_read(year, "CSALUD01", unique(c("HHID", "QHCLUSTER", "QSRESULT", w, vars)), vault)
  r <- endes_read(year, "RECH0", c("HHID", "HV022", "HV024"), vault)
  r[, YEAR := NULL]
  suppressMessages(endes_merge(h, r, by = "HHID", card = "m:1", how = "left"))   # hogares sin persona de salud: no es un error
}

# Items con codigo 9 (perdido de usuario) pasan a NA.
.na9 <- function(x) { x <- as.numeric(x); x[x %in% 9] <- NA_real_; x }

# Declara el diseño de salud 15+, deja el universo con subset() sobre el diseño y estima una proporcion o media con la t
# de los gl del diseño (F2D-3). `num` es 0/1 (o numerico para la media); `den` es logico (universo del indicador).
# RV2-D12: en 2015 QSRESULT esta perdido en todo CSALUD01 y el peso de salud > 0 no coincide con QSRESULT == 1 en ningun año
# (docs/fase2/qsresult_peso.csv, derived), asi que el universo de 2015 no se puede reconstruir: se excluye con un mensaje (Q050).
.csmc_years <- function(year) {
  if (2015L %in% year) message("2015 excluido: QSRESULT esta perdido en CSALUD01 2015 y el peso de salud no lo reemplaza ",
                               "(RV2-D12, docs/fase2/qsresult_peso.csv); consulta al INEI Q050.")
  y <- setdiff(as.integer(year), 2015L)
  if (!length(y)) stop("Sin anos estimables: 2015 no tiene universo CSMC (QSRESULT perdido; RV2-D12, Q050).", call. = FALSE)
  y
}

.ind_estimate <- function(dt, year, num, den, label, mean = FALSE) {
  dt <- data.table::copy(dt)
  den <- as.logical(den); den[is.na(den)] <- FALSE
  if (!any(den)) stop(year, ": el universo del indicador ", label, " tiene n = 0 (QSRESULT == 1 y denominador); no se estima (RV2-D12).",
                      call. = FALSE)
  n_na <- sum(den & is.na(num))                     # en el universo pero con el valor perdido (codigo 9 o NA): se excluyen y se informan
  dt[, `:=`(.num = as.numeric(num), .den = den & !is.na(num))]
  w <- .endes_table("endes_design_map.csv")
  wcol <- w$weight[w$year == as.integer(year) & w$questionnaire == "health15"]
  nw <- dt[is.na(get(wcol)), .N]
  if (nw > 0L) { message(nw, " fila(s) sin peso en ", year, ": no entran en el diseno."); dt <- dt[!is.na(get(wcol))] }
  des <- suppressMessages(endes_design(dt, "health15", year = year))
  sub <- subset(des, .den)
  est <- .quiet_lonely(survey::svymean(~.num, sub, na.rm = TRUE))
  ci <- .quiet_lonely(endes_ci(est, sub))
  data.table::data.table(year = as.integer(year), indicator = label, est = as.numeric(coef(est)), se = as.numeric(survey::SE(est)),
                         lcl = ci[1, 1], ucl = ci[1, 2], df = survey::degf(sub), n = sum(dt$.den),
                         n_psu = length(unique(des$cluster[dt$.den, 1])), n_missing = n_na)
}

# Con survey.lonely.psu = "adjust" survey avisa en cada calculo por cada estrato con una UPM; el aviso global ya lo da
# endes_design() (F2D-1) y endes_lonely_report() lo desglosa por dominio. Aqui se silencia solo ese aviso.
.quiet_lonely <- function(expr) withCallingHandlers(expr, warning = function(w) if (grepl("only one PSU", conditionMessage(w))) invokeRestart("muffleWarning"))
