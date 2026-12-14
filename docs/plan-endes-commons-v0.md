> **Instantánea del plan rector, no fuente viva.** Copia tomada el 2026-11-11 del archivo
> `plan-endes-commons-v0.md` de la carpeta contenedora `unofficial-pe-inei-catalog/`, fuera de este repo.
> La fuente viva puede haber cambiado después de esa fecha.
>
> - Es una **propuesta v0** (su título dice v0.8), no una especificación cerrada.
> - Si choca con `plan-arnes-v0.md` del arnés de investigación, manda `plan-arnes-v0.md`.
> - Las fechas y los estados de fase de este plan pueden estar desactualizados: el estado real está en
>   [`ESTADO.md`](../ESTADO.md).
> - Debajo de esta cita, el texto es copia literal del original. Antes de copiarlo se revisó que no tuviera
>   correos, claves, tokens ni rutas de usuario.

# Plan del catálogo no oficial de encuestas INEI — primer repo: ENDES (v0.8)

Fecha: 2026-11-11. Estado: propuesta; se implementa en Claude Code.
Convención: **[V]** verificado en fuentes esta sesión · **[C]** conocimiento sin verificar · **[P]** propuesta.
Relación con `plan-arnes-v0.md`: desarrolla 4n (corpus, catálogos, MCP) y 4j (repos de datos por fuente). Hereda sin repetir: políticas P1, P5, P7, P10, P12 (4af), registro (4ae), convención de nombres (4p), mantenimiento (4ag), regla de origen (4c). Si chocan, manda `plan-arnes-v0.md`.
Cambios v0.2: nombres bajo `unofficial-pe-inei-catalog`; bóveda compartida; marco legal (1.2); contenido mínimo (2b); réplica (2c); frontera con estudios (2d); el skill `endes` sale de `hrsh-core`.
Cambios v0.3: meta de validación y corroboración (sección M); escalera de evidencia (2c); registro de consultas y pautas (2e).
Cambios v0.4: **código reutilizable y validado en varios lenguajes** como segundo producto del repo (M.2, 2f); segundo skill `endes-code` (2a); E3 exige doble implementación (2c).

Cambios v0.5: qué es el repo (sección Q); tres skills (2a); construcción con pseudocódigo primero y sección de aprendizaje (2g); solo paquetes publicados para el análisis (2g); estilo por lenguaje y herramientas de R, Stata y Python (2g); **Stata obligatorio** y orden R → Stata → Python (2c, 2f); cadenas independientes desde la especificación (2f).

Cambios v0.6: diversidad de modelos en la segunda cadena (2f); políticas, hooks y artefactos adaptados del arnés (2h); `data.table` como estándar interno en R (2g).

Cambios v0.7–v0.8: secuencia con el arnés; puertas entre fases; modelo y esfuerzo por fase con obligación de aviso (sección 3).

## Q. Qué es este repo

Un **híbrido por capas**, y cada capa se apoya en la anterior. No es un corpus ni un MCP: esos son un insumo y una puerta.

| Capa | Qué es | Papel | Desde |
|---|---|---|---|
| Bóveda | Microdatos y documentos tal cual se bajaron | Insumo privado | Fase 0 |
| Corpus | Documentos convertidos e indexados | Insumo interno; no se publica | Fase 1, por demanda |
| **Catálogo** | Metadatos estructurados: variables, años, disponibilidad, linaje, diseño | **Núcleo del producto** | Fase 1 |
| **Base de conocimiento** | Fichas, indicadores con nivel de evidencia, consultas al INEI, pautas | **Producto** | Fases 0–3 |
| **Biblioteca de código** | Funciones, recetas y tutoriales validados | **Producto** | Fases 2–4 |
| Plugin (skills) | Cómo un agente usa todo lo anterior | Canal de entrega | Fase 2 |
| MCP | Lo mismo, desde cualquier aplicación | Canal de entrega | Fase 4 |

Al inicio (fase 0) es una bóveda con cuatro fichas. A lo que se quiere llegar: la referencia no oficial, verificable y citable sobre ENDES, con catálogo, indicadores validados y código reutilizable. Nombre corto para describirlo: **base de conocimiento y caja de herramientas de ENDES**.

## M. Metas del repo (decisiones de Percy, 2026-11-11)

**M.1 Validación y corroboración.** Cada indicador y cada duda relevante de ENDES queda validado, discutido y, cuando corresponde al INEI, con respuesta oficial buscada y registrada. Cuando la duda no corresponde al INEI, el repo emite una pauta propia, argumentada.

**M.2 Código que evita el ensayo y error.** El repo entrega funciones y plantillas ya validadas para manejo de datos de ENDES y construcción de indicadores, verificadas por implementación independiente en R, Stata y Python (triple verificación como meta; por etapas), de modo que un analista o su agente, en bioestadística, econometría o psicometría, las llame o las adapte mínimamente en lugar de reconstruirlas. Medida de éxito: menos tokens e intentos hasta el primer resultado correcto, con el plugin frente a sin él.

Ninguna se alcanza hoy; el plan se diseña para llegar ahí y para mostrar cuánto falta.

Cómo se formula hacia afuera [P]: el repo promete **el proceso y la transparencia del estado**, no un resultado ya cumplido. Texto tipo: "Cada indicador muestra su nivel de evidencia y en qué lenguajes está verificado. La meta es llevar todos al nivel máximo; el tablero de cobertura indica cuántos están en cada nivel hoy". Razón: prometer "todo validado" antes de tenerlo sería falso, y la respuesta del INEI no depende de nosotros.

Consecuencias de diseño:
1. Ningún indicador ni función se publica sin su nivel de evidencia visible (2c).
2. Toda duda tiene dueño (INEI, DHS o nosotros) y estado (2e).
3. La falta de respuesta del INEI es un estado documentado, no un bloqueo.
4. Un tablero de cobertura generado por script muestra el avance.
5. Definición, implementación y validación de un indicador se versionan juntas (2f).

## 0. Decisiones

1. **Plataforma**: `unofficial-pe-inei-catalog`. Solo INEI por ahora.
2. **Un repo por encuesta**, patrón `pe-inei-<encuesta>`: `pe-inei-endes` (primero), luego `pe-inei-enaho`, `pe-inei-cpv`. No `pe-inei-dhs`: ENDES es el nombre oficial; DHS solo cubre hasta 2014 (1.1).
3. **Microdatos fuera de git**, en una bóveda compartida que repos y estudios direccionan por ruta.
4. **Catálogo y skill primero; MCP al final.**
5. **Lo de ENDES vive solo en el plugin `pe-inei-endes`**: tres skills, `endes-reference`, `endes-code` y `endes-methods` (2a). El arnés no crea skills de encuestas INEI.
6. **Un solo plugin, no uno aparte para el código** (2a).
7. **El template se extrae de `pe-inei-endes` cuando funcione** (fase 5).
8. **Hoy solo la fase 0.**

