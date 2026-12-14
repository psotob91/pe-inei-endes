# Indicadores de CSMC sobre la boveda de ejemplo (2019: 6 completas con pesos 1,1 0,9 1,3 0,7 1,0 1,0 y una incompleta de peso 2).
# Los valores esperados se calculan a mano en el roxygen de cada funcion.
est <- function(x) x$est
quiet <- function(expr) suppressMessages(suppressWarnings(expr))

test_that("depresion_12m: 0,4 con code8 = no, 2,4/5,3 con exclude, y code8 es obligatorio", {
  expect_equal(est(quiet(endes_ind_csmc_tratamiento_depresion_12m(2019, vault, "no"))), 0.4)
  r <- quiet(endes_ind_csmc_tratamiento_depresion_12m(2019, vault, "exclude"))
  expect_equal(est(r), 2.4 / 5.3); expect_equal(r$n, 5L); expect_equal(r$n_missing, 1L)
  expect_error(endes_ind_csmc_tratamiento_depresion_12m(2019, vault), "Falta `code8`")
})

test_that("depresion_12m == paso a paso (ind_csmc_depresion_12m.R), estimacion y EE", {
  a <- quiet(endes_ind_csmc_tratamiento_depresion_12m(2019, vault, "no"))
  b <- quiet(paso("ind_csmc_depresion_12m.R", year = 2019, vault = vault, code8 = "no"))
  expect_equal(c(a$est, a$se, a$lcl, a$ucl), c(b$est, b$se, b$lcl, b$ucl))
})

test_that("sintomas 9 items: media 12,083; ge10 = 0,5667; ge15 = 0,3833; inei = 0,5667", {
  r <- quiet(endes_ind_csmc_sintomas_depresivos_9items(2019, vault))
  expect_equal(r$est, c(72.5 / 6, 3.4 / 6, 2.3 / 6, 3.4 / 6))
  b <- quiet(paso("ind_csmc_sintomas9.R", year = 2019, vault = vault))
  expect_equal(c(r$est[2], r$se[2]), c(b$est, b$se))
})

test_that("brecha: cuatro reglas de denominador y equivalencia con el paso a paso", {
  f <- function(d) est(quiet(endes_ind_csmc_brecha_tratamiento(2019, vault, d, "no")))
  expect_equal(f("any-item"), 2.9 / 5.3); expect_equal(f("score-ge10"), 2 / 3.3)
  expect_equal(f("score-ge15"), 1 / 2.3); expect_equal(f("q703-yes"), 2.9 / 5.3)
  a <- quiet(endes_ind_csmc_brecha_tratamiento(2019, vault, "score-ge10", "no"))
  b <- quiet(paso("ind_csmc_brecha.R", year = 2019, vault = vault, code8 = "no"))
  expect_equal(c(a$est, a$se), c(b$est, b$se))
  expect_error(endes_ind_csmc_brecha_tratamiento(2019, vault, code8 = "no"), "Falta `denominator`")
})

test_that("alcohol: ever-drinkers 1,1/3,7; all-15plus 1,1/6,0 (el filtro de la 730 cuenta como no tratado)", {
  f <- function(d) quiet(endes_ind_csmc_tratamiento_alcohol(2019, vault, d, "no"))
  expect_equal(est(f("ever-drinkers")), 1.1 / 3.7); expect_equal(est(f("all-15plus")), 1.1 / 6)
  b <- quiet(paso("ind_csmc_alcohol.R", year = 2019, vault = vault, code8 = "no"))
  expect_equal(c(est(f("ever-drinkers")), f("ever-drinkers")$se), c(b$est, b$se))
})

test_that("minsa 2019 (letras) y 2023 (una variable por lugar); 2022 y csmc-solo antes de 2023 se detienen", {
  g <- function(y, r, d = "all-15plus") est(quiet(endes_ind_csmc_tratamiento_minsa(y, vault, r, d, "no")))
  expect_equal(g(2019, "minsa-amplio"), 0.4); expect_equal(g(2019, "minsa-primer-nivel"), 1.3 / 6)
  expect_equal(g(2019, "minsa-amplio", "treated"), 1); expect_equal(g(2019, "minsa-primer-nivel", "treated"), 1.3 / 2.4)
  expect_equal(c(g(2023, "minsa-amplio"), g(2023, "minsa-primer-nivel"), g(2023, "csmc-solo")), c(0.75, 0.5, 0.25))
  expect_error(endes_ind_csmc_tratamiento_minsa(2022, vault, "minsa-amplio", "all-15plus", "no"), "Q036")
  expect_error(endes_ind_csmc_tratamiento_minsa(2019, vault, "csmc-solo", "all-15plus", "no"), "desde 2023")
  a <- quiet(endes_ind_csmc_tratamiento_minsa(2019, vault, "minsa-amplio", "all-15plus", "no"))
  b <- quiet(paso("ind_csmc_minsa.R", year = 2019, vault = vault, code8 = "no"))
  expect_equal(c(a$est, a$se), c(b$est, b$se))
})

