---
id: G-002
title: Estratos con una sola UPM y UPM únicas en dominios
status: approved
version: 0.1.0
date: 2026-12-14
author: Claude (Opus 5.5) para Percy Soto-Becerra
decision: S4-2 (puerta fase3-s4), decidida por Percy en la página 2026-12-14, «propuesta»
related: [F2D-1, Q046, S3 comparación]
---
# G-002 · Estratos con una sola UPM y UPM únicas en dominios

> Pauta propia del catálogo no oficial. **No** es la posición del INEI.

## Problema
La varianza por linealización necesita al menos dos UPM por estrato. En la ENDES pasa en dos niveles:
1. **Diseño completo**: estratos con una sola UPM.
2. **Dominio** (subpoblación, p. ej. personas con puntaje PHQ-9 ≥ 15): estratos donde solo una UPM tiene casos del dominio,
   aunque el estrato tenga varias en el diseño.

## Hechos
- **Diseño completo** (derived, `docs/fase2/diag_diseno_rech0.csv`): 0 estratos con una sola UPM de 2009 a 2020; **17**
  por año de 2021 a 2024 (240 estratos). La causa y la regla del INEI siguen abiertas (Q046: ¿inclusión forzosa?).
- **R `survey` 4.5** [V: `?surveyoptions`]: `survey.lonely.psu = "adjust"` centra el estrato de una UPM en la media
  poblacional en vez de la media del estrato. Para dominios, la ayuda dice que la fórmula da un resultado positivo
  pero no insesgado cuando solo una UPM tiene datos del dominio; con `survey.adjust.domain.lonely = TRUE` aplica el
  mismo ajuste dentro del dominio.
- **Stata 19** [V: `svy.pdf`, svyset p210 y Variance estimation p230, páginas del visor]: `singleunit(centered)` centra
  los estratos de una unidad en la media global (y toma nₕ/(nₕ − 1) = 1). `svy, subpop()` calcula sobre el diseño completo.
- **Comparación R-Stata** (derived, S3, `docs/fase3/comparacion/README.md`): con `adjust.domain.lonely = FALSE`, R y Stata
  coinciden a 1e-15 en el EE de las 240 cifras de CSMC (con y sin estratos de una UPM): `adjust` del diseño completo
  equivale a `centered`. Con la opción del paquete (F2D-1: `TRUE`) el EE de R es **mayor** en dominios pequeños, también
  en 2014-2020 (sin estratos de una UPM en el diseño): brecha de tratamiento hasta 7e-5 absoluto (≈ 0,5 % del EE). Los
  grados de libertad de la t también difieren (R: UPM con datos en el dominio; Stata: diseño completo).

## Opciones
| Opción | Gana | Pierde o arriesga |
|---|---|---|
| **A. F2D-1: `adjust` + `adjust.domain.lonely = TRUE`** (paquete hoy) | EE algo más conservador en dominios pequeños; no subestima donde el dominio deja una UPM | no coincide con Stata ni con software que no ajusta el dominio (diferencia ≤ 0,5 % medida en CSMC) |
| B. `adjust` + `adjust.domain.lonely = FALSE` | coincide con Stata `centered` a 1e-15; replicación entre programas exacta | en dominios con una UPM por estrato, la contribución de ese estrato puede ser casi nula (EE sesgado hacia abajo, según la ayuda de `survey`) |
| C. `"certainty"` | correcto si las 17 UPM son de inclusión forzosa | si no lo son, subestima el EE; solo con respuesta del INEI (Q046) |
| D. `"average"` / `scaled` | estable | otro estimador; ni el paquete ni Stata lo usan por defecto |
| E. `"remove"` o colapsar estratos a mano | — | `remove` subestima; colapsar exige criterio documentado del diseño |

## Recomendación
1. **Análisis propios**: mantener F2D-1 (opción A). Informar en métodos: «estratos con una sola UPM: centrado en la media
   poblacional (`survey.lonely.psu = "adjust"`), aplicado también dentro de dominios». `endes_design` informa cuántos
   estratos de una UPM hay en el diseño y en cada dominio (`endes_lonely_report`).
2. **Replicar con Stata u otro software**: correr también la opción B para separar el efecto de software del de método,
   y decirlo. La diferencia de S3 es un hecho de software, no un error.
3. **Dominios con muchos estratos de una UPM** [P]: si la proporción de estratos con una sola UPM en el dominio es alta,
   el EE es frágil con cualquier opción: reportar el CV y marcar la estimación (criterio del INEI de CV, si aplica).
4. **Si el INEI responde Q046** que son de certeza: nueva decisión que reemplace F2D-1 para 2021-2024 (opción C).

## Qué pasa si el supuesto falla
El supuesto de A es que el ajuste dentro del dominio es preferible a dejar la contribución casi nula. Si un estudio de
simulación o la respuesta del INEI mostrara lo contrario, la opción B pasa a principal; el cambio en el EE es ≤ 0,5 %
en lo medido.

## Alcance
Varianza por linealización (Taylor) con el paquete. No aplica al jackknife de tasas (no usa `lonely.psu`; la ayuda de
`survey` dice que el ajuste de dominio no existe para diseños de réplicas). Esta pauta **no** cambia F2D-1.
