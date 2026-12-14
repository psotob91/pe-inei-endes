# Prueba del hook guard_publish (F3A-3): umbral de 5 MB en general y de 20 MB solo para
# catalog/lineage.csv y catalog/levels.csv. Monta un repo git temporal con una copia de hooks/,
# prepara archivos de distinto tamaño y simula la entrada PreToolUse de "git commit".
# Uso: Rscript scripts/test_guard_publish.R   (sale con estado 1 si un caso falla)
args <- commandArgs(trailingOnly = FALSE)
script <- normalizePath(sub("^--file=", "", args[grep("^--file=", args)]))
repo_real <- dirname(dirname(script))

tmp <- tempfile("guardpub_")
dir.create(file.path(tmp, "hooks"), recursive = TRUE)
invisible(file.copy(list.files(file.path(repo_real, "hooks"), full.names = TRUE), file.path(tmp, "hooks")))
dir.create(file.path(tmp, "catalog"))
dir.create(file.path(tmp, "docs"))
g <- function(...) system2("git", c("-C", shQuote(tmp), ...), stdout = FALSE, stderr = FALSE)
g("init", "-q")

escribir <- function(ruta, mb) {
  con <- file(file.path(tmp, ruta), "wb")
  writeBin(raw(mb * 1e6), con)
  close(con)
}

correr <- function() {
  inp <- tempfile(fileext = ".json")
  writeLines('{"tool_name":"Bash","tool_input":{"command":"git commit -m prueba"}}', inp)
  out <- system2("Rscript", c(shQuote(file.path(tmp, "hooks", "guard_publish.R"))), stdin = inp,
                 stdout = TRUE, stderr = FALSE)
  if (any(grepl('"deny"', out))) "deny" else "pass"
}

casos <- list(
  list(ruta = "docs/grande.csv", mb = 6, espera = "deny"),
  list(ruta = "catalog/otro.csv", mb = 6, espera = "deny"),
  list(ruta = "catalog/lineage.csv", mb = 6, espera = "pass"),
  list(ruta = "catalog/levels.csv", mb = 6, espera = "pass"),
  list(ruta = "catalog/lineage.csv", mb = 21, espera = "deny"),
  list(ruta = "docs/chico.csv", mb = 1, espera = "pass")
)

fallas <- 0L
for (k in casos) {
  g("rm", "-q", "--cached", "-r", "--ignore-unmatch", ".")
  escribir(k$ruta, k$mb)
  g("add", k$ruta)
  r <- correr()
  ok <- identical(r, k$espera)
  if (!ok) fallas <- fallas + 1L
  cat(sprintf("%-5s %-22s %3d MB  espera %-4s obtiene %s\n", if (ok) "OK" else "FALLA", k$ruta, k$mb, k$espera, r))
  unlink(file.path(tmp, k$ruta))
}
unlink(tmp, recursive = TRUE)
if (fallas) quit(save = "no", status = 1)
cat("guard_publish: todos los casos OK\n")
