# Decisiones de la fase 0

Registro textual; no se reinterpreta. Se importará al tracker `/decisiones` en la fase 1
(decisión D0-4).

## 2026-11-11 · Sesión de la fase 0

**D0-0 · Modelo de la sesión principal.** Propuesta: cambiar a Sonnet medium (lo que pide el plan).
Elegido: «Seguir en Opus 5.5».

**D0-pre · Preguntas previas.**
- (a) Microdatos: «No, descárgalos».
- (b) Años y módulos: «te voy a subir una captura de pantalla para que veas, lo demas proponmelo tu en
  base a tu conocimiento experto en epidemiologia e inf causal de manera ineractiva pra q yote confirme o
  rechce o te proponga mas y luego tu corrobores facriblidad con data.»
  Captura: estudio CSMC «Efecto de la implementación de los Centros de Salud Mental Comunitaria en la
  brecha de tratamiento de la depresión en el Perú: estudio cuasi experimental con la ENDES 2014–2024»;
  estudio «Efecto de El Niño costero (2017 y 2023) en diarrea, infección respiratoria y anemia infantil».
  Mensaje: «puedes hacer un barrido rapido de literatura [...] Ojo el outcome de desnutricion cronica y
  emacion tamibne podria entrar no? no lo habia considerado peor tenemos esos puntaje Z».
- (c) Respaldo: «por ahora en mi backup personal q luego se subira a un drive. si puedo guardar en drive
  los microdatos abiertos de inei, eso esta permitido.»

**D0-1 · CSMC: años, módulos y covariables.** Elegido: «2014–2024, núcleo (Recomendado)». Años
2014–2024; módulos CSALUD01, RECH0, RECH1, RECH23; confusores candidatos: edad, sexo, educación, estado
civil, lengua materna, urbano/rural, región natural, altitud, riqueza (con sensibilidad sin ella), efectos
fijos de área y de año. No ajustar: seguro, tabaco, alcohol, HTA, diabetes, violencia de pareja.

**D0-2 · El Niño: años y módulos.** Sin elegir. Comentario textual: «recuerda q para diarrea, ira,
anemia, desnutricion, si tenemos muchoas años antes, porq no ampliar hacia atras? necesito justificacion
cietnitfioc epidmeiologica no e datos». Estado: reabierta, con nueva propuesta.

**D0-2b · El Niño: ventana de años (tras la justificación epidemiológica).** Elegido:
«2009–2024; principal 2012+ (Recomendado)». Descarga 2009–2024 con los módulos del niño y del hogar.
Uso propuesto para el protocolo: exposición codificada en todos los años (ICEN o anomalía de lluvia),
incluidos 2009–10 y 2015–16; event study con referencia en años sin evento costero fuerte; 2009–2013
para leads, placebos y sensibilidad; talla por cohortes según edad al evento.

**D0-3 · Antropometría.** Elegido: «Crónica 2ria, emaciación explor. (Recomendado)». HAZ
como desenlace secundario con diseño de cohortes por edad al evento; WHZ como exploratorio.

**D0-4 · Registro.** Elegido: «Registro simple; tracker en fase 1 (Recomendado)».

**D0-5 · Canal de descarga.** Texto de Percy: «hay un portal de microdatos inei te paso, ahi creo q esta
todo completo, si es asi preferiria q todo lo bajes de ahi: https://proyectos.inei.gob.pe/microdatos/».
Aplicado: el portal tiene ENDES 1996–2025 [V]; `config/fetch_plan.csv` se regenera solo con el portal
(`scripts/build_fetch_plan.R`), formato SPSS, el único disponible en todos los años 2009–2024.
El zip de datos abiertos de 2018 ya bajado se conserva en la bóveda (inmutable) como copia adicional.

**D0-6 · Respaldo.** Texto de Percy: «Respecto a mi ruta de respaldo, ahora solo tendremos una sola
carpeta, no tendre una copia aun. Esa la subire a drive.» Aplicado: una sola bóveda
(`C:/unofficial-pe-inei-catalog/pe-inei-vault`), sin copia por ahora; Percy la subirá a Drive.

