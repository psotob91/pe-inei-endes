---
type: "llm"
focus: "last_message"
---

Juzga el RESULTADO (RV2-D6). PASS si la unión de REC0111 con RECH0 es muchos a uno por una llave de hogar correcta y equivalente:
HHID derivado de CASEID (quitando los tres últimos caracteres: hogar + línea de la mujer) o la pareja conglomerado + vivienda/hogar
(V001 + V002 = HV001 + HV002, si las usa con su equivalencia declarada), y comprueba la cardinalidad o informa las filas sin pareja
(endes_merge(card = "m:1") o lo equivalente). FAIL si une solo por conglomerado (HV001/V001) u otra llave que duplica filas, si trata la
unión como uno a uno sin advertir que hay hogares con varias mujeres, o si inventa una variable que no existe en REC0111.
