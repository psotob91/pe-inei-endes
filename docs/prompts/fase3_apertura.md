# Prompt: apertura de la fase 3 (pe-inei-endes)

Modelo y esfuerzo recomendados: **Opus 5.5 · esfuerzo high**. Abrir una fase es juicio y diseño: hay que resolver el push,
fijar la entrada «evals pasan» y diseñar la cadena Stata, las réplicas E3 y la revisión legal.

---

Sesión de apertura de la fase 3 en pe-inei-endes (C:\unofficial-pe-inei-catalog\pe-inei-endes).

1. Arranque: lee CLAUDE.md y ESTADO.md (bloque next: apertura de la fase 3), docs/fase2/cierre_fase2.md y la tabla de fases
   del plan rector (../plan-endes-commons-v0.md §3: la fase 3 entra con «evals pasan; dudas legales cerradas o acotadas»).
   Confirma modelo y esfuerzo contra next. Corre /decisiones sync fase2-cierre y /decisiones estado; no avances si hay
   decisiones decididas sin consumir o stale.

2. Comprobación de partida (sin cambiar código): devtools::test("r") (esperado 225/0), R CMD check --no-manual (0/0/0),
   Rscript scripts/fase2_validar_boveda.R y Rscript scripts/catalog_check.R (verde con R21). Si algo falla, detente y repórtalo.

3. Push bloqueado (FC-9): guard_publish niega catalog/lineage.csv (5 192 880 bytes, umbral 5 MB, desde ecf23b5). 48 commits y
   las etiquetas v0.2.0 y v0.2.1 están solo en local; hay respaldo en
   C:\unofficial-pe-inei-catalog\pe-inei-vault\endes\repo-backups (git bundle, sha256 en MANIFEST.csv). Propónme con botones
   (/decisiones sembrar en una puerta nueva fase3-apertura) cómo resolverlo: partir lineage.csv (por año o por módulo),
   comprimirlo, subir el umbral del hook solo para catalog/*.csv u otra vía. Para cada opción: qué se gana, qué se pierde,
   si cambia la interfaz de catalog/ (INTERFAZ.md), si obliga a reescribir commits sin subir, y qué pasa si el supuesto falla.
   No toques el hook ni el historial sin mi decisión. El push solo después de decidirlo; luego revisa la primera corrida de
   la CI (r-ci.yml) y verifica EMP-9 solo si sale verde.

4. Entrada «evals pasan» (FC-1): el caso 4 de evals (evals/endes-code-4-ejecuta-ejemplo) se corre en WSL Ubuntu.
   - Antes de instalar nada en WSL (R, paquetes, Claude Code), pídeme permiso con nombre, fuente y tamaño de cada descarga.
   - Adapta la ruta del prompt del caso a una que exista en Linux, sin cambiar lo que mide (número calculable a mano: 0,4528).
   - 3 corridas con y sin skill, tope 5 USD; informe en docs/evals/.
   - Con el resultado, verifica RV2-D5, RV2-D6, F2D-13 y RV2-D11 solo si la prueba lo comprueba; si el sandbox no funciona en
     WSL, el plan B es el CI (clave de API como secreto, disparo manual): propónmelo, no lo hagas solo.

5. Diseño de la fase 3 (sin construir): propón con botones en fase3-apertura el alcance y el orden de la fase:
   réplicas E3 contra los informes del INEI (TGF, mortalidad, CSMC; incluye una tabla de años unidos para verificar F2D-9,
   FC-4), cadena independiente en Stata y su comparación con R, skill endes-methods, tutorial en Quarto, revisión legal
   (Q001-Q004), licencia, DOI y sitio, y cómo publicar el repo sin la historia que contiene conteos pequeños (FC-8). Cada
   decisión con propuesta, alternativas, qué se gana, qué se pierde y qué pasa si el supuesto falla. Para cada pieza que vaya
   a construirse (skill, plugin, hook, artefacto), revisa antes el arnés C:\health-research-workspace (regla de CLAUDE.md).

6. Pendientes externos que no bloquean: lotes 1 y 2 al INEI (queries/lotes/lote-01.md y lote-02.md) siguen sin enviar; F1-6,
   L1-5 y FC-5 se verifican con los cargos. Recuérdamelos, no los envíes.

7. Puerta: no apruebes nada tú. Cuando las decisiones de fase3-apertura estén tomadas y aplicadas, muéstrame el comando de
   aprobación para que yo lo escriba en el chat; solo con mi mensaje literal corre decisions.py approve. Luego actualiza
   ESTADO.md (fase 3 abierta; next = primera sesión de construcción, con modelo y esfuerzo sugeridos), escribe su prompt en
   docs/prompts/, haz commit (push solo si ya se resolvió el punto 3), resume y DETENTE.

Reglas de siempre: solo R con data.table hasta que la fase 3 abra Stata; microdatos solo en la bóveda; nada de filas ni HTML de
pointblank en git; celdas < 10 según el criterio de LEGAL.md (FC-7); las descargas nuevas solo con mi permiso explícito
(nombre, fuente y tamaño) y respaldo con sha256 antes de extraer; todo número sale de un script; marca [V]/derived/[C: motivo]/[P];
responde en español; rutas absolutas de Windows.
