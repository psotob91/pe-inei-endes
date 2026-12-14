# Paso a paso de endes_ind_csmc_tratamiento_depresion_12m(year, vault, code8) para UN año. Existen `year`, `vault` y `code8`.
library(data.table)
# 1. Leer CSALUD01 (QS707, peso de salud 15+ del año, QHCLUSTER, QSRESULT) y unir HV022 y HV024 desde RECH0 por HHID.
mapa <- fread(system.file("extdata", "endes_design_map.csv", package = "peineiendes"))
peso <- mapa$weight[mapa$year == year & mapa$questionnaire == "health15"]
salud <- endes_read(year, "CSALUD01", c("HHID", "QHCLUSTER", "QSRESULT", peso, "QS707"), vault)
hogar <- endes_read(year, "RECH0", c("HHID", "HV022", "HV024"), vault)[, YEAR := NULL]
d <- suppressMessages(endes_merge(salud, hogar, by = "HHID", card = "m:1"))
# 2. Numerador: QS707 == 1. El codigo 9 (perdido de usuario) es NA; el 8 (no sabe) segun `code8`.
q <- as.numeric(d$QS707); q[q %in% 9] <- NA
if (code8 == "exclude") q[q %in% 8] <- NA
d[, `:=`(num = as.numeric(q == 1), den = d$QSRESULT %in% 1L)]
d[, den := den & !is.na(num)]
d <- d[!is.na(get(peso))]
# 3. Diseño de salud 15+ (L1-2) y universo con subset() sobre el diseño (nunca antes).
dis <- suppressMessages(endes_design(d, "health15", year = year))
uni <- subset(dis, den)
# 4. Proporcion = media del 0/1; IC con la t de los gl del diseño (F2D-3).
est <- suppressWarnings(survey::svymean(~num, uni))
ic <- suppressWarnings(confint(est, df = survey::degf(uni)))
data.table(year = as.integer(year), est = as.numeric(coef(est)), se = as.numeric(survey::SE(est)), lcl = ic[1, 1], ucl = ic[1, 2])
