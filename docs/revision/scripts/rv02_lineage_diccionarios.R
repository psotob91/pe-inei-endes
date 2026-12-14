# rv02_lineage_diccionarios.R — revisión escéptica de la fase 1 (2026-12-08), puntos 1 y 2.
# (a) Filas `verified` de diseño/marco (kind derived|frame): ¿el diccionario citado corresponde al archivo de la fila?
#     El script del lineage cae a cualquier diccionario del año sin «_-_» en el id (2014) cuando no hay uno por archivo.
# (b) ¿La página citada contiene el nombre de la variable? (se busca como palabra en la página del texto extraído)
# (c) Prioritarias `candidate` por «sin diccionario del año» y si hoy hay diccionario registrado (D-5) para ese año que
#     liste la variable (búsqueda del nombre como palabra en todos los diccionarios del año en sources.yaml).
# Solo lee documentos y catalog/. No escribe en catalog/. Salida: tablas por consola y docs/revision/rv02_*.csv
suppressMessages(library(data.table))
vault <- yaml::read_yaml("paths.local.yaml")$vault
txt <- file.path(vault, "endes", "sources", "_txt")
src <- yaml::read_yaml("manifests/sources.yaml")$sources
S <- rbindlist(lapply(src, function(s) data.table(id = s$id, kind = s$kind %||% NA_character_,
  year = as.character(s$year %||% NA), also_in = paste(unlist(s$also_in), collapse = ";"),
  file_in_zip = as.character(s$file_in_zip %||% s$member %||% NA))), fill = TRUE)
S[, has_txt := file.exists(file.path(txt, paste0(id, ".txt")))]
pages <- function(id) {
  x <- readLines(file.path(txt, paste0(id, ".txt")), encoding = "UTF-8", warn = FALSE)
  hp <- grepl("^=== PAGINA [0-9]+ ===", x)
  data.table(pg = as.integer(sub("^=== PAGINA ([0-9]+) ===.*$", "\\1", x[hp]))[pmax(cumsum(hp), 1)], t = x)[!hp]
}
word <- function(v) paste0("(^|[^A-Za-z0-9_$])", v, "([^A-Za-z0-9_$]|$)")
L <- fread("catalog/lineage.csv", colClasses = "character", encoding = "UTF-8")

cat("== (a)+(b) verified de diseño/marco ==\n")
D <- L[state == "verified" & kind %in% c("derived", "frame")]
D[, on_page := mapply(function(id, p, v) any(grepl(word(v), pages(id)[pg == as.integer(p)]$t, ignore.case = TRUE)),
                      source_id, page, variable)]
D[, dict_file_hint := fifelse(grepl("_-_", source_id), toupper(sub("^.*_-_", "", source_id)),
                      fifelse(grepl("Salud", source_id, ignore.case = TRUE), "SALUD",
                      fifelse(grepl("Hogar", source_id, ignore.case = TRUE), "HOGAR", "?")))]
D[, file_matches := (dict_file_hint == file) | (dict_file_hint == "SALUD" & grepl("^CSALUD", file)) |
                    (dict_file_hint == "HOGAR" & grepl("^RECH", file))]
print(D[, .(year, file, variable, source_id, page, on_page, file_matches)])
fwrite(D[, .(year, file, variable, source_id, page, on_page, file_matches)], "docs/revision/rv02_verified_disenio.csv")
cat(sprintf("\nverified diseño/marco: %d; página sin el nombre: %d; diccionario de otro archivo: %d\n",
            nrow(D), sum(!D$on_page), sum(!D$file_matches)))

cat("\n== (c) prioritarias candidate «sin diccionario del año» frente a los diccionarios registrados hoy ==\n")
P <- L[priority == "TRUE" & state == "candidate"]
cat("prioritarias candidate por motivo:\n"); print(P[, .N, by = check][order(-N)])
Q <- P[grepl("sin diccionario", check)]
DIC <- S[has_txt & (grepl("diccionario", kind, ignore.case = TRUE) | grepl("dicc", id, ignore.case = TRUE))]
cat(sprintf("\ndiccionarios con texto registrados: %d; por año (año del id):\n", nrow(DIC)))
print(DIC[, .N, by = year][order(year)])
# índice: nombre de variable (palabra en mayúsculas) -> (id, página), por diccionario
idx <- rbindlist(lapply(DIC$id, function(id) {
  P <- pages(id)
  tok <- regmatches(P$t, gregexpr("[A-Za-z][A-Za-z0-9_$]{1,20}", P$t))
  data.table(id = id, pg = rep(P$pg, lengths(tok)), w = toupper(unlist(tok)))[!duplicated(data.table(id, w))]
}))
idx <- merge(idx, DIC[, .(id, year, also_in)], by = "id")
# un diccionario deduplicado vale para su año y para los años de also_in (ids de otros zips)
yrs_of <- function(y, a) {
  if (!nzchar(a)) return(y)
  parts <- trimws(strsplit(a, ";")[[1]])
  unique(c(y, sub("^.*raw/((19|20)[0-9]{2})/.*$", "\\1", parts[grepl("raw/(19|20)[0-9]{2}/", parts)])))
}
idx_y <- idx[, .(year2 = yrs_of(year[1], also_in[1])), by = .(id, pg, w, year)]
Q[, hit := mapply(function(y, v) { h <- idx_y[year2 == y & w == toupper(v)]
  if (nrow(h)) paste0(h$id[1], ":", h$pg[1]) else "" }, year, variable)]
cat(sprintf("\nprioritarias «sin diccionario del año»: %d; hoy el nombre aparece en un diccionario del año: %d\n",
            nrow(Q), sum(nzchar(Q$hit))))
print(Q[, .(n = .N, con_dicc = sum(nzchar(hit))), by = .(file, variable)][order(file, variable)])
print(Q[, .(n = .N, con_dicc = sum(nzchar(hit))), by = year][order(year)])
fwrite(Q[, .(year, file, variable, check, hit)], "docs/revision/rv02_candidatas_con_diccionario.csv")
