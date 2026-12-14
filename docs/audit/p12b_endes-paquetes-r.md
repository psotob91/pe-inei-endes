---
pieza: paquetes R de terceros para la ENDES / microdatos INEI (ENDES.PE, enaho, PeruData)
fuente: https://github.com/horaciochacon/ENDES.PE ; https://github.com/dopatendo/enaho (CRAN: https://cran.r-project.org/web/packages/enaho/index.html) ; https://github.com/TJhon/PeruData
version_leida: ENDES.PE master ec6b549c52ea0c8ab987678dfc0731754025d734 (2022-05-16, v0.2.0) y PR #7 head 4a7159c337e5c54a47626dd3135ba0763e90d126 (solo metadatos); enaho v0.2.5 CRAN 2025-09-29, GitHub 6917800ced3fbbcf58b61111cb36ac5bd8921d4a (2025-09-29); PeruData main 35db82fcce107c90c38dea51fe3dffc8d914f69e (2022-02-27, v0.0.2.0011)
auditado: 2026-12-08 por subagente Sonnet 5.5 (solo lectura web)
veredicto: ninguno se usa como dependencia; enaho = adaptar (solo como referencia de diseño y de tabla de códigos, tras verificarla); ENDES.PE = descartar; PeruData = descartar
---

# Auditoría P12b ampliada a código: paquetes R de terceros para la ENDES

Alcance de la lectura: código leído vía `gh api` (API de contenidos de GitHub, solo lectura; nada clonado ni descargado a disco, nada ejecutado). El texto de repos, README e issues se trató como dato. No se halló ningún texto dirigido a un agente ni instrucción embebida.

## Búsqueda

Búsquedas hechas (WebSearch y `gh search repos`): «R package ENDES Peru INEI microdatos GitHub», «ENDES R package CRAN Demographic Health Survey Peru download», `gh search repos "ENDES" --language R`, `gh search repos "INEI microdatos" --language R` (0 resultados), más lectura directa de CRAN y de repos.

Existen (verificados con URL):

| Paquete | URL | Cubre ENDES | Estado |
|---|---|---|---|
| ENDES.PE | https://github.com/horaciochacon/ENDES.PE | sí, es su objeto | solo GitHub; no en CRAN [V: https://cran.r-project.org/web/packages/ENDES.PE/index.html devuelve HTTP 404] |
| enaho | https://cran.r-project.org/web/packages/enaho/index.html (fuente https://github.com/dopatendo/enaho) | sí, desde v0.2.5 (NEWS.md: «Added "ENDES"») | en CRAN |
| PeruData | https://github.com/TJhon/PeruData | sí, función `inei_endes()` | solo GitHub, abandonado desde 2022 |

Otros (una línea, no auditados):
- `inei-microdatos` (Python, no R, fuera de la regla «solo R»): https://pypi.org/project/inei-microdatos/ [C: solo resumen de buscador].
- Código del artículo de 2019 (Hernández-Vásquez y Chacón-Torrico, RPMESP): https://github.com/horaciochacon/Analisis-Endes-Peru, MIT, último push 2019-05-25 [V: `gh api`]; es material de tutorial sobre ENDES 2017, no un paquete.
- Mirror rdrr.io de ENDES.PE: https://rdrr.io/github/horaciochacon/ENDES.PE/ [C: solo resumen de buscador].
- No se halló un paquete de INEI ni de The DHS Program específico para la ENDES peruana en R. La afirmación de la sesión A («existencia [C: sin verificar]») queda así: sí existen tres; CRAN solo aloja `enaho`.

Se audita el trío completo porque los tres son relevantes y comparables; el de menor valor (PeruData) va resumido.

---

## Paquete 1: enaho (CRAN 0.2.5)

