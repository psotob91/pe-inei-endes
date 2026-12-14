# Paso a paso de endes_ind_csmc_sintomas_depresivos_9items(year, vault, measure = "ge10") para UN año. Existen `year`, `vault`.
library(data.table)
# 1. Leer CSALUD01 con los 9 items QS700A-I y QS702, y unir HV022 y HV024.
mapa <- fread(system.file("extdata", "endes_design_map.csv", package = "peineiendes"))
peso <- mapa$weight[mapa$year == year & mapa$questionnaire == "health15"]
items <- paste0("QS700", LETTERS[1:9])
salud <- endes_read(year, "CSALUD01", c("HHID", "QHCLUSTER", "QSRESULT", peso, items, "QS702"), vault)
hogar <- endes_read(year, "RECH0", c("HHID", "HV022", "HV024"), vault)[, YEAR := NULL]
d <- suppressMessages(endes_merge(salud, hogar, by = "HHID", card = "m:1"))
# 2. Items con codigo 9 -> NA; el puntaje (0-27) exige los 9 items.
m <- as.matrix(d[, ..items]); m[m == 9] <- NA
puntaje <- rowSums(m); puntaje[!complete.cases(m)] <- NA
# 3. Medida: corte >= 10 (principal). Universo QSRESULT == 1.
d[, `:=`(num = as.numeric(puntaje >= 10), den = QSRESULT %in% 1L)]
d[, den := den & !is.na(num)]
d <- d[!is.na(get(peso))]
# 4. Diseño y estimacion.
dis <- suppressMessages(endes_design(d, "health15", year = year))
uni <- subset(dis, den)
est <- suppressWarnings(survey::svymean(~num, uni))
ic <- suppressWarnings(confint(est, df = survey::degf(uni)))
data.table(year = as.integer(year), est = as.numeric(coef(est)), se = as.numeric(survey::SE(est)), lcl = ic[1, 1], ucl = ic[1, 2])