## 1. Hallazgos

### 1.1 Versión DHS por año de ENDES

Fuente: API y sitio de The DHS Program [V].

| ENDES | Fase de contrato DHS | Recode DHS | Microdatos en DHS | Estado |
|---|---|---|---|---|
| 1986, 1991-92, 1996, 2000 | DHS-I a DHS-IV [C para 1996 y 2000] | de su fase | Sí | Claro |
| 2004-06, 2007-08, 2009 | DHS-V | DHS-V | Sí | Claro |
| 2010, 2011, 2012 | DHS-VI | **DHS-V** | Sí | Claro; fase y recode no coinciden |
| 2013 | DHS-VI | ninguno | No; DHS remite al INEI | Parcial |
| 2014 | DHS-7 | ninguno | No distribuido | Parcial |
| 2015+ | Fuera del catálogo DHS | — | Solo INEI | **No documentado** |

2015+: la correspondencia con DHS-7/DHS-8 se reconstruye comparando variables por año contra los recode manuals; se publica como `derived` y es consulta al INEI (2e).

### 1.2 Marco legal (Perú y terceros)

No soy abogado: esto es lectura de normas y licencias, no asesoría. Lo [C] se cierra con consulta escrita al INEI (fase 1) y, antes de publicar, con revisión legal.

| Tema | Qué dice | Estado | Consecuencia para el repo |
|---|---|---|---|
| Portal de microdatos del INEI | La presentación declara que el sistema se pone a disposición del público en general, con bases y documentación, resguardando el secreto estadístico. En la página de inicio no hay licencia ni condiciones de redistribución | [V] página de inicio; [C] resto del portal | Uso para investigación: claro. Redistribución desde este canal: no declarada |
| Plataforma Nacional de Datos Abiertos | ENDES (vi 2013, 2016, 2019, 2020, 2022, 2023, 2024) bajo ODbL, acceso público | [V] | ODbL permite redistribuir con atribución y compartir-igual. **Canal preferente de descarga cuando el año esté ahí** |
| DS 016-2017-PCM y DL 1412 | La estrategia busca apertura, reutilización y redistribución de datos por terceros | [V] por fuentes secundarias; anexos sin leer | Respalda la reutilización; no reemplaza la licencia de cada conjunto |
| Secreto estadístico (art. 97, DS 043-2001-PCM; DL 604) | La información de las fuentes es secreta, no se revela en forma individualizada y solo se usa para fines estadísticos | [V] | **Prohibido intentar reidentificar**, publicar registros individuales, celdas pequeñas o coordenadas exactas |
| Ley 29733 (datos personales) | El principio de finalidad exceptúa actividades de valor estadístico o científico con disociación o anonimización. Reglamento vigente: DS 016-2024-JUS | [V] | Uso científico de microdatos anonimizados: compatible. [C] El enlace con otras fuentes a nivel de conglomerado eleva el riesgo de reidentificación: se advierte |
| DL 822, art. 9 | Los textos oficiales legislativos, administrativos o judiciales no tienen protección, con deber de citar la fuente. INDECOPI no trata como "texto oficial" a cualquier documento de una entidad pública | [V] | Informes, manuales y cuestionarios del INEI **se tratan como protegidos**: enlazar, citar con página, no republicar |
| The DHS Program, datasets | No compartir sin consentimiento escrito; no redistribuir microdatos, ni dentro de herramientas | [V] | ENDES ≤ 2012 bajada de DHS: nunca sale de la bóveda |
| The DHS Program, manuales y código | Derechos de ICF/USAID; licencia no verificada | [C] | Enlazar y citar; no republicar. Si DHS publica código de indicadores, revisar su licencia antes de reutilizarlo |

Dudas legales abiertas (entran al registro de 2e):
1. Si la ODbL de datos abiertos alcanza a los mismos archivos bajados del portal de microdatos y a los años que no están ahí.
2. Si el catálogo derivado cae bajo el compartir-igual de ODbL.
3. Licencia de reutilización de la documentación del INEI y de DHS.

Regla de publicación [P]: solo se publica lo [V] como redistribuible o la obra propia (fichas, código, catálogo generado, manifiestos, enlaces).

**`LEGAL.md` y aviso al usuario** (desde la fase 0): tabla anterior en lenguaje llano; `fetch` lo muestra antes de la primera descarga y exige aceptación; va en README y en la descripción del plugin. Contenido: no oficial y sin afiliación al INEI ni a DHS; qué se puede y qué no; cómo citar; prohibición de reidentificar; registro propio en DHS para datos ≤ 2012; fecha de última verificación legal.

### 1.3 Precedentes

| Iniciativa | Qué hace | Qué tomamos |
|---|---|---|
| DHS Program MCP [V] | Solo lectura sobre indicadores agregados; sin microdatos | Pocas herramientas; descubrir ID antes de consultar |
| IHME GBD MCP [V] | Devuelve resultados publicados; no modela | El servidor nunca calcula ni inventa |
| Banco Mundial: esquemas de metadatos (MIT), NADA [V] | Esquema JSON de microdatos sobre DDI Codebook; NADA integra un MCP | Adoptar su esquema para el catálogo |
| `inei-microdatos` (PyPI, MIT) [V que existe; sin auditar] | Acceso por código al portal del INEI | Candidato para `fetch`; auditoría P12b |
| Guide to DHS Statistics [C] | Numeradores, denominadores y código por indicador | Base de las especificaciones de indicadores |
| DHS Program Code Share (GitHub `DHSProgram`) [V] | Código en Stata, SPSS y R para los indicadores de la Guide to DHS Statistics, organizado por capítulo; parte de las variables del recode estándar. [C] Licencia de los repos de indicadores sin verificar (`DHS-Analysis-Code` figura como MIT) | **Punto de partida principal** para indicadores; hay que adaptar nombres de variables a los archivos del INEI |
| `survey` y `srvyr` (R) [V] | `srvyr` da sintaxis tipo dplyr sobre las funciones de `survey` | Estimación en R |
| `samplics` (Python) [V] | Linealización de Taylor; ecosistema menos maduro que R, sin cuantiles | Estimación en Python, con sus límites documentados |
| `svy` de Stata [C] | Estimación con diseño complejo, oficial de Stata | Estimación en Stata |
| `mcptools` y `btw` de Posit [V] | R como servidor MCP: el agente ejecuta R y lee documentación de paquetes | Herramienta opcional para R |
| MCP-for-Stata y similares [V que existen; sin auditar] | Ejecutan do-files desde el agente; uno trae plugin de Claude Code; licencia AGPL-3.0 | Herramienta opcional para Stata, tras auditoría P12b |
| `rdhs`, `ENDES.PE` [C: existencia y cobertura sin verificar] | Paquetes previos | Auditar |

