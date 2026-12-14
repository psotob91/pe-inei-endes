# Paso a paso de endes_ind_csmc_tratamiento_alcohol(year, vault, "ever-drinkers", code8) para UN año. Existen `year`, `vault`, `code8`.
library(data.table)
# 1. Leer QS730 y QS206 de CSALUD01 y unir HV022 y HV024.
mapa <- fread(system.file("extdata", "endes_design_map.csv", package = "peineiendes"))
peso <- mapa$weight[mapa$year == year & mapa$questionnaire == "health15"]
salud <- endes_read(year, "CSALUD01", c("HHID", "QHCLUSTER", "QSRESULT", peso, "QS730", "QS206"), vault)
hogar <- endes_read(year, "RECH0", c("HHID", "HV022", "HV024"), vault)[, YEAR := NULL]
d <- suppressMessages(endes_merge(salud, hogar, by = "HHID", card = "m:1"))
# 2. Codigo 9 -> NA; 8 segun `code8`.
q <- as.numeric(d$QS730); q[q %in% 9] <- NA
if (code8 == "exclude") q[q %in% 8] <- NA
s206 <- as.numeric(d$QS206); s206[s206 %in% 9] <- NA
# 3. Denominador: alguna vez bebio (QS206 == 1); numerador QS730 == 1.
d[, `:=`(num = as.numeric(q == 1), den = QSRESULT %in% 1L & s206 %in% 1)]
d[, den := den & !is.na(num)]
d <- d[!is.na(get(peso))]
# 4. Diseño y estimacion.
dis <- suppressMessages(endes_design(d, "health15", year = year))
uni <- subset(dis, den)
est <- suppressWarnings(survey::svymean(~num, uni))
ic <- suppressWarnings(confint(est, df = survey::degf(uni)))
data.table(year = as.integer(year), est = as.numeric(coef(est)), se = as.numeric(survey::SE(est)), lcl = ic[1, 1], ucl = ic[1, 2])