test_that("RV2-D12: 2015 se excluye con mensaje, solo 2015 se detiene y n = 0 se detiene en las cinco funciones", {
  expect_message(peineiendes:::.csmc_years(c(2015, 2019)), "2015 excluido")
  expect_equal(quiet(peineiendes:::.csmc_years(c(2015, 2019))), 2019L)
  expect_error(endes_ind_csmc_tratamiento_depresion_12m(2015, vault, "no"), "Q050")
  v <- endes_example_vault()
  d <- quiet(endes_read(2019, "CSALUD01", NULL, v))[, YEAR := NULL]
  d[, QSRESULT := 2L]
  put_module(v, 2019, "CSALUD01", d)
  expect_error(quiet(endes_ind_csmc_tratamiento_depresion_12m(2019, v, "no")), "n = 0")
  expect_error(quiet(endes_ind_csmc_sintomas_depresivos_9items(2019, v)), "n = 0")
  expect_error(quiet(endes_ind_csmc_brecha_tratamiento(2019, v, "any-item", "no")), "n = 0")
  expect_error(quiet(endes_ind_csmc_tratamiento_alcohol(2019, v, "all-15plus", "no")), "n = 0")
  expect_error(quiet(endes_ind_csmc_tratamiento_minsa(2019, v, "minsa-amplio", "all-15plus", "no")), "n = 0")
})

test_that("RV2-D7: brecha informa n_missing y n_missing_704; los 9 items perdidos no cuentan como sin sintomas", {
  r0 <- quiet(endes_ind_csmc_brecha_tratamiento(2019, vault, "any-item", "no"))
  expect_true(all(c("n_missing", "n_missing_704") %in% names(r0))); expect_equal(r0$n_missing_704, 1)  # la bóveda de ejemplo ya trae una persona con los 9 items perdidos
  v <- endes_example_vault()
  d <- quiet(endes_read(2019, "CSALUD01", NULL, v))[, YEAR := NULL]
  i <- which(d$QSRESULT %in% 1L)[1]
  for (it in paste0("QS704", LETTERS[1:9])) data.table::set(d, i, it, NA)
  put_module(v, 2019, "CSALUD01", d)
  r <- quiet(endes_ind_csmc_brecha_tratamiento(2019, v, "any-item", "no"))
  expect_equal(r$n_missing_704, r0$n_missing_704 + 1)
})

test_that("RV2-D5: la receta a mano de skills/endes-code/SKILL.md da lo mismo que la función (code8 = exclude)", {
  salud <- quiet(endes_read(2019, "CSALUD01", c("HHID", "QHCLUSTER", "QSRESULT", "PESO15_AMAS", "QS707"), vault))
  hogar <- quiet(endes_read(2019, "RECH0", c("HHID", "HV022", "HV024"), vault))[, YEAR := NULL]
  d <- quiet(endes_merge(salud, hogar, by = "HHID", card = "m:1"))
  d[QS707 == 9, QS707 := NA]; d[QS707 == 8, QS707 := NA]
  des <- quiet(endes_design(d, "health15", year = 2019))
  u <- subset(des, QSRESULT == 1 & !is.na(QS707))
  est <- quiet(survey::svymean(~I(QS707 == 1), u))
  f <- quiet(endes_ind_csmc_tratamiento_depresion_12m(2019, vault, "exclude"))
  expect_equal(unname(coef(est)[2]), f$est); expect_equal(d[QSRESULT == 1, sum(is.na(QS707))], f$n_missing)
})

test_that("S3: minsa con code8 = 'exclude' saca del denominador a quien responde 8 aunque no haya ido al MINSA (NA & FALSE)", {
  g <- function(c8) est(quiet(endes_ind_csmc_tratamiento_minsa(2019, vault, "minsa-amplio", "all-15plus", c8)))
  expect_equal(g("no"), 2.4 / 6)       # el «8» (0,7) cuenta como no tratado
  expect_equal(g("exclude"), 2.4 / 5.3) # el «8» sale del universo
  b <- quiet(paso("ind_csmc_minsa.R", year = 2019, vault = vault, code8 = "exclude"))
  expect_equal(b$est, 2.4 / 5.3)
})
