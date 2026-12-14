* csmc_tratamiento_alcohol.do — indicador csmc-tratamiento-alcohol (fase 3, S2; cadena independiente)
* spec.yaml: numerador QS730 == 1. Flujo: quien nunca bebió (QS206 = 2) salta la 730.
* El spec no fija el denominador ni el código 8; se estiman todas las combinaciones:
*   den = all-15plus (quien nunca bebió cuenta como no tratado) | ever-drinkers (solo QS206 == 1)
*   code8 = no_tratado | excluir (código 8 de QS730)
* Lectura de esta cadena [P]:
*   - all-15plus: si QS730 tiene 1, 2 u 8 se usa; si falta y QS206 == 2, vale 0 (no tratado); si no, sin dato (n_missing).
*   - ever-drinkers: QS206 == 1 y QS730 con 1, 2 u 8; QS206 == 1 con QS730 sin dato va a n_missing.
args repo
do "`repo'/stata/00_config.do" "`repo'"
do "$REPO/stata/csmc_comun.do"
local id "csmc-tratamiento-alcohol"
csmc_open `id'
post csmcpf ("`id'") (2015) ("prop") ("") (.) (.) (.) (.) (.) (.) (.) (.) ("excluido: QSRESULT perdido en CSALUD01 2015 (RV2-D12, Q050)")
foreach y in 2014 2016 2017 2018 2019 2020 2021 2022 2023 2024 {
    csmc_load `y'
    * valor de 730 en la escala 1/2/8; nunca bebió sin 730 -> 2 (no tratado)
    generate byte a730 = cond(inlist(QS730, 1, 2, 8), QS730, cond(QS206 == 2, 2, .))
    foreach dd in all-15plus ever-drinkers {
        if "`dd'" == "all-15plus" generate byte base = U == 1
        else generate byte base = U == 1 & QS206 == 1
        generate byte miss = base == 1 & missing(a730)
        foreach c8 in no_tratado excluir {
            generate byte den = base == 1 & (inlist(a730, 1, 2) | (a730 == 8 & "`c8'" == "no_tratado"))
            generate byte num = den == 1 & a730 == 1
            csmc_post, id(`id') year(`y') measure(prop) variant("den=`dd';code8=`c8'") num(num) den(den) miss(miss)
            drop den num
        }
        drop base miss
    }
    drop a730
}
csmc_close `id'