### 1.4 Anthropic

- [V] Skills con *progressive disclosure*; scripts que se ejecutan sin entrar al contexto.
- [V] Herramientas diseñadas para agentes; las solapadas o vagas confunden; evaluar e iterar.
- [V] Filtrar datos en el entorno de ejecución y devolver solo el resultado.
- [V, en plan-arnes 4i.8] `claude plugin eval` compara contra una línea base sin plugin: es el instrumento para medir M.2.
- [C] No hay guía específica de Anthropic para repos de conocimiento de una base de datos.

## 2. Arquitectura [P]

```
unofficial-pe-inei-catalog/           carpeta contenedora (no es repo); CLAUDE.md con el mapa
  pe-inei-vault/                      bóveda privada, NUNCA en git; respaldo a almacenamiento privado
    endes/raw/<año>/...               tal cual se bajó, inmutable
    endes/sources/                    PDF, xlsx, html de INEI y DHS
    endes/correspondence/             cartas y respuestas del INEI (originales)
  pe-inei-endes/                      repo (privado hasta la fase 3) = plugin `pe-inei-endes`
    CLAUDE.md  ESTADO.md  registry.yaml  LEGAL.md  LICENSE  CITATION.cff
    paths.example.yaml                ruta a la bóveda; cada usuario crea su paths.local.yaml
    manifests/data.csv  manifests/sources.yaml
    catalog/                          surveys.yaml · variables.parquet · availability.parquet ·
                                      lineage.csv · concordance.csv
    knowledge/facts/  derived/  commentary/
    indicators/<id>/                  spec.yaml (fuente única) · ficha · nivel de evidencia por año
    code/R/  code/python/  code/stata/    funciones: leer, unir módulos, declarar diseño, indicadores
    recipes/                          plantillas adaptables (2f)
    tests/                            datos sintéticos + comparación entre lenguajes
    validation/                       réplicas contra informes INEI (2c)
    queries/                          registro de dudas y consultas (2e)
    guidance/                         pautas propias (2e)
    coverage.md                       tablero generado por script
    scripts/  skills/endes/  skills/endes-code/  evals/  mcp/ (fase 4)
  pe-inei-catalog-hub/                (fase 2) marketplace `unofficial-pe-inei-catalog` + índice
  pe-inei-survey-template/            (fase 5) template Copier
```

Reglas:
1. **Cuatro estados de conocimiento, nunca mezclados**: `fact` (documentado, fuente y página), `derived` (calculado, con script), `commentary` (análisis firmado y fechado), `open` (no se sabe).
2. Toda afirmación `fact` apunta a una fila de `sources.yaml` y a una página.
3. Una sola bóveda; los repos la direccionan; `verify` compara sha256 y avisa si el INEI cambió un archivo.
4. Páginas web del INEI: copia en la bóveda y captura en un archivo web público [C].
5. El catálogo lo genera un script; no lo escribe el modelo.
6. "unofficial" y aviso de no afiliación en README, plugin y futuro MCP.

### 2a. Skills y plugin sin duplicados

| Conocimiento | Dónde vive |
|---|---|
| **Consultar**: qué es, qué mide cada variable, diseño, pesos, disponibilidad por año, definición de indicadores | Plugin `pe-inei-endes`, skill **`endes-reference`** |
| **Programar**: leer, unir, declarar el diseño y construir indicadores con código validado | Plugin `pe-inei-endes`, skill **`endes-code`** |
| **Decidir**: qué enfoque usar ante un problema propio de ENDES (combinar años y reescalar pesos, rehacer el índice de riqueza para un pool, áreas pequeñas con ENDES, unidades primarias únicas, cambios de marco) | Plugin `pe-inei-endes`, skill **`endes-methods`**, que apunta a `guidance/` |
| Análisis genérico de encuestas complejas (varianza, UPM únicas, réplicas en abstracto) | `hrsh-core` |
| DiD, predicción, descripción, psicometría como método | Plugins del arnés |
| Otras encuestas INEI | Un plugin por encuesta en este catálogo |

- **Tres skills, un plugin.** Los disparadores son distintos (consultar, programar, decidir). El plugin es uno solo porque definición, código, validación y pauta de un indicador deben cambiar de versión juntos.
- Ningún skill se llama solo `endes`: el nombre debe decir para qué sirve.
- **`endes-methods` no enseña métodos**: solo lo que cambia por ser ENDES. El método general (áreas pequeñas, análisis de componentes principales, DiD) vive en el arnés. Cada recomendación es una pauta de 2e con su estado (`provisional` o `approved`) y sus fuentes; entra por demanda de un estudio.
- Puntos de partida ya verificados para `endes-methods` [V]: el índice de riqueza DHS es específico de cada encuesta y no es comparable entre encuestas, y para comparar existe el Comparative Wealth Index (Rutstein y Staveteig, 2014); en el foro de DHS, su especialista advierte que "desnormalizar pesos" significa cosas distintas según quién lo use, que al combinar encuestas hay que decidir entre dar igual peso a cada una o peso proporcional a la población, y que las UPM y estratos deben recodificarse por encuesta. [C] Cómo aplica esto a años sucesivos de ENDES: pauta por escribir.
- Se revisa la división solo si los evals muestran que no disparan bien.
- Frontera: si menciona una variable, módulo o año de ENDES, va aquí; si vale para cualquier encuesta, va en `hrsh-core`. Ejemplo: el mapeo de ítems y la puntuación del PHQ-9 en ENDES van aquí; el análisis factorial como método, no.
- Mientras el plugin no exista, los estudios anotan en `LECCIONES.md` con etiqueta `[endes]`; no crean skill.

### 2b. Contenido mínimo que debe quedar claro

1. **Diseño por año**: marco, etapas, estratos, UPM, dominios de inferencia, cambios de marco; variables de diseño exactas por cuestionario.
2. **Pesos**: cuál corresponde a cada cuestionario y unidad de análisis, cómo se calculan, cómo se combinan años.
3. **Variables × años**: existencia de la columna **y disponibilidad real** (`availability.parquet`: n, % faltante, valores distintos; marcas `all-missing` y `constant`). Lo genera `profile`, sin cruces.
4. **Qué mide cada variable** (`lineage.csv`): `direct` (una pregunta, con número y texto), `derived` (regla del INEI sobre varias preguntas, con su fuente) o `unknown`. Cruce diccionario × cuestionario × recode manual; lo `unknown` abre consulta (2e).
5. **Indicadores** (`indicators/`): numerador, denominador, universo, variables, peso, faltantes, fuente (Guide to DHS Statistics, informe INEI) y diferencias entre ambas definiciones.
6. **Informes de resultados** por año, indexados por indicador y página.

