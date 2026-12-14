---
pieza: inei-microdatos (paquete Python, cliente del portal de microdatos del INEI)
fuente: https://github.com/fiorellarmartins/inei-microdatos ; https://pypi.org/project/inei-microdatos/
version_leida: "GitHub main, commit 76a2cf839c1f7f4c58d05edad0f4ec01789810e3 (2026-11-17), pyproject version 0.5.0; PyPI: última versión publicada 0.2.3 (2026-05-19). Leído el 2026-12-08."
auditado: 2026-12-08 por subagente Sonnet 5.5 (solo lectura web)
veredicto: leer-solo-referencia
---

# Auditoría P12b ampliada a código: inei-microdatos

## Resumen

- Paquete Python (MIT, alfa, una sola autora, repo creado el 2026-03-31) que replica el formulario AJAX del portal `proyectos.inei.gob.pe/microdatos` y baja zips de microdatos y documentación. Cubre ENDES y ENAHO y ~67 encuestas más. [V] https://pypi.org/pypi/inei-microdatos/json y https://github.com/fiorellarmartins/inei-microdatos (README, pyproject.toml).
- Es el mismo método que usa pe-inei-endes (POST a `CambiaEnc.asp`, `CambiaAnio.asp`, `cambiaPeriodo.asp`, cuerpo en latin-1 con `escape()` de JavaScript). [V] `src/inei_microdatos/client.py`.
- Los códigos de encuesta NO están cableados ni se adivinan: se raspan del HTML de las respuestas del portal (columna "código" y los enlaces `descarga/<FMT>/<codigo>-Modulo<nn>.zip`) y se guardan en un `catalog.json` empaquetado (5,5 MB). [V] `client.py` (`_parse_modules`), `data/catalog.json`.
- El catálogo empaquetado contiene los 23 códigos de ENDES 1996-2024, incluidos los de nuestra lista (238, 260, 290, 323, 407, 441, 504, 910, 968) y otros que nuestra lista no nombra (548, 605, 638, 691, 739, 760, 786). [V] lectura de `data/catalog.json` vía `gh api` (ver tabla en (e)).
- Hallazgos de mayor valor: (1) la URL real de descarga está bajo `/iinei/srienaho/descarga/`, no bajo `/microdatos/descarga/`; (2) trata los zips como unidades con candado por ruta porque varios módulos de ENDES comparten zip padre; (3) valida el zip tras bajar y borra el parcial.
- Discrepancia de versiones: PyPI está en 0.2.3 (mayo 2026) y GitHub en 0.5.0 (octubre 2026); lo publicado en PyPI no es lo que se leyó en GitHub. [V] https://pypi.org/pypi/inei-microdatos/json (releases) y `pyproject.toml` en GitHub.
- Veredicto: leer-solo-referencia. No se instala ni se ejecuta; se rescatan ideas para `scripts/fetch.R` y se reevalúa en la fase 4.

## Lista P12b

