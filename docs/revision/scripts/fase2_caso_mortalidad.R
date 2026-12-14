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
V008 <- 1430L
W <- data.table(CASEID = sprintf("%06d 01", 1:5), V001 = c(1, 1, 2, 3, 3), V005 = c(1, 2, 1.5, .5, 1) * 1e6, V008 = V008,
                V011 = V008 - 300L, V012 = 25L, V015 = 1L, V022 = 1, V023 = 1, V024 = 1, V025 = 1)
# hijos: c1..c10 (ver informe): madre, B3, B5, B7
K <- data.table(i  = c(1, 1, 2, 2, 3, 3, 4, 4, 5, 5),
                B3 = c(1429, 1429, 1370, 1369, 1368, 1427, 1424, 1418, 1360, 1430),
                B5 = c(1, 0, 0, 0, 0, 0, 1, 0, 0, 1),
                B7 = c(NA, 0, 0, 0, 2, 1, NA, 11, 12, NA))
K[, CASEID := W$CASEID[i]]; K[, BIDX := seq_len(.N), by = CASEID]
put(2019, "REC0111", W); put(2019, "REC21", K[, .(CASEID, BIDX, B3, B5, B7)])
w <- W$V005[K$i] / 1e6   # c1..c10 -> 1,1,2,2,1.5,1.5,.5,.5,1,1
# a mano, cohorte por cohorte (guia DHS-8 p348-349, excepcion del ultimo periodo: C completo en el numerador)
n1 <- 1*1 + 2*1 + 2*.5;                 d1 <- 1*.5 + 1*.5 + 2*1 + 2*.5 + 1.5*1 + .5*1 + .5*1   # c2(C), c3(B), c4(A) | c1 c2 (C), c3 B, c4 A, c6 B, c7 B, c8 B
n2 <- 1.5*.5 + 1.5*1;                   d2 <- 1.5*.5 + 1.5*.5 + .5*1 + .5*1                   # c5 A, c6 C | c5 A, c6 C, c7 B, c8 B
n3 <- 0;                                d3 <- .5*.5 + .5*1                                    # c7 C, c8 B
n4 <- .5*1;                             d4 <- .5*.5 + 1*.5                                    # c8 C (muere a 11) | c8 C, c9 A (muere a 12: sobrevive al segmento)
q <- c(n1/d1, n2/d2, n3/d3, n4/d4)
cat("q a mano:", round(q, 6), "\n")
cat("neonatal a mano =", 1000*q[1], " infantil a mano =", 1000*(1 - prod(1 - q)), "\n")
Kf <- suppressMessages(peineiendes:::.mort_children(2019, vault, "0-4"))
ww <- Kf$V005/1e6
cat("q funcion:", round(sapply(1:4, function(s) sum(ww*Kf[[paste0("N", s)]]) / sum(ww*Kf[[paste0("D", s)]])), 6), "\n")
r <- suppressWarnings(suppressMessages(endes_ind_mortalidad(2019, vault)))
print(r[, .(indicator, est, se)])
# B3 perdido (la ENDES tiene 2-3 por año sin imputar en 2015, 2020, 2024)
K2 <- copy(K); K2[10, B3 := NA]
put(2019, "REC21", K2[, .(CASEID, BIDX, B3, B5, B7)])
r2 <- tryCatch(suppressWarnings(suppressMessages(endes_ind_mortalidad(2019, vault, "neonatal"))), error = function(e) conditionMessage(e))
cat("Con un B3 = NA: "); print(r2)
