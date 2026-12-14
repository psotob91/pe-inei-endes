# RV2-D2 (investigación antes de diseñar): ¿cuánto cambian la TGF y la mortalidad infantil nacionales según cómo se traten los
# hijos con B3 perdido? Prototipo de los rangos lógicos de Croft (1991) [V: dhs-DHSG3-data-editing-imputation-croft-1991
# p7-15]: rango inicial (mes y año → punto; solo año → 12 meses; sin año → desde los 12 años de la madre hasta la entrevista),
# restricciones aisladas (edad del hijo vivo B8 con el mes 13; edad al morir B7 solo acota arriba), restricciones vecinas
# (7 meses entre nacimientos, 0 entre mellizos B0 > 0; madre de 12 años al primer hijo), separación de rangos superpuestos e
# imputación uniforme. NO usa los datos auxiliares (amenorrea, abstinencia, anticoncepción) de la Tabla V [C: simplificación].
# Prototipo: no es la API del paquete (el diseño final lo decide Percy). Salida: docs/fase2/b3_sensibilidad.csv (solo
# estimaciones nacionales y conteos; ninguna fila).
suppressMessages(pkgload::load_all("r", quiet = TRUE))
library(data.table)
vault <- yaml::read_yaml("paths.local.yaml")$vault
options(peineiendes.vault = vault)

# Rangos lógicos por hijo de las madres con algún B3 perdido. k: REC21 (CASEID, BORD, B0, B1, B2, B3, B5, B7, B8); w: madres.
b3_ranges <- function(k, w) {
  k <- merge(k, w[, .(CASEID, V008, V011)], by = "CASEID")
  moms <- unique(k[is.na(B3), CASEID])
  r <- k[CASEID %in% moms][order(CASEID, BORD)]
  yr_int <- r$V008 %/% 12 + 1900                                   # año de la entrevista
  okm <- !is.na(r$B1) & r$B1 %between% c(1, 12); oky <- !is.na(r$B2) & r$B2 %between% c(1900, 2100) & r$B2 <= yr_int
  r[, `:=`(lo = V011 + 144, hi = V008 - 1, kind = "sin año")]       # 1) rango inicial (sin el mes de la entrevista: B3 < V008)
  r[!is.na(B3), `:=`(lo = B3, hi = B3, kind = "B3 dado")]
  r[is.na(B3) & okm & oky, `:=`(lo = 12 * (B2 - 1900) + B1, hi = 12 * (B2 - 1900) + B1, kind = "mes y año (recalculo)")]
  r[is.na(B3) & !okm & oky, `:=`(lo = 12 * (B2 - 1900) + 1, hi = 12 * (B2 - 1900) + 12, kind = "solo año")]
  r[is.na(B3) & okm & !oky, kind := "solo mes"]
  r[, month := fifelse(is.na(B3) & okm & !oky, B1, NA_real_)]
  # 2) aisladas: vivo con edad B8 (mes 13 incluido); muerto: B3 <= V008 - B7
  r[is.na(B3) & B5 == 1 & !is.na(B8), `:=`(lo = pmax(lo, V008 - 12 * (B8 + 1)), hi = pmin(hi, V008 - 12 * B8))]
  r[is.na(B3) & B5 == 0 & !is.na(B7), hi := pmin(hi, V008 - B7)]
  # 3) vecinas, hacia adelante y hacia atrás; 4) separación; por madre
  r[, gap := fifelse(B0 > 0 & shift(B0, 1L, fill = 0) > 0, 0, 7), by = CASEID]   # intervalo con el hijo anterior
  r <- r[, {
    lo_ <- lo; hi_ <- hi; n <- .N; g <- gap
    for (i in seq_len(n)) if (i > 1) lo_[i] <- max(lo_[i], lo_[i - 1] + g[i])
    for (i in rev(seq_len(n))) if (i < n) hi_[i] <- min(hi_[i], hi_[i + 1] - g[i + 1])
    for (i in seq_len(n - 1L)) { ov <- hi_[i] + g[i + 1] - lo_[i + 1]
      if (ov > 0) { fx_i <- lo_[i] == hi_[i]; fx_j <- lo_[i + 1] == hi_[i + 1]
        if (fx_i) lo_[i + 1] <- lo_[i + 1] + ov else if (fx_j) hi_[i] <- hi_[i] - ov
        else { hi_[i] <- hi_[i] - ceiling(ov / 2); lo_[i + 1] <- lo_[i + 1] + (ov - ceiling(ov / 2)) } } }
    .(BIDX, BORD, B3, kind, month, lo = lo_, hi = hi_)
  }, by = CASEID]
  r[is.na(B3)]
}

place <- function(rg, how, seed = 20261213L) {
  set.seed(seed)
  vapply(seq_len(nrow(rg)), function(i) {
    cand <- rg$lo[i]:rg$hi[i]
    if (!is.na(rg$month[i])) cand <- cand[((cand - 1) %% 12) + 1 == rg$month[i]]
    if (!length(cand)) return(NA_real_)
    switch(how, lower = min(cand), upper = max(cand), random = cand[sample.int(length(cand), 1L)])
  }, numeric(1))
}

out <- list(); rng <- list(); real_read <- peineiendes::endes_read
for (y in c(2015L, 2020L, 2024L)) {
  k <- endes_read(y, "REC21", c("CASEID", "BIDX", "BORD", "B0", "B1", "B2", "B3", "B5", "B7", "B8"), vault)
  w <- suppressMessages(endes_women(y, vars = "V011", vault = vault))
  rg <- b3_ranges(k, w)
  rng[[length(rng) + 1L]] <- rg[, .(year = y, kind, ancho = hi - lo + 1, mes_fijo = !is.na(month))]
  for (how in c("exclude", "lower", "upper", "random")) {
    kk <- copy(k)
    if (how != "exclude") { v <- place(rg, how); kk[rg, on = .(CASEID, BIDX), B3 := v] }
    fake <- function(year, file, vars = NULL, vault) {
      if (file == "REC21") { d <- kk[, intersect(c("YEAR", vars), names(kk)), with = FALSE]; return(d) }
      real_read(year, file, vars, vault)
    }
    res <- testthat::with_mocked_bindings({
      t <- suppressMessages(endes_ind_tgf(y, vault, b3_missing = "exclude"))
      m <- suppressMessages(endes_ind_mortalidad(y, vault, c("infantil", "neonatal"), b3_missing = "exclude"))
      rbind(t[, .(indicator, est, se, n_missing_b3)], m[, .(indicator, est, se, n_missing_b3)])
    }, endes_read = fake, .package = "peineiendes")
    out[[length(out) + 1L]] <- cbind(year = y, b3 = how, res)
  }
}
res <- rbindlist(out)
res[, est_pub := fifelse(grepl("tgf", indicator), round(est, 1), round(est))]   # precisión de los informes (TGF 1 decimal; tasas por mil enteras)
print(res)
fwrite(res, "docs/fase2/b3_sensibilidad.csv")
# solo conteos por año y tipo de rango (ninguna fila por hijo en git)
fwrite(rbindlist(rng)[, .(n_hijos = .N, ancho_min_meses = min(ancho), ancho_max_meses = max(ancho)), by = .(year, kind)],
       "docs/fase2/b3_rangos_croft.csv")
