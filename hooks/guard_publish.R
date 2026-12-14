# Hook de bloqueo 3 (publicación): nada no redistribuible entra a git.
# Ante "git commit" o "git push" revisa los archivos en juego y niega si hay:
# microdatos o binarios de terceros por extensión, archivos > 5 MB, rutas de la bóveda,
# o archivos marcados redistributable: false en manifests/sources.yaml (cuando exista).
args <- commandArgs(trailingOnly = FALSE)
here <- dirname(normalizePath(sub("^--file=", "", args[grep("^--file=", args)])))
source(file.path(here, "_common.R"))
repo <- dirname(here)

ext_prohibidas <- "\\.(dta|sav|por|sas7bdat|xpt|dbf|zip|rar|7z|gz|pdf|xls|xlsx|doc|docx|rds|rdata|feather|sqlite|db)$"

archivos_en_juego <- function(cmd) {
  g <- function(...) suppressWarnings(system2("git", c("-C", shQuote(repo), ...), stdout = TRUE, stderr = FALSE))
  if (grepl("git\\s+push", cmd)) {
    up <- g("rev-parse", "--abbrev-ref", "@{u}")
    if (length(up) && nzchar(up[1])) return(g("diff", "--name-only", paste0(up[1], "..HEAD")))
    return(g("ls-tree", "-r", "--name-only", "HEAD"))
  }
  staged <- g("diff", "--cached", "--name-only")
  # "commit -a" incluye además los modificados sin preparar
  if (grepl("commit\\s+(.*\\s)?-[a-z]*a", cmd)) staged <- c(staged, g("diff", "--name-only"))
  unique(staged)
}

ejecutar_hook(function(x) {
  if (is.null(x)) return(invisible())
  if (!(x$tool_name %||% "") %in% c("Bash", "PowerShell")) return(invisible())
  cmd <- tolower(x$tool_input$command %||% "")
  if (!grepl("git\\s+(-c\\s+\\S+\\s+)*(commit|push)", cmd, perl = TRUE)) return(invisible())
  if (grepl("--no-verify", cmd, fixed = TRUE))
    decidir("deny", "No se usa --no-verify en este repo.")

  f <- archivos_en_juego(cmd)
  if (!length(f)) return(invisible())
  malos <- f[grepl(ext_prohibidas, tolower(f), perl = TRUE) | grepl("pe-inei-vault", f, fixed = TRUE)]
  tam <- file.size(file.path(repo, f))
  # F3A-3 (Percy, 2026-12-13): solo estas dos rutas exactas del catálogo (metadatos generados por script) pueden
  # pesar hasta 20 MB; todo lo demás sigue con 5 MB. catalog_check (R4b) prueba que no lleven celdas pequeñas.
  limite <- ifelse(f %in% c("catalog/lineage.csv", "catalog/levels.csv"), 20e6, 5e6)
  grandes <- f[!is.na(tam) & tam > limite]
  nored <- character()
  sy <- file.path(repo, "manifests", "sources.yaml")
  if (file.exists(sy)) {
    s <- yaml::read_yaml(sy)
    ent <- if (!is.null(s$sources)) s$sources else s
    # no redistribuible = redistributable FALSE (YAML "no"/"false"); se bloquea la ruta del repo (si existe)
    # y cualquier copia del archivo de la bóveda por su nombre (sha256 no se calcula aquí)
    nr <- unlist(lapply(ent, function(e) if (isFALSE(e$redistributable))
      c(e$repo_path, if (!is.null(e$vault_path)) basename(e$vault_path))))
    nored <- f[f %in% nr | basename(f) %in% nr]
  }
  todo <- unique(c(malos, grandes, nored))
  if (length(todo))
    decidir("deny", paste0("Publicación bloqueada: archivos no redistribuibles o de datos: ",
                           paste(head(todo, 10), collapse = ", "),
                           ". Sácalos del índice (git restore --staged) o revisa LEGAL.md."))
  invisible()
})
