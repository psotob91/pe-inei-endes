# Prompt: fase 3, sesión S6 — publicación (pe-inei-endes)

Modelo y esfuerzo recomendados: **Opus 5.5 · esfuerzo high**. Hay juicio legal y de publicación irreversible (Zenodo archiva para siempre; repo público desde una instantánea).

---

Sesión S6 de la fase 3 en pe-inei-endes (C:\unofficial-pe-inei-catalog\pe-inei-endes): publicación (F3A-12, F3A-13).

1. Arranque: lee CLAUDE.md, ESTADO.md (bloque next y «Fase 3 — S5»), docs/fase3/plan_fase3.md (§S6 y pendientes) y LEGAL.md. Confirma modelo y esfuerzo contra next.
   Corre /decisiones sync (sin ArtifactData, lee decisions.json) y /decisiones estado.
2. Licencias de EMP-7 sin cambio (MIT código, CC BY 4.0 contenido, ODbL 1.0 catálogo). Revisión legal de fondo y escaneo de celdas pequeñas
   (R4b y escaneo de docs/ y profiles/) antes de la primera versión pública.
3. Propón a Percy (puerta nueva) el repo público desde una instantánea (commit raíz) de la etiqueta v0.3.0; el repo privado queda como archivo.
   Los SHA citados en decisions.json, ESTADO.md y registros apuntan al archivo; el README lo dice. Nada se publica sin la decisión de Percy en el chat.
4. Sitio: GitHub Pages desde learn/ cuando el repo sea público; los enlaces de pautas.qmd a guidance/ se resuelven a la URL de GitHub.
5. DOI de Zenodo (integración con GitHub en v0.3.0): la cuenta y el enlace los crea Percy.
6. Pendiente de S5: EMP-9 sigue applied. El secreto existe y `evals` corrió (run 49301260534) pero el caso endes-methods-1 con plugin dio 2/3; investiga el informe (artefacto del run) y vuelve a disparar antes de verificar.
7. Cierre: ESTADO.md, commit y push. Resume y DETENTE.

Reglas de siempre: solo R con data.table; microdatos solo en la bóveda; descargas solo con permiso; todo número sale de un script; marca
[V]/derived/[C: motivo]/[P]; responde en español; rutas absolutas de Windows. Toda decisión se propone y se consulta con Percy.
