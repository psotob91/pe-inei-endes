# Origen (P12, regla de promover en vez de copiar): esta funcion promueve dos lecturas sueltas de estudios,
# leidas antes de adaptar:
#  - insurance-htn-dm-care-cascade/tools/lib-endes.R, funcion `read_mod` (l. 12-27): ubica el zip por
#    survey_code y module_code de modules.csv, busca el miembro sin distinguir mayusculas, lee con
#    haven::read_sav(col_select =) y pasa los nombres a MAYUSCULAS.
#  - elnino-endes-mde/R/02-frame.R, funcion `read_cols` (l. 33-48): lista cerrada de variables,
#    read_sav(user_na = TRUE) y conversion a numerico plano / texto recortado.
# Lo nuevo aqui: tabla de archivos empaquetada, aviso por variable ausente, columna YEAR y nunca escribe en la boveda.
# Ambas copias son codigo propio de Percy en sus estudios (no ajeno); se adaptan, no se ejecutan tal cual.

#' Lee un modulo de la ENDES desde la boveda local
#'
#' **Paso 1 (proposito y firma).** Recibe el año y el archivo canonico (p. ej. `"RECH0"`, `"REC0111"`,
#' `"CSALUD01"`) y devuelve un `data.table` con solo las variables pedidas, con nombres en MAYUSCULAS
#' y una columna `YEAR`. Lee del zip del portal sin copiarlo ni escribir en la boveda.
#'
#' **Paso 2 (ejemplos, calculables a mano).** En la boveda de ejemplo ([endes_example_vault()]):
#' `endes_read(2019, "RECH0", c("HHID", "HV001"), vault)` devuelve 8 filas (8 hogares) y las columnas
#' `YEAR`, `HHID`, `HV001`; en 2021 el archivo trae las columnas en minusculas y el resultado es igual
#' de MAYUSCULAS; pedir una variable que no existe da un aviso y no un error.
#'
#' **Paso 3 (pseudocodigo).**
#' 1. Buscar en la tabla de archivos el zip del año y el nombre fisico del archivo.
#' 2. Abrir el zip, ubicar el archivo sin distinguir mayusculas y extraerlo a una carpeta temporal.
#' 3. Leer solo los encabezados y quedarse con las variables pedidas que existan (sin distinguir mayusculas);
#'    avisar por las que falten.
#' 4. Leer esas columnas conservando los codigos de perdido de SPSS como numeros (nada se vuelve `NA` en silencio).
#' 5. Pasar los nombres a MAYUSCULAS, quitar etiquetas, recortar textos, añadir `YEAR` y borrar el temporal.
#'
#' **Pasos 4 y 5.** El codigo paso a paso esta en `inst/pasoapaso/read.R`; esta funcion lo empaqueta y la
#' prueba `test-equivalencia.R` comprueba que dan lo mismo.
#'
#' @param year Año de la ENDES (entero, 2009-2024).
#' @param file Archivo canonico en MAYUSCULAS y sin sufijo de año (`"RECH0"`, `"REC0111"`, `"CSALUD01"`...).
#' @param vars Variables a leer (cualquier mayuscula/minuscula). `NULL` lee todas.
#' @param vault Ruta de la boveda (la carpeta que contiene `endes/raw/`). Por defecto
#'   `getOption("peineiendes.vault")` o la variable de entorno `PE_INEI_VAULT`.
#' @return Un `data.table` con `YEAR` y las variables, en MAYUSCULAS.
#' @export
endes_read <- function(year, file, vars = NULL, vault = .endes_vault()) {
  info <- .read_1_resolve(year, file, vault)
  tmp  <- .read_2_extract(info)
  on.exit(unlink(tmp$dir, recursive = TRUE), add = TRUE)
  keep <- .read_3_select(tmp$path, vars, year, file)
  .read_4_5_finish(tmp$path, keep, year)
}

.endes_vault <- function() {
  v <- getOption("peineiendes.vault", Sys.getenv("PE_INEI_VAULT", ""))
  if (!nzchar(v)) stop("Falta la boveda: pasa `vault =`, o define options(peineiendes.vault = ) o PE_INEI_VAULT.", call. = FALSE)
  v
}

# Paso 3.1
.read_1_resolve <- function(year, file, vault) {
  f <- .endes_table("endes_files.csv")
  ok <- f$year == as.integer(year) & f$file == toupper(file)   # fuera de `[`: ahi `year` y `file` serian columnas
  r <- f[ok]
  if (nrow(r) != 1L) stop("No hay una fila unica para ", file, " ", year, " en la tabla de archivos (", nrow(r), ").", call. = FALSE)
  zip <- file.path(vault, "endes", "raw", r$year, "portal", sprintf("%s-Modulo%s.zip", r$survey_code, r$module_code))
  if (!file.exists(zip)) stop("No existe el zip: ", zip, call. = FALSE)
  list(zip = zip, physical = r$file_physical)
}

# Paso 3.2
.read_2_extract <- function(info) {
  members <- utils::unzip(info$zip, list = TRUE)$Name
  hit <- members[grepl(paste0("(^|/)", info$physical, "$"), members, ignore.case = TRUE, useBytes = TRUE)]
  if (length(hit) != 1L) stop("Esperaba un miembro ", info$physical, " en el zip y hay ", length(hit), ".", call. = FALSE)
  dir <- tempfile("endes_"); dir.create(dir)
  path <- utils::unzip(info$zip, files = hit, exdir = dir, junkpaths = TRUE)
  list(dir = dir, path = path)
}

# Paso 3.3
.read_3_select <- function(path, vars, year, file) {
  nm <- names(haven::read_sav(path, n_max = 0))
  if (is.null(vars)) return(nm)
  keep <- nm[toupper(nm) %in% toupper(vars)]
  miss <- setdiff(toupper(vars), toupper(nm))
  if (length(miss)) warning("En ", file, " ", year, " no existen: ", paste(miss, collapse = ", "), call. = FALSE)
  keep
}

# Pasos 3.4 y 3.5
.read_4_5_finish <- function(path, keep, year) {
  d <- data.table::as.data.table(haven::read_sav(path, user_na = TRUE, col_select = tidyselect::all_of(keep)))
  d <- d[, lapply(.SD, .plain)]
  data.table::setnames(d, toupper(names(d)))
  d[, YEAR := as.integer(year)]
  data.table::setcolorder(d, "YEAR")
  d[]
}


# Quita etiquetas y atributos de SPSS: numerico plano o texto recortado.
.plain <- function(x) {
  z <- if (is.character(x)) trimws(as.character(x)) else as.numeric(unclass(x))
  attributes(z) <- NULL
  z
}
