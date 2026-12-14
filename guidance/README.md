# guidance/ — pautas propias de la ENDES (plan rector §2e)

Pautas para decisiones que **no son mecánicas** y que no tienen respuesta oficial del INEI ni del DHS: cómo unir años,
qué hacer con estratos de una sola UPM, cómo comparar riqueza entre años. Una pauta **nunca** es la posición del INEI.
La skill `endes-methods` (`skills/endes-methods/SKILL.md`) apunta aquí; el método general de encuestas complejas vive en
el arnés (`hrsh-methods`, skill `complex-surveys`).

Formato (plan §2e): problema · opciones · recomendación · sustento · alcance · autor, fecha y versión · estado.
Estados: `provisional` (redactada, sin decisión de Percy) o `approved` (decidida por Percy en la puerta que la lista).
Marcas: **[V]** fuente y página · **derived** sale de un script del repo · **[C: motivo]** sin verificar · **[P]** propuesta.

| Pauta | Tema | Estado | Decisión |
|---|---|---|---|
| [G-001](G-001-unir-anios-pesos.md) | Unir años: pesos, estratos y conglomerado | approved (2026-12-14) | S4-1 (puerta `fase3-s4`) |
| [G-002](G-002-upm-unicas.md) | Estratos con una sola UPM y UPM únicas en dominios | approved (2026-12-14) | S4-2 (puerta `fase3-s4`) |
| [G-003](G-003-indice-riqueza.md) | El índice de riqueza no se compara entre años | approved (2026-12-14) | S4-3 (puerta `fase3-s4`) |

Una pauta pasa a `approved` solo cuando Percy decide su entrada en el tracker (`/decisiones sync fase3-s4`); el cambio
de estado se hace en el archivo de la pauta y en esta tabla, con el commit citado en `apply`.
