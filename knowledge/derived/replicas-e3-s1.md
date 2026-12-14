---
status: draft
kind: derived
authored: 2026-12-13
authored_by: sonnet 5.5 (S1, fase 3)
---
# Réplicas E3 (a), S1: discrepancias con los informes del INEI

Resumen en `docs/fase3/replicas/README.md`; cifras en `docs/fase3/replicas/resultado.csv` (derived, `scripts/fase3_replicas.R`). Dudas para el INEI: Q052 a Q055.

- TGF 2015 (R 2,562 frente a 2,5 [V: Informe principal 2024 p27]) y B.2.33 de 2024 con la regla literal (p353).
- Mortalidad: EE, CV e IC de 2023-2024 no se reproducen (p354-356); 5 de 25 estimaciones puntuales no coinciden.
- Síntomas depresivos `inei`: 2014, 2016 y 2021 [V: informes ENT 2023 p186, 2024 p184]; la regla es inferida de esa serie [C: no es réplica independiente].
- Defecto de código encontrado: unión de años por posición en `endes_ind_mortalidad` y `endes_ind_tgf` (pares que cruzan 2014→2015).
