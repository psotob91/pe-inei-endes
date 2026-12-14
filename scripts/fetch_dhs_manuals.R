# fetch_dhs_manuals.R — espejo INTERNO de manuales públicos de The DHS Program (no datos) en
# <bóveda>/endes/sources/dhs/, registrados en manifests/sources.yaml (link_shareable: yes, file_shareable: no).
# Autorizado por Percy el 2026-11-11 ("Conjunto base", ~17 MB) y el 2026-12-13 (guía 2012 y manual DHS-III, LD-1 en
# docs/decisions/lote-dhs-traspaso_decisiones.md). Nunca sobrescribe; los PDF no van a git.
# Uso: Rscript scripts/fetch_dhs_manuals.R
repo  <- normalizePath("."); vault <- yaml::read_yaml(file.path(repo, "paths.local.yaml"))$vault
B <- "https://dhsprogram.com/pubs/pdf/"
M <- data.frame(stringsAsFactors = FALSE,
  id  = c("dhs-DHSQ6-model-questionnaire-phase6", "dhs-DHSG4-recode6-manual", "dhs-DHSG4-recode6-map",
          "dhs-DHSG4-recode7-manual", "dhs-DHSG4-recode7-map", "dhs-DHSG1-guide-statistics-dhs7-2020",
          "dhs-DHSM4-sampling-manual-dhs6", "dhs-DHSM1-interviewer-manual-dhs6",
          "dhs-DHSG1-guide-statistics-dhs6-2012", "dhs-AISM5-sampling-manual-dhs3-1996"),
  kind = c("cuestionario-modelo", "manual-recode", "mapa-recode", "manual-recode", "mapa-recode", "guia-estadisticas",
           "manual-muestreo", "manual-entrevistador", "guia-estadisticas", "manual-muestreo"),
  path = c("DHSQ6/DHS6_Questionnaires_5Nov2012_DHSQ6.pdf", "DHSG4/Recode6_DHS_22March2013_DHSG4.pdf",
           "DHSG4/Recode6_Map_22March2013_DHSG4.pdf", "DHSG4/Recode7_DHS_10Sep2018_DHSG4.pdf",
           "DHSG4/Recode7_Map_31Aug2018_DHSG4.pdf", "DHSG1/Guide_to_DHS_Statistics_DHS-7_v2.pdf",
           "DHSM4/DHS6_Sampling_Manual_Sept2012_DHSM4.pdf", "DHSM1/DHS6_Interviewer_Manual_19Oct2012_DHSM1.pdf",
           "DHSG1/Guide_to_DHS_Statistics_29Oct2012_DHSG1.pdf", "AISM5/DHS_III_Sampling_Manual.pdf"))
dd <- file.path(vault, "endes", "sources", "dhs"); dir.create(dd, recursive = TRUE, showWarnings = FALSE)
ua <- "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/124 Safari/537.36"
options(HTTPUserAgent = ua, timeout = 600)
sy <- file.path(repo, "manifests", "sources.yaml"); s <- yaml::read_yaml(sy)
have <- vapply(s$sources, `[[`, "", "id"); new <- list()
for (i in seq_len(nrow(M))) {
  dest <- file.path(dd, basename(M$path[i]))
  if (!file.exists(dest)) {
    r <- tryCatch(utils::download.file(paste0(B, M$path[i]), dest, mode = "wb", quiet = TRUE), error = function(e) e)
    if (inherits(r, "error") || !file.exists(dest) || file.size(dest) < 5000) { cat("FALLO", M$id[i], "\n"); unlink(dest); next }
  }
  if (M$id[i] %in% have) next
  new[[length(new) + 1]] <- list(id = M$id[i], publisher = "The DHS Program (ICF)", kind = M$kind[i],
    year = NA, vault_path = file.path("endes", "sources", "dhs", basename(dest)), bytes = file.size(dest),
    sha256 = digest::digest(file = dest, algo = "sha256"), origin = "descarga directa dhsprogram.com",
    origin_url = paste0(B, M$path[i]), license = "sin verificar (derechos ICF; LEGAL.md)", redistributable = FALSE,
    link_shareable = TRUE, file_shareable = FALSE, extracted = format(Sys.Date()),
    provided_by = "descarga del agente a pedido de psotob91")
  cat("ok", M$id[i], round(file.size(dest) / 1e6, 2), "MB\n")
}
# Agrega al final sin reescribir el archivo (write_yaml de todo el manifiesto cambia listas de un elemento a escalar).
if (length(new)) cat(yaml::as.yaml(new), file = sy, append = TRUE)  # en Windows el modo texto escribe CRLF, como el resto
