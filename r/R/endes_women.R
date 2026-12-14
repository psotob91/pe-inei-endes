#' Mujeres entrevistadas de REC0111 (atajo de `endes_read`)
#'
#' **Paso 1 (proposito y firma).** `endes_women(year, vars = NULL, vault)` lee REC0111 con las variables de
#' diseño y las que se pidan, y deja solo a las mujeres con entrevista completa (`V015 == 1`, F2D-6).
#' **No filtra por edad** (F2D-7: cada `spec.yaml` declara la edad de su universo) y usa `V005` tambien en 2020
#' (F2D-8, confirmado por Percy el 2026-12-13 con la ficha tecnica 2020, p12 del PDF, y el diccionario de REC0111 2020: `V005` es el factor mujer
#' para indicadores de entrevista; `V005A` es el factor de mediciones —antropometria y anemia— y solo se lee si se pide en `vars`).
#'
#' **Paso 2 (ejemplos).** En la boveda de ejemplo, 2018 trae 8 mujeres, una no entrevistada (`V015` distinto de 1,
#' `V005 = 0`) y una de 13 años: el resultado tiene 7 filas y la de 13 años sigue ahi.
#'
#' **Paso 3 (pseudocodigo).** 1. Leer REC0111 del año con `CASEID`, `V001`, `V005`, `V008`, `V012`, `V015`, `V022`,
#' `V023`, `V024`, `V025` y las variables pedidas. 2. Quedarse con `V015 == 1`. 3. Comprobar que toda entrevistada
#' tiene `V005 > 0`; si no, avisar. 4. Informar cuantas filas se quitaron.
#'
#' **Pasos 4 y 5.** `inst/pasoapaso/women.R` y la prueba de equivalencia.
#'
#' @inheritParams endes_read
#' @return `data.table` con `YEAR` y las columnas pedidas; el atributo `dropped` trae las filas quitadas.
#' @export
endes_women <- function(year, vars = NULL, vault = .endes_vault()) {
  base <- c("CASEID", "V001", "V005", "V008", "V012", "V015", "V022", "V023", "V024", "V025")
  d <- endes_read(year, "REC0111", unique(c(base, toupper(vars))), vault)
  n0 <- nrow(d)
  d <- d[V015 == 1]
  bad <- d[is.na(V005) | V005 <= 0, .N]
  if (bad > 0L) warning(bad, " entrevistada(s) con V005 <= 0 o perdido en ", year, ".", call. = FALSE)
  if (n0 > nrow(d)) message("Se quitaron ", n0 - nrow(d), " mujeres sin entrevista completa (V015 distinto de 1).")
  data.table::setattr(d, "dropped", n0 - nrow(d))
  d[]
}
