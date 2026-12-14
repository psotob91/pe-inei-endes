---
pieza: rdhs (paquete R, rOpenSci)
fuente: https://github.com/ropensci/rdhs ; https://cran.r-project.org/web/packages/rdhs/index.html ; https://api.dhsprogram.com/rest/dhs/surveys?countryIds=PE
version_leida: GitHub main a1e1b864c52d0a30825be182bc3bb64de3c2ce4b (commit 2025-02-27, DESCRIPTION Version 0.8.4); CRAN 0.8.1 (publicada 2023-11-21). Lectura 2026-12-08
auditado: 2026-12-08 por subagente Sonnet 5.5 (solo lectura web)
veredicto: descartar (como dependencia o fuente de datos de la ENDES); adaptar solo ideas puntuales
---
# P12b — rdhs

## Resumen
`rdhs` es un cliente R de la API de DHS y un gestor de descargas desde la web de DHS (requiere cuenta DHS: correo, proyecto y contraseña). No lee ni descarga datos del INEI. Los datasets de Perú en la API de DHS terminan en la encuesta 2012 (10 encuestas, 1986-2012), así que no cubren la ENDES 2013-2024 que catalogamos. Guarda la contraseña en claro en un JSON y escribe caché en disco. Utilidad real para este repo: solo como referencia de diseño (caché con hash, diccionario de etiquetas); no como herramienta.

