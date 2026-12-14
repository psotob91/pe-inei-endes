# fetch_rv2_d16_sources.R — dos publicaciones del INEI con poblacion por año calendario y edad (RV2-D16), a la boveda y a manifests/sources.yaml
# ANTES de extraer texto (regla de respaldo de originales). Autorizados por Percy en el chat el 2026-12-13 (botones):
#   - RV2-D16 «Buscar fuente anual INEI»; descarga de ambos PDF: «Ambos (Recomendada)».
# Nunca sobrescribe; agrega al final de sources.yaml sin reescribirlo; los PDF no van a git.
# Uso: Rscript scripts/fetch_rv2_d16_sources.R
repo <- normalizePath("."); vault <- yaml::read_yaml(file.path(repo, "paths.local.yaml"))$vault
M <- data.frame(stringsAsFactors = FALSE,
  id = c("inei-boletin-especial-24-poblacion-anual-edad-simple", "inei-2020-boletin-especial-25-departamental-Lib1722"),
  publisher = c("INEI", "INEI"), kind = c("proyecciones-poblacion", "proyecciones-poblacion"), year = c("[C: no leído aún]", "2020"),
  dir = c("inei/proyecciones", "inei/proyecciones"), file = c("libro_bol_esp_24_4.pdf", "Lib1722_boletin_especial25_libro.pdf"),
  url = c("https://www.inei.gob.pe/media/principales_indicadores/libro_bol_esp_24_4.pdf",
          "https://www.inei.gob.pe/media/MenuRecursivo/publicaciones_digitales/Est/Lib1722/libro.pdf"),
  license = c("sin verificar (publicacion del INEI; LEGAL.md)", "sin verificar (publicacion del INEI; LEGAL.md)"),
  decision = c("RV2-D16", "RV2-D16"))
options(HTTPUserAgent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/124 Safari/537.36", timeout = 600)
sy <- file.path(repo, "manifests", "sources.yaml"); have <- vapply(yaml::read_yaml(sy)$sources, `[[`, "", "id"); new <- list()
for (i in seq_len(nrow(M))) {
  dd <- file.path(vault, "endes", "sources", M$dir[i]); dir.create(dd, recursive = TRUE, showWarnings = FALSE)
  dest <- file.path(dd, M$file[i])
  if (!file.exists(dest)) {
    r <- tryCatch(utils::download.file(M$url[i], dest, mode = "wb", quiet = TRUE), error = function(e) e)
    if (inherits(r, "error") || !file.exists(dest) || file.size(dest) < 5000) { cat("FALLO", M$id[i], "\n"); unlink(dest); next }
  }
  if (M$id[i] %in% have) next
  new[[length(new) + 1]] <- list(id = M$id[i], publisher = M$publisher[i], kind = M$kind[i], year = M$year[i],
    vault_path = file.path("endes", "sources", M$dir[i], M$file[i]), bytes = file.size(dest),
    sha256 = digest::digest(file = dest, algo = "sha256"), origin = "descarga directa del sitio oficial",
    origin_url = M$url[i], license = M$license[i], redistributable = FALSE, link_shareable = TRUE, file_shareable = FALSE,
    extracted = format(Sys.Date()), provided_by = paste0("descarga del agente autorizada por psotob91 en el chat (", M$decision[i], ")"))
  cat("ok", M$id[i], file.size(dest), "bytes", new[[length(new)]]$sha256, "\n")
}
if (length(new)) cat(yaml::as.yaml(new), file = sy, append = TRUE)
