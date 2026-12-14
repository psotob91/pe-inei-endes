test_that("endes_women 2018: 7 filas; quita la no entrevistada y deja a la de 13 años (F2D-6, F2D-7)", {
  expect_message(w <- endes_women(2018, vault = vault), "Se quitaron 1")
  expect_equal(nrow(w), 7L)
  expect_true(all(w$V015 == 1))
  expect_true(13 %in% w$V012)         # no se filtra por edad
  expect_true(all(w$V005 > 0))
  expect_equal(attr(w, "dropped"), 1L)
})

test_that("endes_women 2019: 9 mujeres, ninguna se quita", {
  w <- endes_women(2019, vault = vault)
  expect_equal(nrow(w), 9L)
})

test_that("endes_women acepta variables extra", {
  w <- endes_women(2019, vars = "v012", vault = vault)
  expect_true("V012" %in% names(w))
})

test_that("endes_women usa V005 y no lee V005A salvo que se pida (F2D-8, FC-3; ficha técnica 2020 p12)", {
  w <- endes_women(2019, vault = vault)
  expect_true("V005" %in% names(w))
  expect_false("V005A" %in% names(w))
})
