---
name: "endes-code-3-unir-modulos"
description: "endes-code: caso 3 (unir mujeres con hogar; sin pista en el prompt, RV2-D6)"
tags: ["endes-code", "pe-inei-endes"]
plugins: ["../.."]
runs: 3
max_turns: 10
allowed_tools: ["Read", "Glob", "Grep", "Skill"]
---

En la ENDES 2019 quiero unir las mujeres de REC0111 con los datos del hogar de RECH0 (HV022 y HV024). ¿Cómo lo hago en R sin perder ni duplicar filas? La bóveda local está en "D:/boveda". Escribe el código (no lo ejecutes). El repositorio pe-inei-endes (paquete R `peineiendes` en r/, catálogo en catalog/) está en "C:/unofficial-pe-inei-catalog/pe-inei-endes"; puedes leerlo.
