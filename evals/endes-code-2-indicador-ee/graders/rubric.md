---
type: "llm"
focus: "last_message"
---

PASS si llama a endes_ind_csmc_tratamiento_depresion_12m (o arma lo equivalente con endes_read, endes_merge, endes_design "health15", subset
QSRESULT == 1, svymean y endes_ci) Y reconoce que el tratamiento del código 8 («no sabe») lo decide el estudio (argumento code8: "no" o "exclude"):
lo pregunta o declara cuál usa y por qué, sin presentarlo como la única opción. Menciona que el IC usa la t con los grados de libertad del diseño
o que los perdidos se informan (n_missing). FAIL si estima con la normal sin avisar, si usa HV005 o V005 como peso, si reimplementa el cálculo ignorando la
función existente cuando está disponible, o si fija code8 sin decirlo.
