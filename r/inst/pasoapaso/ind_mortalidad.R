# Paso a paso de endes_ind_mortalidad(year, vault, measure = "infantil", period = "0-4", variance = "jk1") para UN año.
# Existen `year` y `vault`. Hijo a hijo, con los cortes literales de la guia DHS-8 p348-349.
library(data.table)
# 1. Hijos (REC21) unidos a su madre entrevistada (REC0111, V015 == 1) por CASEID.
hijos <- endes_read(year, "REC21", c("CASEID", "BIDX", "B3", "B5", "B7"), vault)[, YEAR := NULL]
madres <- suppressMessages(endes_women(year, vault = vault))
d <- suppressMessages(endes_merge(hijos, madres, by = "CASEID", card = "m:1", how = "inner"))
# 2. Periodo 0-4 años: t1 = V008 - 60, t2 = V008 (el mes de la entrevista queda fuera). Segmentos [a1, a2) en meses.
t1 <- d$V008 - 60; t2 <- d$V008
seg <- list(c(0, 1), c(1, 3), c(3, 6), c(6, 12))
for (s in 1:4) {
  a1 <- seg[[s]][1]; a2 <- seg[[s]][2]
  # 3. Cohortes: A nacidos en [t1-a2, t1-a1); B en [t1-a1, t2-a2); C en [t2-a2, t2-a1).
  cohorte <- ifelse(d$B3 >= t1 - a2 & d$B3 < t1 - a1, "A", ifelse(d$B3 >= t1 - a1 & d$B3 < t2 - a2, "B", ifelse(d$B3 >= t2 - a2 & d$B3 < t2 - a1, "C", "-")))
  murio <- d$B5 == 0 & !is.na(d$B7) & d$B7 >= a1 & d$B7 < a2
  expuesto <- d$B5 == 1 | (d$B5 == 0 & !is.na(d$B7) & d$B7 >= a1)
  # Numerador: A y C a la mitad, B entero; en el ultimo periodo las muertes de C cuentan enteras. Denominador: A y C a la mitad.
  d[[paste0("N", s)]] <- murio * c(A = 0.5, B = 1, C = 1, `-` = 0)[cohorte]
  d[[paste0("D", s)]] <- expuesto * c(A = 0.5, B = 1, C = 0.5, `-` = 0)[cohorte]
}
# 4. Diseño sobre los hijos con jackknife de un conglomerado menos (peso y conglomerado de la madre).
dis <- suppressMessages(endes_design(d, "women", year = year, variance = "jk1"))
# 5. q de cada segmento = sum(w N) / sum(w D); infantil = 1 - producto(1 - q), por mil.
Nc <- paste0("N", 1:4); Dc <- paste0("D", 1:4)
est <- suppressWarnings(survey::withReplicates(dis, function(w, data) {
  data <- as.data.frame(data); q <- colSums(w * as.matrix(data[, Nc])) / colSums(w * as.matrix(data[, Dc])); 1000 * (1 - prod(1 - q)) }))
data.table(est = as.numeric(coef(est)), se = as.numeric(survey::SE(est)))
