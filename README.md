# pe-inei-endes

Catálogo, base de conocimiento y caja de herramientas **no oficial** sobre la Encuesta Demográfica y de Salud
Familiar (ENDES) del Perú, 2009-2024: qué variable existe en qué año y qué pregunta mide, cómo se declara el diseño
muestral, indicadores implementados en R y verificados contra una cadena independiente en Stata, pautas para
decisiones que no tienen respuesta oficial, y un plugin con skills para agentes (Claude Code).

> **Aviso.** Repositorio no oficial, sin afiliación con el Instituto Nacional de Estadística e Informática
> (INEI) ni con The DHS Program (ICF/USAID). Nada de lo que contiene es una posición oficial de esas instituciones;
> las pautas de `guidance/` son del catálogo, aunque estén `approved`. No es asesoría legal: ver [`LEGAL.md`](LEGAL.md).
> Licencias por carpeta: [`LICENSES.md`](LICENSES.md) (código MIT, contenido CC BY 4.0, catálogo ODbL 1.0).
> Qué es estable y cómo se versiona: [`INTERFAZ.md`](INTERFAZ.md).

## Historia y archivo

Este repositorio público nace en **v0.3.0** de una instantánea (un solo commit raíz) del repositorio privado de
desarrollo, que queda como archivo con la historia completa de las fases 0 a 3 (F3A-13, PUB-1). Por eso **los SHA de
commit citados en `docs/decisions/decisions.json`, `ESTADO.md`, `CHANGELOG.md` y los registros `docs/decisions/*.md`
apuntan a ese archivo privado, no a este repo.** Las decisiones, fechas y textos literales sí están aquí. El desarrollo
sigue en este repositorio. Quedaron fuera de la instantánea solo los borradores de cartas al INEI sin enviar (PUB-3).

## Qué hay

| Pieza | Dónde | Estado (v0.3.0) |
|---|---|---|
| Catálogo de variables por año, disponibilidad, niveles (celdas < 10 enmascaradas), linaje a la pregunta del cuestionario, módulos, llaves y diseño, concordancia con DHS | [`catalog/`](catalog/) | 2009-2024, generado por script; `scripts/catalog_check.R` lo prueba |
| Fichas con fuente y página | [`knowledge/facts/`](knowledge/facts/), [`knowledge/derived/`](knowledge/derived/) | 7 `fact`, 2 `derived` |
| Paquete R `peineiendes`: leer, unir, declarar el diseño, estimar | [`r/`](r/) | funciones Estables y Provisionales en `INTERFAZ.md` |
| Indicadores con nivel de evidencia | [`indicators/`](indicators/), [`docs/fase3/coverage.md`](docs/fase3/coverage.md) | 7: cuatro de CSMC en E3 parcial (coinciden con Stata, sin cifra oficial que replicar), tres en E2 |
| Cadena independiente en Stata | [`stata/`](stata/) | un `.do` por indicador; salida agregada en `stata/out/` |
| Pautas (unir años y pesos, UPM únicas, índice de riqueza) | [`guidance/`](guidance/) | G-001 a G-003 `approved` |
| Plugin con tres skills: `endes-reference`, `endes-code`, `endes-methods` | [`skills/`](skills/), [`.claude-plugin/`](.claude-plugin/) | evals en [`evals/`](evals/) y [`docs/evals/`](docs/evals/) |
| Tutorial y sitio | [`learn/`](learn/) | Quarto, sobre una bóveda sintética (sin microdatos) |
| Dudas y consultas al INEI | [`queries/queries.yaml`](queries/queries.yaml) | 55 entradas |

## Qué no hay

- **Microdatos ni PDF.** Viven en una bóveda privada fuera del repo; `.gitignore` y el hook `guard_publish` impiden su
  entrada. Cada usuario los baja del portal del INEI (los scripts lo hacen; `manifests/data.csv` da URL y sha256).
- **Documentos del INEI o de DHS.** Se enlazan y se citan con página (`manifests/sources.yaml`), no se republican.
- **Datos de The DHS Program.** Todos los microdatos del catálogo vienen del INEI.
- **Coordenadas, registros individuales ni celdas pequeñas** de personas (`LEGAL.md`).

## Instalar el plugin

En Claude Code:

```text
/plugin marketplace add psotob91/pe-inei-endes
/plugin install pe-inei-endes@unofficial-pe-inei-catalog
```

Fija la versión con la etiqueta (`v0.3.0`) en `extraKnownMarketplaces` de `.claude/settings.json` de tu estudio. El
plugin no trae microdatos ni hooks.

## Paquete R

```r
# install.packages("remotes")
remotes::install_github("psotob91/pe-inei-endes", subdir = "r")
library(peineiendes)
vault <- endes_example_vault()   # bóveda sintética para probar sin microdatos
```

Con microdatos reales, la ruta de tu bóveda va en `paths.local.yaml` (plantilla: `paths.example.yaml`).

## Cómo reproducir el catálogo

Requisitos: R con `data.table`, `haven`, `yaml`, `digest` y `pdftools`, y unos 0,7 GB para los zips del INEI. Desde la
raíz del repo:

```bash
Rscript scripts/fetch.R             # muestra LEGAL.md y pide aceptarlo; baja los zips a tu bóveda
Rscript scripts/extract_sources.R   # PDF de los zips -> bóveda; manifests/sources.yaml
Rscript scripts/catalog_check.R     # reglas del catálogo (--sin-boveda para las que no leen microdatos)
```

Después, los scripts `scripts/catalog_*.R` regeneran `catalog/`; qué script produce cada archivo y de qué entradas está en
`manifests/derived.csv`. `fetch.R` nunca sobrescribe: si el zip existe, compara su sha256 con el manifiesto.

## Cómo citar

- **Este repo:** [`CITATION.cff`](CITATION.cff) (el DOI de Zenodo se añade al publicar v0.3.0).
- **Datos:** cita al INEI como indica [`LEGAL.md`](LEGAL.md) («Cómo citar»), con canal y fecha de descarga.
- Si reutilizas una afirmación de las fichas, cita también la fuente original y su página.

## Para agentes y colaboradores

Lee [`CLAUDE.md`](CLAUDE.md) (reglas duras y hooks) y [`ESTADO.md`](ESTADO.md) (fase, puertas y próxima sesión) antes de
trabajar. Marcas usadas en todo el repo: **[V]** verificado en la fuente y página citadas; **derived** sale de un
script del repo; **[C: motivo]** sin verificar; **[P]** propuesta. Las decisiones del proyecto están en
[`docs/decisions/`](docs/decisions/), con su texto literal.

Hoja de ruta: fase 3 (validación y publicación) en curso; fase 4 (MCP, Python y paquetes) planificada. Detalle en
[`docs/plan-endes-commons-v0.md`](docs/plan-endes-commons-v0.md) (instantánea fechada del plan rector).
