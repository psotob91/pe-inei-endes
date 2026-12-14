# rv05_specs.R — revisión escéptica de la fase 1 (2026-12-08), punto 4: los cinco indicators/*/spec.yaml (E1).
# (a) Para cada spec y año: la página citada contiene una línea que empieza con el número de pregunta del indicador
#     (707, 700, 704, 708, 730). (b) Perdidos de usuario SPSS (na_spss) por año de las variables citadas, para la
#     afirmación «9 = perdido de usuario desde 2015». (c) % de perdido de sistema de QS730 y QS731 (availability).
# Solo lee documentos y catalog/. Salida: consola y docs/revision/rv05_specs_paginas.csv
suppressMessages(library(data.table))
vault <- yaml::read_yaml("paths.local.yaml")$vault
txt <- file.path(vault, "endes", "sources", "_txt")
pages <- function(id) {
  x <- readLines(file.path(txt, paste0(id, ".txt")), encoding = "UTF-8", warn = FALSE)
  hp <- grepl("^=== PAGINA [0-9]+ ===", x)
  data.table(pg = as.integer(sub("^=== PAGINA ([0-9]+) ===.*$", "\\1", x[hp]))[pmax(cumsum(hp), 1)], t = x)[!hp]
}
qn <- c("csmc-tratamiento-depresion-12m" = "707", "csmc-sintomas-depresivos-9items" = "700",
        "csmc-brecha-tratamiento" = "704", "csmc-tratamiento-minsa" = "708", "csmc-tratamiento-alcohol" = "730")
out <- rbindlist(lapply(names(qn), function(id) {
  s <- yaml::read_yaml(file.path("indicators", id, "spec.yaml"))
  rbindlist(lapply(names(s$sources), function(y) {
    sid <- sub(":[0-9]+$", "", s$sources[[y]]); pg <- as.integer(sub("^.*:", "", s$sources[[y]]))
    P <- pages(sid); rx <- paste0("^[[:space:]]{0,3}", qn[[id]], "[[:space:]]{2,}[^[:space:]]")
    real <- P[grepl(rx, t), pg]
    data.table(spec = id, q = qn[[id]], year = y, source = sid, page_spec = pg,
               pages_found = paste(unique(real), collapse = ";"), ok = pg %in% real)
  }))
}))
fwrite(out, "docs/revision/rv05_specs_paginas.csv")
cat(sprintf("(a) páginas de los spec: %d filas, %d sin la pregunta en la página citada\n", nrow(out), sum(!out$ok)))
print(out[ok == FALSE])
source(file.path("scripts", "catalog_lib.R"))
V <- read_table("variables"); A <- read_table("availability")
cat("\n(b) na_spss por año:\n")
print(dcast(V[file == "CSALUD01" & variable %in% c("QS707", "QS700A", "QS704A", "QS730"), .(year, variable, na_spss)],
            year ~ variable, value.var = "na_spss"))
cat("\n(c) perdido de sistema de QS730 y QS731:\n")
print(dcast(A[file == "CSALUD01" & variable %in% c("QS730", "QS731"), .(year, variable, pct_sysmiss)],
            year ~ variable, value.var = "pct_sysmiss"))