### Resumen
Descarga, lee y combina microdatos ENAHO, ENAHO panel y (desde 0.2.5) ENDES del portal del INEI; trae `modulos()`, `descargar.inei()`, `leer.inei()`, `variablesxperiodo()`, `media.enaho()`, `proporcion.enaho()`. Mantenedor: Andrés Christiansen. Dependencias: haven, tibble, tidyselect. [V: https://cran.r-project.org/web/packages/enaho/index.html y DESCRIPTION en GitHub 6917800]

### Lista P12b
| # | Ítem | Resultado | Evidencia |
|---|---|---|---|
| 1 | Qué hace / cuándo usarlo | Descarga zips SPSS por (encuesta, módulo, año), descomprime y lee con `haven`. Útil como referencia para construir la tabla año/código. | [V: R/descargar.inei.R, R/leer.inei.R @6917800] |
| 2 | Tamaño y estructura | Pequeño: 10 archivos R; tablas en `inst/extdata/*.rds` (`codigosencuesta.rds` 845 bytes, `modulosdata.rds` 1527 bytes). Los .rds son binarios que NO se leyeron. | [V: árbol del repo] ; contenido [C: no leído en la fuente] |
| 3 | Lo determinista, con manejo de errores | Parcial. Descarga con `suppressWarnings(download.file())` y `try(unzip())`: los fallos se silencian. Un 404 por código de módulo desconocido no se señala; se aborta después con errores poco claros o sin archivo. | [V: R/descargar.inei.R] |
| 4 | Opción por defecto | `encuesta = "ENAHO"`; para ENDES hay que pasarlo. `dirdescarga = getwd()`. `tipo = "anual"`. | [V: R/descargar.inei.R] |
| 5 | Información caducable | Sí: URL base fija `https://proyectos.inei.gob.pe/iinei/srienaho/descarga/SPSS` y tablas de códigos empaquetadas en .rds (caducan con cada versión de CRAN). Cobertura de años ENDES de la tabla: [C: no leído en la fuente]. | [V: R/descargar.inei.R] |
| 6 | Rutas portables, dependencias, Windows | `file.path`, `tempdir()`. Dependencias declaradas y mínimas. Cadena `paste0(directorio,"/",...)` en lectura; es compatible con Windows. R >= 3.5. | [V: DESCRIPTION, R/leer.inei.R] |
| 7 | N/A (código) | N/A | — |
| 8 | Contradice políticas del repo | Usa tibble y haven (no `data.table`); es lectura/descarga, no cruza desenlace con exposición. `media.enaho()` y `proporcion.enaho()` son estimaciones (diseño muestral: [C: no leído en la fuente]). Tensión con la regla «no ejecutar código ajeno sin leerlo»: resuelta al leerlo aquí, pero no con lo que no se leyó. | [V: DESCRIPTION; NEWS.md] |
| 9 | Pruebas | No se vio ningún directorio `tests/` en el árbol del repo. | [V: árbol del repo] |
| 10 | Licencia y atribución | «GPL (>= 2.0)» en CRAN y DESCRIPTION; no hay archivo LICENSE en el árbol; GitHub no detecta licencia. | [V: DESCRIPTION; `gh api repos/dopatendo/enaho`] |

### Ampliación
- (a) Licencia: GPL (>= 2). Usar el paquete como dependencia o ejecutarlo no obliga a nada sobre nuestro repo. Copiar o adaptar su código a un repo público lo contagia con GPL (>= 2). Copiar solo datos de hechos (códigos de encuesta) no es problema, pero hay que verificarlos contra el portal (P12), no contra el paquete.
- (b) Mantenimiento: el más vivo. Último commit 2025-09-29 (CRAN el mismo día); la versión 0.2.5 es la que añadió ENDES. Un mantenedor con ORCID. [V: `gh api` y CRAN]
- (c) Red: descarga con `utils::download.file` desde proyectos.inei.gob.pe; sin credenciales ni scraping del HTML del portal (usa una tabla de códigos empaquetada). Fija `options(timeout = Inf)` (restaurada con `on.exit`). [V: R/descargar.inei.R]
- (d) Escritura en disco: sí. Descarga a `tempdir()/desc`, descomprime en `dirdescarga` (por defecto el directorio de trabajo) en carpetas `<encuesta>_<año>_Modulo<mm>_<tipo>`; `junkpaths = TRUE` aplana subcarpetas. No hay protección contra sobrescritura: choca con la regla «`endes/raw/` inmutable, `fetch.R` nunca sobrescribe». Además borra `tempdir()/desc` (`unlink`). [V: R/descargar.inei.R]
- (e) Supuestos: relleno de módulo a dos dígitos solo si es < 10 (módulos de 4 cifras como 1637 y 1635 no se tocan: bien). Los códigos de encuesta y módulo salen de .rds ([C: no leído en la fuente]; hay que comprobar que contengan 73→1637 y 71→1635 y la cobertura 2014-2024). `leer.inei` lee «la base con mayor peso» cuando el módulo trae varios archivos; en la ENDES un módulo contiene varios archivos (p. ej. RECH0, RECH1…), así que ese criterio elegiría uno solo y podría ser el equivocado. Nombres de variable: lee `.sav` con `haven`; el manejo de mayúsculas/minúsculas entre años no se vio (hay `ignore.case = TRUE` solo al localizar archivos). El nombre de archivo con año desde 2023 no se contrastó. [V: R/leer.inei.R] / [C: no leído en la fuente] para las tablas.
- (f) Riesgos con la ENDES: (1) tabla de códigos opaca y posiblemente desactualizada o incompleta; (2) lectura de un solo archivo por módulo; (3) `junkpaths` puede colisionar nombres iguales de subcarpetas distintas; (4) fallos silenciados: se podría creer que un año se descargó cuando no; (5) `proporcion.enaho` y `media.enaho` no se auditaron para el diseño muestral de la ENDES (ponderador V005, conglomerado, estrato): no usarlos.

### Qué servirá a pe-inei-endes
- Como referencia de diseño: el patrón URL `<codigo>-Modulo<mm>.zip` bajo `.../iinei/srienaho/descarga/SPSS` y la tabla año→código como dato. Todo se re-verifica contra el portal y se escribe en `manifests/`, no se hereda del .rds.
- Posible contraste cruzado: una vez leídos `codigosencuesta.rds` y `modulosdata.rds` (instalación local en entorno aislado, fuera de esta auditoría), comparar con `config/fetch_plan.csv` para detectar años/módulos que faltan.

### Riesgos
Escritura sin protección en disco, errores silenciados, tablas opacas, GPL si se copia código, ninguna prueba visible.

### Veredicto: adaptar (solo como referencia, no como dependencia)
No se instala en el flujo; `scripts/fetch.R` ya cubre lo que necesitamos con manifiesto, sha256 e inmutabilidad, que el paquete no ofrece. Lo aprovechable es la tabla de códigos tras verificarla. Si se quisiera reutilizar código, tendría que hacerse con aviso de licencia GPL (>= 2).

---

## Paquete 2: ENDES.PE (GitHub, 0.2.0)

### Resumen
Paquete GitHub de Horacio Chacón-Torrico: `consulta_endes()`, `archivos_endes()`, `unir_endes()`, `diccionario_encuesta()`, más equivalentes ENAHO. Descarga el zip SPSS, extrae una base y la lee con `haven`. [V: README y R/ @ec6b549, https://github.com/horaciochacon/ENDES.PE]

### Lista P12b
| # | Ítem | Resultado | Evidencia |
|---|---|---|---|
| 1 | Qué hace / cuándo usarlo | Bajar una base de un módulo y año; unir bases por `HHID` y `QSNUMERO`. | [V: R/consulta_endes.R, R/unir_endes.R] |
| 2 | Tamaño y estructura | Pequeño: 7 archivos R, `data/modulos_endes.rda`, tests/tests.R (no es una suite de pruebas, contiene comentarios de script). | [V: árbol del repo; tests/tests.R] |
| 3 | Determinista, manejo de errores | Mínimo. `download.file` sin comprobar estado; no hay manejo de código de encuesta ausente (si el año no está en la matriz, `codigo_encuesta` queda vacío y la URL sale malformada). | [V: R/consulta_endes.R] |
| 4 | Opción por defecto | `guardar = FALSE`, `ruta = ""`; `codificacion = NULL`. | [V: R/consulta_endes.R] |
| 5 | Información caducable | Sí, grave: matriz `versiones` incrustada en el código con años 2004-2020 (en `archivos_endes` solo hasta 2019), módulo con minúscula `-modulo` y host `http://iinei.inei.gob.pe/iinei/srienaho/descarga/SPSS/` (http, host antiguo). | [V: R/consulta_endes.R, R/archivos_endes.R] |
| 6 | Rutas portables, dependencias, Windows | `paste(getwd(), "/", ruta)`; sin `file.path`; funciona en Windows pero frágil. Dependencias declaradas (haven, labelled, stringr, magrittr, dplyr, sjlabelled, rlang). `Depends: R (>= 2.10)`. | [V: DESCRIPTION] |
| 7 | N/A (código) | N/A | — |
| 8 | Contradice políticas | Usa dplyr/stringr (no `data.table`). `unir_endes` hace `left_join`; no cruza desenlace con exposición por sí mismo. Descarga sin verificación ni sha256. | [V: R/unir_endes.R] |
| 9 | Pruebas | No hay pruebas reales (tests/tests.R no contiene `testthat`). Hay R-CMD-check en `.github/workflows`. | [V: árbol y tests.R] |
| 10 | Licencia y atribución | GPL-3 (DESCRIPTION y LICENSE.md). | [V: DESCRIPTION; `gh api repos/horaciochacon/ENDES.PE`] |

### Ampliación
- (a) Licencia: GPL-3; copiar código a un repo público lo obliga a GPL-3. Como herramienta externa, sin compromiso.
- (b) Mantenimiento: la rama `master` termina el 2022-05-16 (ec6b549). El `pushed_at` 2025-10-20 de GitHub corresponde a otras ramas (hay una rama `claude/validate-r-package-011CUK41HtNyzkapk5CwxAuS`) y a un PR abierto #7 «Version 0.2.1» (autor `ddelcastillof`, 5 archivos, +95/−31; texto: «Añadidos años 2020-25 con fixes específicos para años 2023 a más; nueva dirección url con https») NO fusionado. El issue #5 (abierto, 2025-07-09) dice que «El paquete no funciona con versiones de 2020 en adelante». El issue #6 describe cómo agregar años a mano a `versiones`. Contenido del PR no leído. [V: `gh api repos/horaciochacon/ENDES.PE/issues/5,6,7` y `/pulls/7`; diff: [C: no leído en la fuente]]
- (c) Red: `download.file` a HTTP plano del host antiguo; sin credenciales ni scraping.
- (d) Escritura en disco: temporal con `tempfile()`/`tempdir()`; con `guardar = TRUE` extrae en `getwd()/<ruta>` sin proteger contra sobrescritura. [V: R/consulta_endes.R]
- (e) Supuestos: códigos de encuesta de 2004 a 2020 (hasta 739 para 2020 en `consulta_endes`), nombre de módulo `-modulo<N>`, un `.sav` por patrón `<base>\.` (str_detect con regex sin ancla, p. ej. «RECH1» también coincide con «RECH1x»), todas las variables a mayúsculas (`toupper`) al leer, y `CASEID` con los últimos 3 caracteres como número de línea (`QSNUMERO`) para unir. Los módulos de violencia (73→1637) y nupcialidad (71→1635) no figuran en la lógica; desde 2020 el código es ajeno a las reglas actuales (issue #5 lo confirma). [V: R/consulta_endes.R, R/unir_endes.R, issue #5]
- (f) Riesgos con la ENDES: `unir_endes` supone un identificador (`HHID` + `QSNUMERO`) y renombra `HVIDX`, `HC0`, `HA0` a `QSNUMERO` sin documentación; la regla del repo es verificar el identificador real en documentación oficial. Unión `left_join` sin comprobación de duplicados. Descarga HTTP sin integridad.

### Qué servirá a pe-inei-endes
Poco. Solo la idea de contrastar la matriz año→código (2004-2020) con nuestro `manifests/data.csv` como segunda fuente independiente para los años ≤ 2020, y el issue #6 como descripción de cómo se halla el «Código Encuesta» en el portal. Ningún código.

### Riesgos
Roto para 2020 en adelante (confirmado por su autor en el issue #5), http, sobrescritura, uniones con supuestos no documentados, GPL-3.

### Veredicto: descartar
Desactualizado, con el fallo reconocido por su autor y sin aportar nada que `fetch.R` no haga mejor. El PR #7 podría arreglarlo, pero no está fusionado ni se leyó.

---

## Paquete 3: PeruData (TJhon, 0.0.2.0011)

### Resumen
Miscelánea de datos de Perú (BCRP, COVID, mapas, INEI). `inei_endes(.mod, .year, .tp)` descarga los zips ENDES, los descomprime y copia los `.sav` a `endes/solo-data`. [V: R/inei_endes.R @35db82f, https://github.com/TJhon/PeruData]

### Lista P12b
| # | Ítem | Resultado | Evidencia |
|---|---|---|---|
| 1 | Qué hace | Descarga masiva de módulos×años ENDES a una estructura de carpetas. | [V: R/inei_endes.R] |
| 2 | Tamaño y estructura | Paquete miscelánico con 20+ dependencias (sf, raster, rvest, …); la ENDES es una función. | [V: DESCRIPTION] |
| 3 | Errores | `try(download.file(...))` silencia todo fallo; sigue con lo que haya. | [V: R/inei_endes.R] |
| 4 | Por defecto | `.tp = 'spss'` | [V: R/inei_endes.R] |
| 5 | Caducable | Tabla `inei_db` (binario, no leído) y host http://iinei.inei.gob.pe antiguo. | [V: R/inei_endes.R]; tabla [C: no leído en la fuente] |
| 6 | Portabilidad | Usa `here::here()` (depende del directorio del proyecto); R >= 4.1. | [V: DESCRIPTION] |
| 7 | N/A | N/A | — |
| 8 | Políticas | Usa tidyverse; `fs::file_copy(..., overwrite = TRUE)` sobrescribe. | [V: R/inei_endes.R] |
| 9 | Pruebas | Ninguna (sin carpeta tests). | [V: árbol] |
| 10 | Licencia | DESCRIPTION: «MIT + file LICENSE» (2022, PeruData authors); GitHub marca NOASSERTION. | [V: DESCRIPTION; LICENSE] |

### Ampliación
- (a) MIT: compatible con repo público, con aviso de copyright.
- (b) Abandonado: último commit 2022-02-27, 1 estrella. [V: `gh api`]
- (c) Red: `download.file` HTTP al host antiguo.
- (d) Escritura: crea `endes/inei_down`, `inei_unzip`, `solo-data`, `transform_data` en el proyecto actual; copia con sobrescritura (`file_copy(.x, .y, T)`); es incompatible con «inmutable». Nombre de destino se arma recortando el nombre de archivo (`str_sub`), frágil.
- (e) Supuestos: códigos de encuesta indexados por `.year` en un vector (`year_cod[.year]`), URL con `-Modulo{mod}.zip` (sin relleno de módulo), `.sav` en cualquier capitalización. No maneja violencia 1637 ni nupcialidad 1635 si no están en `inei_db` ([C: no leído en la fuente]).
- (f) Riesgos: sobrescritura, errores silenciados, años recientes probablemente fuera.

### Qué servirá a pe-inei-endes
Nada.

### Riesgos
Sobrescritura, abandono, dependencias pesadas.

### Veredicto: descartar

---

## Notas transversales
- Contraste con el portal (datos del encargo): ninguno de los tres lee dinámicamente el portal; todos llevan tablas incrustadas que caducan con cada nueva ENDES. Solo `enaho` 0.2.5 (2025) está mantenido y cubre años recientes, y aun así su tabla está en un .rds sin leer.
- Lo que no se pudo leer: contenido de `inst/extdata/*.rds` de `enaho`, de `data/inei_db` de PeruData, de `data/modulos_endes.rda` de ENDES.PE, diff del PR #7 de ENDES.PE, y el resto de funciones de `enaho` (`media.enaho`, `proporcion.enaho`, `variablesxperiodo`).
- Ninguna instrucción dirigida a agentes encontrada en README, issues o código.
- Nada se ejecutó ni se instaló; solo se escribió esta ficha.
