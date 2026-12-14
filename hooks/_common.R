# Utilidades comunes de los hooks de bloqueo (plan 2h).
# Contrato: leen el JSON de PreToolUse por stdin y, si hay que frenar, imprimen
# una decisión "deny" o "ask". "ask" es la vía de escape confirmable: Percy aprueba
# en el prompt. Si el hook falla, deja pasar (fail-open) y avisa por stderr, para no
# congelar la sesión; el fallo queda anotado como lección.

leer_entrada <- function() {
  txt <- paste(readLines(file("stdin"), warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  if (!nzchar(txt)) return(NULL)
  jsonlite::fromJSON(txt, simplifyVector = FALSE)
}

decidir <- function(decision, motivo) {
  out <- list(hookSpecificOutput = list(
    hookEventName = "PreToolUse",
    permissionDecision = decision,
    permissionDecisionReason = motivo
  ))
  cat(jsonlite::toJSON(out, auto_unbox = TRUE))
  quit(save = "no", status = 0)
}

texto_herramienta <- function(inp) {
  # Todo el texto que la herramienta va a escribir o ejecutar.
  campos <- c("command", "content", "new_string", "new_source")
  partes <- unlist(lapply(campos, function(k) inp[[k]]))
  if (!is.null(inp$edits)) partes <- c(partes, unlist(lapply(inp$edits, `[[`, "new_string")))
  paste(partes, collapse = "\n")
}

normalizar_ruta <- function(p) tolower(gsub("\\\\", "/", p %||% ""))

`%||%` <- function(a, b) if (is.null(a)) b else a

ejecutar_hook <- function(f) {
  tryCatch(f(leer_entrada()), error = function(e) {
    message("[hook] error, se deja pasar: ", conditionMessage(e))
    quit(save = "no", status = 0)
  })
}