## Lista P12b
| # | Ítem | Resultado | Evidencia |
|---|---|---|---|
| 1 | Qué hace / cuándo usarlo | Claro: API DHS, búsqueda de indicadores y datasets, descarga, lectura y combinación de datasets DHS | [V] DESCRIPTION, https://github.com/ropensci/rdhs/blob/main/DESCRIPTION |
| 2 | Tamaño y estructura | Paquete R estándar: `R/` (API, authentication, cache, client, config, read_*, extraction), `man/`, `vignettes/`, `tests/`, `data-raw/`. Documentación pkgdown y viñeta | [V] árbol del repo, https://github.com/ropensci/rdhs |
| 3 | Determinista con manejo de errores | Parcial. `last_api_update` maneja timeout y estados HTTP con mensajes; pero `available_datasets` hace scraping de HTML del sitio DHS con POST y regex, frágil. Hay incidencias abiertas por fallos (502, Comoros, OGR) | [V] R/cache.R, R/authentication.R; issues #161, #162, #155 en https://github.com/ropensci/rdhs/issues |
| 4 | Una opción por defecto | Sí en lo general (`reformat=TRUE`, `all_lower=TRUE`, `download_option` con zip/rds/both) | [V] R/authentication.R, R/read_datasets.R |
| 5 | Sin información caducable | No cumple del todo: depende de la estructura HTML de dhsprogram.com (cambió ya varias veces, ver NEWS 0.7.6), incluye clave de API interna embebida y usa `iotools` (issue #152 pide reemplazarlo) | [V] NEWS.md; R/authentication.R; DESCRIPTION; issue #152 |
| 6 | Rutas portables, dependencias, Windows | Usa `rappdirs` (portable). Dependencias declaradas: brio, R6, httr, jsonlite, foreign, haven, iotools, sf, storr, getPass, etc. (`sf` es pesada). Windows: [C: no ejecutado; hay workflow check-standard en .github pero no leí sus matrices] | [V] DESCRIPTION; R/cache.R `rappdirs_rdhs()` |
| 7 | model/effort | N/A (código) | — |
| 8 | Duplica o contradice políticas | Contradice: (a) no es `data.table` (usa base/httr; solo permite `data_frame` configurable), (b) escribe credenciales en JSON, (c) escribe `.gitignore` de forma automática, (d) la caché de datasets quedaría fuera de la bóveda salvo `cache_path` explícito. No cruza desenlace con exposición (no aplica) | [V] R/config.R (`write_rdhs_config_file`, `add_line(".gitignore", path)`) |
| 9 | Pruebas | Existen: `tests/testthat/` (api_calls, downloads, authentication, extraction, read_dhs_flat, ui...). Dependen de credenciales cifradas (`rdhs.json.tar.enc`) y de la red. No ejecutados | [V] árbol del repo; `.github/workflows/check-standard.yaml` listado |
| 10 | Licencia y atribución | `License: MIT + file LICENSE`; archivo LICENSE: «YEAR: 2018 / COPYRIGHT HOLDER: OJ Watson». La API de GitHub devuelve «NOASSERTION» porque el LICENSE es la plantilla CRAN de dos líneas | [V] DESCRIPTION y LICENSE en https://github.com/ropensci/rdhs ; CRAN: https://cran.r-project.org/web/packages/rdhs/index.html |

## Ampliación de código (a-f)
**(a) Licencia y reutilización.** MIT con LICENSE de plantilla CRAN: compatible con reutilizar o adaptar en un repo público, conservando aviso de copyright (OJ Watson). Ojo: la licencia del código no cubre los datos DHS, que tienen sus propios términos de uso de DHS [C: memoria del modelo; no leí los términos de DHS]. Un hallazgo de forma: el texto MIT completo no está en el archivo (solo la plantilla), así que al adaptar conviene citar «MIT + file LICENSE» y el copyright.

**(b) Mantenimiento.** Último commit 2025-02-27 («function to allow user to set internal rdhs client»); sin releases en GitHub más recientes que v0.8.0 (2023-10-11); CRAN en 0.8.1 (2023-11-21) mientras main va en 0.8.4: CRAN está atrasada respecto al repo. 39 issues abiertos, el más reciente de 2026-03-03 (Comoros). No archivado. Mantenimiento bajo pero vivo. [V] https://github.com/ropensci/rdhs ; https://cran.r-project.org/web/packages/rdhs/index.html ; https://github.com/ropensci/rdhs/issues

**(c) Acceso a red.** Sí, y en dos niveles. (1) API pública de DHS (`https://api.dhsprogram.com/rest/dhs/...`) con una clave de API interna del paquete (`api_key_internal`, existe en `R/sysdata.rda`; no leí su contenido). (2) Para descargar datos, inicia sesión en dhsprogram.com con POST (correo, proyecto, contraseña), parsea el HTML de `dataset_admin/download-datasets.cfm` y descarga zips. Pide credenciales: correo, nombre de proyecto DHS y contraseña (vía `getPass`, o variable de entorno `RDHS_USER_PASS`). [V] R/authentication.R, R/config.R. Además, al cargar el paquete (`.onLoad` → `rdhs_setup`) crea o lee config y cliente. [V] R/zzz.R

**(d) Escritura en disco.** (i) Archivo de config `rdhs.json` en uno de: `./rdhs.json`, `~/.rdhs.json`, `<user_cache_dir>/rdhs/rdhs.json` o `tempdir()/rdhs/rdhs.json`. Contiene `email`, `project`, **`password` en texto plano**, `cache_path`. (ii) Caché `storr_rds` en `<cache_path>/db` y `client_dhs.rds`; ahí van llamadas a la API, datasets descargados (zip/rds) y límites espaciales. (iii) Con config local (`global=FALSE`) añade la línea a `.gitignore` del directorio actual. (iv) Pide permiso (prompt) antes de escribir en el directorio de caché del usuario; con `prompt=FALSE` escribe en `tempdir`. [V] R/config.R (`write_rdhs_config_file`, `set_rdhs_config`), R/cache.R, R/client.R. Hay que fijar `cache_path` dentro de la bóveda y nunca config local dentro del repo.

**(e) Variables y nombres asumidos.** Asume datasets Recode DHS con nombres de archivo estándar y los formatos `dta`, `sav`, `dat` (flat con `FL`), `sas7bdat` (sin soporte), `dbf`/`csv` (geográficos). `factor_format` convierte nombres de variable y etiquetas a **minúsculas por defecto** (`all_lower=TRUE`, o mayúsculas si FALSE), lo cual neutraliza la mezcla mayúsculas/minúsculas de la ENDES por año, pero no resuelve nombres propios. Lee `.sav` con `haven::read_spss(user_na = TRUE)`, lo que coincide con el formato SPSS de la ENDES. Pero asume el esquema DHS (`CASEID`, `V001...`, módulos Recode agregados: IR/KR/BR/PR/HR...), mientras que la ENDES del INEI viene por módulo (RECH0, REC0111, REC21, REC43, REC84DV, CSALUD01...) con variables propias QS*, SH* y el cuestionario de salud del INEI. `extract_dhs`/`search_variables` buscan por etiquetas de datasets DHS descargados, no de zips del INEI. [V] R/read_datasets.R; [C: inferido de diccionario] la correspondencia con la estructura de la ENDES (según tu CLAUDE.md y lo que describes en el encargo, no verificado contra los zips en esta auditoría).

**(f) Riesgos para la ENDES.** Ver sección de riesgos.

## Qué servirá a pe-inei-endes (concreto)
- Perú en DHS (API): 10 encuestas, 1986, 1991-92, 1996, 2000, 2004-06, 2007-08, 2009, 2010, 2011, 2012, todas «Completed»; la ENDES 2013-2024 **no está** en la API. [V] https://api.dhsprogram.com/rest/dhs/surveys?countryIds=PE (consulta del 2026-12-08). Por tanto el paquete no sirve para obtener la ENDES reciente. Sobre si los datasets 2004-2012 son «los mismos» que publica el INEI: la DHS los describe como Perú Continuous DHS, con trabajo de campo del INEI y asistencia técnica de ORC Macro/ICF [V] https://dhsprogram.com/data/dataset/Peru_Continuous-DHS_2004.cfm?flag=1 (solo resumen de buscador, no abrí la página); son versiones armonizadas en formato Recode DHS, que en general recodifican variables y no son idénticas a los módulos INEI [C: memoria del modelo]. No se verificó variable a variable.
- Ideas aprovechables (reescribir en `data.table`, no depender del paquete): caché indexada por hash de la consulta, minúsculas uniformes de nombres, tabla de descripción variable/etiqueta a partir de atributos `label` de `haven`. El repo ya tiene `profile.R`/`manifests` que cubren lo esencial.
- Uso acotado opcional: consultar solo metadatos de la API pública (sin cuenta, sin descarga) para citar encuestas DHS de Perú 2004-2012 como comparación externa. Eso es `GET` sobre la API, que se puede hacer con `httr2`/`curl` sin el paquete.

## Riesgos y qué verificar antes de ejecutar
1. **Contraseña en texto plano** en `rdhs.json` (y en la variable de entorno `RDHS_USER_PASS`). Contradice «secretos nunca en el repo»; el hook `guard_secrets.R` lo marcaría (ask). Si se llegara a usar, config fuera del repo y de OneDrive/sincronizaciones.
2. **Escritura implícita al cargar** (`.onLoad` crea cliente y puede crear directorios) y edición de `.gitignore`. Verificar rutas antes de `library(rdhs)`.
3. **Fragilidad por scraping** del HTML de dhsprogram.com; errores abiertos (#161, #162, #155).
4. **Cobertura**: sin ENDES 2013-2024; riesgo de mezclar silenciosamente datos DHS armonizados con módulos INEI al comparar.
5. **Dependencias pesadas** (`sf`, `iotools`) y CRAN 0.8.1 distinta de GitHub 0.8.4.
6. **Reglas del repo**: no es `data.table`; credenciales en JSON; caché fuera de la bóveda por defecto.
7. **No leído**: contenido de `R/sysdata.rda` (clave API interna), `R/extraction.R`, `R/client.R` completo, `R/http.R`, workflows CI, términos de uso de DHS y páginas DHS de Perú (solo resumen de buscador). Nada fue ejecutado ni descargado. En la lectura no hallé texto del repo que diera instrucciones al agente.
8. **Antes de ejecutar**: auditar `R/http.R` y `R/extraction.R`, revisar términos DHS, fijar `cache_path` a la bóveda.

## Veredicto y por qué
**Descartar** como herramienta para la ENDES: no cubre 2013-2024, exige cuenta DHS con contraseña guardada en claro, escribe config y caché en disco por defecto y se rompe cuando DHS cambia su web. Su licencia (MIT) permite adaptar ideas. Si más adelante se quiere comparar con DHS Perú 2004-2012, bastará un GET a la API pública con código propio en R (`data.table`), sin instalar `rdhs`.
