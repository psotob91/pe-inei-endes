# Revision esceptica fase 2: caso reconstruido a mano (distinto de los sinteticos del repo).
suppressMessages(pkgload::load_all("C:/unofficial-pe-inei-catalog/pe-inei-endes/r", quiet = TRUE))
library(data.table)
vault <- endes_example_vault()
put <- function(yy, ff, d) {   # reemplaza un modulo de la boveda de ejemplo con datos del caso
  r <- peineiendes:::.endes_table("endes_files.csv"); r <- r[r$year == yy & r$file == ff]
  zdir <- file.path(vault, "endes", "raw", yy, "portal"); tmp <- tempfile(); dir.create(tmp)
  if ("V015" %in% names(d)) d$V015 <- haven::labelled(as.integer(d$V015), c(`entrevista completa` = 1L))
  sav <- file.path(tmp, r$file_physical); haven::write_sav(as.data.frame(d), sav)
  zp <- file.path(zdir, sprintf("%s-Modulo%s.zip", r$survey_code, r$module_code)); unlink(zp)
  zip::zipr(zp, sav, mode = "cherry-pick")
}
V008 <- 1430L
a0 <- c(240L, 216L, 200L, 599L, 361L, 300L, 444L, 510L)          # edad en meses en el mes de la entrevista
W <- data.table(CASEID = sprintf("%06d 01", 1:8), V001 = c(1, 1, 2, 2, 3, 3, 4, 4), V005 = c(1, 2, 1.5, .5, 1, 3, 1, 2) * 1e6,
                V008 = V008, V011 = V008 - a0, V012 = a0 %/% 12, V015 = 1L, V022 = 1, V023 = 1, V024 = c(1, 1, 1, 1, 2, 2, 2, 2), V025 = 1)
# nacimientos: (mujer, B3)
B <- data.table(i = c(1, 1, 5, 5, 3, 6, 6, 8), B3 = c(1429, 1430, 1394, 1393, 1409, 1429, 1400, 1399))
B[, CASEID := W$CASEID[i]]; B[, BIDX := seq_len(.N), by = CASEID]; B[, `:=`(B5 = 1L, B7 = NA_integer_)]
put(2019, "REC0111", W); put(2019, "REC21", B[, .(CASEID, BIDX, B3, B5, B7)])
# --- a mano (cuentas del informe), con la regla de la guia DHS-8 p210-211 ---
E <- c(E3 = 3*1 + 3*2 + 20/12*1.5, E4 = 3*3, E5 = 35/12*1, E6 = 1/12*1 + 1*1, E7 = 2*1 + .5*2, E8 = 2.5*2, E9 = 3*.5)
N <- c(1*1, 2*3, 1*1, 0, 1*2, 0, 0)
tgf_mano <- 5 * sum(N / E)
r <- suppressWarnings(suppressMessages(endes_ind_tgf(2019, vault, "jk1")))
cat("TGF a mano =", round(tgf_mano, 6), "| funcion =", round(r$est, 6), "| se =", r$se, "\n")
Wf <- suppressMessages(peineiendes:::.tgf_women(2019, vault))
print(Wf[, c("CASEID", paste0("E", 3:9), paste0("B", 3:9)), with = FALSE])
# jackknife a mano: quitar el conglomerado 4 deja E7 = 0 en esa replica
# --- jackknife a mano (manual DHS p89 / INEI 2024 p319) ---
w <- Wf$V005 / 1e6; cl <- Wf$V001; Ec <- paste0("E", 3:9); Bc <- paste0("B", 3:9)
th <- function(keep) 5 * sum(colSums(w[keep] * as.matrix(Wf[keep, ..Bc])) / colSums(w[keep] * as.matrix(Wf[keep, ..Ec])))
k <- length(unique(cl)); full <- th(rep(TRUE, nrow(Wf)))
ri <- sapply(sort(unique(cl)), function(c) th(cl != c))   # (sin reescalar: el reescalado k/(k-1) se cancela en una razon)
cat("replicas r(i):", round(ri, 5), "\n")
ok <- is.finite(ri)
pv <- k * full - (k - 1) * ri
cat("var DHS/INEI literal (centrada en r, todas las replicas):", sum((pv - full)^2) / (k * (k - 1)), "\n")
cat("se DHS/INEI literal sin la replica NaN, k sin cambiar:", sqrt(sum((pv[ok] - full)^2) / (k * (k - 1))), "\n")
cat("se mse=TRUE con k-1 replicas validas (k' = 3):", sqrt((sum(ok) - 1) / sum(ok) * sum((ri[ok] - full)^2)), "\n")
cat("se (k-1)/k * sum((ri-full)^2) sin NaN, k=4:", sqrt((k - 1) / k * sum((ri[ok] - full)^2)), "\n")
des <- suppressMessages(endes_design(Wf, "women", variance = "jk1"))
est <- withCallingHandlers(survey::withReplicates(des, function(w, data) 5 * sum(colSums(w * as.matrix(as.data.frame(data)[, Bc])) / colSums(w * as.matrix(as.data.frame(data)[, Ec])))),
  warning = function(wn) { cat("AVISO de survey:", conditionMessage(wn), "\n"); invokeRestart("muffleWarning") })
cat("survey withReplicates se =", survey::SE(est), "\n")
cat("degf del diseno jk1 =", survey::degf(des), "\n")
