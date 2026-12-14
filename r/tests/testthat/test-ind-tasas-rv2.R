# Aplicacion de la revision escéptica de la fase 2 en las tasas: RV2-D1 (jk1 centrado en r), RV2-D4 (replicas NA),
# RV2-D3 (factor DHS por año con las mujeres entrevistadas), RV2-D14 (motor con totales por conglomerado == survey) y el
# tratamiento temporal del B3 perdido (RV2-D2 pendiente).
quiet <- function(expr) suppressMessages(suppressWarnings(expr))
Ec <- paste0("E", 3:9); Bc <- paste0("B", 3:9); nc <- paste0("N", 1:4); dc <- paste0("D", 1:4)

# referencia con survey::withReplicates (la implementacion anterior a RV2-D14)
ref_survey <- function(dt, theta_wd, mse) {
  des <- quiet(endes_design(dt, "women", variance = if (mse) "jk1" else "jk1_mean"))
  e <- quiet(survey::withReplicates(des, theta_wd))
  c(est = unname(coef(e)), se = unname(survey::SE(e)))
}

test_that("RV2-D14: TGF con el motor nuevo == survey::withReplicates (jk1 y jk1_mean), 2018 y 2019", {
  for (y in c(2018, 2019)) {
    W <- quiet(peineiendes:::.tgf_women(y, vault3))
    th <- function(w, data) 5 * sum(colSums(w * as.matrix(as.data.frame(data)[, Bc])) / colSums(w * as.matrix(as.data.frame(data)[, Ec])))
    for (vv in c("jk1", "jk1_mean")) {
      a <- quiet(endes_ind_tgf(y, vault3, vv))
      b <- ref_survey(W, th, vv == "jk1")
      expect_equal(c(a$est, a$se), unname(b))
      expect_equal(a$df, data.table::uniqueN(W$V001) - 1L)
      expect_equal(a$n_rep_dropped, 0)
    }
  }
})

test_that("RV2-D14: mortalidad (tres medidas, dos periodos) con el motor nuevo == survey::withReplicates", {
  for (per in c("0-4", "5-9")) {
    K <- quiet(peineiendes:::.mort_children(2019, vault3, per))
    r <- quiet(endes_ind_mortalidad(2019, vault3, period = per))
    for (m in c("neonatal", "infantil", "posneonatal")) {
      th <- function(w, d) { d <- as.data.frame(d); q <- colSums(w * as.matrix(d[, nc])) / colSums(w * as.matrix(d[, dc]))
        inf <- 1 - prod(1 - q); 1000 * switch(m, neonatal = q[1], infantil = inf, posneonatal = inf - q[1]) }
      b <- tryCatch(ref_survey(K, th, TRUE), error = function(e) NULL)
      a <- r[indicator == paste0("mortalidad-", m, "[jk1]")]
      expect_false(is.null(b))
      expect_equal(c(a$est, a$se), unname(b))
    }
  }
})

test_that("RV2-D1: jk1 de la TGF == formula literal del manual DHS p89 / INEI 2024 p319 escrita a mano (centrada en r)", {
  W <- quiet(peineiendes:::.tgf_women(2019, vault3))
  w <- W$V005 / 1e6; cl <- W$V001; k <- data.table::uniqueN(cl)
  th <- function(keep) 5 * sum(colSums(w[keep] * as.matrix(W[keep, ..Bc])) / colSums(w[keep] * as.matrix(W[keep, ..Ec])))
  r <- th(rep(TRUE, nrow(W))); ri <- sapply(unique(cl), function(c) th(cl != c))
  pv <- k * r - (k - 1) * ri
  a <- quiet(endes_ind_tgf(2019, vault3, "jk1"))
  expect_equal(a$se, sqrt(sum((pv - r)^2) / (k * (k - 1))))
  expect_equal(quiet(endes_ind_tgf(2019, vault3, "jk1_mean"))$se, sqrt(sum((pv - mean(pv))^2) / (k * (k - 1))))
  expect_error(endes_ind_tgf(2019, vault, "jk1_dhs"), "jk1_mean")
})

