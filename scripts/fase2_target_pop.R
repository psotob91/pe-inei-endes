# RV2-D10: mujeres de 15 a 49 años al 30 de junio, Perú, desde el Boletín 38 del INEI (inei-2019-boletin38-proyecciones-Lib1665,
# Cuadro Nº 02 «Población total al 30 de junio de cada año, según sexo y grupo de edad»), leídas del texto extraído en la bóveda.
# El cuadro solo trae años quinquenales (1950, 1955, ..., 2070): la serie anual 2009-2024 necesita interpolar (RV2-D16, pendiente).
# [C: supuesto de fecha y edad] target_pop del DHS (§1.13.7) = mujeres 15-49 a mitad de año; la ENDES se levanta todo el año y
# entrevista de 12 a 49 desde 2018 (la base de base_n sigue siendo 15-49).
# Salida: docs/fase2/target_pop_mujeres_15_49_quinquenal.csv (cifras publicadas por el INEI, agregadas, con página).
library(data.table)
vault <- yaml::read_yaml("paths.local.yaml")$vault
txt <- readLines(file.path(vault, "endes", "sources", "_txt", "inei-2019-boletin38-proyecciones-Lib1665.txt"), encoding = "UTF-8")
page <- cumsum(grepl("^=== PAGINA [0-9]+ ===", txt)); pnum <- as.integer(sub("^=== PAGINA ([0-9]+) ===.*", "\\1", txt[grepl("^=== PAGINA", txt)]))
pg <- c(NA, pnum)[page + 1L]
num <- function(s) as.numeric(gsub(" ", "", s))
starts <- grep("POBLACI.N TOTAL AL 30 DE JUNIO DE CADA A.O, SEG.N SEXO Y GRUPO", txt)
out <- rbindlist(lapply(starts, function(i) {
  blk <- i:min(length(txt), i + 90L)
  yl <- txt[blk][grep("^\\s+([0-9]{4}\\s+){2,}[0-9]{4}\\s*$", txt[blk])[1]]
  yrs <- as.integer(regmatches(yl, gregexpr("[0-9]{4}", yl))[[1]])
  m <- blk[grep("^\\s*Mujeres\\s", txt[blk])[1]]
  rows <- txt[m:(m + 20L)]
  g <- c("15-19", "20-24", "25-29", "30-34", "35-39", "40-44", "45-49")
  v <- sapply(g, function(a) { L <- rows[grep(paste0("^\\s*", a, "\\s"), rows)[1]]
    p <- strsplit(trimws(L), "\\s{2,}")[[1]][-1]; num(p) })   # columnas separadas por 2+ espacios; miles por 1
  data.table(year = yrs, mujeres_15_49 = rowSums(matrix(v, nrow = length(yrs))), pagina = pg[i],
             fuente = "inei-2019-boletin38-proyecciones-Lib1665, Cuadro Nº 02")
}))
setorder(out, year)
print(out); stopifnot(!anyNA(out$mujeres_15_49), all(diff(out$year) == 5))
print(out)
fwrite(out, "docs/fase2/target_pop_mujeres_15_49_quinquenal.csv")

# RV2-D16 («Buscar fuente anual INEI», 2026-12-13): serie anual del Boletín Especial Nº 24 (INEI, agosto 2019, «Perú: Estimaciones y
# Proyecciones de la Población Nacional, por Año Calendario y Edad Simple, 1950-2050»; inei-boletin-especial-24-poblacion-anual-edad-simple),
# Cuadro 2 (población por año calendario, sexo y grupo quinquenal de edad). El INEI ya desagrega por año: no interpolamos nosotros.
t24 <- readLines(file.path(vault, "endes", "sources", "_txt", "libro_bol_esp_24_4.txt"), encoding = "UTF-8")
p24 <- cumsum(grepl("^=== PAGINA [0-9]+ ===", t24))
yrline <- grep("^\\s*((19|20)[0-9]{2}\\s+){3,}(19|20)[0-9]{2}\\s*$", t24)
ann <- rbindlist(lapply(grep("^\\s*Mujeres\\s+[0-9]", t24), function(m) {
  yl <- t24[max(yrline[yrline < m])]
  yrs <- as.integer(regmatches(yl, gregexpr("(19|20)[0-9]{2}", yl))[[1]])
  rows <- t24[m:(m + 20L)]
  g <- c("15-19", "20-24", "25-29", "30-34", "35-39", "40-44", "45-49")
  v <- sapply(g, function(a) { L <- rows[grep(paste0("^\\s*", a, "\\s"), rows)[1]]; num(strsplit(trimws(L), "\\s{2,}")[[1]][-1]) })
  if (!is.matrix(v) || nrow(v) != length(yrs)) stop("columnas inesperadas cerca de la línea ", m)
  data.table(year = yrs, mujeres_15_49 = rowSums(v), pagina_pdf = p24[m],
             fuente = "inei-boletin-especial-24-poblacion-anual-edad-simple, Cuadro 2")
}))
setorder(ann, year)
chk <- merge(ann, out[, .(year, b38 = mujeres_15_49)], by = "year")
print(chk[year >= 2005])
stopifnot(all(diff(ann$year) == 1), nrow(chk) > 0, all(abs(chk$mujeres_15_49 - chk$b38) <= 1))  # mismo marco que el Boletín 38
fwrite(ann[year %between% c(2009, 2024)], "docs/fase2/target_pop_mujeres_15_49_anual.csv")
print(ann[year %between% c(2009, 2024)])
