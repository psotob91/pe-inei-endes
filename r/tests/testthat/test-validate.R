# Reglas de pointblank (F2-1) sobre la boveda de ejemplo. Las reglas viven en indicators/<id>/validation.yaml (raiz del repo):
# la prueba se omite si no estan (R CMD check corre en una copia del paquete sin la carpeta indicators/).
rules <- normalizePath(file.path("..", "..", "..", "indicators"), mustWork = FALSE)
skip_if_not(dir.exists(rules), "no esta la carpeta indicators/ del repo")
skip_if_not_installed("pointblank")
quiet <- function(expr) suppressMessages(suppressWarnings(expr))

test_that("los siete validation.yaml corren sobre los sinteticos sin fallas ni errores de evaluacion", {
  for (id in c("csmc-tratamiento-depresion-12m", "csmc-sintomas-depresivos-9items", "csmc-brecha-tratamiento",
               "csmc-tratamiento-alcohol", "csmc-tratamiento-minsa")) {
    r <- quiet(endes_validate(id, 2019, vault, rules))
    expect_false(any(r$eval_error), info = id); expect_equal(sum(r$n_failed), 0, info = id)
    expect_true(all(nzchar(r$label)), info = id)
  }
  for (id in c("tgf", "mortalidad-infantil")) {
    r <- quiet(endes_validate(id, 2019, vault, rules))
    expect_false(any(r$eval_error), info = id); expect_equal(sum(r$n_failed), 0, info = id)
  }
})

test_that("2018: la mujer de 13 años pasa F2D-7 (12-49) y la no entrevistada no entra a F2D-6; los resultados no traen filas", {
  r <- quiet(endes_validate("tgf", 2018, vault, rules))
  expect_equal(sum(r$n_failed), 0)
  expect_false(any(c("extracts", "tbl_checked") %in% names(r)))
  expect_true(all(vapply(r, function(x) !is.list(x) || all(lengths(x) <= 1), TRUE)))
})

test_that("una falla inyectada se detecta (QS707 = 5) y el umbral es un conteo entero", {
  y <- readLines(file.path(rules, "csmc-tratamiento-depresion-12m", "validation.yaml"))
  expect_true(any(grepl("warn_count: 1", y)))   # umbral global en conteo; solo el aviso de QSRESULT perdido usa fraccion (RV2-D8)
  expect_true(any(grepl("Cuestionario de Salud 2019 p16", y)))
  tmp <- tempfile(); dir.create(file.path(tmp, "csmc-tratamiento-depresion-12m"), recursive = TRUE)
  file.copy(file.path(rules, "csmc-tratamiento-depresion-12m", "validation.yaml"), file.path(tmp, "csmc-tratamiento-depresion-12m"))
  local_mocked_bindings(.validation_table = function(indicator, year, vault) { d <- peineiendes:::.ind_health_table(year, vault, "QS707"); d[, PESO15 := PESO15_AMAS / 1e6]; d[, YEAR := 2019L]; d[2, QS707 := 5]; d[] })
  r <- quiet(endes_validate("csmc-tratamiento-depresion-12m", 2019, vault, tmp))
  expect_equal(r[column == "QS707" & assertion == "col_vals_in_set"]$n_failed, 1)
  expect_true(r[column == "QS707" & assertion == "col_vals_in_set"]$warn)
})

test_that("RV2-D13: las reglas que comparan dos columnas detectan una falla inyectada (B3 y V011 no anteriores a V008)", {
  real <- peineiendes:::.validation_table
  local_mocked_bindings(.validation_table = function(indicator, year, vault) {
    d <- real(indicator, year, vault)
    if (indicator == "tgf") d[which(d$V015 == 1)[1], V011 := V008 + 1] else d[which(!is.na(d$B3))[1], B3 := V008 + 1]
    d[] })
  r <- quiet(endes_validate("tgf", 2019, vault, rules))
  expect_equal(r[column == "D_V008_V011"]$n_failed, 1); expect_false(any(r$eval_error))
  r <- quiet(endes_validate("mortalidad-infantil", 2019, vault, rules))
  expect_equal(r[column == "D_V008_B3"]$n_failed, 1)  # B3 = V008 + 1 inyectado abajo; expect_false(any(r$eval_error))
  # sin falla inyectada, la regla evalua todas las filas elegibles y no falla (antes fallaba la mitad de n)
  local_mocked_bindings(.validation_table = real)
  r <- quiet(endes_validate("tgf", 2019, vault, rules))
  expect_equal(r[column == "D_V008_V011"]$n_failed, 0); expect_gt(r[column == "D_V008_V011"]$n, 0)
})

test_that("RV2-D8: QSRESULT usa el conjunto del año y avisa si esta mayormente perdido", {
  real <- peineiendes:::.validation_table
  local_mocked_bindings(.validation_table = function(indicator, year, vault) { d <- real(indicator, year, vault); d[, QSRESULT := NA_integer_]; d[] })
  r <- quiet(endes_validate("csmc-tratamiento-depresion-12m", 2019, vault, rules))
  nn <- r[column == "QSRESULT" & assertion == "col_vals_not_null"]
  expect_true(nn$warn); expect_false(nn$stop)
  local_mocked_bindings(.validation_table = function(indicator, year, vault) { d <- real(indicator, year, vault); d[1, QSRESULT := 7L]; d[] })
  r <- quiet(endes_validate("csmc-tratamiento-depresion-12m", 2019, vault, rules))
  expect_equal(sum(r[column == "QSRESULT" & assertion == "col_vals_in_set"]$n_failed), 1)
})