test_that("RV2-D4: caso de 4 conglomerados de la revision: 3 replicas sin exposicion en un grupo -> la TGF se detiene", {
  v <- caso_rv2()
  W <- quiet(peineiendes:::.tgf_women(2019, v))
  expect_equal(5 * sum(colSums(W$V005 / 1e6 * as.matrix(W[, ..Bc])) / colSums(W$V005 / 1e6 * as.matrix(W[, ..Ec]))), 8.815735, tolerance = 1e-6)
  expect_error(quiet(endes_ind_tgf(2019, v)), "3 de 4 replicas")
  # survey, en cambio, las descartaba con solo un aviso (la conducta que RV2-D4 corrige)
  th <- function(w, data) 5 * sum(colSums(w * as.matrix(as.data.frame(data)[, Bc])) / colSums(w * as.matrix(as.data.frame(data)[, Ec])))
  des <- quiet(endes_design(W, "women", variance = "jk1"))
  expect_warning(survey::withReplicates(des, th), "replicates gave NA")
})

test_that("RV2-D2/D15: un B3 perdido detiene TGF y mortalidad; con b3_missing = 'exclude' se excluye e informa", {
  v <- endes_example_vault(copies = 3L)
  k <- quiet(endes_read(2019, "REC21", c("CASEID", "BIDX", "B3", "B5", "B7"), v))[, YEAR := NULL]
  k0 <- data.table::copy(k)
  k[1, B3 := NA]
  put_module(v, 2019, "REC21", k)
  expect_error(quiet(endes_ind_mortalidad(2019, v)), "Q049")
  expect_error(quiet(endes_ind_tgf(2019, v)), "Q049")
  r <- quiet(endes_ind_mortalidad(2019, v, b3_missing = "exclude"))
  expect_equal(unique(r$n_missing_b3), 1)
  v0 <- endes_example_vault(copies = 3L); put_module(v0, 2019, "REC21", k0[-1])
  expect_equal(r$est, quiet(endes_ind_mortalidad(2019, v0))$est)
  t <- quiet(endes_ind_tgf(2019, v, b3_missing = "exclude"))
  expect_equal(t$n_missing_b3, 1); expect_equal(t$est, quiet(endes_ind_tgf(2019, v0))$est)
  expect_equal(quiet(endes_ind_tgf(2019, vault3))$n_missing_b3, 0)
})

test_that("RV2-D15: b3_missing = 'dhs' recalcula con mes y año, imputa dentro del rango de Croft y es reproducible", {
  v <- endes_example_vault(copies = 3L)
  k <- quiet(endes_read(2019, "REC21", c("CASEID", "BIDX", "B3", "B5", "B7"), v))[, YEAR := NULL]
  w <- quiet(endes_women(2019, vars = "V011", vault = v))
  k <- k[CASEID %in% w$CASEID]
  k0 <- data.table::copy(k)
  k[, `:=`(B1 = (B3 - 1) %% 12 + 1, B2 = (B3 - 1) %/% 12 + 1900)]
  # hijo 1: mes y año validos -> recalculo exacto; hijo 2: solo año -> 12 meses de ese año
  k[1, B3 := NA]; k[2, `:=`(B3 = NA, B1 = NA)]
  put_module(v, 2019, "REC21", k)
  set.seed(1); seed0 <- .Random.seed
  r1 <- quiet(endes_ind_mortalidad(2019, v, "infantil", b3_missing = "dhs"))
  expect_identical(.Random.seed, seed0)                    # no toca la semilla global
  expect_equal(r1$n_missing_b3, 2); expect_equal(r1$n_imputed_b3, 2)
  expect_equal(r1$est, quiet(endes_ind_mortalidad(2019, v, "infantil", b3_missing = "dhs"))$est)  # reproducible
  x <- data.table::copy(k)[, BORD := max(BIDX) - BIDX + 1, by = CASEID][, `:=`(B0 = NA_real_, B8 = NA_real_)]
  imp <- peineiendes:::.b3_croft(x, w)
  expect_equal(imp$B3_imp[imp$CASEID == k$CASEID[1] & imp$BIDX == k$BIDX[1]], k0$B3[1])
  i2 <- imp$B3_imp[imp$CASEID == k$CASEID[2] & imp$BIDX == k$BIDX[2]]
  expect_equal((i2 - 1) %/% 12 + 1900, k$B2[2])
  t <- quiet(endes_ind_tgf(2019, v, b3_missing = "dhs"))
  expect_equal(t$n_imputed_b3, 2)
})