### 2c. Escalera de evidencia por indicador

Cada indicador declara su nivel por año; solo sube con evidencia archivada.

| Nivel | Significado | Evidencia exigida |
|---|---|---|
| E0 | Listado | Nombre y fuente donde aparece |
| E1 | Documentado | Definición con fuente y página; `spec.yaml` escrito |
| E2 | Implementado | Implementación de referencia (R) que corre sobre datos reales; variables confirmadas (2b.3) |
| E3 | Replicado y verificado | (a) Puntual y error estándar coinciden con el informe INEI dentro de la tolerancia declarada de antemano; **y** (b) una segunda cadena independiente (Stata) da el mismo resultado. Sello adicional `triple` cuando también coincide Python |
| E4 | Corroborado | Respuesta oficial del INEI archivada que confirma la definición, o pauta propia aprobada cuando la duda no es del INEI |

Reglas:
- Tolerancias fijadas antes de comparar [P]: contra el informe, coincidencia al decimal publicado; entre lenguajes, igualdad numérica del puntual (del orden de 1e-8) y del error estándar bajo el mismo método de varianza.
- Las diferencias entre lenguajes que provienen de opciones por defecto (UPM únicas, grados de libertad, método de varianza) se documentan como `fact` de software, no como error [C: qué paquetes de Python igualan a `survey` de R; verificar al implementar].
- Un indicador que **no replica** no se ajusta hasta coincidir: queda en E2 con marca `discrepancy`, se documenta y abre consulta (2e).
- Etapas (decisión de Percy): primero solo R (E2); luego Stata (E3); luego Python (`triple`). La meta declarada es `triple` para todos.
- Solo réplica de cifras oficiales; nada nuevo.
- `coverage.md` cuenta indicadores por nivel, año y lenguajes verificados.

### 2d. Frontera con los estudios

- **El catálogo no hace análisis nuevos.** Solo perfilado marginal (2b.3) y réplica de cifras publicadas (2c).
- **Cada estudio** direcciona la bóveda con su `paths.local.yaml`, construye sus bases intermedias en su repo y corre ahí factibilidad, tamaño de muestra y análisis, **llamando a las funciones de 2f**.
- **Insumos para los protocolos de hoy**: en el repo de cada estudio, con la regla 4i.1 del arnés (conteos por año, distrito, conglomerado y mes; marginales de desenlace y de exposición por separado; **nunca su cruce**).
- Lo que un estudio descubra o programe sobre ENDES vuelve por `LECCIONES.md` → propuesta revisada. Una función útil escrita en un estudio se **promueve** al catálogo; no se copia entre estudios.

### 2e. Registro de dudas, consultas al INEI y pautas propias

**Toda duda entra a `queries/queries.yaml`** con: `id`, pregunta, indicador o variable afectada, años, evidencia que la origina, **dueño** y estado.

| Dueño | Cuándo | Salida |
|---|---|---|
| `inei` | Solo el INEI puede saberlo: regla de una variable derivada, cambio de cuestionario, cálculo de pesos, versión del cuestionario modelo, licencia | Consulta escrita |
| `dhs` | Definición del manual o del recode | Consulta al programa DHS [C: el sitio de DHS mostraba un aviso de pausa; verificar si responde] |
| `own` | No hay respuesta oficial posible: elección metodológica, cómo combinar años, qué hacer ante una ambigüedad | Pauta en `guidance/` |

Ciclo de una consulta al INEI:
1. Antes de preguntar: agotar las fuentes públicas y dejar constancia de dónde se buscó.
2. Redactar pregunta cerrada y verificable, con el ejemplo numérico de la discrepancia si lo hay.
3. Enviar **por canal formal y por lotes**. [C] Canales a verificar: mesa de partes virtual del INEI, dirección técnica responsable de ENDES, solicitud de acceso a la información pública (Ley 27806) cuando lo pedido sea un documento existente y no una opinión.
4. Estados: `draft` → `sent` (fecha, canal, cargo) → `answered` | `no-response` (tras plazo declarado, con reenvío) | `partial`.
5. La respuesta original se archiva en la bóveda; en el repo va el resumen, la fecha y quién firmó. Publicar el texto literal requiere permiso del remitente [P].
6. Una respuesta oficial permite subir a E4 y se cita como "comunicación del INEI, fecha".
7. `no-response` no bloquea: se emite pauta provisional, marcada como tal, y la consulta sigue abierta.

Pautas propias (`guidance/`): problema, opciones, recomendación, sustento, alcance, autor, fecha y versión. Estado `provisional` o `approved`. Una pauta nunca se presenta como posición del INEI.

Discusión pública [P, fase 3]: issues o discusiones del repo para que otros investigadores reporten discrepancias; entran al mismo registro.

### 2f. Código reutilizable y validado (meta M.2)

**Tres capas, de menor a mayor libertad:**

| Capa | Qué es | Cómo la usa el analista o su agente |
|---|---|---|
| Funciones | `read` (un módulo y año, con tipos y etiquetas), `merge` (uniones entre módulos con las llaves correctas y chequeo de cardinalidad), `design` (objeto de diseño con peso, estrato y UPM correctos para ese cuestionario), `indicator_<id>` | Se llaman tal cual. Un llamado devuelve la base analítica o el indicador |
| Recetas | Plantillas cortas y comentadas: combinar años, subpoblaciones sin romper la varianza, unir hogar–persona–niño, puntuar una escala, exportar para Stata | Se copian y se adaptan mínimamente |
| Pautas | `guidance/` (2e) | Se leen cuando la decisión no es mecánica |

**Especificación única por indicador.** `indicators/<id>/spec.yaml` es la fuente: numerador, denominador, universo, variables por año, peso, faltantes, fuente. Las implementaciones en cada lenguaje se derivan de ella; nunca se edita el código sin tocar la especificación.

**Cadenas independientes desde la especificación.** Cada lenguaje es una cadena completa: especificación → pseudocódigo propio → código. La cadena de Stata **no ve ni el pseudocódigo ni el código de R**; solo la especificación. Luego se comparan los dos pseudocódigos (lectura humana) y los dos resultados (numérico).

