#' Une dos modulos de la ENDES por sus llaves y comprueba la cardinalidad
#'
#' **Paso 1 (proposito y firma).** `endes_merge(x, y, by = NULL, card = "1:1", how = "left")` une dos
#' tablas leidas con [endes_read()] y devuelve un `data.table`. Falla si la llave no es unica donde la
#' cardinalidad declarada lo exige, e informa las filas sin pareja.
#'
#' **Paso 2 (ejemplos).** En la boveda de ejemplo, 2019: RECH0 (8 hogares) con REC0111 (8 mujeres) por
#' `"HHID"` derivado de `CASEID` es `"m:1"` (muchas mujeres por hogar, un hogar por mujer) y da 8 filas;
#' unir RECH0 consigo mismo como `"1:1"` da 8 filas; unir REC0111 consigo misma como `"m:1"` por `HHID`
#' falla porque `HHID` no es unica en REC0111 cuando hay mas de una mujer por hogar.
#'
#' **Paso 3 (pseudocodigo).**
#' 1. Si no se dio `by`, deducir las llaves de las columnas que traen ambas tablas, segun
#'    `catalog/modules.csv`: `CASEID`+`BIDX`, `CASEID`, `HHID`+`HVIDX`, `HHID`; si `x` trae `CASEID` e `y`
#'    solo `HHID`, sacar `HHID` de `CASEID` quitando los 3 ultimos caracteres. Si ambas traen `YEAR`, es parte de la llave.
#' 2. Comprobar que las columnas no llaves no se repitan entre las dos tablas.
#' 3. Comprobar la cardinalidad declarada (`"1:1"`, `"m:1"`, `"1:m"`).
#' 4. Unir (`how`: `"left"`, `"inner"`, `"full"`) y contar las filas sin pareja en cada lado.
#'
#' **Pasos 4 y 5.** `inst/pasoapaso/merge.R` y la prueba de equivalencia.
#'
#' @param x,y Tablas de [endes_read()].
#' @param by Llaves; `NULL` las deduce (ver pseudocodigo).
#' @param card Cardinalidad declarada de `x` hacia `y`: `"1:1"`, `"m:1"` o `"1:m"`.
#' @param how `"left"` (todas las filas de `x`), `"inner"` o `"full"`.
#' @return `data.table` unido; el atributo `unmatched` trae las filas sin pareja (`x` e `y`).
#' @export
endes_merge <- function(x, y, by = NULL, card = c("1:1", "m:1", "1:m"), how = c("left", "inner", "full")) {
  card <- match.arg(card); how <- match.arg(how)
  k  <- .merge_1_keys(x, y, by)
  x2 <- k$x; by <- k$by
  .merge_2_columns(x2, y, by)
  .merge_3_cardinality(x2, y, by, card)
  .merge_4_join(x2, y, by, how, k$derived)
}

.merge_1_keys <- function(x, y, by) {
  x <- data.table::copy(data.table::as.data.table(x)); derived <- NULL
  nx <- names(x); ny <- names(y)
  if (is.null(by)) {
    if (all(c("CASEID", "BIDX") %in% nx) && all(c("CASEID", "BIDX") %in% ny)) by <- c("CASEID", "BIDX")
    else if ("CASEID" %in% nx && "CASEID" %in% ny) by <- "CASEID"
    else if ("CASEID" %in% nx && "HHID" %in% ny && !"CASEID" %in% ny) {
      x[, HHID := substr(CASEID, 1L, nchar(CASEID) - 3L)]; by <- "HHID"; derived <- "HHID"
    } else if (all(c("HHID", "HVIDX") %in% nx) && all(c("HHID", "HVIDX") %in% ny)) by <- c("HHID", "HVIDX")
    else if ("HHID" %in% nx && "HHID" %in% ny) by <- "HHID"
    else stop("No puedo deducir las llaves: pasa `by =`.", call. = FALSE)
    if ("YEAR" %in% nx && "YEAR" %in% ny) by <- c("YEAR", by)
  }
  miss <- setdiff(by, names(x)); if (length(miss)) stop("Faltan llaves en x: ", paste(miss, collapse = ", "), call. = FALSE)
  miss <- setdiff(by, names(y)); if (length(miss)) stop("Faltan llaves en y: ", paste(miss, collapse = ", "), call. = FALSE)
  list(x = x, by = by, derived = derived)
}

.merge_2_columns <- function(x, y, by) {
  dup <- setdiff(intersect(names(x), names(y)), by)
  if (length(dup)) stop("Columnas repetidas fuera de las llaves: ", paste(dup, collapse = ", "),
                        ". Selecciona o renombra antes de unir.", call. = FALSE)
}

.merge_3_cardinality <- function(x, y, by, card) {
  nd <- function(d) nrow(d) - nrow(unique(d[, by, with = FALSE]))
  need_x <- card %in% c("1:1", "1:m"); need_y <- card %in% c("1:1", "m:1")
  if (need_x && nd(x) > 0L) stop("Cardinalidad ", card, ": la llave (", paste(by, collapse = "+"), ") se repite ", nd(x), " veces en x.", call. = FALSE)
  if (need_y && nd(y) > 0L) stop("Cardinalidad ", card, ": la llave (", paste(by, collapse = "+"), ") se repite ", nd(y), " veces en y.", call. = FALSE)
}

.merge_4_join <- function(x, y, by, how, derived) {
  y <- data.table::as.data.table(y)
  out <- merge(x, y, by = by, all.x = how %in% c("left", "full"), all.y = how == "full", sort = FALSE)
  um <- list(x = nrow(x[!y, on = by]), y = nrow(y[!x, on = by]))
  if (um$x > 0L || um$y > 0L) message("Filas sin pareja: x = ", um$x, ", y = ", um$y)
  data.table::setattr(out, "unmatched", um)
  out[]
}
