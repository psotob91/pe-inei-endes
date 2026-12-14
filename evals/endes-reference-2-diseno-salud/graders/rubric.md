---
type: "llm"
focus: "last_message"
---

PASS si indica las tres cosas: (1) peso PESO15_AMAS del archivo CSALUD01 (dividido entre 1 000 000, o al menos
que es el peso propio del cuestionario de salud y no HV005 ni V005); (2) conglomerado QHCLUSTER (o equivalente
HV001 del hogar); (3) estrato construido como departamento por HV022 (o HV022 con el departamento), tomado de RECH0
porque no viene en CSALUD01, unido por HHID. FAIL si propone HV005 o V005 como peso del cuestionario de salud, si
omite el estrato o si inventa variables que no existen.
