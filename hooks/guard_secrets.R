# Hook de bloqueo 2 (P10 Seguridad): secretos fuera del repo.
# - Contenido con forma de clave, token o llave privada -> deny.
# - Escribir .env, .Renviron, credenciales o paths.local.yaml -> ask (son locales; no van a git).
args <- commandArgs(trailingOnly = FALSE)
here <- dirname(normalizePath(sub("^--file=", "", args[grep("^--file=", args)])))
source(file.path(here, "_common.R"))

patrones <- c(
  aws        = "AKIA[0-9A-Z]{16}",
  anthropic  = "sk-ant-[A-Za-z0-9_-]{20,}",
  openai     = "\\bsk-[A-Za-z0-9]{32,}",
  github     = "\\b(ghp|gho|ghs|github_pat)_[A-Za-z0-9_]{20,}",
  google     = "AIza[0-9A-Za-z_-]{35}",
  llave      = "-----BEGIN [A-Z ]*PRIVATE KEY-----",
  asignacion = "(?i)\\b(password|passwd|secret|api[_-]?key|token)\\s*[:=]\\s*['\"][^'\"\\s]{8,}['\"]"
)

ejecutar_hook(function(x) {
  if (is.null(x)) return(invisible())
  tool <- x$tool_name %||% ""
  if (!tool %in% c("Write", "Edit", "MultiEdit", "NotebookEdit")) return(invisible())
  inp <- x$tool_input %||% list()
  txt <- texto_herramienta(inp)
  hit <- names(patrones)[vapply(patrones, grepl, logical(1), x = txt, perl = TRUE)]
  if (length(hit))
    decidir("deny", paste0("Posible secreto en el contenido (", paste(hit, collapse = ", "),
                           "). Los secretos van en variables de entorno, nunca en archivos del repo."))
  p <- normalizar_ruta(inp$file_path)
  if (grepl("(^|/)(\\.env[^/]*|\\.renviron|credentials[^/]*|paths\\.local\\.yaml)$", p, perl = TRUE))
    decidir("ask", "Archivo local de configuración o credenciales. Confirma que no se versiona.")
  invisible()
})
