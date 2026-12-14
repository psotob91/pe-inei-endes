# Hook de bloqueo 1 (P5 Datos): la bóveda es inmutable.
# - Write/Edit dentro de pe-inei-vault/endes/raw/  -> deny (solo scripts/fetch.R escribe ahí,
#   y nunca sobrescribe).
# - Write/Edit en el resto de la bóveda             -> ask.
# - Bash/PowerShell que nombra la bóveda y borra, mueve o sobrescribe -> ask.
args <- commandArgs(trailingOnly = FALSE)
here <- dirname(normalizePath(sub("^--file=", "", args[grep("^--file=", args)])))
source(file.path(here, "_common.R"))

ejecutar_hook(function(x) {
  if (is.null(x)) return(invisible())
  tool <- x$tool_name %||% ""
  inp <- x$tool_input %||% list()

  if (tool %in% c("Write", "Edit", "MultiEdit", "NotebookEdit")) {
    p <- normalizar_ruta(inp$file_path %||% inp$notebook_path)
    if (grepl("pe-inei-vault/endes/raw/", p, fixed = TRUE))
      decidir("deny", "Bóveda inmutable: endes/raw/ solo lo escribe scripts/fetch.R (sin sobrescribir).")
    if (grepl("pe-inei-vault/", p, fixed = TRUE))
      decidir("ask", "Escritura en la bóveda fuera de raw/. ¿La autorizas?")
  }

  if (tool %in% c("Bash", "PowerShell")) {
    cmd <- tolower(inp$command %||% "")
    if (grepl("pe-inei-vault", cmd, fixed = TRUE)) {
      destructivo <- "(\\brm\\b|\\bmv\\b|\\brmdir\\b|\\bdel\\b|remove-item|move-item|rename-item|set-content|out-file|clear-content|sed\\s+-i|\\bunlink\\(|file\\.remove|file\\.rename|\\btruncate\\b|>\\s*[^&])"
      if (grepl(destructivo, cmd, perl = TRUE))
        decidir("ask", "El comando borra, mueve o sobrescribe algo en la bóveda (inmutable). ¿Lo autorizas?")
    }
  }
  invisible()
})
