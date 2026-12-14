# Paso a paso de endes_ind_csmc_tratamiento_minsa(year, vault, "minsa-amplio", "all-15plus", code8) para UN año distinto de 2022.
# Existen `year`, `vault` y `code8`.
library(data.table)
# 1. Leer QS707 y el lugar (QS708 texto de letras hasta 2021; QS708_<codigo> 0/1 desde 2023) y unir HV022 y HV024.
mapa <- fread(system.file("extdata", "endes_design_map.csv", package = "peineiendes"))
peso <- mapa$weight[mapa$year == year & mapa$questionnaire == "health15"]
cols <- if (year >= 2023) paste0("QS708_", c("A", "AA", "AB", "E", "EA")) else "QS708"
salud <- endes_read(year, "CSALUD01", c("HHID", "QHCLUSTER", "QSRESULT", peso, "QS707", cols), vault)
hogar <- endes_read(year, "RECH0", c("HHID", "HV022", "HV024"), vault)[, YEAR := NULL]
d <- suppressMessages(endes_merge(salud, hogar, by = "HHID", card = "m:1"))
# 2. Lugar en el MINSA (regla amplia): A o E; desde 2023 tambien EA, AA y AB.
lugar <- if (year >= 2023) {
  Reduce(`|`, lapply(cols, function(v) d[[v]] %in% 1))
} else {
  sapply(strsplit(ifelse(is.na(d$QS708), "", toupper(trimws(d$QS708))), ""), function(z) any(z %in% c("A", "E")))
}
# 3. Tratado (QS707 == 1) y en el MINSA; denominador toda la poblacion 15+.
q <- as.numeric(d$QS707); q[q %in% 9] <- NA
if (code8 == "exclude") q[q %in% 8] <- NA
d[, `:=`(num = ifelse(is.na(q), NA_real_, as.numeric(q == 1 & lugar)), den = QSRESULT %in% 1L)]
d[, den := den & !is.na(num)]
d <- d[!is.na(get(peso))]
# 4. Diseño y estimacion.
dis <- suppressMessages(endes_design(d, "health15", year = year))
uni <- subset(dis, den)
est <- suppressWarnings(survey::svymean(~num, uni))
ic <- suppressWarnings(confint(est, df = survey::degf(uni)))
data.table(year = as.integer(year), est = as.numeric(coef(est)), se = as.numeric(survey::SE(est)), lcl = ic[1, 1], ucl = ic[1, 2])
