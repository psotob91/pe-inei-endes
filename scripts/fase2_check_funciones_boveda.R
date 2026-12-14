# fase2_check_funciones_boveda.R — comprobación LOCAL de las funciones r/ contra la bóveda (sesión B, fase 2).
# Las funciones leen RECH0 de cada año y el diseño reproduce los conteos de docs/fase2/diag_diseno_rech0.csv
# (estratos, UPM, estratos de una UPM). Además lee un año real de REC0111 (endes_women) y de CSALUD01 (unido a RECH0)
# y cuenta solo diseño. Nunca cruza desenlace con exposición: no se calcula ninguna estimación.
# Salida: docs/fase2/check_funciones_boveda.csv (solo conteos de diseño). Uso: Rscript scripts/fase2_check_funciones_boveda.R
suppressPackageStartupMessages({ library(data.table); pkgload::load_all("r", quiet = TRUE) })
vault <- yaml::read_yaml("paths.local.yaml")$vault
ref <- fread("docs/fase2/diag_diseno_rech0.csv")

cuenta <- function(des) {
  k <- data.table(s = as.character(des$strata[[1]]), p = as.character(des$cluster[[1]]))
  u <- unique(k)[, .N, by = s]
  list(n_estratos = nrow(u), n_upm = nrow(unique(k)), estratos_1_upm = u[N == 1L, .N])
}

res <- rbindlist(lapply(ref$year, function(y) {
  d <- endes_read(y, "RECH0", c("HHID", "HV001", "HV005", "HV022", "HV024"), vault)
  des <- suppressMessages(endes_design(d[HV005 > 0], "household"))   # el diagnóstico de referencia usa hogares con peso > 0
  c1 <- cuenta(des)
  data.table(year = y, fuente = "RECH0", n_hog = des$variables[, .N], n_estratos = c1$n_estratos, n_upm = c1$n_upm,
             estratos_1_upm = c1$estratos_1_upm)
}))
chk <- merge(res, ref[, .(year, ref_hog = n_hog, ref_estratos = n_estratos, ref_upm = n_upm, ref_1upm = estratos_1_upm)], by = "year")
chk[, coincide := n_hog == ref_hog & n_estratos == ref_estratos & n_upm == ref_upm & estratos_1_upm == ref_1upm]

# Un año real de mujeres (REC0111) y de salud (CSALUD01 + RECH0): solo conteos de diseño y universos.
y <- 2021
w <- suppressMessages(endes_women(y, vault = vault))
dw <- suppressMessages(endes_design(w, "women"))
s  <- endes_read(y, "CSALUD01", c("HHID", "QHCLUSTER", "PESO15_AMAS"), vault)
h  <- endes_read(y, "RECH0", c("HHID", "HV022", "HV024"), vault)
sh <- endes_merge(s, h, card = "m:1")
ds <- suppressMessages(endes_design(sh[PESO15_AMAS > 0], "health15"))
extra <- rbind(
  data.table(year = y, fuente = "REC0111 (V015==1)", n_hog = nrow(w), n_estratos = cuenta(dw)$n_estratos, n_upm = cuenta(dw)$n_upm, estratos_1_upm = cuenta(dw)$estratos_1_upm),
  data.table(year = y, fuente = "CSALUD01+RECH0 (peso>0)", n_hog = nrow(sh[PESO15_AMAS > 0]), n_estratos = cuenta(ds)$n_estratos, n_upm = cuenta(ds)$n_upm, estratos_1_upm = cuenta(ds)$estratos_1_upm),
  fill = TRUE)
out <- rbind(chk, extra, fill = TRUE)
fwrite(out, "docs/fase2/check_funciones_boveda.csv")
print(out)
cat("\nRECH0 que coinciden con el diagnóstico de referencia:", chk[, sum(coincide)], "de", nrow(chk), "\n")
