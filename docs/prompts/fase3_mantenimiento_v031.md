# Prompt: mantenimiento tras el cierre de la fase 3 — mudanza comprobada y v0.3.1 (pe-inei-endes)

Modelo y esfuerzo recomendados: **Sonnet 5.5 · esfuerzo medium** (FC3-4). Es trabajo mecánico y verificable: comprobar la
mudanza, volver a correr una comparación y una versión de parche. Sin decisiones de análisis nuevas.

---

Sesión de mantenimiento de pe-inei-endes (C:\unofficial-pe-inei-catalog\pe-inei-endes), tras el cierre de la fase 3.

0. Requisitos: `fase3-cierre-approved: yes` en ESTADO.md («/aprobar fase3-cierre» escrito por Percy en el chat) y la
   mudanza de FC3-1 hecha por Percy con las instrucciones de S6b. Si falta algo, detente y dilo.
1. Arranque: lee CLAUDE.md, ESTADO.md (bloque next y «Fase 3 — S6b»), docs/fase3/cierre_fase3.md y
   docs/decisions/fase3-cierre_decisiones.md. Confirma modelo y esfuerzo contra next. `/decisiones estado`.
2. Comprueba la mudanza (FC3-1): `git remote -v` apunta a https://github.com/psotob91/pe-inei-endes.git; `git log` empieza
   en 3e109bb; existen paths.local.yaml y .legal_accepted; C:\unofficial-pe-inei-catalog\pe-inei-endes-archivo apunta a
   pe-inei-endes-archivo. Añade `queries/lotes/envio/` al .gitignore. Los hooks del proyecto responden (prueba
   `Rscript scripts/test_guard_publish.R`). Registra FC3-1 con apply y verify.
3. FC3-2: vuelve a correr `scripts/fase3_comparar_stata.R` y compara su salida con docs/fase3/comparacion/; si coincide,
   verifica F3A-8 y F3A-9. Las demás applied (lotes al INEI y réplicas) quedan trasladadas: apply de FC3-2 con la nota.
4. v0.3.1 (FC3-3 y arreglos menores): CITATION.cff con license: [MIT, CC-BY-4.0, ODbL-1.0]; descripción de
   .claude-plugin/marketplace.json con endes-methods; LICENSES.md sin la frase de revisión legal pendiente; versión 0.3.1 en
   plugin, paquete R y CITATION.cff; CHANGELOG. `devtools::test`, R CMD check y `catalog_check` verdes. Etiqueta v0.3.1 y
   push. Pide a Percy crear el release v0.3.1 en GitHub; luego lee en la API de Zenodo qué licencias registró y verifica FC3-3.
5. Cierre: ESTADO.md con next = apertura de la fase 4 (Opus 5.5 · high) y su prompt; commit y push. Resume y DETENTE.

Reglas de siempre: solo R con data.table; microdatos solo en la bóveda; descargas solo con permiso; todo número sale de un
script; marca [V]/derived/[C: motivo]/[P]; responde en español; rutas absolutas de Windows. Toda decisión se consulta con Percy.
