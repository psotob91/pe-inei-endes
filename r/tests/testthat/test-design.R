# Estimador de proporcion con Taylor escrito a mano (linealizacion, estratos y UPM), independiente de `survey`.
taylor_prop_se <- function(y, w, strata, psu) {
  p <- sum(w * y) / sum(w)
  u <- w * (y - p) / sum(w)
  t <- tapply(u, list(strata, psu), sum)
  v <- 0
  for (h in rownames(t)) {
    th <- t[h, ]; th <- th[!is.na(th)]; n <- length(th)
    v <- v + n / (n - 1) * sum((th - mean(th))^2)
  }
  c(est = p, se = sqrt(v))
}

hh19 <- function() endes_read(2019, "RECH0", c("HHID", "HV001", "HV005", "HV022", "HV024", "HV025"), vault)
hh21 <- function() endes_read(2021, "RECH0", c("HHID", "HV001", "HV005", "HV022", "HV024", "HV025"), vault)

test_that("2019: 4 UPM, 2 estratos, gl = 2 y el EE de Taylor coincide con el calculo a mano (paso 2)", {
  d <- hh19(); des <- endes_design(d, "household")
  expect_s3_class(des, "survey.design2")
  expect_equal(nlevels(des$cluster[[1]]), 4L)
  expect_equal(nlevels(des$strata[[1]]), 2L)
  expect_equal(survey::degf(des), 2)
  d[, rural := as.numeric(HV025 == 2)]
  des <- endes_design(d, "household")
  e <- survey::svymean(~rural, des)
  mano <- taylor_prop_se(d$rural, d$HV005 / 1e6, paste(d$HV024, d$HV022), d$HV001)
  expect_equal(unname(coef(e)), unname(mano["est"]))
  expect_equal(as.numeric(survey::SE(e)), unname(mano["se"]))
  expect_equal(unname(mano["est"]), 0.5)           # 4 de 8 de peso: calculable a mano
})

test_that("F2D-1, trampa 2021: un estrato de una UPM; sin la opcion survey se detiene, con endes_design no", {
  d <- hh21()
  options(survey.lonely.psu = "fail")
  expect_message(des <- endes_design(d, "household"), "1 estrato\\(s\\) con una sola UPM")
  expect_equal(getOption("survey.lonely.psu"), "adjust")
  d[, rural := as.numeric(HV025 == 2)]
  des <- suppressMessages(endes_design(d, "household"))
  se_adj <- survey::SE(survey::svymean(~rural, des))
  expect_true(is.finite(se_adj))
  options(survey.lonely.psu = "remove"); se_rem <- survey::SE(survey::svymean(~rural, des))
  expect_gte(se_adj, se_rem)                        # "adjust" es la opcion conservadora
  options(survey.lonely.psu = "adjust")
  expect_equal(survey::degf(des), 5 - 3)
  options(survey.lonely.psu = "fail")
  expect_error(survey::svymean(~rural, survey::svydesign(ids = ~HV001, strata = ~HV022, weights = ~HV005, data = as.data.frame(d), nest = TRUE)))
  options(survey.lonely.psu = "adjust")
})

test_that("endes_lonely_report cuenta los estratos de una UPM en todo el diseño y por dominio", {
  d <- hh21(); des <- suppressMessages(endes_design(d, "household"))
  r <- endes_lonely_report(des)
  expect_equal(r$n_strata, 3L); expect_equal(r$n_lonely, 1L)
  r2 <- endes_lonely_report(des, domain = d$HV024)
  expect_equal(r2[domain == "1", n_lonely], 0L)
  expect_equal(r2[domain == "2", n_lonely], 1L)
})

test_that("F2D-4: con dos años se pide pool_weights y los estratos y UPM se separan por año", {
  d <- rbind(hh19(), hh21())
  expect_error(endes_design(d, "household"), "pool_weights")
  des <- suppressMessages(endes_design(d, "household", pool_weights = "inei"))
  expect_equal(nlevels(des$cluster[[1]]), 4L + 5L)      # el HV001 101 de 2019 y el de 2021 NO son la misma unidad
  expect_equal(nlevels(des$strata[[1]]), 2L + 3L)
})

test_that("F2D-9 / RV2-D3: 'dhs' desnormaliza por año (peso x poblacion / casos completados) y pide target_pop y base_n", {
  d <- rbind(hh19(), hh21())
  expect_error(endes_design(d, "household", pool_weights = "dhs"), "target_pop")
  pop <- c("2019" = 1000, "2021" = 3000)
  expect_error(endes_design(d, "household", pool_weights = "dhs", target_pop = pop), "base_n")
  bn <- c("2019" = 8, "2021" = 10)    # casos completados (aqui, hogares); DHSM4 §1.13.7 p38
  des <- suppressMessages(endes_design(d, "household", pool_weights = "dhs", target_pop = pop, base_n = bn))
  w <- weights(des)
  dd <- d[order(YEAR)]; yr <- dd$YEAR
  expect_equal(unname(w), dd$HV005 / 1e6 * ifelse(yr == 2019, 1000 / 8, 3000 / 10))
  # los pesos "inei" no cambian con la poblacion
  des2 <- suppressMessages(endes_design(d, "household", pool_weights = "inei"))
  expect_equal(sum(weights(des2)[yr == 2019]), 8)
})