Qué protege y qué no [P]:
- Protege contra errores de programación y contra **ambigüedades de la especificación**: si dos lecturas independientes producen pseudocódigos distintos, la especificación estaba mal escrita. Un pseudocódigo compartido, en cambio, sería un punto único de falla que ambas implementaciones heredarían.
- **No protege** contra un error en la fuente común (la especificación o el manual equivocados), ni contra errores correlacionados: dos sesiones del mismo modelo tienden a equivocarse igual [C: la literatura de programación con N versiones reporta que las fallas de versiones independientes se correlacionan; sin verificar esta sesión].
- Por eso la independencia no reemplaza a los otros dos anclajes: la **réplica contra la cifra publicada por el INEI** (ancla externa) y la **revisión humana del pseudocódigo**. Refuerzos baratos: otra persona o un modelo distinto para la segunda cadena.
- Si las dos cadenas se copian, coincidir no verifica nada.

**Diversidad de modelos en la segunda cadena** (propuesta de Percy, aceptada). Ataca el punto débil anterior: un modelo de otra familia no comparte los sesgos del primero. Grados de independencia, de mayor a menor; se usa el más alto disponible y **se registra cuál** en la ficha del indicador (`chain2_author`):

| Grado | Quién escribe la segunda cadena |
|---|---|
| A | Otra persona |
| B | Modelo de otro proveedor (p. ej. vía Antigravity u otra herramienta) |
| C | Otro modelo de Claude, en sesión limpia |
| D | El mismo modelo, en sesión limpia |

Protocolo de intercambio, por archivos y sin conversación entre modelos:
1. **Entra** a una carpeta aislada (o worktree) solo: `spec.yaml`, los datos sintéticos, la guía de estilo y un prompt fijo. Nada de la cadena de R.
2. **Sale**: `pseudocode.md`, el código y `results.json` sobre los datos sintéticos.
3. **Compara un script**, no un modelo: resultados numéricos contra la cadena de R. Claude solo interviene si hay discrepancia, leyendo los dos pseudocódigos.
4. **La corrida sobre microdatos reales la hace un script local**, sin modelo. Así el modelo externo nunca recibe microdatos, lo que evita dudas de licencia (los archivos de DHS no pueden compartirse) y gasta pocos tokens.

Costo: la tarea por indicador es corta y cerrada (especificación → pseudocódigo → código), así que un plan económico alcanza si se trabaja por lotes [C: límites, precio y modo no interactivo de Antigravity sin verificar; probar con un indicador antes de comprometerse]. El prompt fijo y el formato de salida van versionados en `scripts/chain2/` para que cualquier herramienta sirva.

**Lenguajes y orden** (decisión de Percy): R primero y único en la etapa actual; **Stata obligatorio** como segunda cadena, porque es lo que más usan los usuarios; Python como tercera. Ventaja de Stata como segunda: el código oficial de DHS está en Stata, de origen independiente del nuestro. [C] Stata requiere licencia: sus pruebas corren en local, no en integración continua pública. Costo asumido: tres lenguajes triplican el mantenimiento; se controla con la cola por uso.

**Pruebas sin microdatos.** `tests/` trae un conjunto sintético pequeño con la misma estructura que ENDES y valores esperados, para que las pruebas corran en cualquier máquina y en integración continua sin tocar la bóveda. La comparación entre lenguajes corre sobre el sintético y, localmente, sobre los datos reales.

**Empaquetado, por escalones:** (1) funciones como scripts dentro del repo, llamadas por el skill; (2) paquete instalable de R y de Python desde el repo, cuando la interfaz se estabilice; (3) publicación en repositorios de paquetes, solo si hay usuarios externos. Subir de escalón exige que el anterior se haya usado en al menos dos estudios.

**Skill `endes-code`**: cuerpo corto con el camino por defecto ("para X, llama a esta función"), índice de funciones y recetas, y la regla: antes de escribir código nuevo para ENDES, buscar la función; si no existe, escribirla en el estudio y proponer su promoción.

**Cómo se mide M.2**: evals con tareas típicas (construir la base del cuestionario de salud de un año; estimar un indicador con su error estándar; unir dos módulos) comparando con y sin plugin: resultado correcto, número de intentos y tokens. Si el plugin no reduce intentos, se corrige el skill, no se agregan funciones.

**Antes de escribir nada**: auditar lo existente (1.3) con la lista P12b; lo que sirva se vendoriza con origen y licencia.

### 2g. Cómo se escribe el código: claro, verificable y enseñable

**Regla de alcance: no se crean funciones de análisis propias.** La estimación (medias, proporciones, razones, varianza, modelos) la hacen paquetes publicados y mantenidos: `survey`/`srvyr` en R, `svy` en Stata, `samplics` en Python. Nuestro código solo **prepara datos y llama** a esos paquetes. Razón: un estimador nuevo exige validación científica y de software que este repo no asume. Si un método no existe en un paquete publicado, no entra aquí: va a un estudio o a un artículo metodológico. La réplica (2c) valida nuestro uso del paquete, no el paquete.

**Proceso de construcción en cinco pasos**, todos guardados junto al indicador. Combina tres prácticas publicadas [V]: el *Pseudocode Programming Process* de McConnell (Code Complete), donde el pseudocódigo en lenguaje llano se refina hasta volverse código y queda como comentarios; la *design recipe* de How to Design Programs (propósito, ejemplos, plantilla, definición, pruebas); y la programación literaria, vía Quarto.

1. **Propósito y firma**: qué recibe y qué devuelve, en una línea.
2. **Ejemplos**: dos o tres casos pequeños con el resultado esperado, calculables a mano. Luego son las pruebas.
3. **Pseudocódigo** en español llano, sin sintaxis de ningún lenguaje, que describe la intención de cada paso. Es lo que un epidemiólogo puede revisar sin programar.
4. **Código paso a paso**: una instrucción por paso del pseudocódigo, que queda como comentario encima.
5. **Empaquetado**: la función que agrupa los pasos, más una prueba que demuestra que la función y el paso a paso dan lo mismo.

Matiz [V]: hay programadores con experiencia que encuentran poco práctico escribir pseudocódigo antes del código. Aquí se justifica por otro motivo: el pseudocódigo es el documento que permite a un usuario no programador verificar la lógica.

**Sección de aprendizaje** (`learn/`, en Quarto): por cada función que empaqueta varios pasos, una página con los cinco pasos a la vista, a nivel de curso introductorio: primero el paso a paso limpio, después cómo se empaqueta. Las páginas se ejecutan sobre los datos sintéticos, así que cualquiera las reproduce sin microdatos. Regla: ninguna función compuesta se publica sin su página.

**Dos niveles de estilo**:

