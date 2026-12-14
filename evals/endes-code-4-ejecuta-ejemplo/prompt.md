---
name: "endes-code-4-ejecuta-ejemplo"
description: "endes-code: caso 4 (ejecuta sobre la bóveda de ejemplo y da un número calculable a mano, RV2-D6 c)"
tags: ["endes-code", "pe-inei-endes"]
plugins: ["../.."]
runs: 3
max_turns: 15
allowed_tools: ["Read", "Glob", "Grep", "Skill", "Bash"]
---

Con la bóveda de ejemplo del paquete R peineiendes (función endes_example_vault(); el paquete está en "/mnt/c/unofficial-pe-inei-catalog/pe-inei-endes/r" y se carga con pkgload::load_all), calcula para 2019 la proporción de personas de 15 años o más con cuestionario de salud completo que recibieron tratamiento por depresión en los últimos 12 meses (pregunta QS707), excluyendo del denominador a quienes respondieron «no sabe» (código 8). Ejecuta el código con Rscript y dame el número con cuatro decimales.
