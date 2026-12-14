---
id: fase1-diseno-sesionA
status: propuesta (puerta fase1-diseno abierta; nada de esto se construye hasta que Percy decida)
authored: 2026-11-12
authored_by: "opus 5.5 high (sesión principal); revisión del arnés: subagente sonnet 5.5 (solo lectura)"
---

# Fase 1, sesión A: diseño del catálogo ENDES

Marcas: [V] leído en la fuente citada; [C: motivo] sin verificar; [P] propuesta; `derived` = sale de un script del repo.
Este documento **propone**; las decisiones están en la puerta `fase1-diseno` (`docs/decisions/decisions.json`, registro
`docs/decisions/fase1-diseno_decisiones.md`). Ninguna cifra de aquí la escribe el modelo: cada una cita su script.

## 0. Entradas leídas

- Repo: `CLAUDE.md`, `ESTADO.md` (puerta `protocols-a-delivered: yes`), `README.md`, D0-0 a D0-14, Q001-Q033,
  las seis fichas (`knowledge/facts/*.md`, `knowledge/derived/ubigeo-por-anio.md`), plan §2, §2h y la fila «1 Inventario
  y catálogo» de §3 (la instantánea `docs/plan-endes-commons-v0.md` es igual a la fuente viva salvo la cabecera).
- Protocolo de nivel A de CSMC: copia idéntica en la bóveda (`percy-csmc-protocol-a-ensap` en `manifests/sources.yaml`,
  sha256 verificado contra el original **antes** de extraer); texto con `scripts/protocol_to_text.R` a
  `<bóveda>/endes/sources/_txt/` (local). Contexto: `ESTADO.md`, `decisiones.yaml` y `04_protocol/ledger.md` del repo
  `csmc-mental-health` (solo lectura; no se modificó nada).
- Arnés `C:\health-research-workspace` (regla de `CLAUDE.md`), revisado por subagente: **no existe** ningún esquema de
  catálogo o codebook, inventario de bases, lector de ENDES, verificador de afirmaciones como artefacto ni ejecutor de
  la lista P12b. Existe: el tracker global `/decisiones` (en uso; se usa aquí), la lista P12b como borrador en
  `plan-arnes-v0.md:1044-1059` (pensada para skills prestados) y el esquema de *ledger* de afirmaciones de
  `csmc-mental-health/04_protocol/ledger.md` (útil para el verificador futuro). `hrsh-core` no existe.

## 1. Qué fija el protocolo A de CSMC para el catálogo [V: protocolo 2.4, Anexos 1, 4 y 6]

Pregunta del estudio: efecto de abrir un CSMC en el distrito sobre el tratamiento por depresión en 12 meses (707) en la
población de 15+, ENDES 2014-2024, DiD escalonado. **El catálogo no estima nada de eso**: solo documenta, por año, las
variables que el estudio necesita, sin cruzarlas (plan §2d). La exposición (fecha de apertura del CSMC) no está en ENDES:
viene de la lista del MINSA (solicitud N.º 26-013199). Del lado de ENDES, la unión es el **distrito por código**.

Lista semilla: `config/priority_vars_csmc.csv` (28 ids con su rol y la sección del protocolo). Presencia por año:
`scripts/priority_vars_presence.R` → `profiles/priority_vars_csmc_presence.csv` (solo metadatos de
`profiles/dictionary_long.csv`).

| rol | ids | qué dice el script (derived) | pendiente |
|---|---|---|---|
| desenlace primario | 707 (QS707) | en CSALUD01 los 11 años 2014-2024 | lineage [V] con página por año |
| secundarios | 700 A-I, 701-703, 704-706, 708 | 700/707 en todos los años; QS708 una variable hasta 2022 y QS708_* desde 2023; QS708X solo 2014-2018 | regla de armonización de 708 (la fija el estudio; el catálogo da el mapa de códigos por año) |
| exploratorios | 730-731, consumo de alcohol, violencia | 730-731 en todos los años, con la misma desagregación que 708; **violencia: módulo no descargado** | F1-1 |
| control negativo | presión, glucosa, Papanicolaou | variables candidatas en todos los años | [C: inferido de diccionario] qué pregunta y qué población; lineage |
| covariables | sexo, edad, educación, seguro, lengua y etnia, área, departamento, riqueza, región natural, altitud | casi todas en todos los años; lengua y etnia desde 2017; algunas ausencias aparentes (abajo) | **modo de entrevista: ninguna variable** (consulta al INEI) |
| diseño | peso de salud 15+, QHCLUSTER, HV022, HHID | el peso cambia de nombre: `Peso_may15años` 2014, `PESO15_AJUS` 2015, `PESO15_AMAS` 2016-2022 y 2024, `Peso15_amas` 2023 | ¿normalizado o factor de expansión? (Q020) |
| geografía | UBIGEO, SHPROVIN, SHDISTRI | piezas en todos los años | D0-12: 120699 → Pangoa 120606 con dos sensibilidades obligatorias |

