# fase3_riqueza_relativa.R — ¿el índice de riqueza de la ENDES es relativo a cada año? (fase 3, S4, pauta 3)
# Solo marginales de una variable de clasificación (no desenlace): por año, % ponderado de personas en cada quintil
# (HV270) y media y DE ponderadas del puntaje (HV271). Si cada año da ~20 % por quintil y un puntaje centrado y escalado,
# el índice se construyó con la muestra de ese año y los quintiles no se comparan entre años (guía DHS-8 p87 del visor).
# Peso: HV005 × HV012 (personas de jure del hogar), como la guía (quintiles de personas, no de hogares) [P: HV012 = de jure,
# convención del recode DHS; se informa la variante con HV013 de facto].
# Uso: Rscript scripts/fase3_riqueza_relativa.R   → docs/fase3/riqueza/riqueza_por_anio.csv
suppressMessages({ library(data.table); pkgload::load_all("r", quiet = TRUE) })
vault <- yaml::read_yaml("paths.local.yaml")$vault
years <- 2009:2024
out <- rbindlist(lapply(years, function(y) {
  h0 <- endes_read(y, "RECH0", c("HHID", "HV005", "HV012", "HV013"), vault)
  h23 <- endes_read(y, "RECH23", c("HHID", "HV270", "HV271"), vault)
  d <- merge(h0, h23[, !"YEAR"], by = "HHID")
  d <- d[HV005 > 0 & !is.na(HV270) & HV270 %in% 1:5]
  res <- lapply(c("HV012", "HV013"), function(m) {
    w <- d$HV005 * d[[m]]
    q <- tapply(w, d$HV270, sum) / sum(w) * 100
    s <- d$HV271
    ok <- !is.na(s)
    mu <- sum(w[ok] * s[ok]) / sum(w[ok])
    sdv <- sqrt(sum(w[ok] * (s[ok] - mu)^2) / sum(w[ok]))
    data.table(year = y, members = m, n_hogares = nrow(d),
               q1 = q[["1"]], q2 = q[["2"]], q3 = q[["3"]], q4 = q[["4"]], q5 = q[["5"]],
               hv271_mean = mu, hv271_sd = sdv, hv271_min = min(s, na.rm = TRUE), hv271_max = max(s, na.rm = TRUE))
  })
  rbindlist(res)
}))
dir.create("docs/fase3/riqueza", showWarnings = FALSE, recursive = TRUE)
num <- names(out)[sapply(out, is.double)]
out[, (num) := lapply(.SD, signif, 6), .SDcols = num]
fwrite(out, "docs/fase3/riqueza/riqueza_por_anio.csv")
print(out[members == "HV012", .(year, n_hogares, q1, q3, q5, hv271_mean, hv271_sd)])
