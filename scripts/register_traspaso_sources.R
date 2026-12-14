# register_traspaso_sources.R — respaldo de originales del traspaso desde pe-bd-demography (lote lateral DHS,
# 2026-12-13; docs/decisions/lote-dhs-traspaso_decisiones.md). Copia a <bóveda>/endes/sources/traspaso-pe-bd-demography/
# los 5 documentos del traspaso y los digest de pe-bd-demography que cita la ficha
# knowledge/facts/fecundidad-mortalidad-ninez-dhs.md, comprueba sha256 origen = copia y los AÑADE a
# manifests/sources.yaml (sin reescribir lo que hay; dedup por id y por sha256). Nunca sobrescribe una copia.
# Son obra de otro repo privado de Percy (solo agregados, sin microdatos): redistributable: no.
# Uso: Rscript scripts/register_traspaso_sources.R   (después: Rscript scripts/pdf_to_text.R no aplica: no son PDF)
repo  <- normalizePath(".")
vault <- yaml::read_yaml(file.path(repo, "paths.local.yaml"))$vault
tr <- "C:/pe-bd-demography-ws/traspaso-endes-dhs"
dg <- "C:/pe-bd-demography-ws/pe-bd-demography/digest"
commit <- tryCatch(system2("git", c("-C", dirname(dg), "rev-parse", "--short", "HEAD"), stdout = TRUE),
                   error = function(e) NA_character_)
F <- data.frame(stringsAsFactors = FALSE,
  file = c(file.path(tr, c("ENCARGO-para-la-sesion.md", "ENDES-paquete-para-pe-inei-endes.md",
                           "ENDES-extracto-guia-dhs.md", "ENDES-extracto-manual-muestreo-dhs.md",
                           "ENDES-extracto-codigo-dhs.md")),
           file.path(dg, c("ENDES-replica_resumen.md", "ENDES-replica_mortalidad_ninez.json",
                           "ENDES-replica_fecundidad_edad.json", "ENDES-replica_dhs_microdatos.json",
                           "ENDES-replica_variantes.json", "ENDES-diag_tgf_departamento.json"))),
  kind = c("encargo", "paquete-traspaso", rep("extracto-subagente", 3), rep("digest-derived-externo", 6)))
dd <- file.path(vault, "endes", "sources", "traspaso-pe-bd-demography")
dir.create(dd, recursive = TRUE, showWarnings = FALSE)
sy <- file.path(repo, "manifests", "sources.yaml"); s <- yaml::read_yaml(sy)
have_id  <- vapply(s$sources, `[[`, "", "id")
have_sha <- vapply(s$sources, function(x) if (is.null(x$sha256)) "" else x$sha256, "")
new <- list()
for (i in seq_len(nrow(F))) {
  f <- F$file[i]; dest <- file.path(dd, basename(f))
  sh <- digest::digest(file = f, algo = "sha256")
  if (!file.exists(dest)) file.copy(f, dest, copy.date = TRUE)
  if (digest::digest(file = dest, algo = "sha256") != sh) stop("sha256 distinto entre origen y copia: ", basename(f))
  id <- paste0("traspaso-pbd-", tolower(sub("\\.[a-z]+$", "", basename(f))))
  if (id %in% have_id || sh %in% have_sha) { cat("ya registrado", id, "\n"); next }
  from_digest <- startsWith(f, dg)
  new[[length(new) + 1]] <- list(id = id, publisher = "pe-bd-demography (repo privado de Percy)", kind = F$kind[i],
    year = "2026", vault_path = file.path("endes", "sources", "traspaso-pe-bd-demography", basename(f)),
    bytes = file.size(dest), sha256 = sh,
    origin = if (from_digest) paste0("copia local de digest/ en pe-bd-demography@", commit) else
      "copia local de C:/pe-bd-demography-ws/traspaso-endes-dhs (traspaso 2026-11-12)",
    origin_url = "[C: URL no registrada] (archivo local, repo privado sin remoto público)",
    license = "obra propia de Percy en otro repo; contiene citas cortas de manuales DHS",
    redistributable = FALSE, link_shareable = FALSE, file_shareable = FALSE,
    extracted = format(Sys.Date()), provided_by = "psotob91 (traspaso desde pe-bd-demography)")
  cat("ok", id, file.size(dest), "bytes\n")
}
if (length(new)) cat(yaml::as.yaml(new), file = sy, append = TRUE)  # en Windows el modo texto escribe CRLF, como el resto
