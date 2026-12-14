# app.R — inventario interactivo LOCAL de bases (F1-8). No se publica: corre en 127.0.0.1 y lee solo manifiestos.
# Genérica: todo lo propio del proyecto vive en adapter_<proyecto>.R (aquí, adapter_endes.R), que devuelve
# raw / docs / derived / roots (ver la cabecera del adaptador). Candidata a pieza común de hrsh-core.
# Uso (desde la raíz del repo):  Rscript -e "shiny::runApp('tools/inventario', launch.browser = TRUE)"
# «Abrir carpeta» y «Abrir archivo» usan shell.exec() en Windows (browseURL en otros sistemas) y solo abren rutas
# dentro de las carpetas que el adaptador declara en roots (bóveda y repo).
suppressPackageStartupMessages({ library(shiny); library(bslib); library(DT); library(data.table) })

app_dir <- normalizePath(getwd(), winslash = "/")
repo <- if (file.exists(file.path(app_dir, "paths.local.yaml"))) app_dir else normalizePath(file.path(app_dir, "..", ".."), winslash = "/")
source(file.path(repo, "tools", "inventario", "adapter_endes.R"), local = TRUE)
INV <- inventory_load(repo)
RAW <- INV$raw; DOCS <- INV$docs; DER <- INV$derived
TAGS <- sort(unique(trimws(unlist(strsplit(RAW$tags, "[;,]")))))
TAGS <- TAGS[nzchar(TAGS)]

inside_roots <- function(p) {
  p <- normalizePath(p, winslash = "/", mustWork = FALSE)
  any(startsWith(tolower(p), tolower(paste0(INV$roots, "/")))) || tolower(p) %in% tolower(INV$roots)
}
open_path <- function(p, folder = TRUE) {
  target <- if (folder) dirname(p) else p
  if (dir.exists(p) && folder) target <- p
  if (!folder && !can_open_file(p)) {   # RV-15: lista blanca de extensiones; lo demás solo abre la carpeta
    showNotification(paste0("Extensión .", tools::file_ext(p), " fuera de la lista (", paste(OPEN_EXT, collapse = ", "), "): se abre solo la carpeta."), type = "warning")
    folder <- TRUE; target <- dirname(p)
  }
  if (!inside_roots(target)) return(showNotification("Ruta fuera de la bóveda y del repo: no se abre.", type = "error"))
  if (!file.exists(target)) return(showNotification(paste("No existe:", target), type = "error"))
  if (.Platform$OS.type == "windows") shell.exec(normalizePath(target, winslash = "\\")) else utils::browseURL(target)
}
fmt_mb <- function(b) sprintf("%.1f MB", as.numeric(b) / 1024^2)
kv <- function(k, v) tags$tr(tags$th(k, style = "width:9em;vertical-align:top"), tags$td(v))

ui <- page_sidebar(
  title = INV$title,
  sidebar = sidebar(width = 290,
    sliderInput("years", "Años", min = min(as.integer(RAW$year)), max = max(as.integer(RAW$year)),
                value = range(as.integer(RAW$year)), step = 1, sep = ""),
    selectizeInput("tags", "Estudio o uso", choices = TAGS, multiple = TRUE, options = list(placeholder = "todos")),
    checkboxGroupInput("channel", "Canal", choices = sort(unique(RAW$channel)), selected = sort(unique(RAW$channel))),
    textInput("q", "Buscar (módulo, archivo, URL)"),
    tags$small(INV$note)),
  layout_columns(col_widths = c(8, 4),
    navset_card_tab(id = "tab",
      nav_panel("Año × módulo", DTOutput("grid"), tags$small("Clic en una celda para ver la base.")),
      nav_panel("Bases crudas", DTOutput("rawtab")),
      nav_panel("Documentos", DTOutput("doctab")),
      nav_panel("Intermedias", uiOutput("tree"))),
    card(card_header("Detalle"), uiOutput("detail"),
         layout_columns(col_widths = c(6, 6),
           actionButton("open_dir", "Abrir carpeta", icon = icon("folder-open")),
           actionButton("open_file", "Abrir archivo", icon = icon("file"))),
         uiOutput("docpick"))))

