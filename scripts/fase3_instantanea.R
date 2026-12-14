# Instantánea pública desde la etiqueta v0.3.0 (F3A-13, PUB-1 y PUB-3; fase 3, S6).
# Construye en una carpeta NUEVA fuera del repo un repositorio git con un solo commit raíz: el árbol de la etiqueta menos
# las rutas de config/instantanea_excluir.txt. No crea repos en GitHub ni empuja: eso se hace aparte, con la puerta
# fase3-publicacion aprobada por Percy en el chat.
# Uso: Rscript scripts/fase3_instantanea.R <carpeta_destino> [etiqueta=v0.3.0]
suppressPackageStartupMessages(library(data.table))
args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 1) stop("Uso: Rscript scripts/fase3_instantanea.R <carpeta_destino> [etiqueta]")
dest <- normalizePath(args[1], winslash = "/", mustWork = FALSE)
tag <- if (length(args) >= 2) args[2] else "v0.3.0"
repo <- normalizePath(".", winslash = "/")
git <- function(..., dir = repo) {
  out <- system2("git", c("-C", shQuote(dir), ...), stdout = TRUE, stderr = TRUE)
  st <- attr(out, "status")
  if (!is.null(st) && st != 0) stop("git ", paste(c(...), collapse = " "), " falló:\n", paste(out, collapse = "\n"))
  invisible(out)
}
if (!length(git("tag", "--list", tag))) stop("No existe la etiqueta ", tag)
if (dir.exists(dest) && length(list.files(dest, all.files = TRUE, no.. = TRUE))) stop("La carpeta destino no está vacía: ", dest)
if (dest == repo || startsWith(dest, paste0(repo, "/"))) stop("La carpeta destino debe estar fuera del repo")
dir.create(dest, recursive = TRUE, showWarnings = FALSE)

# 1) Árbol de la etiqueta (solo archivos versionados).
files <- git("ls-tree", "-r", "--name-only", tag)
excl <- trimws(readLines(file.path(repo, "config", "instantanea_excluir.txt"), encoding = "UTF-8"))
excl <- excl[nzchar(excl) & !startsWith(excl, "#")]
drop <- Reduce(`|`, lapply(excl, function(e) if (endsWith(e, "/")) startsWith(files, e) else files == e), FALSE)
keep <- files[!drop]
cat(sprintf("Etiqueta %s: %d archivos; excluidos %d (%s)\n", tag, length(files), sum(drop), paste(excl, collapse = ", ")))

# 2) Copiar el contenido exacto de la etiqueta (git show, no el árbol de trabajo).
for (f in keep) {
  out <- file.path(dest, f)
  dir.create(dirname(out), recursive = TRUE, showWarnings = FALSE)
  rc <- system2("git", c("-C", shQuote(repo), "cat-file", "blob", shQuote(paste0(tag, ":", f))), stdout = out)
  if (rc != 0) stop("No se pudo copiar ", f)
}

# 3) Repo nuevo con un solo commit raíz y la misma etiqueta.
git("init", "-q", "-b", "main", dir = dest)
git("config", "core.autocrlf", "false", dir = dest)
git("add", "-A", dir = dest)
src <- git("rev-parse", paste0(tag, "^{commit}"))
msg <- sprintf(paste0("pe-inei-endes %s: primera versión pública\n\n",
  "Instantánea del árbol de %s del repositorio privado de desarrollo (archivo con la historia completa; commit %s).\n",
  "Los SHA citados en docs/decisions, ESTADO.md y CHANGELOG.md apuntan a ese archivo. Excluido: %s (PUB-3)."),
  tag, tag, substr(src, 1, 12), paste(excl, collapse = ", "))
git("commit", "-q", "-m", shQuote(msg), dir = dest)
git("tag", "-a", tag, "-m", shQuote(paste("pe-inei-endes", tag)), dir = dest)

# 4) Comprobaciones: mismo contenido que la etiqueta salvo lo excluido.
n_new <- length(git("ls-files", dir = dest))
stopifnot(n_new == length(keep))
stopifnot(length(git("rev-list", "--count", "HEAD", dir = dest)) == 1, git("rev-list", "--count", "HEAD", dir = dest) == "1")
tree <- function(ref, dir) {
  x <- git("ls-tree", "-r", ref, dir = dir)
  data.table(blob = sub("^\\S+ \\S+ (\\S+)\t.*$", "\\1", x), path = sub("^[^\t]*\t", "", x))
}
cmp <- merge(tree(tag, repo)[path %in% keep], tree("HEAD", dest), by = "path", all = TRUE, suffixes = c("_tag", "_new"))
bad <- cmp[is.na(blob_tag) | is.na(blob_new) | blob_tag != blob_new, path]
if (length(bad)) stop("Blobs distintos de la etiqueta: ", paste(head(bad), collapse = ", "))
cat(sprintf("OK: %s tiene 1 commit raíz, %d archivos con blobs idénticos a %s (commit de origen %s)\n",
            dest, n_new, tag, substr(src, 1, 12)))