test_that("pesos NA se rechazan con un mensaje que dice que hacer", {
  d <- hh19(); d[1, HV005 := NA]
  expect_error(endes_design(d, "household"), "pesos NA")
})

test_that("salud: sin HV022/HV024 pide unir RECH0; con ellos funciona", {
  s <- endes_read(2019, "CSALUD01", c("HHID", "QHCLUSTER", "PESO15_AMAS"), vault)
  expect_error(endes_design(s, "health15"), "Los archivos de salud no traen HV022")
  h <- endes_read(2019, "RECH0", c("HHID", "HV022", "HV024"), vault)
  m <- endes_merge(s, h, card = "m:1")
  des <- endes_design(m, "health15")
  expect_equal(nrow(des$variables), 7L)   # 6 completas + 1 incompleta (QSRESULT = 2): el universo se declara despues, con subset()
  expect_equal(survey::degf(des), 4 - 2)
})

test_that("F2D-3: endes_ci usa la t de los grados de libertad del diseño (no la normal)", {
  d <- hh19(); d[, rural := as.numeric(HV025 == 2)]
  des <- endes_design(d, "household")
  e <- survey::svymean(~rural, des)
  ci <- endes_ci(e, des)
  half <- (ci[1, 2] - ci[1, 1]) / 2
  expect_equal(as.numeric(half), as.numeric(qt(0.975, 2) * survey::SE(e)))
})

jk_manual <- function(d, y) {
  # pseudovalores a mano, formula literal del manual DHS (DHSM4 p89) y del INEI 2024 (p319): k = total de conglomerados; cada
  # replica quita uno de TODA la muestra; r_i = k r - (k - 1) r_(i); SE^2(r) = 1/(k(k-1)) sum (r_i - r)^2, centrado en r (RV2-D1)
  w <- d$HV005 / 1e6; k <- uniqueN(d$HV001)
  th <- sum(w * y) / sum(w)
  th_i <- sapply(unique(d$HV001), function(c) { s <- d$HV001 != c; sum(w[s] * y[s]) / sum(w[s]) })
  pseudo <- k * th - (k - 1) * th_i
  c(var_dhs = sum((pseudo - th)^2) / (k * (k - 1)),                     # formula publicada: centrada en la estimacion completa r
    var_mean = sum((pseudo - mean(pseudo))^2) / (k * (k - 1)),          # variante centrada en la media de los pseudovalores
    var_mse = (k - 1) / k * sum((th_i - th)^2))                         # JK1 con mse = TRUE
}

test_that("F2D-2 / RV2-D1: jk1 (mse = TRUE) es la formula de pseudovalores del DHS y del INEI centrada en r", {
  d <- hh19(); d[, rural := as.numeric(HV025 == 2)]
  des <- endes_design(d, "household", variance = "jk1")
  expect_s3_class(des, "svyrep.design")
  se_jk <- as.numeric(survey::SE(survey::svymean(~rural, des)))
  m <- jk_manual(d, d$rural)
  expect_equal(se_jk^2, unname(m["var_dhs"]))
  expect_equal(unname(m["var_mse"]), unname(m["var_dhs"]))      # identidad algebraica: r_i - r = (k - 1)(r - r_(i))
})

test_that("RV2-D1: con pesos asimetricos jk1 sigue siendo la formula publicada; jk1_mean es la variante centrada en la media", {
  d <- hh19()
  d[, HV005 := c(2000000, 500000, 1000000, 300000, 700000, 1500000, 400000, 1100000)]   # pesos asimetricos a proposito
  d[, rural := c(1, 0, 0, 1, 1, 0, 1, 1)]
  m <- jk_manual(d, d$rural)
  des <- suppressMessages(endes_design(d, "household", variance = "jk1"))
  expect_equal(as.numeric(survey::SE(survey::svymean(~rural, des)))^2, unname(m["var_dhs"]))
  expect_equal(unname(m["var_dhs"]), unname(m["var_mse"]))
  des_m <- suppressMessages(endes_design(d, "household", variance = "jk1_mean"))
  expect_equal(as.numeric(survey::SE(survey::svymean(~rural, des_m)))^2, unname(m["var_mean"]))
  expect_gt(unname(m["var_dhs"]), unname(m["var_mean"]))        # aqui las replicas no promedian r: las dos difieren
  expect_error(endes_design(d, "household", variance = "jk1_dhs"), "jk1_mean")
})