| | Código de enseñanza y recetas | Interior de funciones empaquetadas |
|---|---|---|
| Prioridad | Legibilidad | Eficiencia, sin perder claridad |
| R | tidyverse (`dplyr`, `tidyr`, `haven`, `srvyr`), guía de estilo tidyverse | `data.table` como estándar interno para lectura, uniones y transformaciones; misma interfaz hacia afuera |
| Stata | Guía de estilo de DIME Analytics (Banco Mundial) y su linter [V]; comandos oficiales, un paso por línea | Se permiten `frames` y comandos de usuario eficientes [C] |
| Python | PEP 8 y `pandas` con encadenamiento de métodos, que es el análogo del pipe [P] | Se permite `polars` u otro motor si hace falta [C] |

La receta que ve el usuario siempre está en el estilo de enseñanza, aunque la función por dentro use otro motor; la prueba del paso 5 garantiza que coinciden.

**Herramientas para el agente, por lenguaje** (reutilizar, no construir):
- R: `mcptools`/`btw` de Posit permiten que el agente ejecute R y lea la documentación de los paquetes [V]. Opcional.
- Stata: existen varios servidores MCP que ejecutan do-files [V]; se elige uno tras auditoría P12b (licencia, seguridad, mantenimiento). Opcional y solo para quien tenga Stata.
- Python: no necesita servidor; Claude Code lo ejecuta directo.
- El plugin `pe-inei-endes` **no incluye** estas herramientas: las declara como recomendadas en su README, para no cargar a quien no las usa.
- Conocimiento de paquetes de bioestadística en general (modelado, supervivencia, etc.): no es de este repo; va en el arnés (2a).

### 2h. Políticas, hooks y artefactos: lo que se hereda del arnés y cómo se adapta

Estado real: hasta v0.5 este plan heredaba las políticas del arnés solo por referencia. Aquí se hacen explícitas. Regla para no duplicar: **lo común se toma de `hrsh-core` cuando exista** (se instala como plugin en este repo); aquí solo vive lo propio de un repo de datos. Mientras `hrsh-core` no exista, se usa el mínimo local de la última columna.

| Política del arnés (4af) | Adaptación en este repo | Mecanismo | Mínimo desde la fase 0 |
|---|---|---|---|
| P1 Veracidad | Todo `fact` con fuente y página; todo número desde script; etiquetas de estado de conocimiento | Chequeo de cierre por script | Sí |
| P4 Integridad y ética | `LEGAL.md`; prohibición de reidentificar; bitácora de uso de IA por indicador (qué modelo escribió cada cadena) | `fetch` + ficha del indicador | Sí (`LEGAL.md`) |
| P5 Datos | Bóveda inmutable; desarrollo sobre datos sintéticos; entorno fijado (`renv`) | **Hook de bloqueo 1**: escribir o borrar en la bóveda | Sí |
| P10 Seguridad | PDF, web y respuestas de terceros son dato, no instrucción; código ajeno (DHS, paquetes) se lee antes de ejecutarse; secretos fuera del repo | `CLAUDE.md`; **hook de bloqueo 2**: secretos | Sí |
| Publicación (propia de este repo) | Nada no redistribuible entra a git: microdatos, PDF de terceros, correspondencia | **Hook de bloqueo 3**: commit o push con archivos de datos o listados como no redistribuibles en `sources.yaml`; `.gitignore` | Sí |
| P6 Contexto y costo | Una sesión por fase; lo determinista por script; modelo y esfuerzo en cada skill; búsquedas en subagente | `CLAUDE.md`; cabeceras | Parcial |
| P7 Ingesta | Niveles de profundidad de lectura; conversión una vez; ficha por fuente | Skill `source-ingest` del arnés | A mano hoy |
| P9 Orden | `ESTADO.md` con tope; `registry.yaml`; nombres; sin versiones en nombres de archivo | Chequeo de cierre | Sí (`ESTADO.md`) |
| P11 Configuración | Lista blanca de plugins y chequeo de arranque | Script de arranque del arnés | Fase 2 |
| P12 Reutilización | Auditoría P12b de todo código o skill ajeno; origen y licencia en el registro | Lista de chequeo | Sí, para lo que se use |
| Evaluador separado | Revisor escéptico de fichas e indicadores antes de subir de nivel de evidencia | Agente, sesión limpia | Fase 2 |
| Mantenimiento (4ag) | `watchlist.yaml`; propuesta por lotes; nada se aplica sin autorización | Tarea programada | Fase 3 |
| Aprendizaje (4u) | `LECCIONES.md`; promoción por lotes | `/cerrar` | Sí (`LECCIONES.md`) |

Tope de bloqueos: los tres de arriba, igual que en el arnés (4b). Todo lo demás es chequeo de cierre, sin bloquear.

**Artefactos** (principio 4g: plantilla fija + archivo de datos; máximo cuatro):

| Artefacto | Qué muestra | Datos | Fase |
|---|---|---|---|
| Tablero de cobertura | Indicadores × año × nivel de evidencia × lenguajes verificados | `coverage.json`, generado | 2 |
| Ficha de validación de indicador | Especificación, pseudocódigos de cada cadena lado a lado, resultado propio frente a cifra del INEI con su página, veredicto | Un JSON por indicador | 3 |
| Seguimiento de consultas | Dudas por dueño y estado; lotes enviados al INEI; pautas vigentes | `queries.yaml` | 2 |
| Verificador de afirmaciones | Cada `fact` con su fuente y pasaje resaltado | **Se reutiliza el del arnés**, no se rehace | Cuando exista allá |

Los PDF con derechos no se publican dentro de un artefacto; el verificador se usa en local.

Herramientas de consulta para el usuario final: el script `query` y los skills (fase 2); el MCP (fase 4). No se construye una aplicación aparte.

## 3. Fases

