---
name: "endes-reference-1-trigger"
description: "endes-reference: caso 1 (dispara y da años y archivo de una variable)"
tags: ["endes-reference", "pe-inei-endes"]
plugins: ["../.."]
runs: 3
max_turns: 10
allowed_tools: ["Read", "Glob", "Grep", "Skill"]
---

¿En qué años de la ENDES está la pregunta de tratamiento por depresión en los últimos 12 meses (variable QS707), en qué archivo viene y cuántos casos tiene cada año?
