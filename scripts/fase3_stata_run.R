# fase3_stata_run.R — lanza un .do de stata/ en modo batch (fase 3, S2). No lee microdatos: solo llama a Stata.
# Uso: Rscript scripts/fase3_stata_run.R stata/<archivo>.do
# - Stata batch: StataSE-64.exe /e do <archivo> <args> [V: Stata GSW, B.5 Stata batch mode, p152].
# - Se lanza desde R y no desde Git Bash: MSYS convierte «/e» en «E:/» y Stata abre en modo interactivo (S2, 2026-12-13).
# - El .log queda en <bóveda>/endes/work/stata_s2/logs (puede traer conteos; no va a git). Stata nombra el log con el
#   texto de los argumentos que siguen al .do («<carpeta del repo> <archivo>.log», derived en S2). Se pasa el nombre del
#   .do como argumento extra (los .do lo ignoran) para que dos corridas simultáneas no compartan log, y al final se
#   renombra a <archivo>.log.
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) >= 1)
repo <- normalizePath(".", winslash = "/")
do_file <- normalizePath(args[1], winslash = "/", mustWork = TRUE)
yaml_lines <- readLines(file.path(repo, "paths.local.yaml"), warn = FALSE)
vault <- gsub('"', "", trimws(sub("^vault:", "", grep("^vault:", yaml_lines, value = TRUE)[1])))
logs <- file.path(vault, "endes", "work", "stata_s2", "logs")
dir.create(logs, recursive = TRUE, showWarnings = FALSE)
stata <- "C:/Program Files/StataNow19/StataSE-64.exe"
old <- setwd(logs)
t0 <- Sys.time()
stem <- sub("\\.do$", "", basename(do_file))
st <- system2(stata, c("/e", "do", shQuote(do_file, type = "cmd"), shQuote(repo, type = "cmd"), stem), wait = TRUE)
setwd(old)
src <- file.path(logs, paste0(basename(repo), " ", stem, ".log"))
dst <- file.path(logs, paste0(stem, ".log"))
if (file.exists(src)) file.rename(src, dst)
lg <- if (file.exists(dst)) readLines(dst, warn = FALSE) else character()
err <- grep("^r\\([0-9]+\\);", lg)
cat(sprintf("Stata: estado %s, %.0f s, log %s\n", st, as.numeric(difftime(Sys.time(), t0, units = "secs")), dst))
if (length(err)) {
  cat("ERROR en el log:\n"); cat(lg[max(1, err[1] - 25):err[1]], sep = "\n"); quit(status = 1)
}
cat(tail(lg, 15), sep = "\n")