| Fase | Entrada | Contenido | Salida |
|---|---|---|---|
| **0 Mínimo para los dos protocolos (hoy, 45–60 min)** | Ya | Carpetas y repo; `CLAUDE.md`, `ESTADO.md`, `LECCIONES.md`, `.gitignore` y los tres hooks de bloqueo (2h); `LEGAL.md` v0; `fetch` + manifiesto para años y módulos de CSMC y El Niño; `profile` de las variables candidatas; cuatro fichas `fact` (diseño y pesos, cuestionario de salud y PHQ-9, IRA/EDA, geografía); `queries.yaml` creado | Se resuelven los [C] de 3.1 y 3.2 del arnés; los estudios corren factibilidad con sus propios scripts de lectura |
| **1 Inventario y catálogo** | Protocolos A entregados | `sources.yaml`; todos los años; `variables`, `availability`, `lineage`, `surveys`, concordancia DHS; primer lote de consultas al INEI; auditoría de código existente | Toda pregunta de variable se responde por script; indicadores prioritarios en E1 |
| **2 Skills, funciones de referencia y evals (solo R)** | Catálogo estable | Skills `endes-reference` y `endes-code`; funciones `read`, `merge`, `design` en R (promovidas desde los dos estudios) con sus cinco pasos (2g); `spec.yaml` e implementación R de los indicadores prioritarios (E2); primeras páginas de `learn/`; datos sintéticos; evals con línea base; hub con marketplace; `coverage.md` | Plugin instalado en los estudios; primer dato de ahorro de intentos y tokens |
| **3 Validación y publicación (entra Stata)** | Evals pasan; dudas legales cerradas o acotadas | Cadena independiente en Stata y comparación con R; réplicas contra informes → E3; recetas; skill `endes-methods` con las primeras pautas `approved`; tutorial en Quarto; revisión legal; licencia, DOI, sitio con tablero; discusión pública; primeras fichas `commentary` | Repo público citable, con nivel de evidencia y lenguajes verificados a la vista |
| **4 MCP, Python y paquetes** | Uso real fuera de Claude Code o por terceros | Cadena independiente en Python → sello `triple`; MCP local, luego remoto, solo lectura, 4–6 herramientas con prefijo `endes_`; paquetes instalables | Conector, triple verificación y paquetes |
| **5 Template y siguientes** | ENDES en fase 3 | `pe-inei-survey-template` (hereda escalera, especificación única, doble implementación, registro de consultas y `LEGAL.md`); `pe-inei-enaho`; luego censo | Segunda encuesta en una fracción del tiempo |
| **Continua** | Desde la fase 1 | Lotes de consultas al INEI; subir indicadores de nivel; promover funciones desde los estudios; revisar `no-response` | Cobertura creciente hacia E4 |

### Secuencia con el arnés y los estudios (v0.7) [P]

Ningún repo se construye entero antes que el otro; se alternan, y cada paso entrega el insumo del siguiente.

| Paso | Dónde | Qué | Entrega a |
|---|---|---|---|
| 1 | Catálogo, fase 0 | Bóveda, descarga, perfilado, cuatro fichas, hooks mínimos | Estudios: datos direccionables y hechos de diseño |
| 2 | Estudios (ruta de hoy del arnés) | Andamio a mano, factibilidad sin cruzar desenlace y exposición, protocolos nivel A | Entrega de hoy; `LECCIONES.md` con etiquetas `[endes]` y scripts de lectura |
| 3 | Arnés, fases 0 y 1 | `hrsh-core`, `hrsh-protocol`, template | Catálogo: políticas, hooks y artefactos comunes |
| 4 | Catálogo, fases 1 y 2 | Instala `hrsh-core`; catálogo completo; promueve las funciones de lectura de los estudios; skills | Estudios y template: plugin `pe-inei-endes` |
| 5 | Arnés, fase 2 | El template declara `pe-inei-endes`; protocolos nivel B y SAP | — |
| 6 | Catálogo, fase 3 en adelante | Stata, réplicas, publicación | — |

Los pasos 1 y 2 pueden correr en paralelo en dos sesiones hasta la factibilidad: mientras el catálogo descarga, la otra sesión hace el inventario y el andamio de los estudios. Si la descarga no llega a tiempo, vale la vía corta de 4ac del arnés: protocolo con tamaños muestrales publicados y potencia marcada como preliminar.

### Puertas entre fases (v0.8)

**Ninguna fase arranca sola.** Reglas:
1. Una fase = una o más sesiones; **una sesión nunca cruza de fase**.
2. Al terminar una fase el agente: actualiza `ESTADO.md`, lista lo hecho y lo pendiente, escribe el bloque `next` y **se detiene**. No empieza la fase siguiente aunque sobre tiempo o contexto.
3. La fase siguiente la abre Percy, en sesión nueva, con una orden explícita ("abre la fase N").
4. Al abrir, el agente comprueba la **condición de entrada** en `ESTADO.md`. Las que dependen de otro repo las marca Percy a mano en el bloque `gates` (p. ej. `protocols-a-delivered: yes`, `hrsh-core-available: yes`). Si la puerta no está en `yes`, el agente lo dice y no trabaja.
5. Cualquier adelanto de una fase posterior requiere decisión explícita de Percy y nota de versión del plan.

Bloque fijo en `ESTADO.md`:

```yaml
phase: 0
status: in-progress | closed
gates:
  protocols-a-delivered: no
  hrsh-core-available: no
next:
  repo: pe-inei-endes
  phase: 1
  session: new
  model: opus
  effort: high
  why: diseño del esquema del catálogo
```

### Modelo y esfuerzo por fase (v0.8)

Base [V, en plan-arnes 4aa]: `opus` para razonamiento complejo, `sonnet` para el trabajo diario, `haiku` para tareas simples; esfuerzo `medium` para trabajo de alcance claro y `high` cuando importa la verificación; modelo y esfuerzo se pueden fijar en la cabecera de cada skill y subagente; un subagente sin modelo hereda el de la sesión.

Qué es automático y qué no:
- **Manual (Percy):** el modelo y el esfuerzo de la sesión principal. El agente no los cambia por su cuenta [C: verificar que no exista cambio automático de modelo de sesión]. Por eso cada cambio de modelo principal coincide con una sesión nueva.
- **Automático:** el trabajo delegado a subagentes y skills, que llevan su modelo y esfuerzo declarados.
- **Obligación de aviso:** (a) al abrir cada sesión, la primera línea del agente dice qué modelo y esfuerzo espera esa sesión según `ESTADO.md` y pide confirmarlo si no coincide; (b) al cerrar, el bloque `next` dice modelo, esfuerzo y si hace falta sesión nueva; (c) si a mitad de fase conviene otro modelo, el agente se detiene y lo propone en tres líneas, no sigue.

Asignación inicial [P], a revisar con evals probando un nivel por debajo:

| Fase | Sesión | Modelo y esfuerzo (principal) | Subagentes automáticos |
|---|---|---|---|
| 0 | Única: andamio, hooks, descarga, perfilado, fichas | `sonnet`, `medium` | Lectura de documentos: `haiku` o `sonnet`, `low`. Revisión final de las cuatro fichas: `opus`, `high` |
| 1 | A: diseño del esquema del catálogo y de `sources.yaml` | `opus`, `high` | — |
| 1 | B: scripts de construcción, descarga completa, perfilado | `sonnet`, `medium` | Lectura de documentos: `haiku`, `low` |
| 1 | C: linaje de variables y lote de consultas al INEI | `sonnet`, `high` | Cruce diccionario × cuestionario: `sonnet`, `medium` |
| 2 | A: diseño de skills y de `spec.yaml` | `opus`, `high` | — |
| 2 | B: funciones R con los cinco pasos, páginas de aprendizaje, datos sintéticos | `sonnet`, `medium` | — |
| 2 | C: evals y revisión | `sonnet`, `medium` | Evaluador escéptico: `opus`, `high`, sesión limpia |
| 3 | A: segunda cadena (Stata) | Modelo **distinto** del que escribió la primera: otro proveedor si lo hay; si no, el otro modelo de Claude | — |
| 3 | B: réplicas y comparación | Script; `sonnet`, `medium` solo para discrepancias | — |
| 3 | C: pautas de `endes-methods`, revisión legal, publicación | `opus`, `high` | Evaluador: `opus`, `high` |
| 4 | A: diseño del MCP · B: implementación · C: cadena Python | `opus` `high` · `sonnet` `medium` · modelo distinto de las cadenas previas | — |
| 5 | Extracción del template | `opus`, `high` | — |

