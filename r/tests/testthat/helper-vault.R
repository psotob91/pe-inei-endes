# Boveda de ejemplo compartida por todas las pruebas (datos sinteticos hechos a mano, F2D-12).
vault <- endes_example_vault()
# La misma boveda con las mujeres y sus hijos copiados en 3 juegos de conglomerados: las tasas no cambian y el jackknife no
# tiene replicas sin expuestos (con 4 conglomerados si las tiene y las tasas se detienen, RV2-D4).
vault3 <- endes_example_vault(copies = 3L)

# Ejecuta un paso a paso de inst/pasoapaso/ con las variables dadas (paso 5 del plan 2g).
paso <- function(nombre, ...) {
  env <- new.env(parent = globalenv()); list2env(list(...), env)
  source(system.file("pasoapaso", nombre, package = "peineiendes"), local = env)$value
}

# Reemplaza un modulo de una boveda de ejemplo con datos de un caso (para los casos de la revision escéptica, RV2).
put_module <- function(vault, yy, ff, d) {
  r <- peineiendes:::.endes_table("endes_files.csv"); r <- r[r$year == yy & r$file == ff]
  zdir <- file.path(vault, "endes", "raw", yy, "portal"); dir.create(zdir, recursive = TRUE, showWarnings = FALSE)
  tmp <- tempfile(); dir.create(tmp)
  if ("V015" %in% names(d)) d$V015 <- haven::labelled(as.integer(d$V015), c(`entrevista completa` = 1L))
  sav <- file.path(tmp, r$file_physical); haven::write_sav(as.data.frame(d), sav)
  zp <- file.path(zdir, sprintf("%s-Modulo%s.zip", r$survey_code, r$module_code)); unlink(zp)
  zip::zipr(zp, sav, mode = "cherry-pick")
  invisible(vault)
}

# Caso de 4 conglomerados de la revision (docs/revision/scripts/fase2_caso_tgf.R): 8 mujeres, 2019, V008 = 1430.
caso_rv2 <- function() {
  v <- endes_example_vault()
  a0 <- c(240L, 216L, 200L, 599L, 361L, 300L, 444L, 510L)
  W <- data.table::data.table(CASEID = sprintf("%06d 01", 1:8), V001 = c(1, 1, 2, 2, 3, 3, 4, 4), V005 = c(1, 2, 1.5, .5, 1, 3, 1, 2) * 1e6,
                              V008 = 1430L, V011 = 1430L - a0, V012 = a0 %/% 12, V015 = 1L, V022 = 1, V023 = 1, V024 = c(1, 1, 1, 1, 2, 2, 2, 2), V025 = 1)
  B <- data.table::data.table(i = c(1, 1, 5, 5, 3, 6, 6, 8), B3 = c(1429, 1430, 1394, 1393, 1409, 1429, 1400, 1399))
  B[, CASEID := W$CASEID[i]]; B[, BIDX := seq_len(.N), by = CASEID]; B[, `:=`(B5 = 1L, B7 = NA_integer_)]
  put_module(v, 2019, "REC0111", W); put_module(v, 2019, "REC21", B[, .(CASEID, BIDX, B3, B5, B7)])
  v
}
