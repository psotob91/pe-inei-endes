# Paso a paso de endes_ind_csmc_brecha_tratamiento(year, vault, "score-ge10", code8) para UN año. Existen `year`, `vault`, `code8`.
library(data.table)
# 1. Leer QS704A-I y QS707 de CSALUD01 y unir HV022 y HV024.
mapa <- fread(system.file("extdata", "endes_design_map.csv", package = "peineiendes"))
peso <- mapa$weight[mapa$year == year & mapa$questionnaire == "health15"]
items <- paste0("QS704", LETTERS[1:9])
salud <- endes_read(year, "CSALUD01", c("HHID", "QHCLUSTER", "QSRESULT", peso, items, "QS707"), vault)
hogar <- endes_read(year, "RECH0", c("HHID", "HV022", "HV024"), vault)[, YEAR := NULL]
d <- suppressMessages(endes_merge(salud, hogar, by = "HHID", card = "m:1"))
# 2. Puntaje de 704 (codigo 9 -> NA; exige los 9 items) y denominador: puntaje >= 10.
m <- as.matrix(d[, ..items]); m[m == 9] <- NA
puntaje <- rowSums(m); puntaje[!complete.cases(m)] <- NA
sintomas <- puntaje >= 10; sintomas[is.na(sintomas)] <- FALSE
# 3. Numerador: NO tratado (QS707 != 1); 9 -> NA; 8 segun `code8`.
q <- as.numeric(d$QS707); q[q %in% 9] <- NA
if (code8 == "exclude") q[q %in% 8] <- NA
d[, `:=`(num = as.numeric(q != 1), den = QSRESULT %in% 1L & sintomas)]
d[, den := den & !is.na(num)]
d <- d[!is.na(get(peso))]
# 4. Diseño y estimacion sobre el subconjunto del diseño.
dis <- suppressMessages(endes_design(d, "health15", year = year))
uni <- subset(dis, den)
est <- suppressWarnings(survey::svymean(~num, uni))
ic <- suppressWarnings(confint(est, df = survey::degf(uni)))
data.table(year = as.integer(year), est = as.numeric(coef(est)), se = as.numeric(survey::SE(est)), lcl = ic[1, 1], ucl = ic[1, 2])
