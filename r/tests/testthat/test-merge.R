test_that("REC0111 (9 mujeres) con RECH0 (8 hogares), m:1 por HHID derivado de CASEID: 9 filas (paso 2)", {
  w <- endes_read(2019, "REC0111", c("CASEID", "V012"), vault)
  h <- endes_read(2019, "RECH0", c("HHID", "HV022"), vault)
  m <- endes_merge(w, h, card = "m:1")
  expect_equal(nrow(m), 9L)
  expect_true("HV022" %in% names(m))
  expect_equal(attr(m, "unmatched"), list(x = 0L, y = 0L))
})

test_that("RECH0 con RECH0 es 1:1 (renombrando para no repetir columnas)", {
  h <- endes_read(2019, "RECH0", c("HHID", "HV022"), vault)
  h2 <- copy(h)[, .(YEAR, HHID, HV022b = HV022)]
  expect_equal(nrow(endes_merge(h, h2, card = "1:1")), 8L)
})

test_that("falla cuando la cardinalidad declarada no se cumple (mas de una mujer por hogar)", {
  w <- endes_read(2019, "REC0111", c("CASEID"), vault)
  w2 <- copy(w)[, HHID := substr(CASEID, 1, nchar(CASEID) - 3)][, .(YEAR, HHID)]
  h <- endes_read(2019, "RECH0", c("HHID", "HV022"), vault)
  expect_error(endes_merge(h, w2, by = c("YEAR", "HHID"), card = "1:1"), "se repite 1 veces en y")
})

test_that("informa las filas sin pareja", {
  h <- endes_read(2019, "RECH0", c("HHID", "HV022"), vault)
  c1 <- endes_read(2019, "CSALUD01", c("HHID", "QSNUMERO"), vault)
  expect_message(m <- endes_merge(h, c1, card = "1:1", how = "left"), "x = 1, y = 0")
  expect_equal(nrow(m), 8L)
  expect_equal(attr(m, "unmatched"), list(x = 1L, y = 0L))
})

test_that("columnas repetidas fuera de las llaves se rechazan", {
  h <- endes_read(2019, "RECH0", c("HHID", "HV022"), vault)
  expect_error(endes_merge(h, h, card = "1:1"), "Columnas repetidas")
})
