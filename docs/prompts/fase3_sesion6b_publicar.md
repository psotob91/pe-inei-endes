# Prompt: fase 3, sesión S6b — publicar v0.3.0 (pe-inei-endes)

Modelo y esfuerzo recomendados: **Opus 5.5 · esfuerzo high**. Son acciones irreversibles en GitHub y Zenodo (repo público, archivo permanente).

---

Sesión S6b de la fase 3 en pe-inei-endes (C:\unofficial-pe-inei-catalog\pe-inei-endes): publicar v0.3.0 (F3A-12, F3A-13, PUB-1 a PUB-7).

1. Arranque: lee CLAUDE.md, ESTADO.md (bloque next y «Fase 3 — S6»), docs/fase3/publicacion/revision_legal.md y el registro
   docs/decisions/fase3-publicacion_decisiones.md. Confirma modelo y esfuerzo contra next. Corre /decisiones sync fase3-publicacion
   (filas con db_list del artefacto si no hay ArtifactData) y /decisiones estado.
2. Nada se publica sin que Percy escriba en el chat «/aprobar fase3-publicacion» (regístralo con la CLI: approve --chat-text literal).
3. Con la aprobación: etiqueta anotada v0.3.0 en main y push al privado; `gh repo rename pe-inei-endes-archivo`;
   `Rscript scripts/fase3_instantanea.R <carpeta fuera del repo>`; crear psotob91/pe-inei-endes público desde esa carpeta y empujar main y
   v0.3.0; apuntar el remoto local al archivo. Comprueba en GitHub que el repo nuevo tiene 1 commit y no trae queries/lotes/envio/.
4. Pide a Percy (no lo hagas tú): fuente de Pages = «GitHub Actions»; secreto ANTHROPIC_API_KEY en el repo nuevo si quiere evals; activar
   el repo en Zenodo y crear el release v0.3.0 (Zenodo archiva al crear el release y solo ve repos públicos).
5. Con el DOI: CITATION.cff y README en un commit del repo público; verifica PUB-1, PUB-6, PUB-7, F3A-12, F3A-13 y FC-8 con evidencia.
6. Informe de cierre de la fase 3 (docs/fase3/cierre_fase3.md) y propuesta de la puerta de cierre a Percy.
7. Cierre: ESTADO.md, commit y push. Resume y DETENTE.

Reglas de siempre: solo R con data.table; microdatos solo en la bóveda; descargas solo con permiso; todo número sale de un script; marca
[V]/derived/[C: motivo]/[P]; responde en español; rutas absolutas de Windows. Toda decisión se propone y se consulta con Percy.