test_that("RV2-D3: pool_weights = 'dhs' usa target_pop / mujeres 15-49 entrevistadas por año, tambien en la mortalidad", {
  tp <- c(`2018` = 1000, `2019` = 3000)
  nw <- sapply(c(2018, 2019), function(y) { w <- quiet(endes_women(y, vault = vault3)); sum(w$V012 >= 15 & w$V012 <= 49) })
  fac <- tp / nw
  # los dos años difieren en hijos por mujer: el factor por la suma de pesos de los hijos daria otro peso relativo
  K <- lapply(c(2018, 2019), function(y) quiet(peineiendes:::.mort_children(y, vault3, "0-4")))
  W <- lapply(c(2018, 2019), function(y) quiet(endes_women(y, vault = vault3)))
  expect_false(isTRUE(all.equal(nrow(K[[1]]) / nrow(W[[1]]), nrow(K[[2]]) / nrow(W[[2]]))))
  # mortalidad unida a mano con el factor de las mujeres
  tot <- Reduce(`+`, lapply(1:2, function(i) colSums(K[[i]]$V005 / 1e6 * fac[i] * as.matrix(K[[i]][, c(nc, dc), with = FALSE]))))
  q <- tot[nc] / tot[dc]
  r <- quiet(endes_ind_mortalidad(c(2018, 2019), vault3, "infantil", pool_weights = "dhs", target_pop = tp))
  expect_equal(r$est, 1000 * (1 - prod(1 - q)))
  # la regla anterior (suma de pesos de las filas recibidas) da otro numero
  old <- Reduce(`+`, lapply(1:2, function(i) { w <- K[[i]]$V005 / 1e6; colSums(w / sum(w) * tp[i] * as.matrix(K[[i]][, c(nc, dc), with = FALSE])) }))
  expect_false(isTRUE(all.equal(r$est, 1000 * (1 - prod(1 - old[nc] / old[dc])))))
  # TGF unida a mano
  Wt <- lapply(c(2018, 2019), function(y) quiet(peineiendes:::.tgf_women(y, vault3)))
  tt <- Reduce(`+`, lapply(1:2, function(i) colSums(Wt[[i]]$V005 / 1e6 * fac[i] * as.matrix(Wt[[i]][, c(Bc, Ec), with = FALSE]))))
  expect_equal(quiet(endes_ind_tgf(c(2018, 2019), vault3, pool_weights = "dhs", target_pop = tp))$est, 5 * sum(tt[Bc] / tt[Ec]))
  # endes_design pide base_n con "dhs"
  expect_error(endes_design(rbind(W[[1]], W[[2]]), "women", pool_weights = "dhs", target_pop = tp), "base_n")
})

test_that("S1-2: unir años une las columnas por nombre aunque el orden cambie entre años (2014 -> 2015)", {
  src <- system.file("extdata", "synthetic", package = "peineiendes")
  d <- data.table::fread(file.path(src, "2019_REC0111.csv"), colClasses = list(character = "CASEID"))
  base_t <- quiet(endes_ind_tgf(c(2018, 2019), vault3, pool_weights = "inei"))
  base_m <- quiet(endes_ind_mortalidad(c(2018, 2019), vault3, "infantil", pool_weights = "inei"))
  v <- endes_example_vault(copies = 3L)
  # 2019 con las columnas en orden inverso (en la ENDES real el orden cambia en 2015)
  d3 <- data.table::rbindlist(c(list(d), lapply(1:2, function(j) { x <- data.table::copy(d); x[, CASEID := paste0(90L + j, substring(CASEID, 3L))]; x[, V001 := V001 + 1000L * j]; x })))
  put_module(v, 2019, "REC0111", d3[, rev(names(d3)), with = FALSE])
  expect_equal(quiet(endes_ind_tgf(c(2018, 2019), v, pool_weights = "inei"))[, .(est, se)], base_t[, .(est, se)])
  expect_equal(quiet(endes_ind_mortalidad(c(2018, 2019), v, "infantil", pool_weights = "inei"))[, .(est, se)], base_m[, .(est, se)])
})
