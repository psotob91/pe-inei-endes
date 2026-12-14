#' peineiendes: funciones de referencia de la ENDES (no oficial)
#'
#' Cuatro funciones que preparan datos y llaman a `survey`; ninguna estima por su cuenta
#' (plan 2g del catalogo). Cada una se escribio en cinco pasos (proposito y firma, ejemplos,
#' pseudocodigo, codigo paso a paso, empaquetado); el paso a paso vive en `inst/pasoapaso/` y
#' una prueba demuestra que la funcion y el paso a paso dan lo mismo.
#'
#' Funciones: [endes_read()], [endes_merge()], [endes_design()], [endes_women()],
#' y los auxiliares [endes_lonely_report()], [endes_ci()] y [endes_example_vault()].
#'
#' Proyecto no oficial, sin afiliacion al INEI ni a The DHS Program.
#'
#' @import data.table
#' @importFrom stats confint coef
#' @keywords internal
"_PACKAGE"

# Evita las notas de R CMD check por las columnas de data.table.
utils::globalVariables(c("B3_imp", "BIDX", "BORD", "V001", "i.B3_imp", "n_missing_704", ".", ".N", ".SD", ".w", ".strata", ".psu", "YEAR", "n_psu", "year", "questionnaire",
                         "n_strata", "stratum_id", "domain", "weight", "cluster", "dept", "stratum", "psu",
                         "HHID", "CASEID", "V005", "V015", "V008", "V011", "B3", "g", ".den", "QS708", "PESO15"))

# Lee una de las tablas de nombres que lleva el paquete (derived de catalog/modules.csv).
.endes_table <- function(name) {
  f <- system.file("extdata", name, package = "peineiendes")
  if (!nzchar(f)) stop("No encuentro la tabla ", name, " dentro del paquete.", call. = FALSE)
  data.table::fread(f)
}
