# FC-2 (fase2-cierre): pruebas de contrato del paquete. F2D-10: nombre del paquete y prefijo endes_ en toda
# exportación. F2D-5: survey y data.table en Imports; srvyr nunca en Imports ni Depends (solo Suggests).
test_that("F2D-10: el paquete se llama peineiendes y toda exportación empieza por endes_", {
  expect_identical(utils::packageName(environment(endes_read)), "peineiendes")
  ex <- getNamespaceExports("peineiendes")
  expect_gt(length(ex), 0L)
  expect_true(all(startsWith(ex, "endes_")), info = paste(ex[!startsWith(ex, "endes_")], collapse = ", "))
})

test_that("F2D-5: survey y data.table en Imports; srvyr solo en Suggests", {
  dsc <- utils::packageDescription("peineiendes")
  dep <- function(f) trimws(sub("\\(.*", "", strsplit(gsub("\n", " ", if (is.null(dsc[[f]])) "" else dsc[[f]]), ",")[[1]]))
  imp <- dep("Imports")
  expect_true(all(c("survey", "data.table") %in% imp))
  expect_false("srvyr" %in% c(imp, dep("Depends")))
  expect_true("srvyr" %in% dep("Suggests"))
})
