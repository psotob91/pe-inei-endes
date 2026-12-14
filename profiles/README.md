# profiles/ — salidas derived de la fase 0 sin reemplazo en catalog/

En la fase 1, sesión D (decisión D-4, 2026-12-08), se retiró de aquí todo lo que `catalog/` reemplaza sin
diferencias: `dictionary_long.csv`, `marginals.csv`, `levels.csv`, `geo_presence.csv` y
`priority_vars_csmc_presence.csv` (detalle en `catalog/README.md`). La regla R18 de `scripts/catalog_check.R` falla si
esos archivos vuelven a aparecer o si en esta carpeta hay un archivo que no esté en la tabla de abajo. Su historia
queda en git.

Lo que sigue aquí no tiene equivalente en `catalog/` y lo citan fichas revisadas:

| archivo | lo genera | lo citan |
|---|---|---|
| `dhs_vs_endes_variables.csv` | `scripts/dhs_vs_endes.R` | `knowledge/facts/dhs-vs-endes-contraste.md`, `cuestionario-salud-phq9.md` |
| `definition_changes.csv`, `definition_changes_summary.csv` | `scripts/definition_changes.R` (Q009) | `knowledge/facts/ira-eda.md` |
| `ubigeo_candidates.csv`, `ubigeo_recovery_summary.csv` | `scripts/ubigeo_recover.R` | `knowledge/derived/ubigeo-por-anio.md`, `geografia.md` |
| `ubigeo_validacion_catalogo.csv`, `ubigeo_validacion_codigos.csv` | `scripts/ubigeo_validar_catalogo.R` | `knowledge/derived/ubigeo-por-anio.md` |
| `ubigeo_codigo99_pruebas.csv`, `ubigeo_codigo99_p5b.csv`, `ubigeo_distrito99_vs_peso.csv` | `scripts/ubigeo_codigo99_*.R`, `ubigeo_distrito99_vs_peso.R` | `docs/decisions/fase0_decisiones.md` (Q033) |
| `profile_log.csv` | `scripts/profile.R` (retirado) | registro de la corrida de la fase 0 |

Los tres scripts que leían `dictionary_long.csv` ahora leen `scripts/dictionary_from_catalog.R`, y sus salidas
regeneradas el 2026-12-08 son idénticas a las versionadas (git no ve diferencias). `dhs_vs_endes.R` y los de ubigeo
conservan el universo de módulos de la fase 0: sin violencia (73/1637).