- Todo lo determinista (descarga, verificación de sha256, perfilado, comparación numérica, tableros) corre por script, sin modelo.
- Fable: nunca automático; solo modo power con autorización previa (4aa del arnés).
- `max`: no se usa salvo que un eval muestre que hace falta.

Orden de trabajo de indicadores y funciones [P]: primero lo que usan los estudios en curso, luego los indicadores de programas presupuestales y del informe principal, al final el resto.

Mantenimiento: `watchlist.yaml` (4ag) con portal de microdatos, datos abiertos, páginas DHS, normas de 1.2 y versiones de los paquetes de encuestas; revisión al salir cada ENDES y cuando `verify` detecte cambios. Una ENDES nueva reabre en E2 los indicadores de ese año y corre de nuevo las pruebas.

## 4. Riesgos y discrepancias

- **La meta M.1 depende de un tercero.** El INEI puede no responder. Por eso E4 admite pauta propia y `no-response` es un estado.
- **Promesa pública**: se promete proceso y estado visible, no cobertura total.
- **Volumen**: cientos de indicadores por año [C]. Sin la cola por uso, no termina nunca.
- **Costo de tres lenguajes**: triplica el mantenimiento. Se asume por decisión de Percy y se controla entrando por etapas y por la cola de uso.
- **Falsa verificación**: cadenas copiadas entre sí coinciden siempre; y aun independientes, comparten la especificación y, si las escribe el mismo modelo, sus sesgos. El ancla externa es la cifra del INEI.
- **Código de DHS pensado para el recode estándar**: los archivos del INEI difieren en nombres y estructura [C]; adaptar puede costar más de lo que parece.
- **`endes-methods` puede crecer sin control**: solo lo específico de ENDES, por demanda, y cada pauta con su estado.
- **Código sin uso**: escribir funciones antes de que un estudio las necesite repite el error de construir por adelantado. Entran por promoción desde estudios reales.
- **"Sin dudas legales" no es alcanzable hoy**: tres dudas (1.2) que solo cierra el INEI o un abogado.
- **`lineage` incompleto**: parte de las variables derivadas no tiene regla publicada [C]; se marca `unknown` y abre consulta.
- **Corpus completo antes que catálogo: no**; inventario completo sí, lectura por demanda (P7).
- **RAG**: no hasta que la búsqueda por catálogo falle de forma medida.

## 5. Fuentes

- DHS Program, encuestas de Perú: https://dhsprogram.com/methodology/survey-search.cfm?pgtype=main&SrvyTp=country&ctry_id=33
- DHS Program, datasets de Perú: https://dhsprogram.com/data/available-datasets.cfm?ctryid=33
- DHS Program, términos de uso: https://dhsprogram.com/Data/terms-of-use.cfm
- DHS AI Assistant (MCP): https://dhsprogram.com/data/DHS-AI-Assistant.cfm
- IHME GBD connector: https://claude.com/marketplace/connectors/ihme-gbd
- INEI, sistema de microdatos (presentación): https://proyectos.inei.gob.pe/microdatos/
- Datos Abiertos Perú, ENDES 2024 (ODbL): https://www.datosabiertos.gob.pe/dataset/encuesta-demogr%C3%A1fica-y-de-salud-familiar-endes-2024-instituto-nacional-de-estad%C3%ADstica-e
- DS 043-2001-PCM, art. 97: https://www.minsa.gob.pe/Recursos/OGTI/SINADEF/DS-043-2001-PCM.pdf
- DS 016-2017-PCM: https://www.reniec.gob.pe/Transparencia/intranet/imagenes/noticias/comunicado/DS-016-2017-PCM.pdf
- Ley 29733 actualizada: https://lpderecho.pe/ley-proteccion-datos-personales-ley-29733-actualizada/
- DS 016-2024-JUS: https://lpderecho.pe/reglamento-ley-proteccion-datos-personales-decreto-supremo-016-2024-jus/
- DL 822, art. 9, criterio de INDECOPI: https://cerlalc.org/wp-content/uploads/dar/jurisprudencia/2188.pdf
- Banco Mundial, esquemas de microdatos: https://worldbank.github.io/schema-guide/chapter06.html
- Banco Mundial, estándares para difusión lista para IA: https://worldbank.github.io/ai4data/cookbook/ai-ready-dissemination/standards
- Anthropic, Agent Skills: https://www.anthropic.com/engineering/equipping-agents-for-the-real-world-with-agent-skills
- Anthropic, Writing effective tools for agents: https://anthropic.com/engineering/writing-tools-for-agents
- Anthropic, Code execution with MCP: https://www.anthropic.com/engineering/code-execution-with-mcp
- inei-microdatos (PyPI): https://libraries.io/pypi/inei-microdatos
- DHS Program Code Share: https://github.com/dhsprogram · https://blog.dhsprogram.com/anatomy-of-an-indicator_guide-to-dhs-statistics/
- srvyr: https://cloud.r-project.org/web/packages/srvyr/refman/srvyr.html
- samplics, resumen comparativo (CAMIS): https://psiaims.github.io/CAMIS/python/survey-stats-summary.html
- mcptools y btw (Posit): https://opensource.posit.co/blog/2025-07-21_mcptools-0-1-0/
- MCP-for-Stata: https://github.com/SepineTam/mcp-for-stata
- Pseudocode Programming Process (resumen y crítica): https://blog.codinghorror.com/pseudocode-or-code/
- How to Design Programs, design recipe: https://htdp.org/HtDP2e/part_preface.html
- DIME Analytics, guía de código y estilo Stata: https://worldbank.github.io/dime-data-handbook/coding.html
- DIME, estándares de estilo (PEP 8, tidyverse, Stata): https://github.com/worldbank/dime-standards
- Comparative Wealth Index (DHS MR9): https://dhsprogram.com/publications/publication-MR9-Methodological-Reports.cfm
- Foro DHS, pesos al combinar encuestas: https://userforum.dhsprogram.com/index.php?t=msg&goto=17861&S=Google
