# Licencias de este repositorio

Decisión EMP-7 (Percy, 2026-12-13, opción «propuesta»; registro en
`docs/decisions/empaquetado-dependencia_decisiones.md`). No es asesoría legal: la revisión legal queda pendiente
antes de hacer público el repo (fase 3; dudas abiertas en `LEGAL.md`). Carpetas de la fase 3 asignadas por PUB-4 (Percy, 2026-12-14), sin cambiar ninguna licencia.

| Qué | Carpetas | Licencia | Texto oficial |
|---|---|---|---|
| Código | `scripts/`, `tools/`, `hooks/`, `.claude/`, `.claude-plugin/`, `.github/`, `stata/*.do`, el paquete R (`r/`, con su propio `LICENSE`) y los scripts de las skills | MIT | [`LICENSE`](LICENSE) |
| Contenido propio | `knowledge/`, `guidance/`, `queries/`, `indicators/`, `docs/`, `config/`, `manifests/`, `stata/out/`, `learn/`, `evals/`, `README.md`, `LEGAL.md` y el texto de las skills (`skills/`) | Creative Commons Atribución 4.0 Internacional (CC BY 4.0) | <https://creativecommons.org/licenses/by/4.0/legalcode.es> |
| Catálogo derivado de los microdatos | `catalog/` y `profiles/` | Open Database License 1.0 (ODbL), con el compartir-igual | <https://opendatacommons.org/licenses/odbl/1-0/> |

Por qué la ODbL en el catálogo: varios años de la ENDES se publican en la Plataforma Nacional de Datos Abiertos bajo
ODbL (`LEGAL.md`), y sigue abierto si el catálogo derivado cae bajo su compartir-igual (duda legal 2). Mientras no se
resuelva, se elige la lectura prudente: quien publique una base derivada de `catalog/` la comparte bajo ODbL.

## Lo que ninguna de estas licencias cubre

- **Material de terceros**: informes, cuestionarios, diccionarios y manuales del INEI y del programa DHS. Se enlazan
  y se citan con página; no se republican. Las citas breves dentro de las fichas son citas con fuente, no licencia.
- **Microdatos**: viven en la bóveda privada, nunca en git. Su uso se rige por las condiciones de cada canal
  (`LEGAL.md`); los del programa DHS no se comparten con nadie.
- Las licencias de arriba no dan derechos sobre los nombres INEI, ENDES ni DHS. Este repositorio no está afiliado a
  esas instituciones.

## Cómo atribuir

`CITATION.cff` da la cita del repositorio. Para los datos, cita también al INEI como dice `LEGAL.md` («Cómo citar»).

Desde v0.3.0 el repositorio es público (F3A-13, PUB-1) y estas licencias rigen para cualquiera. El archivo privado
con la historia completa (`pe-inei-endes-archivo`) sigue bajo EMP-8: tener acceso no autoriza a redistribuirlo.
