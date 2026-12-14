# Cobertura de evidencia por indicador (fase 3, S3, 2026-12-14)

Escalera (plan §2c): E2 implementado en R · **E3 parcial** = cadena independiente en Stata coincide (parte b) pero no hay cifra oficial para la réplica (parte a) ·
**E3** = (a) y (b). Fuentes: `docs/fase3/replicas/README.md` (a), `docs/fase3/comparacion/README.md` (b). Marcas: derived = sale de un script.

| Indicador | Nivel | (a) réplica de cifra publicada | (b) R frente a Stata | Rótulo |
|---|---|---|---|---|
| `csmc-tratamiento-depresion-12m` | **E3 parcial** | sin cifra oficial (S1-4, Q055) | puntual 20/20; EE 20/20 con `adjust.domain.lonely = FALSE`, 18/20 con F2D-1 | sin cifra oficial |
| `csmc-brecha-tratamiento` | **E3 parcial** | sin cifra oficial | puntual 80/80; EE 80/80 (FALSE), 24/80 (F2D-1) | sin cifra oficial |
| `csmc-tratamiento-alcohol` | **E3 parcial** | sin cifra oficial | puntual y EE 40/40 | sin cifra oficial |
| `csmc-tratamiento-minsa` | **E3 parcial** | sin cifra oficial | puntual 60/60 (tras corregir `code8`, v0.2.2); EE 60/60 (FALSE), 36/60 (F2D-1) | sin cifra oficial |
| `csmc-sintomas-depresivos-9items` | E2 | discrepancy: `inei` 11/16 coinciden (S1; S1-3, Q054) | puntual 40/40; EE 40/40 (FALSE), 36/40 (F2D-1) | (a) pendiente |
| `tgf` | E2 | discrepancy: 18/22 (S1; S1-1, Q052) | puntual 31/31; EE 31/31 con réplicas float32 | (a) pendiente |
| `mortalidad-infantil` | E2 | discrepancy: 22/37 (S1; EE publicado no se reproduce, Q053) | puntual 186/186; EE 186/186 con réplicas float32 | (a) pendiente |

Ninguno llega a E3 completo: los tres con cifra oficial no pasan (a), los cuatro sin cifra oficial no tienen (a). Las diferencias de EE entre R y Stata son hechos de software
documentados (UPM únicas en el dominio; réplicas en float de Stata), no errores de método. Subirán a E3 si el INEI responde Q052-Q055 o si Percy decide otra regla de comparación.
