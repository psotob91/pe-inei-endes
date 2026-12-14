# Paso a paso de endes_ind_tgf(year, vault, variance = "jk1") para UN año. Existen `year` y `vault`.
library(data.table)
# 1. Mujeres entrevistadas (V015 == 1) con la fecha de entrevista V008 y la de nacimiento V011 (en meses CMC).
mujeres <- endes_women(year, vars = "V011", vault = vault)[!is.na(V011)]
# 2. Exposicion: meses 1-36 antes de la entrevista (sin el mes de la entrevista) en cada grupo de edad de 5 años.
#    Edad en meses en el mes m = V008 - m - V011; grupo = edad %/% 60 (3 = 15-19 ... 9 = 45-49).
for (g in 3:9) {
  expo <- sapply(seq_len(nrow(mujeres)), function(i) sum((mujeres$V008[i] - 1:36 - mujeres$V011[i]) %/% 60 == g))
  mujeres[[paste0("E", g)]] <- expo / 12
}
# 3. Nacimientos de esas mujeres en los meses 1-36, por grupo de edad de la madre al nacer (REC21 unido por CASEID).
hijos <- endes_read(year, "REC21", c("CASEID", "B3"), vault)
hijos <- merge(hijos, mujeres[, .(CASEID, V008, V011)], by = "CASEID")
hijos <- hijos[(V008 - B3) >= 1 & (V008 - B3) <= 36]
hijos[, g := (B3 - V011) %/% 60]
for (g_ in 3:9) mujeres[[paste0("B", g_)]] <- sapply(mujeres$CASEID, function(id) sum(hijos$CASEID == id & hijos$g == g_))
# 4. Diseño de mujeres con jackknife de un conglomerado menos (SB-1, SB-2): sin estratos, mse = TRUE.
dis <- suppressMessages(endes_design(mujeres, "women", year = year, variance = "jk1"))
# 5. TGF = 5 × suma de las tasas por edad (nacimientos ponderados ÷ años-mujer ponderados), con su error por jackknife.
Ec <- paste0("E", 3:9); Bc <- paste0("B", 3:9)
est <- suppressWarnings(survey::withReplicates(dis, function(w, data) 5 * sum(colSums(w * as.matrix(as.data.frame(data)[, Bc])) /
                                                                          colSums(w * as.matrix(as.data.frame(data)[, Ec])))))
data.table(est = as.numeric(coef(est)), se = as.numeric(survey::SE(est)))
