# LEGAL — aviso de uso (v0, 2026-11-11)

**Repositorio no oficial.** No tiene afiliación con el Instituto Nacional de Estadística e Informática
(INEI) ni con The DHS Program (ICF/USAID). No es asesoría legal: es una lectura de normas y licencias.
Lo marcado [C] (sin verificar) se cierra con una consulta escrita al INEI (fase 1) y, antes de publicar,
con revisión legal.

Última verificación legal: 2026-11-11 (fuente: `plan-endes-commons-v0.md` §1.2).

## Qué puedes y qué no puedes hacer

| Tema | En lenguaje llano | Estado |
|---|---|---|
| Portal de microdatos del INEI | El INEI pone bases y documentación a disposición del público, resguardando el secreto estadístico. La página de inicio **no declara licencia** ni condiciones de redistribución. Usar los datos para investigar: sí. Redistribuirlos desde este canal: no está declarado, así que **no lo hacemos**. | [V] página de inicio; [C] resto del portal |
| Plataforma Nacional de Datos Abiertos | Varios años de ENDES están publicados bajo **ODbL**. Puedes redistribuirlos citando la fuente y compartiendo bajo la misma licencia. **Es el canal preferido de descarga cuando el año está ahí.** | [V] |
| DS 016-2017-PCM y DL 1412 | La política de datos abiertos promueve la reutilización y redistribución por terceros. No reemplaza la licencia de cada conjunto. | [V] por fuentes secundarias |
| Secreto estadístico (art. 97, DS 043-2001-PCM; DL 604) | La información individual es secreta y solo se usa con fines estadísticos. **Prohibido intentar reidentificar** a personas u hogares, publicar registros individuales, celdas pequeñas o coordenadas exactas. | [V] |
| Ley 29733 de datos personales (reglamento DS 016-2024-JUS) | El uso científico de datos anonimizados es compatible. Unir ENDES con otras fuentes a nivel de conglomerado o distrito **aumenta el riesgo de reidentificación**: hazlo solo con agregados y sin publicar celdas pequeñas. | [V]; riesgo de enlace [C] |
| DL 822, art. 9 (derecho de autor) | Informes, manuales y cuestionarios del INEI **se tratan como protegidos**: se enlazan y se citan con página; no se republican. **Postura provisional (Percy, 2026-11-11, hasta completar la investigación legal, Q003):** los **enlaces** oficiales a los documentos del INEI **sí se comparten**; los **archivos PDF no se redistribuyen** (los usuarios los obtienen igual desde el enlace). Percy mantiene un **espejo interno** en la bóveda. Se pueden **revisar, analizar, usar ya procesados** (fichas, diccionarios y metadatos derivados, con cita de fuente) y **guardar en respaldo privado**. | [V] norma; [C: postura provisional, sin investigación legal] |
| The DHS Program, datos | No se comparten sin consentimiento escrito ni se redistribuyen, tampoco dentro de herramientas. **ENDES ≤ 2012 bajada de DHS nunca sale de la bóveda.** Cada usuario debe registrarse en DHS. | [V] |
| The DHS Program, manuales y código | Derechos de ICF/USAID; licencia no verificada. Se enlazan y se citan; antes de reutilizar código se revisa su licencia. | [C] |

## Qué publica este repo
Solo lo verificado como redistribuible o la obra propia: fichas, código, catálogo generado por script,
manifiestos (URL, sha256, fechas) y enlaces. **Nunca** microdatos, PDF de terceros ni correspondencia.
Los microdatos viven en una bóveda privada fuera de git, y un hook bloquea su entrada al repositorio.

### Celdas pequeñas: qué se enmascara y qué no (FC-7, Percy, 2026-12-13)
- **Se enmascara como `<10`** todo conteo de personas u hogares entre 1 y 9 en tablas que crucen población con
  geografía (departamento, provincia, distrito, conglomerado, área) o con atributos de las personas (edad, sexo, respuestas
  del cuestionario, estado de salud). Lo prueba `catalog_check` (R4b) en `catalog/levels`.
- **No se enmascaran** los conteos de diagnóstico de calidad de datos a **nivel nacional por año**, sin geografía ni
  atributos de las personas: datos perdidos de una variable, registros que no pasan una regla de validación, registros
  con peso cero o código fuera de rango. Son metadatos de los archivos publicados por el INEI, no estadísticas sobre
  personas, y no permiten reidentificar a nadie. Hoy hay de estos en `docs/fase2/b3_rangos_croft.csv`,
  `docs/fase2/b3_sensibilidad.csv`, `docs/fase2/tiempo_jackknife.csv`, `docs/revision/fase2_csmc_nmissing.csv`,
  `docs/revision/fase2_validate_boveda.csv` y `profiles/ubigeo_distrito99_vs_peso.csv` (derived, escaneo del 2026-12-13).
