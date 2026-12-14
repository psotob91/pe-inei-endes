# Revisión legal y escaneo de celdas pequeñas antes de la primera versión pública (fase 3, S6)

Fecha: 2026-12-14 (Opus 5.5). Decisiones de origen: F3A-12 (revisión antes de publicar) y F3A-13 (repo público desde una
instantánea, DOI). No es asesoría legal: es una lectura del repo contra `LEGAL.md`, `LICENSES.md` y las decisiones
EMP-7, FC-7 y FC-8. Marcas: **[V]** fuente leída; **derived** sale de un script o comando de esta sesión; **[C: motivo]**;
**[P]** propuesta para Percy (puerta `fase3-publicacion`).

## 1. Qué se revisó y con qué

| Revisión | Cómo | Resultado |
|---|---|---|
| R4b (celdas < 10 en `catalog/levels`) | `Rscript scripts/catalog_check.R` con bóveda | derived: VERDE, 0 reglas con falla (R4b OK, R21 OK) |
| Conteos 1-9 en los CSV versionados fuera de `catalog/levels` | `Rscript scripts/fase3_escaneo_celdas.R` → `docs/fase3/publicacion/escaneo_celdas.csv` | derived: 67 CSV, 31 columnas con valores 1-9 en 19 archivos; clasificación abajo |
| Coordenadas | `git grep` de pares lat/long de Perú con ≥ 4 decimales | derived: ninguna |
| Datos personales | `git grep` de correos, DNI, teléfonos | derived: solo marcadores `[nombre, DNI, correo…]` en las cartas; ningún dato real |
| Binarios y PDF de terceros | `git ls-files` por extensión; `.gitignore`; hook `guard_publish` | derived: ningún PDF, `.sav`, `.zip` ni ofimática en git |
| Canal de los microdatos | `manifests/data.csv`, columna `channel` | derived: 150 `portal` y 1 `datos_abiertos`; ningún archivo bajado de DHS, así que el catálogo no deriva de datos DHS |
| Texto de terceros | `git grep` de avisos de copyright; fichas con citas «literal parcial» | derived: solo menciones en las auditorías P12b; las fichas citan frases breves con fuente y página |

## 2. Celdas pequeñas: clasificación (criterio FC-7 de `LEGAL.md`)

**Sin problema (no son conteos de personas u hogares, o son diagnóstico nacional por año que FC-7 deja sin máscara):**
`catalog/availability.csv` (perdidos y valores distintos por variable y año, nacional), `catalog/modules.csv` (n de
variables), `docs/fase2/*` y `docs/revision/fase2_*` (ya listados en FC-7), `rv01_muestra_lineage.csv` y
`rv16_pesos_conglomerado.csv` (tamaños de muestra de auditoría y número de estratos), `profiles/definition_changes_summary.csv`,
`profiles/dhs_vs_endes_variables.csv`, `profiles/ubigeo_candidates.csv` (conteos de variables o etiquetas),
`profiles/ubigeo_distrito99_vs_peso.csv` (ya en FC-7; `deps_dist99` es el número de departamentos, no un código).
`stata/out/` y `docs/fase2/qsresult_peso.csv` ya enmascaran como `<10` (derived).

**Dudosos, para Percy [P]:**

| Archivo | Qué contiene | Por qué es dudoso |
|---|---|---|
| `profiles/ubigeo_codigo99_pruebas.csv` | conglomerados por año en un distrito concreto (Junín, provincia 06: `conglomerados_d99` = 1-5, `conglomerados_Satipo_1206_otros_distritos` = 4-7) | conteo desagregado por **distrito**. Son conglomerados (10-15 hogares cada uno), no personas, pero FC-7 dice que un diagnóstico desagregado por geografía «deja de ser diagnóstico» |
| `profiles/ubigeo_codigo99_p5b.csv` | `n_conglomerados_con_coord` = 1-2 y medianas de distancia en km por distrito (120603, 120604, 120606) | geografía fina más una distancia derivada de las coordenadas; las coordenadas no se publican (secreto estadístico, `LEGAL.md`) |
| `profiles/ubigeo_validacion_codigos.csv` | UBIGEO inexistentes o legados por año (30 filas) | revela que la muestra de un año tocó un distrito concreto; sin conteos, riesgo bajo |
| `docs/revision/rv17_coordenadas.csv` | conglomerados fuera de su polígono por área (urbano/rural) y año: 1-9 en varias celdas | geografía gruesa (área) y unidades conglomerado; sin coordenadas |
| `knowledge/derived/ubigeo-por-anio.md`, fila de 120609 | «25 hogares, 1 conglomerado» en un distrito en 2013 | 25 hogares no es < 10, pero es un conglomerado identificable por distrito y año |
| `docs/revision/fase2_csmc_universo.csv`, `qs707_cod8` | personas con código 8 en QS707 por año, nacional (3-29) | es un código de respuesta del cuestionario de salud, nacional por año; lo leo como «código fuera de rango» de FC-7 (sin máscara) |

