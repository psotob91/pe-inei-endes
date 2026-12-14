# pe-inei-endes

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25198267.svg)](https://doi.org/10.5281/zenodo.25198267)
[![Sitio](https://img.shields.io/badge/sitio-tutorial-blue)](https://psotob91.github.io/pe-inei-endes/)
[![Licencias](https://img.shields.io/badge/licencias-MIT%20%C2%B7%20CC%20BY%204.0%20%C2%B7%20ODbL-lightgrey)](LICENSES.md)

**Una guía de campo no oficial para trabajar con la ENDES** (Encuesta Demográfica y de Salud Familiar del Perú,
2009-2024): qué variable existe en qué año, qué pregunta del cuestionario mide, cómo declarar el diseño muestral y cómo
estimar indicadores con su error estándar en R.

> **No oficial.** Este proyecto no está afiliado al Instituto Nacional de Estadística e Informática (INEI) ni a
> The DHS Program. Nada de lo que contiene es una posición de esas instituciones. Las cifras oficiales son las del INEI.

## ¿Qué quieres hacer?

| Quiero… | Empieza aquí |
|---|---|
| Saber si una variable existe en un año y en qué módulo está | [Consultar el catálogo](#consultar-el-catálogo) |
| Leer, unir y estimar con los microdatos en R | [El paquete R en 5 minutos](#el-paquete-r-en-5-minutos) y el [tutorial](https://psotob91.github.io/pe-inei-endes/tutorial.html) |
| Saber cómo unir años, qué hacer con estratos de una sola UPM o con el índice de riqueza | [Pautas](https://psotob91.github.io/pe-inei-endes/pautas.html) |
| Saber qué tan verificado está un indicador | [Tablero de cobertura](https://psotob91.github.io/pe-inei-endes/tablero.html) |
| Que Claude Code me ayude con la ENDES | [Plugin para Claude Code](#plugin-para-claude-code) |
| Citar este trabajo | [Cómo citar](#cómo-citar) |

## Consultar el catálogo

El catálogo son archivos CSV en [`catalog/`](catalog/): se pueden abrir en Excel o leer directo desde GitHub, sin
descargar microdatos. Por ejemplo, en qué años y módulos está la variable `QS700A`:

```r
library(data.table)
base <- "https://raw.githubusercontent.com/psotob91/pe-inei-endes/main/catalog/"
disp <- fread(paste0(base, "availability.csv"))
disp[variable == "QS700A", .(year, file, n)]
```

| Archivo | Qué responde |
|---|---|
| [`availability.csv`](catalog/availability.csv) | ¿La variable existe en ese año y módulo? ¿Cuántos casos y cuántos perdidos tiene? |
| [`lineage.csv`](catalog/lineage.csv) | ¿Qué pregunta del cuestionario mide, con fuente y página? |
| [`levels.csv`](catalog/levels.csv) | ¿Qué códigos y etiquetas tiene? (celdas menores de 10 enmascaradas) |
| [`modules.csv`](catalog/modules.csv) | ¿Qué módulos hay cada año y qué contienen? |
| [`concordance.csv`](catalog/concordance.csv) | ¿Cómo se corresponde con el estándar DHS? |

Más detalle en [`catalog/README.md`](catalog/README.md).

## El paquete R en 5 minutos

```r
# install.packages("remotes")
remotes::install_github("psotob91/pe-inei-endes", subdir = "r")
library(peineiendes)

vault <- endes_example_vault()   # datos sintéticos para practicar: no son cifras de la ENDES
mujeres <- endes_read(2019, "REC0111", c("CASEID", "V001", "V005", "V012", "V015", "V022", "V023", "V024", "V025"), vault)
dis <- endes_design(mujeres, "women")   # pesos, estratos y conglomerados según la convención del catálogo
```

El flujo es siempre el mismo: **leer** (`endes_read`), **unir** (`endes_merge`), **declarar el diseño**
(`endes_design`) y **estimar** con su error estándar (`survey` y `endes_ci`). Hay siete indicadores listos
(`endes_ind_tgf`, `endes_ind_mortalidad` y cinco de salud mental del cuestionario de salud). El
[tutorial](https://psotob91.github.io/pe-inei-endes/tutorial.html) lo recorre paso a paso.

**Con microdatos reales:** bájalos del portal del INEI (el script [`scripts/fetch.R`](scripts/fetch.R) lo hace y
comprueba cada archivo contra [`manifests/data.csv`](manifests/data.csv)) y pon la ruta de tu carpeta en
`paths.local.yaml` (plantilla: [`paths.example.yaml`](paths.example.yaml)). Este repo no trae microdatos.

## Plugin para Claude Code

```text
/plugin marketplace add psotob91/pe-inei-endes
/plugin install pe-inei-endes@unofficial-pe-inei-catalog
```

Trae tres skills: `endes-reference` (qué variable, año o módulo), `endes-code` (programar con el paquete) y
`endes-methods` (pautas de método). No trae microdatos ni hooks. Para fijar la versión, usa la etiqueta `v0.3.2` en
`extraKnownMarketplaces` del `.claude/settings.json` de tu proyecto.

## Qué tan confiable es

- **Todo número sale de un script del repo**; nada se escribe a mano.
- Las afirmaciones llevan marca: **[V]** verificada en la fuente y página citadas; **derived** calculada por un script;
  **[C: motivo]** sin verificar todavía; **[P]** propuesta.
- Cada indicador tiene un **nivel de evidencia**. Hoy (v0.3.0): cuatro de salud mental coinciden con una cadena
  independiente escrita en Stata, pero el INEI no publica su cifra para compararla; tres (fecundidad, mortalidad y
  síntomas depresivos) siguen con discrepancias abiertas frente al informe oficial. Detalle en el
  [tablero](https://psotob91.github.io/pe-inei-endes/tablero.html) y en [`docs/fase3/coverage.md`](docs/fase3/coverage.md).
- Las [pautas](guidance/) son recomendaciones de este catálogo, no reglas del INEI ni del DHS.
- Las dudas que el catálogo no puede resolver están en [`queries/queries.yaml`](queries/queries.yaml).

## Qué no hay aquí

- **Microdatos ni documentos del INEI o del DHS.** Se enlazan y se citan con página ([`manifests/sources.yaml`](manifests/sources.yaml)), no se republican.
- **Datos de The DHS Program.** Todos los microdatos del catálogo vienen del INEI.
- **Registros individuales, coordenadas ni celdas pequeñas** de personas ([`LEGAL.md`](LEGAL.md)).

## Cómo citar

Soto-Becerra, P. (2026). *pe-inei-endes: catálogo no oficial de la Encuesta Demográfica y de Salud Familiar (ENDES)
del Perú* [Software]. Zenodo. https://doi.org/10.5281/zenodo.25198267

- Ese es el DOI de concepto: cubre todas las versiones y lleva siempre a la última.
- Si necesitas citar **la versión exacta** que usaste (recomendable en un artículo), usa su DOI: v0.3.0 es
  https://doi.org/10.5281/zenodo.25198268; las siguientes aparecen en la página de Zenodo.
- Formato legible por máquina: [`CITATION.cff`](CITATION.cff) (GitHub ofrece «Cite this repository» con APA y BibTeX).
- **Cita también los datos del INEI** como indica [`LEGAL.md`](LEGAL.md) («Cómo citar»), con fecha de descarga, y la
  fuente original con su página si reutilizas una afirmación de las fichas.

## Licencias

Código bajo MIT, contenido propio bajo CC BY 4.0 y catálogo derivado de los microdatos bajo ODbL 1.0. Qué licencia
tiene cada carpeta: [`LICENSES.md`](LICENSES.md). Condiciones de uso de los datos y cuestiones legales: [`LEGAL.md`](LEGAL.md).
Qué partes son estables y cómo se versionan: [`INTERFAZ.md`](INTERFAZ.md).

## Mapa del repositorio

| Carpeta | Qué contiene |
|---|---|
| [`catalog/`](catalog/) | Catálogo de variables por año (generado por script, probado por `scripts/catalog_check.R`) |
| [`r/`](r/) | Paquete R `peineiendes` |
| [`stata/`](stata/) | Cadena independiente en Stata, un `.do` por indicador; salida agregada en `stata/out/` |
| [`indicators/`](indicators/) | Especificación de cada indicador |
| [`guidance/`](guidance/) | Pautas de método |
| [`knowledge/`](knowledge/) | Fichas con fuente y página |
| [`learn/`](learn/) | Sitio y tutorial (Quarto) |
| [`skills/`](skills/), [`evals/`](evals/) | Plugin para Claude Code y sus pruebas |
| [`scripts/`](scripts/), [`manifests/`](manifests/) | Descarga, extracción y construcción del catálogo; registro de cada archivo con URL y sha256 |
| [`docs/`](docs/) | Diseño, revisiones, decisiones e informes de cada fase |

### Reproducir el catálogo desde cero

Requisitos: R con `data.table`, `haven`, `yaml`, `digest` y `pdftools`, y unos 0,7 GB para los zips del INEI.

```bash
Rscript scripts/fetch.R             # muestra LEGAL.md, pide aceptarlo y baja los zips a tu carpeta privada
Rscript scripts/extract_sources.R   # extrae los PDF de los zips y registra manifests/sources.yaml
Rscript scripts/catalog_check.R     # prueba las reglas del catálogo (--sin-boveda para las que no leen microdatos)
```

Después, los scripts `scripts/catalog_*.R` regeneran `catalog/`; qué script produce cada archivo está en
[`manifests/derived.csv`](manifests/derived.csv). `fetch.R` nunca sobrescribe un archivo ya bajado.

## Historia del repositorio

Este repositorio público nace en **v0.3.0** de una instantánea (un solo commit) del repositorio privado de desarrollo,
que se conserva como archivo con la historia completa de las fases 0 a 3. Por eso **los SHA de commit citados en
`docs/decisions/`, `ESTADO.md` y `CHANGELOG.md` apuntan a ese archivo, no a este repo**; las decisiones, fechas y textos
literales sí están aquí. Quedaron fuera de la instantánea solo los borradores de cartas al INEI sin enviar.

## Colaborar

Sugerencias y errores: abre un *issue*. Si eres un agente o vas a contribuir código, lee antes [`CLAUDE.md`](CLAUDE.md)
(reglas del proyecto) y [`ESTADO.md`](ESTADO.md) (fase actual y próxima sesión); las decisiones del proyecto están en
[`docs/decisions/`](docs/decisions/) con su texto literal. Hoja de ruta: fase 3 (validación y publicación) en cierre;
fase 4 (servidor MCP, Python y paquetes) planificada ([`docs/plan-endes-commons-v0.md`](docs/plan-endes-commons-v0.md)).