- Si un conteo de diagnóstico se desagrega por geografía o por atributos, deja de ser diagnóstico y se enmascara.
- **Perfiles de ubigeo con conglomerados por distrito (PUB-2, Percy, 2026-12-14, opción «otra»):** se publican tal cual
  (`profiles/ubigeo_*`, `docs/revision/rv17_coordenadas*.csv`). Texto literal de Percy: «pero los datos son abiertos en
  endes, no hay ese problema q tienes , ya es politica compartirlos a nivel indivudla para descarga libre sin logue opor
  parte de nuetro INEI y su ley del secreto estadistco». Las coordenadas siguen sin publicarse.
- El historial local también los contiene (commits d91874e y 48a400b, este último ya enmascarado en HEAD); la forma de
  publicar sin esa historia se decide al hacer público el repo en la fase 3 (FC-8).

## Respaldo privado
Guardar copias privadas de los microdatos abiertos del INEI en un almacenamiento personal (backup o Drive
privado) es compatible con la ODbL y con el uso de investigación. Compartir esa carpeta con terceros es
redistribución y se rige por la fila correspondiente. Los datos de DHS no se comparten con nadie.

## Cómo citar
- Datos: Instituto Nacional de Estadística e Informática (INEI). *Encuesta Demográfica y de Salud
  Familiar – ENDES <año>*. Lima: INEI. Indica el canal (portal de microdatos o datos abiertos, con
  licencia ODbL si aplica) y la fecha de descarga que figura en `manifests/data.csv`.
- Este repo: ver `CITATION.cff`.

## Licencias de este repo (EMP-7, 2026-12-13)
Código con MIT (`LICENSE`); contenido propio con CC BY 4.0; catálogo derivado (`catalog/`, `profiles/`) con ODbL 1.0
mientras no se resuelva la duda 2 de abajo. Detalle y exclusiones (material del INEI y DHS, microdatos): `LICENSES.md`.
Revisión técnica antes de publicar: `docs/fase3/publicacion/revision_legal.md` (2026-12-14); no hubo revisión de un abogado.

### Dependencias de terceros del paquete R (`r/`, v0.2.0)
`survey` (GPL-2 | GPL-3), `data.table` (MPL-2.0), `haven` (MIT), `zip` (MIT) y, solo para validar, `pointblank` 0.12.4 (MIT, Posit Software, PBC;
auditoría P12b en `docs/audit/p12b_pointblank.md`). Se usan como dependencias, sin copiar su código. `pointblank` arrastra 20 paquetes
directos (tidyverse, `gt`, `blastula`): es una sugerencia (`Suggests`), no una dependencia dura de `peineiendes`. Citar con `citation("pointblank")`.

## Dudas legales abiertas (en `queries/queries.yaml`)
1. ¿La ODbL de datos abiertos alcanza a los mismos archivos bajados del portal de microdatos y a los
   años que no están en datos abiertos?
2. ¿El catálogo derivado cae bajo el compartir-igual de la ODbL?
3. ¿Cuál es la licencia de reutilización de la documentación del INEI y de DHS?
4. Las fichas de datos abiertos de 2018 y 2019 declaran ODC-By y no ODbL: ¿cuál rige?

### Acotamiento para abrir la fase 3 (F3A-2, Percy, 2026-12-13)
Las cuatro siguen **abiertas** (Q001, Q003 y Q004 en el lote 1; Q002 entra como inciso 7(d) de su pieza B). Están
**acotadas**: lo que este repo publica no depende de su respuesta, o ya usa la opción conservadora.

| Duda | Qué de lo publicado depende de ella | Cómo se acota |
|---|---|---|
| Q001 · alcance de la ODbL al portal de microdatos | Nada: no se publican microdatos (hook `guard_publish`, «Qué publica este repo») | Los microdatos siguen solo en la bóveda privada |
| Q002 · compartir-igual del catálogo derivado | `catalog/` y `profiles/` | Ya llevan ODbL 1.0 (EMP-7): si la respuesta es «sí», cumple; si es «no», se puede relajar después |
| Q003 · licencia de los documentos del INEI y de DHS | Nada: se enlazan y se citan con página, no se republican | Sigue la regla de enlazar y citar |
| Q004 · ODC-By o ODbL en 2018-2019 | La atribución | Ya se atribuye al INEI con canal y fecha («Cómo citar»), lo que pide cualquiera de las dos |

La revisión legal de fondo sigue en la fase 3, antes de hacer público el repo (F3A-6, sesión S6). Si una respuesta del
INEI resulta adversa (p. ej. otra licencia obligatoria para el catálogo), se corrige mientras el repo es privado.

## Aceptación
`scripts/fetch.R` muestra este aviso antes de la primera descarga y pide aceptarlo. La aceptación se
guarda en local (`.legal_accepted`, no versionado).
