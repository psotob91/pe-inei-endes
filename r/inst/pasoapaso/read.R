# Paso a paso de endes_read(), con el pseudocodigo como comentario (pasos 3 y 4 del plan 2g).
# Usa solo funciones basicas, haven y data.table; no usa el paquete. `year`, `file`, `vars` y `vault` ya existen.
# Lo usan test-equivalencia.R y la pagina learn/read.qmd.
library(data.table)
files <- fread(system.file("extdata", "endes_files.csv", package = "peineiendes"))

# 1. Buscar en la tabla de archivos el zip del año y el nombre fisico del archivo.
coincide <- files$year == year & files$file == toupper(file)   # fuera de `[`: dentro, `year` y `file` serian columnas
fila <- files[coincide]
zip  <- file.path(vault, "endes", "raw", year, "portal", sprintf("%s-Modulo%s.zip", fila$survey_code, fila$module_code))

# 2. Abrir el zip, ubicar el archivo sin distinguir mayusculas y extraerlo a una carpeta temporal.
miembros <- unzip(zip, list = TRUE)$Name
miembro  <- miembros[grepl(paste0("(^|/)", fila$file_physical, "$"), miembros, ignore.case = TRUE)]
carpeta  <- tempfile("pasoapaso_"); dir.create(carpeta)
ruta     <- unzip(zip, files = miembro, exdir = carpeta, junkpaths = TRUE)

# 3. Leer solo los encabezados y quedarse con las variables pedidas que existan.
nombres <- names(haven::read_sav(ruta, n_max = 0))
quedan  <- nombres[toupper(nombres) %in% toupper(vars)]

# 4. Leer esas columnas conservando los codigos de perdido de SPSS como numeros.
crudo <- as.data.table(haven::read_sav(ruta, user_na = TRUE, col_select = tidyselect::all_of(quedan)))

# 5. Pasar los nombres a MAYUSCULAS, quitar etiquetas, recortar textos, añadir YEAR y borrar el temporal.
plano <- function(x) { z <- if (is.character(x)) trimws(x) else as.numeric(unclass(x)); attributes(z) <- NULL; z }
resultado <- crudo[, lapply(.SD, plano)]
setnames(resultado, toupper(names(resultado)))
resultado[, YEAR := as.integer(year)]
setcolorder(resultado, "YEAR")
unlink(carpeta, recursive = TRUE)
resultado
