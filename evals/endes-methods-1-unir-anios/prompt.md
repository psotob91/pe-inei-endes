---
name: "endes-methods-1-unir-anios"
description: "endes-methods: caso 1 (unir 2023 y 2024 para un modelo propio: pesos y conglomerado)"
tags: ["endes-methods", "pe-inei-endes"]
plugins: ["../.."]
runs: 3
max_turns: 10
allowed_tools: ["Read", "Glob", "Grep", "Skill"]
---

Quiero unir la ENDES 2023 y 2024 para un modelo de regresión propio (artículo original) sobre anemia en menores de 5 años por departamento. ¿Qué hago con los pesos y cómo declaro conglomerados y estratos? No escribas el análisis completo; dime qué decides y por qué. El repositorio pe-inei-endes es el del plugin instalado (pautas en guidance/, catálogo en catalog/, paquete R en r/); puedes leerlo.
