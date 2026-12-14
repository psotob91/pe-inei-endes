# Prompt de arranque: fase 2, sesión B (funciones de referencia, datos sintéticos, learn/)

Modelo y esfuerzo: **Sonnet 5.5 · esfuerzo medium**. Es construcción contra un diseño ya fijado
(`docs/fase2/diseno-fase2.md` y la puerta `fase2-diseno`); el juicio de diseño ya se hizo en la apertura. Si a mitad
de sesión aparece una decisión de análisis nueva, se detiene y se propone a Percy (no se decide en silencio).
Abrir una sesión nueva con carpeta de trabajo `C:/unofficial-pe-inei-catalog/pe-inei-endes` y pegar el texto de abajo.

---

Primera línea de tu respuesta: confirma que eres Sonnet con esfuerzo medium (lo que espera ESTADO.md) y, si no, dilo.
Responde siempre en español. Solo R con data.table.

Sesión B de la fase 2 del catálogo ENDES pe-inei-endes. Comprueba en ESTADO.md que `phase: 2`, `status: open` y
`fase2-diseno-decided: yes`. Si esa puerta no está en `yes`, corre `/decisiones sync fase2-diseno`: si F2D-1 a F2D-12
siguen sin decidir, dilo a Percy y no construyas.

Lee, en este orden: CLAUDE.md, ESTADO.md (sección «Fase 2 — sesión de apertura»), docs/fase2/diseno-fase2.md,
docs/decisions/fase2-diseno_decisiones.md (texto literal de cada decisión y comentarios de Percy),
docs/audit/p12b_survey-srvyr.md, docs/audit/p12b_pointblank.md (condiciones de uso), INTERFAZ.md,
knowledge/facts/fecundidad-mortalidad-ninez-dhs.md §4-§5 y el plan rector §2g (cinco pasos, learn/).

Qué hacer:
1. `/decisiones sync fase2-diseno`; aplica solo lo decidido.
2. Paquete R en `r/` (EMP-6; nombre según F2D-10): DESCRIPTION, NAMESPACE por roxygen2, testthat. Imports: data.table,
   haven, survey (y lo que F2D-5 diga de srvyr).
3. Funciones `read`, `merge`, `design` (y el atajo de mujeres de REC0111) con los **cinco pasos** del plan 2g, cada una
   con su prueba de equivalencia paso a paso = función. Antes, lee las copias de los estudios que se promueven
   (`C:\health-research-workspace\insurance-htn-dm-care-cascade\tools\lib-endes.R` `read_mod`;
   `C:\health-research-workspace\elnino-endes-mde\R\02-frame.R` `read_cols`) y anota su origen (P12).
4. Datos sintéticos según F2D-12 (fixtures a mano con las trampas: estrato de una UPM, nombres en minúsculas, mujer no
   entrevistada, mujer de 13 años en 2018) y prueba en ellos lonely.psu (F2D-1) y, si se decidió, que el jackknife JK1
   con `mse = TRUE` reproduce la fórmula de pseudovalores del DHS (F2D-2).
5. Páginas `learn/` en Quarto para cada función compuesta, sobre los sintéticos.
6. Comprobación local contra la bóveda: las funciones leen un año real de RECH0, CSALUD01 y REC0111 y el diseño
   reproduce los conteos de `docs/fase2/diag_diseno_rech0.csv` (estratos, UPM, estratos de una UPM). Solo conteos de
   diseño: nunca cruces desenlace con exposición.
7. `catalog_check.R` en verde; `CHANGELOG.md` (sin publicar) e `INTERFAZ.md` (las funciones pasan a «Estable» solo al
   etiquetar v0.2.0, en la sesión C).

Reglas: nunca cruces desenlace con exposición (solo marginales); todo número sale de un script; marcas [V]/[C: motivo]/[P];
microdatos solo en la bóveda; ningún extracto de filas ni informe HTML de pointblank en git. Toda decisión nueva se
propone con alternativas y se consulta con Percy con botones; se registra en docs/decisions/.

Cierre: actualiza ESTADO.md (next → sesión C, Sonnet medium), escribe `docs/prompts/fase2_sesionC.md`, commit (push solo
si Percy lo pide), resume y DETENTE. Declara el modelo de cada subagente.
