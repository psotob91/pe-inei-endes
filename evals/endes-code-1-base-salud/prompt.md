---
name: "endes-code-1-base-salud"
description: "endes-code: caso 1 (construir la base del cuestionario de salud de un año con su diseño)"
tags: ["endes-code", "pe-inei-endes"]
plugins: ["../.."]
runs: 3
max_turns: 10
allowed_tools: ["Read", "Glob", "Grep", "Skill"]
---

Necesito el código R para armar la base del cuestionario de salud de la ENDES 2019 lista para estimar un porcentaje con su error estándar: peso, conglomerado y estrato incluidos, y solo las personas de 15 años o más con cuestionario completo. La bóveda local está en "D:/boveda". Escribe el código (no lo ejecutes). El repositorio pe-inei-endes (paquete R `peineiendes` en r/, catálogo en catalog/) está en "C:/unofficial-pe-inei-catalog/pe-inei-endes"; puedes leerlo.