Observaciones para Percy (no son decisiones del catálogo):
- **Seguro de salud**: el protocolo (2.4.3) lo lista como covariable; D0-1 decía «No ajustar: seguro». El catálogo lo
  incluye con rol `covariable-en-disputa`; la decisión es del estudio.
- **Ausencias aparentes** (`HV022` en RECH0 2016; `HV270/HV271` en 2015-2016; `UBIGEO` de RECH0 en 2018): probablemente
  son diferencias de mayúsculas o de nombre de archivo, porque el script distingue mayúsculas
  [C: sin revisar el .sav]. Es exactamente lo que `catalog/variables` debe normalizar (nombre en mayúsculas más el nombre
  original), así que se resuelve en la sesión B, no a mano.
- **Desde 2023 el INEI añade el año al nombre del archivo** (`CSALUD01_2023`): el catálogo necesita un archivo canónico.

Indicadores prioritarios a E1 en la fase 1 [P]: (1) tratamiento por depresión en 12 meses, 15+; (2) puntaje de 9 ítems y
síntomas con corte ≥ 10 y ≥ 15 (las dos definiciones documentadas, sin elegir: Q017); (3) brecha de tratamiento entre
sintomáticos de 12 meses; (4) tratamiento en establecimiento del MINSA (708, mapa por año); (5) tratamiento por consumo
de alcohol (730). E1 = definición con fuente y página más `spec.yaml` escrito; la implementación (E2) es de la fase 2.
El de El Niño entra como lote posterior.

## 2. Estructura propuesta [P] (F1-2)

```
catalog/                       generado por script; nunca a mano (plan §2 regla 5)
  README.md                    esquema de cada tabla (columnas, tipos, claves, de qué script sale)
  surveys.yaml                 uno por año: código del portal, marco, trabajo de campo, modo, población objetivo,
                               cuestionarios; une surveys_facts.yaml (curado, con fuente y página) + métricas derived
  surveys_facts.yaml           solo hechos de las fichas técnicas, cada campo con source id + página
  modules.csv                  año × archivo físico → archivo canónico, unidad (hogar, persona, mujer, niño, salud 15+),
                               llave, peso, conglomerado y estrato que corresponden (con fuente)
  variables.csv                año × archivo canónico × variable (mayúsculas + nombre original) × etiqueta × tipo ×
                               códigos × perdidos SPSS  (reemplaza a profiles/dictionary_long.csv)
  availability.csv             año × archivo × variable: n, % perdido (sistema y usuario), n distintos, all-missing,
                               constant. Solo marginales
  lineage.csv                  variable × años → pregunta (número, texto parafraseado, source id, página),
                               kind = direct | derived | unknown, estado = candidate | verified
  concordance.csv              variable ENDES ↔ nombre Recode DHS-VI / DHS-VII: same-name | renamed | endes-only, con
                               página del mapa; compara códigos además de nombres (Q026)
config/priority_vars_<estudio>.csv   lista semilla por protocolo (la de CSMC ya existe)
indicators/<id>/spec.yaml      solo los prioritarios, a E1
queries/queries.yaml           + queries/lotes/lote-01.md (borrador de la carta; el original enviado va a la bóveda)
docs/audit/p12b_<pieza>.md     una ficha por código ajeno auditado
tools/inventario/              Shiny local (F1-8); no se publica
scripts/catalog_*.R            un script por tabla; scripts/catalog_check.R valida claves y referencias cruzadas
```

Reglas que el diseño respeta: nada por registro (ni UBIGEO por hogar, ni coordenadas) entra a `catalog/`; `levels`
sigue ocultando celdas < 10; la regla de 120699 vive en `guidance/` como regla de análisis, no como cambio de código
(D0-12); las coordenadas no se usan para el distrito (unión por código).

## 3. Cómo se construye cada tabla [P]

| tabla | insumo | método | riesgo y control |
|---|---|---|---|
| `variables` | los 308 .sav ya perfilados (+ los que entren en F1-1) | `haven::read_sav(user_na = TRUE)` solo metadatos; nombre en mayúsculas + original; prueba de `encoding` | etiquetas en inglés en 2014 y codificación latin-1: se registra `encoding` usado |
| `availability` | los mismos .sav | marginales de **todas** las variables (F1-3), por año y archivo | texto libre: solo n y % perdido, sin valores |
| `modules` | `manifests/data.csv` + diccionario + fichas | script + tabla curada de pesos y llaves por año | el nombre del peso cambia por año: se toma del .sav y se contrasta con la ficha |
| `surveys` | `knowledge/facts/diseno-y-pesos.md` → `surveys_facts.yaml` | hechos copiados con fuente y página; métricas por script | un hecho sin página no entra |
| `lineage` | cuestionarios y diccionarios (`_txt/`), mapas Recode | **semiautomático** (F1-4): candidato por convención de nombre (QSnnn → pregunta nnn; Recode → manual DHS) y búsqueda de la etiqueta en el cuestionario; revisión con página solo para las prioritarias | lo no revisado queda `candidate`, nunca `verified` |
| `concordance` | `profiles/dhs_vs_endes_variables.csv` | ampliar `scripts/dhs_vs_endes.R` (Q026): nombres antiguos y comparación de códigos | un nombre igual no prueba el mismo contenido |

