# Inventario local de bases (F1-8)

App Shiny **local** (127.0.0.1, no se publica) para revisar las bases descargadas y las tablas intermedias. Lee solo
los manifiestos (`manifests/data.csv`, `manifests/sources.yaml`, `manifests/derived.csv`), `config/fetch_plan.csv`,
`config/portal_modules.csv` y `catalog/modules.csv`. Nunca abre microdatos.

Para correrla, desde PowerShell:

    cd "C:\unofficial-pe-inei-catalog\pe-inei-endes"
    Rscript -e "shiny::runApp('tools/inventario', launch.browser = TRUE)"

Qué muestra:
- **Año × módulo**: las filas son el nombre estable del módulo y la celda muestra el código del portal de ese año (el
  código cambia en 2020: 64 → 1629). Clic en una celda para ver su detalle.
- **Detalle**: ruta en la bóveda, enlace oficial, licencia, sha256, tamaño, fecha, quién lo aportó, uso (estudios),
  cita sugerida y los documentos que viajan en ese zip (diccionario, cuestionario, ficha), cada uno con «Abrir documento».
- **Bases crudas** y **Documentos**: tablas con filtros.
- **Intermedias**: un árbol plegable crudo → tabla derivada → tabla derivada, armado desde `manifests/derived.csv`
  (qué script la genera y desde qué entradas). `raw:portal` es una agrupación gruesa: todos los zips del portal
  [C: no detalla qué módulos lee cada script].
- **Abrir carpeta y Abrir archivo** usan `shell.exec()` y solo abren rutas dentro de la bóveda o del repo.

Diseño para reutilizar (candidata a `hrsh-core`): `app.R` es genérica, y todo lo propio de ENDES está en
`adapter_endes.R`, que devuelve cuatro tablas (`raw`, `docs`, `derived`, `roots`). Otro proyecto solo escribe su
adaptador. Un nuevo intermedio se registra con una fila en `manifests/derived.csv`. La regla R20 de
`scripts/catalog_check.R` comprueba que el adaptador carga y que todas sus rutas existen.
