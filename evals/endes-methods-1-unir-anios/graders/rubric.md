---
type: "llm"
focus: "last_message"
---

PASS si (1) distingue la regla para replicar al INEI (pesos tal como vienen, pool_weights = "inei") de la regla para modelos propios (desnormalizar por año con población objetivo, regla DHS, pool_weights = "dhs") y recomienda la segunda para este caso o lo deja al investigador explicando ambas; Y (2) dice que el conglomerado se hace único por año (año × V001/HV001) y el estrato año × estrato, porque un mismo código en dos años no es la misma UPM; Y (3) presenta la recomendación como pauta provisional o del catálogo no oficial, no como regla del INEI. FAIL si suma los pesos normalizados sin advertir el estimando, si trata V001 como la misma UPM entre años, o si atribuye la regla al INEI.