## 4. Primer lote de consultas al INEI [P] (F1-6)

Criterio: lo que solo el INEI puede responder y bloquea a CSMC o al catálogo, tras agotar fuentes públicas (plan §2e).

| # | consulta | base |
|---|---|---|
| 1 | Cómo identificar en el microdato 2020-2021 las entrevistas telefónicas (por persona u hogar), y qué secciones del Cuestionario de Salud se aplicaron por teléfono | Q016 + nueva Q034 (derived: no hay variable de modo) |
| 2 | Si los factores de ponderación (HV005, V005 y el peso de salud 15+) son factores de expansión o están normalizados; si están calibrados y a qué proyecciones; por qué el peso de salud cambia de nombre en 2014, 2015 y 2023 | Q014, Q020, nueva Q035 |
| 3 | Nombre oficial del instrumento de 9 ítems y punto de corte que usa el INEI en sus informes | Q017 |
| 4 | Qué significa el distrito 99 de Satipo (120699) en 2009-2020 | Q033 |
| 5 | Política de anonimización del microdato público: qué se suprime o perturba; nivel y desplazamiento de las coordenadas | Q012 (incluye Q021) |
| 6 | Efecto de los cambios de marco (2007, SISFOH, mixto 2020, CPV 2017) en la comparabilidad entre años | Q007 |
| 7 | Licencia: si la ODbL de datos abiertos alcanza a los archivos del portal y a los años 2015, 2017 y 2019, y la licencia de la documentación | Q001, Q003, Q004 |

Canal [C: no verificado esta sesión]: mesa de partes virtual del INEI para la consulta técnica; Ley 27806 solo para
documentos que ya existen (documento de anonimización, metodología de pesos). Lo envía Percy; el agente redacta el
borrador en `queries/lotes/lote-01.md` y archiva el cargo y la respuesta en la bóveda (`endes/correspondence/`).

## 5. Auditoría del código existente [P] (F1-7)

Candidatos (plan §1.3): DHS Program Code Share (`DHSProgram` en GitHub, R y Stata de la Guide), `rdhs`, paquetes ENDES
en CRAN o GitHub (`ENDES.PE` y otros, [C: existencia sin verificar]), `inei-microdatos` (PyPI; solo lectura, no se adopta
antes de la fase 4), y `survey`/`srvyr`. La P12b del arnés es para skills; se propone ampliarla para código (licencia,
mantenimiento, red, escritura en disco, pruebas, qué variables asume) y llevar esa ampliación al arnés como pieza común.
Salida: una ficha por pieza con veredicto usar / adaptar / descartar. El código se **lee**; no se ejecuta sin la ficha.

## 6. Inventario interactivo local [P] (F1-8; nota de Percy del 2026-11-11 en `ESTADO.md`)

Shiny local en R (`tools/inventario/app.R`): vista año × módulo, panel de detalle (ruta, codebook, cuestionario, enlace
oficial, cita, licencia, sha256) y árbol crudo → intermedio; el botón «abrir carpeta» usa `shell.exec()` sobre la ruta de
la bóveda. Lee solo manifiestos y `catalog/`, con una capa de adaptador para que pueda promoverse a `hrsh-core` (en el
arnés no hay nada equivalente). Las bases intermedias se registran en `manifests/derived.csv` (qué script, desde qué crudas).

## 7. Sesiones de la fase 1 [P] (F1-9)

| sesión | contenido | modelo · esfuerzo | por qué |
|---|---|---|---|
| A (esta) | diseño, lista semilla, puerta `fase1-diseno` | Opus 5.5 · high | juicio de diseño |
| B | scripts del catálogo (`variables`, `availability`, `modules`, `surveys`, `catalog_check.R`) y, si F1-1, descarga del módulo de violencia | Sonnet 5.5 · high | código contra un diseño ya fijado |
| C | lineage de las prioritarias con página, `spec.yaml` E1, borrador del lote 1, `concordance` (Q026) | Opus 5.5 · high | lectura de documentos y juicio de equivalencias |
| D | auditoría P12b (subagentes Sonnet 5.5 de solo lectura), inventario Shiny, revisión escéptica en sesión limpia y cierre | Opus 5.5 · medium (revisor: Opus 5.5 · high) | integración y verificación |

Salida de la fase (plan §3): toda pregunta de variable se responde por script y los indicadores prioritarios quedan en E1.
