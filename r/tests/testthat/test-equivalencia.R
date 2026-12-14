# Paso 5 del plan 2g: la funcion empaquetada y el paso a paso (inst/pasoapaso/*.R) dan lo mismo.
paso <- function(nombre, ...) {
  env <- new.env(parent = globalenv()); list2env(list(...), env)
  source(system.file("pasoapaso", nombre, package = "peineiendes"), local = env)$value
}

test_that("endes_read == paso a paso (read.R)", {
  vars <- c("HHID", "HV001", "HV005")
  a <- endes_read(2021, "RECH0", vars, vault)
  b <- paso("read.R", year = 2021, file = "RECH0", vars = vars, vault = vault)
  expect_equal(a, b, ignore_attr = TRUE)
})

test_that("endes_merge == paso a paso (merge.R)", {
  x <- endes_read(2019, "REC0111", c("CASEID", "V012"), vault)
  y <- endes_read(2019, "RECH0", c("HHID", "HV022"), vault)
  a <- endes_merge(x, y, card = "m:1")
  b <- paso("merge.R", x = x, y = y)
  expect_equal(a, b, ignore_attr = TRUE)
})

test_that("endes_design == paso a paso (design.R): mismas columnas de diseño, estimacion y EE", {
  d <- endes_read(2021, "RECH0", c("HHID", "HV001", "HV005", "HV022", "HV024", "HV025"), vault)
  d[, rural := as.numeric(HV025 == 2)]
  a <- suppressMessages(endes_design(d, "household"))
  b <- paso("design.R", dt = d)
  expect_equal(weights(a), weights(b))
  expect_equal(as.character(a$strata[[1]]), as.character(b$strata[[1]]))
  expect_equal(as.character(a$cluster[[1]]), as.character(b$cluster[[1]]))
  ea <- survey::svymean(~rural, a); eb <- survey::svymean(~rural, b)
  expect_equal(coef(ea), coef(eb))
  expect_equal(survey::SE(ea), survey::SE(eb))
})

test_that("endes_women == paso a paso (women.R)", {
  a <- suppressMessages(endes_women(2018, vault = vault))
  b <- paso("women.R", year = 2018, vault = vault)
  expect_equal(a, b, ignore_attr = TRUE)
})
