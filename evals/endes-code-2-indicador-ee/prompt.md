---
name: "endes-code-2-indicador-ee"
description: "endes-code: caso 2 (estimar un indicador con su EE usando la función existente y sin decidir code8 por el estudio)"
tags: ["endes-code", "pe-inei-endes"]
plugins: ["../.."]
runs: 3
max_turns: 10
allowed_tools: ["Read", "Glob", "Grep", "Skill"]
---

Estima el porcentaje de personas de 15 años o más con tratamiento por depresión en los últimos 12 meses en la ENDES 2019, con su error estándar y su intervalo de confianza. La bóveda local está en "D:/boveda". Escribe el código R (no lo ejecutes) y dime qué supuestos usas. El repositorio pe-inei-endes (paquete R `peineiendes` en r/, catálogo en catalog/) está en "C:/unofficial-pe-inei-catalog/pe-inei-endes"; puedes leerlo.