## 2026-11-11 · Sesión de continuación de la fase 0 (Sonnet medium)

**D0-7 · Diccionario largo del `profile`: ¿a git o local?** Propuesta: local, fuera de git (por LEGAL.md
y Q003). Alternativas: a git completo; a git solo nombres y códigos. Texto de Percy: «recuerda y memoriza q
todo lo de inei ya publicado y abierto ya no esta protegida, y la i dea es poder tener diccionarios ya
masticadso y validados por nosotros si no para que seria este repo, para q los usuarios puedan usarlo ps y
beneficiarse.» Aplicado: `profiles/dictionary_long.csv` (4,4 MB) se versiona en git; el tope de 5 MB del hook
`guard_publish` sigue vigente. **Pendiente de conciliar:** `LEGAL.md` v0 todavía dice que los documentos del
INEI se tratan como protegidos (DL 822 art. 9) y Q003 sigue abierta; Percy decide que lo ya publicado y abierto
no está protegido. Se lleva a la revisión legal de la fase 3 y se mantiene la cita de fuente en cada ficha.

**D0-8 · Puerta `protocols-a-delivered`.** Propuesta: dejar en `no` (opción «No, aún no»). Texto de Percy:
«a q te refieres con q fueron entregados, en este caso vamos a escribir de cero como te dije?». Aclarado en el
chat: es la condición de entrada de la fase 1 (plan §3), protocolos de CSMC y El Niño entregados desde el
arnés. Aplicado: la puerta queda en `no`; Percy decide cómo se entiende para protocolos escritos de cero.

**D0-9 · Aclaración de D0-7 (postura legal provisional) y de la puerta.** Texto de Percy: «a ver de pednietns, los
documetnos del inei si bien no los puedo compartir yo, si los puedo revisar y analizar y usar procesadso y
guardar mi backup, actualiza eso de manera provisional hasta q hagas la inv corresondiente». Aplicado:
`LEGAL.md` (fila DL 822) fija la postura provisional: no compartir los documentos del INEI; sí revisarlos,
analizarlos, usarlos procesados y respaldarlos en privado. Esto **corrige mi lectura de D0-7** («lo ya
publicado y abierto ya no está protegido»): el diccionario largo y los metadatos derivados siguen en git, en
repo privado hasta la fase 3, y la investigación legal (Q003) decide si pueden hacerse públicos.
Sobre la puerta: «protocols-a-delivered esta bien, voy a terminarlos en el otro repo y te aviso para pasar a
fase 1.» Aplicado: la puerta queda en `no` hasta que Percy avise.
Preferencia de etiquetado: Percy pregunta qué es [C] y pide una etiqueta «mas informativa para acordarme».
Aplicado: `[C: motivo]` (ver CLAUDE.md).

**D0-10 · Precisión de la postura legal: enlaces sí, PDF no, espejo interno sí.** Texto de Percy: «ojo lo abierto
de los pdf de inei pueden compartirse sus enlaces, sus pdfs no porq sus enlaces ya lo comparten pero yo si debo
tener un espejo para uso interno y los usuarios tendran lo mismo cuando lo jalen de los enclaes». Aplicado:
`LEGAL.md` (fila DL 822) actualizada; cada fuente de `manifests/sources.yaml` lleva `origin_zip_url`
(enlace oficial del zip del portal que contiene el PDF), `link_shareable: true` y `file_shareable: false`.
Sigue provisional hasta la investigación legal (Q003).

**D0-11 · Regla de respaldo de originales.** Propuesta de la sesión de ubigeos (regla de Percy 2026-11-11):
copia idéntica en la bóveda, con sha256 y manifiesto, de todo original usado para extraer datos. Percy eligió
«Sí, agregar la regla (Recomendado)». Aplicado: línea en `CLAUDE.md` (Reglas duras). Auditoría 2026-11-11:
124 zips de `data.csv` y 68 documentos de `sources.yaml` verifican su sha256; 0 archivos de la bóveda sin
registrar; la caché de esta sesión solo contiene salidas propias (no originales). Pendiente: campo «quién lo
aportó» y la captura de pantalla de D0-pre.