Lectura [P]: los cuatro primeros archivos son útiles para el trabajo interno (Q028, Q029, Q033) pero no para el
usuario del catálogo, y son lo único del repo que baja a distrito con conteos pequeños. Recomiendo **dejarlos fuera de
la instantánea pública** (siguen en el archivo privado) y quitar de la ficha la frase de 120609 o redondearla a
«un conglomerado». `qs707_cod8` queda como diagnóstico.

## 3. Hallazgos legales de fondo

1. **Historia con conteos pequeños (FC-8).** d91874e y 48a400b los contienen [V: `LEGAL.md`]. Una instantánea con un
   solo commit raíz no los lleva: FC-8 se resuelve con F3A-13 sin reescribir la historia del repo privado.
2. **Cartas al INEI sin enviar.** `queries/lotes/envio/*.txt` y `queries/lotes/lote-0{1,2}.md` son borradores de
   correspondencia; solo tienen marcadores, no datos personales (derived). `LEGAL.md` dice que el repo nunca publica
   correspondencia. [P] Publicar los borradores antes de enviarlos adelanta al INEI lo que se le va a preguntar; no
   hay daño legal visible, pero sí una cortesía institucional. Recomiendo excluir `queries/lotes/envio/` de la
   instantánea y dejar `lote-0*.md` (son el registro de dudas, ya citado en todo el repo).
3. **Archivos internos del agente.** `CLAUDE.md`, `ESTADO.md`, `LECCIONES.md`, `docs/prompts/` y `docs/decisions/`
   llevan rutas de Windows de la máquina de Percy (`C:\Users\Usuario\…`, `C:\unofficial-pe-inei-catalog\…`) y su
   usuario de GitHub. No son datos sensibles; son la trazabilidad del proyecto y se publican (F3A-13 ya prevé que los
   SHA citados apuntan al archivo privado).
4. **`LICENSES.md` no cubre todas las carpetas.** Faltan `stata/` (código), `stata/out/` (estimaciones agregadas),
   `learn/`, `evals/`, `skills/` (el texto ya está como «texto de las skills»), `indicators/` (está) y `r/` (tiene su
   propio `LICENSE` MIT). [P] Asignar sin cambiar ninguna licencia de EMP-7: `stata/*.do` → MIT; `stata/out/`, `learn/`
   y `evals/` → CC BY 4.0 (contenido propio, como `docs/`).
5. **Avisos de privacidad del README.** El README dice «el repo es privado hasta la fase 3» y describe la fase 1 como
   actual. Hay que reescribirlo para la versión pública: aviso no oficial, qué es estable, licencias, cómo citar, y
   que los SHA de `decisions.json`, `ESTADO.md` y los registros apuntan al archivo privado.
6. **CITATION.cff** no tiene `version` ni `date-released`; se completan en v0.3.0.
7. **Dudas Q001-Q004** siguen abiertas y acotadas (F3A-2): nada de lo que se publica depende de su respuesta.
8. **Datos de DHS.** Ningún archivo del manifiesto viene del canal DHS (derived), así que la regla «DHS nunca sale de la
   bóveda» no toca el catálogo. Los manuales de DHS se citan con página y no se republican.

## 4. Zenodo y GitHub (F3A-13)

- Zenodo archiva y da un DOI nuevo **cada vez que se crea un release de GitHub**, y solo accede a repos públicos
  [V: GitHub Docs, «Referencing and citing content», https://docs.github.com/en/repositories/archiving-a-github-repository/referencing-and-citing-content,
  leída 2026-12-14]. El orden es: repo público → Percy activa el repo en Zenodo → release v0.3.0.
- Que Zenodo lea `CITATION.cff` (o `.zenodo.json`, con precedencia) y que dé además un DOI de concepto para todas las
  versiones: [C: memoria del modelo; las páginas de ayuda de Zenodo dieron HTTP 404 el 2026-12-14]. Percy lo ve al activar.

## 5. Qué no se revisó

- Los `.md` de `docs/` no se escanearon de forma exhaustiva en busca de conteos 1-9 en tablas por geografía; solo con
  búsquedas dirigidas (ubigeo, distrito, conglomerado, Satipo) [C: escaneo de .md parcial].
- No hubo revisión de un abogado; esto es una lectura técnica de normas ya citadas en `LEGAL.md`.

## 6. Lo que decidió Percy (puerta `fase3-publicacion`, 2026-12-14)

Registro textual: `docs/decisions/fase3-publicacion_decisiones.md`. PUB-1 y PUB-3 a PUB-7: «propuesta». PUB-2: «otra»
(los perfiles de ubigeo y `rv17_coordenadas` se publican tal cual; texto literal en el registro y en `LEGAL.md`). La
instantánea excluye solo lo de `config/instantanea_excluir.txt` (PUB-3). FC-8 queda resuelta por la instantánea: los
commits d91874e y 48a400b solo viven en el archivo privado.
