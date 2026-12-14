# Fixtures HECHOS A MANO (F2D-12): estructura ENDES (llaves, nombres, codigos) con valores inventados y calculables.
# Nada sale de microdatos reales. Se corre una vez: Rscript r/data-raw/fixtures.R (desde la raiz del repo).
# Trampas incluidas: estrato de una UPM (2021), nombres en minusculas (RECH0 2021), mujer no entrevistada (2018),
# mujer de 13 años (2018), mas de una mujer por hogar (2019), y los mismos codigos HV001 en años distintos.
library(data.table); options(scipen = 999)
out <- "r/inst/extdata/synthetic"; dir.create(out, showWarnings = FALSE, recursive = TRUE)

hh <- function(hv001, k) sprintf("%04d%02d", hv001, k)

# --- 2019 y 2018: 2 estratos (HV024 = 1; HV022 = 1 o 2) x 2 UPM x 2 hogares -----------------------------------
mk_hh <- function(hv008) {
  d <- CJ(HV001 = 101:104, k = 1:2)
  d[, `:=`(HHID = hh(HV001, k), HV022 = fifelse(HV001 <= 102, 1L, 2L), HV024 = 1L, HV008 = hv008)]
  d[, HV025 := HV022]                                   # 1 urbano, 2 rural
  d[, HV005 := c(800000, 1200000, 1000000, 1000000, 500000, 1500000, 1000000, 1000000)]
  d[, .(HHID, HV001, HV005, HV008, HV022, HV024, HV025)]
}
rech0_2019 <- mk_hh(1430L); rech0_2018 <- mk_hh(1427L)

mk_w <- function(h, ages, hv008) {
  w <- merge(h, data.table(HHID = names(ages), V012 = unlist(ages)), by = "HHID")
  data.table(CASEID = paste0(w$HHID, " 01"), V001 = w$HV001, V005 = w$HV005, V008 = hv008, V012 = w$V012,
             V011 = hv008 - 12L * w$V012 - 6L,                       # nacida 6 meses despues del cumpleaños: edad en meses = 12 * V012 + 6
             V015 = 1L, V022 = w$HV022, V023 = w$HV022, V024 = w$HV024, V025 = w$HV025)
}
ages <- setNames(as.list(c(20L, 25L, 30L, 35L, 40L, 45L, 22L, 28L)), rech0_2019$HHID)
rec0111_2019 <- mk_w(rech0_2019, ages, 1430L)
extra <- copy(rec0111_2019[1])[, `:=`(CASEID = sub(" 01$", " 02", CASEID), V012 = 18L)]
rec0111_2019 <- rbind(rec0111_2019, extra)               # segunda mujer en el hogar 010101 -> 9 mujeres
rec0111_2018 <- mk_w(rech0_2018, ages, 1427L)
rec0111_2018[3, `:=`(V015 = 4L, V005 = 0)]               # no entrevistada
rec0111_2018[5, `:=`(V012 = 13L, V011 = 1427L - 12L * 13L - 6L)]   # mujer de 13 años (V011 coherente con la edad)

# --- 2021: 3 estratos; el tercero (HV024 = 2, HV022 = 3) tiene UNA sola UPM ---------------------------------
rech0_2021 <- CJ(HV001 = 101:105, k = 1:2)
rech0_2021[, `:=`(HHID = hh(HV001, k), HV024 = fifelse(HV001 <= 104, 1L, 2L),
                  HV022 = fifelse(HV001 <= 102, 1L, fifelse(HV001 <= 104, 2L, 3L)), HV008 = 1462L)]
rech0_2021[, `:=`(HV025 = fifelse(HV022 == 1L, 1L, 2L), HV005 = rep(c(900000, 1100000), 5))]
rech0_2021 <- rech0_2021[, .(HHID, HV001, HV005, HV008, HV022, HV024, HV025)]
setnames(rech0_2021, tolower(names(rech0_2021)))         # TRAMPA: nombres en minusculas
rec0111_2021 <- rech0_2021[k_ <- seq(1, .N, by = 2)]    # una mujer por UPM (primer hogar)
rec0111_2021 <- data.table(CASEID = paste0(rec0111_2021$hhid, " 01"), V001 = rec0111_2021$hv001,
                           V005 = rec0111_2021$hv005, V008 = 1462L, V012 = 21:25, V011 = 1462L - 12L * (21:25) - 6L, V015 = 1L,
                           V022 = rec0111_2021$hv022, V023 = rec0111_2021$hv022, V024 = rec0111_2021$hv024,
                           V025 = rec0111_2021$hv025)

# --- CSALUD01 2019: 6 personas de 15+ completas + 1 incompleta (no traen HV022/HV024: hay que unir RECH0) ---------
# Valores inventados para que cada indicador se calcule a mano (ver r/tests/testthat/test-ind-*.R).
# Pesos /1e6: 1,1 0,9 1,3 0,7 1,0 1,0 (suman 6,0) y la incompleta pesa 2 (debe quedar fuera del universo).
csalud01_2019 <- data.table(HHID = c(hh(c(101, 102, 103, 104, 102, 103), c(1, 1, 1, 1, 2, 2)), hh(104, 2)))
csalud01_2019[, `:=`(QHCLUSTER = as.integer(substr(HHID, 1, 4)), QSNUMERO = 1L, QSRESULT = c(1L, 1L, 1L, 1L, 1L, 1L, 2L),
                     PESO15_AMAS = c(1100000, 900000, 1300000, 700000, 1000000, 1000000, 2000000))]