server <- function(input, output, session) {
  sel <- reactiveVal(NULL)   # list(type = "raw"|"doc"|"derived", id = ...)

  raw_f <- reactive({
    r <- RAW[as.integer(year) >= input$years[1] & as.integer(year) <= input$years[2] & channel %in% input$channel]
    if (length(input$tags)) r <- r[vapply(tags, function(t) any(trimws(strsplit(t, "[;,]")[[1]]) %in% input$tags), TRUE)]
    if (nzchar(input$q)) r <- r[grepl(input$q, paste(group, group_label, file_label, url), ignore.case = TRUE)]
    r
  })
  grid_dt <- reactive({
    r <- raw_f(); if (!nrow(r)) return(data.table(módulo = character()))
    # filas = nombre estable del módulo (el código cambia entre años: 64 → 1629); la celda muestra el código del año
    g <- dcast(r[, .(cod = paste(unique(group), collapse = "+")), by = .(group_key, year)], group_key ~ year,
               value.var = "cod", fill = "")
    setnames(g, "group_key", "módulo"); g
  })
  output$grid <- renderDT(datatable(grid_dt(), selection = list(mode = "single", target = "cell"), rownames = FALSE,
                                    options = list(pageLength = 30, dom = "tip", ordering = FALSE, scrollX = TRUE)))
  observeEvent(input$grid_cells_selected, {
    cs <- input$grid_cells_selected; if (!length(cs)) return()
    g <- grid_dt(); yr <- names(g)[cs[1, 2] + 1]; if (yr == "módulo") return()
    hit <- raw_f()[year == yr & group_key == g[[1]][cs[1, 1]]]
    if (nrow(hit)) sel(list(type = "raw", id = hit$id[1]))
  })
  output$rawtab <- renderDT(datatable(raw_f()[, .(año = year, módulo = group, nombre = group_label, archivos = file_label,
                                                  canal = channel, uso = tags, tamaño = fmt_mb(bytes))],
                                      selection = "single", rownames = FALSE, filter = "top",
                                      options = list(pageLength = 15, scrollX = TRUE)))
  observeEvent(input$rawtab_rows_selected, { i <- input$rawtab_rows_selected; if (length(i)) sel(list(type = "raw", id = raw_f()$id[i])) })
  doc_f <- reactive(DOCS[raw_id %in% raw_f()$id | (is.na(raw_id) & year >= input$years[1] & year <= input$years[2]) |
                           (is.na(raw_id) & !nzchar(year))][!duplicated(doc_id)])
  output$doctab <- renderDT(datatable(doc_f()[, .(año = year, tipo = kind, documento = label, id = doc_id)],
                                      selection = "single", rownames = FALSE, filter = "top", options = list(pageLength = 15)))
  observeEvent(input$doctab_rows_selected, { i <- input$doctab_rows_selected; if (length(i)) sel(list(type = "doc", id = doc_f()$doc_id[i])) })

  # Árbol crudo → intermedio: las crudas del portal alimentan las tablas que declaran raw:portal; cada tabla alimenta a
  # las que la citan en inputs. Plegable, sin apilar todo a la vez.
  output$tree <- renderUI({
    items <- function(d, depth) {
      if (!nrow(d) || depth > 4) return(NULL)
      tags$ul(lapply(seq_len(nrow(d)), function(i) tags$li(
        tags$details(tags$summary(actionLink(paste0("der_", digest_id(d$id[i])), d$id[i]),
                                  tags$small(sprintf(" — %s (%s)", d$description[i], d$level[i]))),
                     tags$small(paste("script:", d$script[i])), kids(d$id[i], depth + 1)))))
    }
    kids <- function(node, depth = 0) items(DER[vapply(strsplit(inputs, ";"), function(v) node %in% trimws(v), TRUE)], depth)
    # Tablas que no salen de una cruda ni de otra intermedia (p. ej. catalog/surveys.yaml, desde hechos curados y
    # sources.yaml): sin esta raíz no aparecían en el árbol (prueba en navegador, cierre de la fase 1, 2026-12-08).
    otras <- DER[!vapply(strsplit(inputs, ";"), function(v) { v <- trimws(v); any(startsWith(v, "raw:")) || any(v %in% DER$id) }, TRUE)]
    tagList(tags$p(sprintf("%d bases crudas (%s) en la bóveda; «raw:portal» son las del portal de microdatos.", nrow(raw_f()), paste(range(raw_f()$year), collapse = "-"))),
            tags$details(open = NA, tags$summary(tags$b("raw:portal")), kids("raw:portal")),
            if (nrow(otras)) tags$details(open = NA, tags$summary(tags$b("documentos y curado (sin cruda)")), items(otras, 0)))
  })
  digest_id <- function(x) gsub("[^A-Za-z0-9]", "_", x)
  lapply(DER$id, function(id) observeEvent(input[[paste0("der_", digest_id(id))]], sel(list(type = "derived", id = id)), ignoreInit = TRUE))

  current_path <- reactive({
    s <- sel(); if (is.null(s)) return(NULL)
    switch(s$type, raw = RAW[id == s$id, path][1], doc = DOCS[doc_id == s$id, path][1], derived = DER[id == s$id, path][1])
  })
  output$detail <- renderUI({
    s <- sel(); if (is.null(s)) return(tags$p("Elige una base, un documento o una tabla intermedia."))
    if (s$type == "raw") {
      r <- RAW[id == s$id][1]; nd <- DOCS[raw_id == s$id]
      tags$table(class = "table table-sm",
        kv("Base", sprintf("%s · módulo %s · %s", r$year, r$group, r$group_label)), kv("Archivos", r$file_label),
        kv("Ruta", tags$code(r$path)), kv("Enlace oficial", tags$a(href = r$url, target = "_blank", r$url)),
        kv("Licencia", r$license), kv("sha256", tags$code(r$sha256)), kv("Tamaño", fmt_mb(r$bytes)),
        kv("Descargado", r$date), kv("Aportó", r$provided_by), kv("Uso", r$tags),
        kv("Documentos", sprintf("%d (diccionario, cuestionario, ficha) — elige abajo", nrow(nd))),
        kv("Cita", tags$small(r$citation)))
    } else if (s$type == "doc") {
      d <- DOCS[doc_id == s$id][1]
      tags$table(class = "table table-sm", kv("Documento", d$label), kv("Tipo", d$kind), kv("Año", d$year),
        kv("Ruta", tags$code(d$path)), kv("sha256", tags$code(d$sha256)),
        kv("Viaja en", paste(DOCS[doc_id == s$id & !is.na(raw_id), raw_id], collapse = "; ")),
        kv("Enlace oficial", if (nzchar(d$url)) tags$a(href = d$url, target = "_blank", d$url) else "—"))
    } else {
      d <- DER[id == s$id][1]
      tags$table(class = "table table-sm", kv("Tabla", d$id), kv("Tipo", d$kind), kv("Nivel", d$level),
        kv("Qué es", d$description), kv("Script", tags$code(d$script)), kv("Entradas", d$inputs), kv("Ruta", tags$code(d$path)))
    }
  })
  output$docpick <- renderUI({
    s <- sel(); if (is.null(s) || s$type != "raw") return(NULL)
    nd <- DOCS[raw_id == s$id]; if (!nrow(nd)) return(NULL)
    tagList(tags$hr(), selectInput("doc_sel", "Documento de esta base", choices = setNames(nd$doc_id, paste(nd$kind, "·", nd$label))),
            actionButton("open_doc", "Abrir documento", icon = icon("file-pdf")))
  })
  observeEvent(input$open_doc, { p <- DOCS[doc_id == input$doc_sel, path][1]; if (length(p)) open_path(p, folder = FALSE) })
  observeEvent(input$open_dir, { p <- current_path(); if (!is.null(p)) open_path(p, folder = TRUE) })
  observeEvent(input$open_file, { p <- current_path(); if (!is.null(p)) open_path(p, folder = FALSE) })
}

shinyApp(ui, server, options = list(host = "127.0.0.1"))
