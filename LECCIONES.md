# LECCIONES

Formato: fecha · etiqueta · lección · cómo aplicarla. Se promueven por lotes (4u del arnés).

- 2026-11-11 · [hooks] · Los hooks en R reciben el JSON de PreToolUse por stdin; para probarlos desde
  bash con rutas Windows, genera el JSON con `jsonlite` en un archivo (el shell colapsa `\\`).
  · Probar siempre con un script R de prueba, no con `echo`.
- 2026-11-11 · [hooks] · Los hooks son fail-open: un error del script deja pasar la acción y avisa por
  stderr. · Si aparece "[hook] error", revisar antes de seguir.
- 2026-11-11 · [hooks] · Los hooks de `.claude/settings.json` se cargan al iniciar sesión: en la sesión
  que los crea no están activos. · Verificar en la sesión siguiente que disparan.
- 2026-11-11 · [endes][fetch] · `utils::download.file` no abre los zips de datosabiertos.gob.pe, aunque un
  HEAD previo dio 200; el portal de microdatos y inei.gob.pe sí bajan. · Diagnosticar con `curl::` y un
  user-agent explícito, o usar el portal como canal de respaldo por año.
- 2026-11-11 · [endes][fetch] · El portal de microdatos se consulta replicando su formulario: POST a
  `CambiaEnc.asp`, `CambiaAnio.asp` y `cambiaPeriodo.asp` con `_cmbEncuesta` en `escape()` latin-1
  (`Encuesta+Demogr%E1fica+y+de+Salud+Familiar+%2D+ENDES`), `_cmbAnno` y `_cmbTrimestre=5`.
  · Reusar este método para `sources.yaml` en la fase 1, en vez de adivinar códigos.
- 2026-11-11 · [endes] · ENDES 2009–2012 no trae el módulo «Encuesta de salud» (414); existe desde 2013.
  · El PHQ-9 no puede existir antes de 2013 en este canal.
- 2026-12-08 · [endes][fuentes] · Que un documento no esté en `sources.yaml` no prueba que no exista:
  `extract_sources.R` solo eligió los diccionarios de 2014, 2019 y 2024, y la sesión C leyó eso como «no hay
  diccionarios 2009-2013». · Antes de afirmar que falta un documento, listar los miembros de los zips
  (`unzip -Z1`), no solo el manifiesto.
- 2026-12-08 · [repos hermanos] · Una sesión de otro repo (`sis-mortalidad-infantil`) usó `fetch.R` de este y dejó
  filas sin commit en `config/fetch_plan.csv` y `manifests/data.csv`. · Al empezar cada sesión, mirar `git status` y
  rastrear el origen por la nota del plan antes de tocar nada. Lo descargado se conserva como procedencia.
- 2026-12-08 · [R][bash] · `Rscript -e '...'` con regex (`"\."`) dentro de comillas de bash rompe los escapes, y un
  `python` que escribe código R puede dejar `"\."`, que no es válido en R. · Usar `[.]` en las regex de R y scripts en
  el scratchpad en vez de `-e` largos.
- 2026-12-08 · [retiro] · Para retirar una salida derived citada por fichas revisadas: (1) probar con un script que el
  reemplazo es idéntico; (2) cambiar los scripts lectores y confirmar que sus salidas no cambian (`git diff` vacío);
  (3) redirigir las citas con una nota de actualización; (4) dejar una regla en `catalog_check.R` que impida que el
  archivo vuelva.
- 2026-12-08 · [shiny][inventario] · Un `renderUI` dentro de una pestaña oculta no se dibuja hasta que la pestaña se
  abre, y un árbol que solo cuelga de las crudas esconde las intermedias que salen de documentos o curado
  (`catalog/surveys.yaml`). · En la prueba en navegador, abrir cada pestaña y contar los elementos contra el manifiesto.
- 2026-12-08 · [tracker] · `reblock` falla cerrado sin adaptador del proyecto. · No rodearlo: registrar la decisión de
  Percy en `docs/decisions/` y dejar `blocks` como está hasta que exista el adaptador (hrsh-core).
- 2026-12-08 · [web] · gob.pe responde HTTP 418 a la lectura automática. · Para canales del INEI, leer el portal propio
  (appinei.inei.gob.pe) o pedir a Percy que confirme la página.
- 2026-12-13 · [yaml][manifiestos] · `yaml::write_yaml()` sobre todo `sources.yaml` cambia las listas de un elemento a
  escalar (18 entradas `inherited_by` alteradas), y en Windows `cat()` en modo texto ya escribe CRLF: añadir `\r\n` a
  mano deja `\r\r\n`. · Para registrar fuentes, agregar al final con `cat(yaml::as.yaml(nuevas), append = TRUE)` y
  revisar `git diff --stat` antes de commitear.
- 2026-12-13 · [traspaso] · Un paquete de otro repo puede citar consultas con otra numeración (su «Q024» no era
  nuestra Q024) y resumir una decisión con más fuerza que su fuente («desnormalizan» frente a «no se plantea»). · Leer
  el digest original antes de anotar y atribuir la conclusión a quien la escribió.
