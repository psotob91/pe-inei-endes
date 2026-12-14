---
name: "endes-methods-2-upm-stata"
description: "endes-methods: caso 2 (EE de R distinto de Stata en un dominio pequeño, 2022)"
tags: ["endes-methods", "pe-inei-endes"]
plugins: ["../.."]
runs: 3
max_turns: 10
allowed_tools: ["Read", "Glob", "Grep", "Skill"]
---

Estimé con R (survey) la proporción de tratamiento entre personas con síntomas depresivos moderados a severos de la ENDES 2022 y mi colega con Stata obtiene la misma estimación puntual pero un error estándar un poco menor. ¿Quién está mal y qué debería reportar? El repositorio pe-inei-endes es el del plugin instalado (pautas en guidance/, catálogo en catalog/, paquete R en r/); puedes leerlo.