it700 <- list(c(3, 3, 3, 3, 0, 0, 0, 1, 0),  # p1: 13 (H cuenta 1)
              c(1, 1, 1, 0, 0, 0, 0, 0, 0),  # p2: 3
              c(3, 3, 3, 3, 3, 0, 0, 0, 0),  # p3: 15
              rep(0, 9),                     # p4: 0
              c(3, 3, 3, 0, 0, 0, 0, 0, 0),  # p5: 9
              rep(3, 9),                     # p6: 27
              rep(0, 9))                     # p7 (incompleta)
it704 <- list(c(2, 0, 0, 0, 0, 0, 0, 0, 0), c(1, 1, 0, 0, 0, 0, 0, 0, 0), c(3, 3, 3, 3, 3, 0, 0, 0, 0), rep(NA_real_, 9),
              c(3, 3, 3, 3, 0, 0, 0, 0, 0), rep(3, 9), rep(0, 9))
for (k in 1:9) {
  csalud01_2019[[paste0("QS700", LETTERS[k])]] <- sapply(it700, `[`, k)
  csalud01_2019[[paste0("QS704", LETTERS[k])]] <- sapply(it704, `[`, k)
}
csalud01_2019[, `:=`(QS702 = c(1L, 3L, 1L, NA, 2L, 2L, NA), QS703 = c(1L, 1L, 1L, 2L, 1L, 1L, 2L),
                     QS707 = c(1L, 2L, 1L, 8L, 2L, 2L, 1L), QS708 = c("A", "", "E", "", "", "", ""),
                     QS206 = c(1L, 1L, 2L, 1L, 1L, 2L, 1L), QS730 = c(1L, 2L, NA, 2L, 2L, NA, 1L))]
# --- CSALUD01 2023: 4 personas, un hogar por conglomerado (2 estratos x 2 UPM); QS708 es una variable 0/1 por lugar
rech0_2023 <- data.table(HHID = hh(201:204, 1L), HV001 = 201:204, HV005 = 1000000, HV008 = 1486L,
                         HV022 = c(1L, 1L, 2L, 2L), HV024 = 1L, HV025 = c(1L, 1L, 2L, 2L))
csalud01_2023 <- data.table(HHID = rech0_2023$HHID, QHCLUSTER = 201:204, QSNUMERO = 1L, QSRESULT = 1L, PESO15_AMAS = 1000000,
                            QS707 = c(1L, 1L, 1L, 2L))
for (cc in c("A", "AA", "AB", "B", "C", "D", "E", "EA", "F", "G", "H", "I", "J", "X", "Y"))
  csalud01_2023[[paste0("QS708_", cc)]] <- 0L
csalud01_2023[1, QS708_E := 1L][2, QS708_EA := 1L][3, QS708_AA := 1L]

# --- REC21 2019 (nacimientos; v008 = 1430) -------------------------------------------------------------------------
# Madre, orden, fecha de nacimiento (CMC), vivo, edad a la muerte en meses (solo si murio). Pesos de las madres: ver rech0_2019.
rec21_2019 <- data.table(
  CASEID = paste0(c("010101", "010102", "010201", "010201", "010202", "010301", "010401", "010302"), " 01"),
  BIDX = c(1L, 1L, 1L, 2L, 1L, 1L, 1L, 1L),
  B3 = c(1400L, 1395L, 1369L, 1420L, 1429L, 1360L, 1429L, 1388L),
  B5 = c(1L, 0L, 1L, 0L, 1L, 0L, 0L, 1L),
  B7 = c(NA, 0L, NA, 2L, NA, 8L, 0L, NA))
rec21_2018 <- data.table(CASEID = paste0(c("010101", "010401"), " 01"), BIDX = 1L, B3 = c(1400L, 1380L), B5 = c(1L, 1L), B7 = NA_integer_)

w <- function(d, n) fwrite(d, file.path(out, n))
w(rech0_2018, "2018_RECH0.csv"); w(rec0111_2018, "2018_REC0111.csv")
w(rech0_2019, "2019_RECH0.csv"); w(rec0111_2019, "2019_REC0111.csv"); w(csalud01_2019, "2019_CSALUD01.csv")
w(rec21_2019, "2019_REC21.csv"); w(rec21_2018, "2018_REC21.csv")
w(rech0_2023, "2023_RECH0.csv"); w(csalud01_2023, "2023_CSALUD01.csv")
w(rech0_2021, "2021_RECH0.csv"); w(rec0111_2021, "2021_REC0111.csv")
cat("fixtures escritos en", out, "\n"); print(file.info(list.files(out, full.names = TRUE))[, "size", drop = FALSE])
