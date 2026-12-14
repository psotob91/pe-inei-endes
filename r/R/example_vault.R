#' Crea una boveda de ejemplo con datos sinteticos
#'
#' Escribe, en una carpeta temporal, una estructura `endes/raw/<año>/portal/<encuesta>-Modulo<modulo>.zip` con
#' archivos `.sav` hechos a mano (F2D-12): llaves, nombres y codigos de la ENDES, valores inventados.
#' Trampas incluidas: un estrato con una sola UPM (2021), nombres en minusculas (RECH0 2021), una mujer no
#' entrevistada y una de 13 años (2018), mas de una mujer por hogar (2019). Los mismos codigos de conglomerado
#' aparecen en años distintos: no son la misma unidad.
#'
#' @param dir Carpeta donde crear la boveda (por defecto una temporal).
#' @param copies Numero de copias de las mujeres y sus hijos (REC0111 y REC21) en conglomerados nuevos (`V001 + 1000 × j`,
#'   `CASEID` con prefijo `9j`). Con `copies = 1` (defecto) la boveda tiene 4 conglomerados en 2019 y el jackknife de las tasas se
#'   detiene (al quitar un conglomerado un grupo de edad queda sin expuestos, RV2-D4). Las copias tienen los mismos pesos, asi que
#'   las tasas no cambian (los ejemplos a mano siguen valiendo) y el jackknife se puede calcular: usa `copies = 3` para ejemplos de tasas.
#' @return La ruta de la boveda (usala como `vault =`).
#' @export
endes_example_vault <- function(dir = tempfile("boveda_ejemplo_"), copies = 1L) {
  src <- system.file("extdata", "synthetic", package = "peineiendes")
  files <- .endes_table("endes_files.csv")
  for (f in list.files(src, pattern = "[.]csv$")) {
    yr <- as.integer(sub("_.*", "", f)); fl <- sub("^[0-9]{4}_(.*)[.]csv$", "\\1", f)
    cc <- intersect(c("HHID", "hhid", "CASEID"), names(data.table::fread(file.path(src, f), nrows = 0L)))
    d <- data.table::fread(file.path(src, f), colClasses = list(character = cc))
    if (copies > 1L && fl %in% c("REC0111", "REC21")) {
      d <- data.table::rbindlist(c(list(d), lapply(seq_len(copies - 1L), function(j) {
        x <- data.table::copy(d); x[, CASEID := paste0(90L + j, substring(CASEID, 3L))]
        if ("V001" %in% names(x)) x[, V001 := V001 + 1000L * j]
        x })))
    }
    if ("V015" %in% names(d)) d$V015 <- haven::labelled(d$V015, c(`entrevista completa` = 1L, `no encontrada` = 4L), label = "Resultado de la entrevista")
    r <- files[files$year == yr & files$file == fl]
    zdir <- file.path(dir, "endes", "raw", yr, "portal"); dir.create(zdir, recursive = TRUE, showWarnings = FALSE)
    tmp <- tempfile("sav_"); dir.create(tmp)
    sav <- file.path(tmp, r$file_physical)
    haven::write_sav(as.data.frame(d), sav)
    zip <- file.path(zdir, sprintf("%s-Modulo%s.zip", r$survey_code, r$module_code))
    zip::zipr(zip, sav, mode = "cherry-pick")
    unlink(tmp, recursive = TRUE)
  }
  dir
}
