test_that("endes_read devuelve MAYUSCULAS, YEAR y solo las variables pedidas (ejemplo del paso 2)", {
  d <- endes_read(2019, "RECH0", c("HHID", "HV001"), vault)
  expect_equal(names(d), c("YEAR", "HHID", "HV001"))
  expect_equal(nrow(d), 8L)
  expect_true(all(d$YEAR == 2019L))
  expect_type(d$HHID, "character")
})

test_that("trampa: nombres en minusculas (RECH0 2021) salen en MAYUSCULAS", {
  d <- endes_read(2021, "RECH0", c("HHID", "HV001", "HV005"), vault)
  expect_equal(names(d), c("YEAR", "HHID", "HV001", "HV005"))
  expect_equal(nrow(d), 10L)
})

test_that("pedir una variable que no existe avisa, no falla", {
  expect_warning(d <- endes_read(2021, "RECH0", c("HHID", "HV999"), vault), "HV999")
  expect_equal(names(d), c("YEAR", "HHID"))
})

test_that("las etiquetas de SPSS se quitan y el codigo numerico se conserva", {
  d <- endes_read(2018, "REC0111", c("V015"), vault)
  expect_false(inherits(d$V015, "haven_labelled"))
  expect_equal(sort(unique(d$V015)), c(1, 4))
})

test_that("la lectura no escribe en la boveda", {
  antes <- list.files(vault, recursive = TRUE)
  endes_read(2019, "RECH0", "HHID", vault)
  expect_equal(list.files(vault, recursive = TRUE), antes)
})

test_that("errores claros: archivo o año sin fila, boveda sin zip", {
  expect_error(endes_read(2019, "NOEXISTE", "HHID", vault), "fila unica")
  expect_error(endes_read(2020, "RECH0", "HHID", vault), "No existe el zip")
})
