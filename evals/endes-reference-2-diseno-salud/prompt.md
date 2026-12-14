---
name: "endes-reference-2-diseno-salud"
description: "endes-reference: caso 2 (peso, conglomerado y estrato del cuestionario de salud)"
tags: ["endes-reference", "pe-inei-endes"]
plugins: ["../.."]
runs: 3
max_turns: 10
allowed_tools: ["Read", "Glob", "Grep", "Skill"]
---

Voy a estimar una proporción con el cuestionario de salud (15 años o más) de la ENDES 2019. ¿Qué variable de peso, qué conglomerado y qué estrato tengo que usar, y de qué archivo sale cada uno?