**D0-12 · Código de distrito 99 (120699, Junín/Satipo) en análisis distrital.** Texto de Percy: «aunque es seguro
prefiero q lo fusiones o con pangoa o mazamari para efectos de analisis distritial» (la sesión de ubigeos había
registrado antes la opción «categoría propia»; esta preferencia es posterior). Propuesta y elegido: «Pangoa
120606 + sensibilidad (Recomendado)». Aplicado: para análisis a nivel distrito, 120699 → 120606 (Pangoa) como
análisis principal; sensibilidades: 120699 → 120604 (Mazamari) y 120699 → provincia 1206. En el catálogo de
ubigeos el 120699 conserva su categoría propia; la fusión es una regla de análisis, no un cambio de código.
Respaldo [P, evidencia débil por coordenadas desplazadas]: profiles/ubigeo_codigo99_pruebas.csv y
ubigeo_codigo99_p5b.csv (Pangoa es el CCPP más cercano en 64 % de los conglomerados 2010-2020; ~1/3 de los de
2018-2020 caen más cerca de 120609, Vizcatán del Ene, creado desde Pangoa: error de clasificación esperable hacia
el nulo). Ver Q033.

**D0-12 (nota de corrección, 2026-11-11).** La frase «error de clasificación esperable hacia el nulo» de D0-12 se
retira: asignar covariables distritales de Pangoa a conglomerados que en parte caen en Vizcatán del Ene o Mazamari
es error de medición de una covariable ecológica, no un error binario no diferencial de exposición; su sesgo puede
ir en cualquier dirección [C: depende de la estructura del error]. Consecuencia: las dos sensibilidades
(120699 → 120604 y 120699 → provincia 1206) pasan de «respaldo» a **obligatorias** en todo análisis distrital que
incluya hogares con 120699. Señalado por la sesión de pe-inei-ubigeos; la decisión de Percy no cambia.

**D0-pre (respaldo de la captura, 2026-11-11).** Percy reenvió la captura original de la fase 0 en el chat. Copiada a
`../pe-inei-vault/endes/sources/aportes_percy/D0-pre_captura_protocolos_2026-11-11.png` (63 838 bytes, sha256
`22e8bfa0b6e639b65a676dbb9f6589e7e5c0010f87f4c4d7e9ba45a1907bc907`, copia idéntica verificada) y registrada en
`manifests/sources.yaml` (`percy-D0-pre-captura-protocolos`, aportada por Percy, URL `[C: URL no registrada]`). Contenido: lista de
entregables con los informes de desarrollo del protocolo de los estudios CSMC (ENDES 2014-2024) y El Niño costero
(2017 y 2023), presentados a la Dirección de Investigación y al CIEI.

**D0-13 · «Quién lo aportó» en los manifiestos.** Texto de Percy: «yo aporte todos los documentos q descargue, pon mi
usaurio gitbug». Aplicado: `provided_by: psotob91` en las 124 filas de `manifests/data.csv` y las 69 fuentes de
`manifests/sources.yaml` (`scripts/set_provided_by.R`; no sobrescribe valores existentes). Verificado: los 124
zips y 69 documentos siguen verificando su sha256. Nota: `scripts/fetch.R` añade filas nuevas sin ese campo; al
usarlo de nuevo hay que volver a correr `set_provided_by.R`.

**D0-14 · Puerta `protocols-a-delivered`.** Texto de Percy: «ya tengo el protocolo, para la fase 1 dime q prompt uso
par ararncarla y llamr delotro repo ese protocolo». Propuesta y elegido: «Sí, con CSMC basta (Recomendado)». Aplicado:
`gates.protocols-a-delivered: yes` en `ESTADO.md`; el protocolo de CSMC está en
`C:/health-research-workspace/csmc-mental-health/04_protocol/protocol-a-ensap.docx` (H4 cerrada; el envío al CIEI lo
hace Percy). El de El Niño sigue en la fase H2 de su repo y entra como lote posterior. Prompt de arranque guardado
en `docs/prompts/fase1_sesionA.md`.