| # | Ítem | Resultado | Evidencia |
|---|------|-----------|-----------|
| 1 | Qué hace y cuándo usarlo | Cumple. Descarga microdatos, documentación e índice de variables del portal INEI sin navegar los menús; CLI y API Python. Útil para bajar masivo en Python; no para validar integridad contra un manifiesto. | [V] https://pypi.org/project/inei-microdatos/ y README en https://github.com/fiorellarmartins/inei-microdatos |
| 2 | Tamaño y estructura | Pequeño en código (~110 KB de .py en `src/`), pero con datos pesados: `catalog.json` 5,5 MB y `variable_index.json.gz` 6,1 MB dentro del paquete. Módulos: client, catalog, download, reader, variables, census, geography, redatam. | [V] árbol del repo vía `gh api repos/fiorellarmartins/inei-microdatos/git/trees/HEAD?recursive=1` |
| 3 | Lo determinista está en código que maneja sus errores | Parcial. Descarga con 3 reintentos, borra parciales, valida zip (`zipfile.is_zipfile`), devuelve contadores ok/skipped/failed/bad_zip. Pero `except Exception` genérico sin registrar la causa y reintento inmediato sin espera; `_post` solo hace `raise_for_status` sin reintento. | [V] `src/inei_microdatos/download.py` (`_download_one_locked`, `_MAX_RETRIES = 3`), `client.py` (`_post`) |
| 4 | Una opción por defecto | Cumple. `fmt="CSV"` con fallback a STATA/SPSS, `layout="default"`, `workers=4`. | [V] `download.py` (firma de `download_modules`) |
| 5 | Sin información caducable | No cumple. El catálogo empaquetado es una foto del portal (crawled_at 2026-05-19) y los años nuevos exigen reconstruirlo; el README declara cifras (67 encuestas, 5 900 módulos) que caducan. Hay `scripts/update_2025.py` para actualizar. | [V] `data/catalog.json` (campo `crawled_at`), PyPI descripción (https://pypi.org/pypi/inei-microdatos/json), árbol del repo |
| 6 | Rutas portables, dependencias declaradas, Windows | Rutas con `pathlib`, dependencias declaradas con cotas inferiores (requests, tqdm, click, pandas, pyreadstat, openpyxl, lxml), Python >=3.9. CI solo en ubuntu-latest (3.9/3.11/3.12), sin Windows. Sin lockfile. | [V] `pyproject.toml`; `.github/workflows/ci.yml` |
| 7 | N/A (código) | N/A | N/A |
| 8 | ¿Contradice políticas del repo? | Sí si se adoptara hoy: Python antes de la fase 4 rompe "solo R hasta la fase 3"; su layout por defecto (`{survey}/{year}/{period}/{code}.zip`) no es la bóveda ni el manifiesto con sha256; no escribe `manifests/data.csv`. Leerlo no contradice nada. Instalarlo ejecutaría código ajeno sin auditoría completa (solo se leyeron client.py, download.py, aliases.py, catalog.py parcial). | [V] `download.py`; política en `CLAUDE.md` del repo |
| 9 | Pruebas | Hay tests (pytest) de `js_escape`, parsing de HTML, catálogo, censo, geografía, redatam. Prueba del parser con HTML sintético, no contra el portal vivo; no hay prueba de `download.py` en la lista de archivos. | [V] `tests/` en el árbol del repo; `tests/test_client.py` |
| 10 | Licencia y atribución | MIT, "Copyright (c) 2026 Fiorella Ramirez". Atribución obligatoria si se copia código. No declara afiliación ni descargo respecto del INEI (búsqueda de "oficial/unofficial/disclaimer" en el README sin resultados). | [V] `LICENSE`; búsqueda por patrón en README (`gh api`) |

## Ampliación

**(a) Licencia y compatibilidad con repo público.** [V] MIT (https://github.com/fiorellarmartins/inei-microdatos, `LICENSE`; PyPI `license_expression`). Compatible con reutilizar o adaptar fragmentos en un repo público, conservando el aviso de copyright y la licencia. Una reimplementación propia en R de la misma idea (replicar el formulario) no requiere atribución legal, pero conviene citarla como antecedente. El paquete no cubre qué licencia tienen los datos del INEI; eso lo rige `LEGAL.md`.

**(b) Mantenimiento.** [V] Repo creado 2026-03-31, 23 estrellas, 5 incidencias abiertas, último commit 2026-11-17 (agrega CODEOWNERS) (https://api.github.com/repos/fiorellarmartins/inei-microdatos). Una sola autora, estado "3 - Alpha". PyPI quedó atrás de GitHub (0.2.3 frente a 0.5.0). Mantenimiento activo pero joven; riesgo de bus factor 1.

**(c) Red.** [V] `client.py`: sesión `requests.Session`, un GET a `Consulta_por_Encuesta.asp?CU=19558` para abrir la sesión, luego POST con retraso fijo de 0,2 s entre peticiones (`delay=0.2`); sin User-Agent propio (usa el de `requests`), sin timeout en los POST/GET del cliente (el timeout de 120 s solo está en la descarga), sin reintento ni backoff en `_post`. [V] `download.py`: 4 hilos paralelos por defecto, 3 reintentos inmediatos, stream con chunks de 8 KB. Rastrear todo el portal con este esquema implica miles de peticiones; para la ENDES basta con una fracción. Desde el 2026-12-08 no se ejecutó nada contra el portal.

**(d) Escritura en disco.** [V] `download.py`: crea directorios bajo `dest`, escribe `.zip` y los borra si fallan o son inválidos; los candados por ruta evitan lecturas de archivos a medio escribir. Para subconjuntos geográficos escribe un `.geography-sources/` con zips fuente. Nada fuera de `dest` según lo leído; no se leyó `reader.py`, `variables.py`, `census.py`, `redatam.py`, `survey_geography.py` ni `cli.py` completos. [C: no leído en la fuente] para esas rutas de escritura.

**(e) Qué códigos, años y módulos asume.**
- Identificador de encuesta: la cadena `value` del `<option>` del portal (para ENDES: `'Encuesta Demográfica y de Salud Familiar - ENDES'`), enviada con `js_escape` en `_cmbEncuesta`. No es el código numérico. [V] `client.py` (`get_years`, `get_periods`, `get_modules`).
- El código numérico por año sale del enlace de descarga raspado con regex `descarga/(CSV|STATA|SPSS)/([^.]+)\.zip`; los alias (`endes`, `enaho`, etc.) son subcadenas de la etiqueta, no códigos. [V] `client.py`, `aliases.py`.
- Códigos de ENDES encontrados en el catálogo empaquetado (año: código): 1996: 32; 2000: 35; 2004: 120; 2005: 150; 2006: 183; 2007: 194; 2008: 209; 2009: 238; 2010: 260; 2011: 290; 2012: 323; 2013: 407; 2014: 441; 2015: 504; 2016: 548; 2017: 605; 2018: 638; 2019: 691; 2020: 739; 2021: 760; 2022: 786; 2023: 910; 2024: 968. Periodo "Unico" con valor `5` salvo 2008 ("Línea de Base PpR ..."). [V] `data/catalog.json` leído vía `gh api` (crawl 2026-05-19).
- Coincide con nuestros códigos conocidos 238, 260, 290, 323, 407, 441, 504, 910 y 968. Los intermedios (548, 605, 638, 691, 739, 760, 786) no están en el enunciado de la tarea, así que no se contrastan; se pueden comparar con `manifests/data.csv`.
- Cobertura: ENDES sí (hasta 2024), no solo ENAHO. Para 2009-2012 el catálogo lista solo SPSS (`csv_code` nulo), p. ej. `238-Modulo64`; para 2024 hay CSV y SPSS (`968-Modulo1629`). El código de módulo cambia de esquema (64, 65, 66... hasta 1629+ desde algún año). Esto es consistente con lo que se ve en el portal y vale como contraste. [V] `data/catalog.json` (años 2009, 2016, 2024).
- Formato "STATA/CSV/SPSS": URL `https://proyectos.inei.gob.pe/iinei/srienaho/descarga/<FMT>/<codigo>.zip`. [V] `client.py` (`DOWNLOAD_BASE`). Difiere de la ruta `.../microdatos/descarga/...` citada en el enunciado de la tarea: conviene comprobar cuál usa `fetch.R`. [C: no se contrastó contra el portal vivo]
- Para ENAHO: división de metodología anterior (<2004) y actualizada (>=2004) con `_dedup_catalog`. [V] `catalog.py`.

**(f) Riesgos.** Ver sección siguiente.

## Qué aprende pe-inei-endes de él

Para `scripts/fetch.R` (todo [V] salvo indicación):
1. Confirma el método (POST latin-1 con `escape()`; sesión iniciada con un GET a la página de entrada con `CU=19558`; cuerpo `bandera=1&_cmbEncuesta=...`). `CambiaAnio.asp` recibe además `_cmbEncuesta0` y `CambiaPeriodo` usa `_cmbTrimestre`.
2. Endpoint de documentación `CambiaPeriodoDoc.asp` con los mismos parámetros, y zips de documentos bajo `.../descarga/DocumentosZIP/<año-periodo>/<archivo>.zip` y fichas por `VerificaFicha.asp?CE=..&MO=..`. Posible fuente para el manifiesto `sources.yaml`.
3. Los códigos del portal se raspan de los enlaces de descarga, no se cablean: usar el enlace como fuente de verdad y no inferir `<codigo>-Modulo<nn>` por patrón.
4. Candado por ruta y verificación del zip tras bajar (y borrar el parcial). Nuestro `fetch.R` ya nunca sobrescribe; añadir la verificación de zip válido y reintentos con espera.
5. Nota de formato: años antiguos pueden tener solo SPSS; el fallback CSV, STATA, SPSS es una lógica útil.
6. Su `catalog.json` sirve como referencia independiente para contrastar nuestro `manifests/data.csv` (códigos y número de módulos por año); no sustituye el original. Si se usa para contrastar, respaldar copia con sha256 en la bóveda según la regla de respaldo. [P]

Para la fase 4 (Python):
- No hay razón para adoptarlo tal cual: no calcula sha256 ni escribe manifiesto, mezcla muchas encuestas y trae dependencias pesadas (pandas, pyreadstat, openpyxl, lxml). Si en la fase 4 se necesita Python, preferir un cliente mínimo propio que lea el manifiesto de R, y usar `pyreadstat` solo para leer `.sav` (comprobar versión en ese momento). [P]
- Reevaluar entonces: PyPI vs GitHub, estado de mantenimiento y si existe una versión publicada que corresponda a lo auditado.

Otros paquetes Python equivalentes (solo mencionados, no leídos más allá del resumen del buscador) [C: solo resumen de buscador]:
- perustats.inei (PyPeruStats): https://tjhon.github.io/PyPeruStats/inei/ y https://tjhon.github.io/PyPeruStats/inei/fetcher/
- enahodata (Maykol Medrano), solo ENAHO: https://maykolmedrano.github.io/software
- enaho (R, CRAN; incluye ENDES): https://cran.r-project.org/web/packages/enaho/index.html (útil para la fase R)

## Riesgos

- Paquete alfa, una autora, creado hace ocho meses; la API puede cambiar entre versiones (0.2.3 en PyPI frente a 0.5.0 en GitHub).
- Dependencia frágil del HTML y de los endpoints ASP del INEI; el parser usa regex sobre tablas (`<td>` en posiciones fijas, mínimo 7 celdas). Un cambio de maquetación rompe el catálogo en silencio (devuelve lista vacía, no error). [V] `client.py`
- Ningún control de integridad más allá de "es un zip válido": sin sha256, sin tamaño esperado, sin manifiesto. Un zip válido pero equivocado pasa.
- `except Exception` silencioso en la descarga: oculta la causa de fallos (HTTP 403, corte, disco lleno). [V] `download.py`
- Carga de red: 4 hilos paralelos por defecto, sin User-Agent propio, sin timeout en peticiones del cliente. Evitar si se replica.
- Dependencias pesadas y sin lockfile; CI sin Windows (nuestro entorno es Windows 10).
- Instrucciones en el contenido: no se detectó ninguna instrucción dirigida a agentes en README, código ni PyPI. Nota: README en español e inglés con instrucciones de instalación normales (pip install); no se siguieron.
- No se leyeron `cli.py`, `reader.py`, `variables.py`, `census.py`, `geography.py`, `redatam.py`, `survey_geography.py`; si se llegara a ejecutar, auditarlos antes (P12b). [C: no leído en la fuente]

## Veredicto y por qué

**leer-solo-referencia.** El valor está en confirmar con una segunda implementación independiente el mismo método que ya usa `fetch.R` (formulario ASP, escape latin-1, códigos raspados y no adivinados) y en el catálogo ENDES 1996-2024 como contraste de códigos. No se adopta porque (1) rompe "solo R hasta la fase 3", (2) no encaja con la bóveda ni con el manifiesto sha256, (3) es alfa con mantenimiento de una persona y con desalineación PyPI/GitHub, (4) tiene capas ajenas a ENDES (censos, geografía, redatam) que amplían la superficie a auditar. Candidato débil para la fase 4 como lector de referencia; la decisión se retoma entonces con una nueva auditoría de la versión vigente.
