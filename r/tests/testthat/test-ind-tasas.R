# TGF y mortalidad infantil sobre la boveda de ejemplo (2019, V008 = 1430). Ver los ejemplos a mano en el roxygen.
quiet <- function(expr) suppressMessages(suppressWarnings(expr))

test_that("TGF: exposicion y nacimientos de una mujer calculados a mano", {
  W <- quiet(peineiendes:::.tgf_women(2019, vault))
  m1 <- W[CASEID == "010101 01"]       # 20 años y 6 meses (V011 = 1184): edad 210-245 meses en los meses 1-36
  expect_equal(c(m1$E3, m1$E4, m1$E5), c(2.5, 0.5, 0))
  expect_equal(c(m1$B3, m1$B4), c(1, 0))   # hijo nacido en 1400: 30 meses antes; la madre tenia 216 meses (grupo 3)
  m4 <- W[CASEID == "010201 01"]       # 30 años y 6 meses; hijo de 1420: 356 meses (grupo 5) y el de 1369 queda fuera de la ventana
  expect_equal(c(m4$B5, sum(m4[, paste0("B", 3:9), with = FALSE])), c(1, 1))
  expect_equal(nrow(W), 9)
})

test_that("TGF == implementacion mes a mes independiente == paso a paso", {
  a <- quiet(endes_ind_tgf(2019, vault3))
  m <- quiet(endes_women(2019, vars = "V011", vault = vault)); k <- quiet(endes_read(2019, "REC21", c("CASEID", "B3"), vault))
  num <- den <- numeric(10)
  for (i in seq_len(nrow(m))) {
    for (mes in 1:36) { g <- (m$V008[i] - mes - m$V011[i]) %/% 60; if (g %in% 3:9) den[g + 1] <- den[g + 1] + m$V005[i] / 1e6 / 12 }
    for (j in which(k$CASEID == m$CASEID[i])) {
      dm <- m$V008[i] - k$B3[j]; g <- (k$B3[j] - m$V011[i]) %/% 60
      if (dm >= 1 && dm <= 36 && g %in% 3:9) num[g + 1] <- num[g + 1] + m$V005[i] / 1e6
    }
  }
  expect_equal(a$est, 5 * sum(num[4:10] / den[4:10]))
  b <- quiet(paso("ind_tgf.R", year = 2019, vault = vault3))
  expect_equal(c(a$est, a$se), c(b$est, b$se))
})

test_that("TGF: 2018 deja fuera a la no entrevistada y la de 13 años no aporta exposicion; pooled pide decidir", {
  W <- quiet(peineiendes:::.tgf_women(2018, vault)); expect_equal(nrow(W), 7)
  expect_equal(sum(W[V012 == 13, paste0("E", 3:9), with = FALSE]), 0)
  r <- quiet(endes_ind_tgf(c(2018, 2019), vault3)); expect_equal(nrow(r), 2)
  expect_equal(nrow(quiet(endes_ind_tgf(c(2018, 2019), vault3, pool_weights = "inei"))), 1)
  expect_error(quiet(endes_ind_tgf(c(2018, 2019), vault3, pool_weights = "dhs")), "target_pop")
  expect_equal(quiet(endes_ind_tgf(2019, vault3, "jk1_mean"))$est, quiet(endes_ind_tgf(2019, vault3))$est)
  expect_error(quiet(endes_ind_tgf(2019, vault)), "replicas jackknife")   # 4 conglomerados: RV2-D4
})

test_that("mortalidad: neonatal 2,2/6,0 a mano; infantil == hijo a hijo independiente == paso a paso", {
  K <- quiet(peineiendes:::.mort_children(2019, vault, "0-4"))
  expect_equal(sum(K$V005 / 1e6 * K$N1), 2.2); expect_equal(sum(K$V005 / 1e6 * K$D1), 6)
  r <- quiet(endes_ind_mortalidad(2019, vault3))
  expect_equal(r[grepl("neonatal", indicator) & !grepl("pos", indicator)]$est, 1000 * 2.2 / 6)
  k <- quiet(merge(endes_read(2019, "REC21", c("CASEID", "B3", "B5", "B7"), vault), endes_women(2019, vault = vault), by = "CASEID"))
  q <- sapply(list(c(0, 1), c(1, 3), c(3, 6), c(6, 12)), function(a) {
    n <- d <- 0
    for (i in seq_len(nrow(k))) {
      t1 <- k$V008[i] - 60; t2 <- k$V008[i]; b3 <- k$B3[i]; w <- k$V005[i] / 1e6
      coh <- if (b3 >= t1 - a[2] && b3 < t1 - a[1]) 0.5 else if (b3 >= t1 - a[1] && b3 < t2 - a[2]) 1 else if (b3 >= t2 - a[2] && b3 < t2 - a[1]) "C" else 0
      dead <- k$B5[i] == 0 && !is.na(k$B7[i]) && k$B7[i] >= a[1] && k$B7[i] < a[2]
      alive <- k$B5[i] == 1 || (k$B5[i] == 0 && !is.na(k$B7[i]) && k$B7[i] >= a[1])
      n <- n + w * dead * (if (identical(coh, "C")) 1 else coh); d <- d + w * alive * (if (identical(coh, "C")) 0.5 else coh)
    }
    n / d })
  expect_equal(r[indicator == "mortalidad-infantil[jk1]"]$est, 1000 * (1 - prod(1 - q)))
  expect_equal(r[indicator == "mortalidad-posneonatal[jk1]"]$est, 1000 * (1 - prod(1 - q)) - 1000 * q[1])
  b <- quiet(paso("ind_mortalidad.R", year = 2019, vault = vault3))
  a <- r[indicator == "mortalidad-infantil[jk1]"]
  expect_equal(c(a$est, a$se), c(b$est, b$se))
  expect_equal(quiet(endes_ind_mortalidad(2019, vault3, "neonatal", "5-9"))$period, "5-9")
})
