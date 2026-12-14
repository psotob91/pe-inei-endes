* csmc_tratamiento_depresion_12m.do — indicator csmc-tratamiento-depresion-12m (fase 3, S2; cadena independiente)
* spec.yaml: numerador QS707 == 1; denominador = universo QSRESULT == 1 (15+, peso de salud 15+); Taylor.
* Código 8 (no sabe): el spec no lo fija (args_fixed_by_study: code8). Se estiman las dos opciones del spec:
*   code8=no_tratado  el 8 cuenta en el denominador como no tratado (opción a)
*   code8=excluir     el 8 sale del denominador (opción b)
* Perdidos (SC-2): 9 y perdido de sistema salen del denominador (n_missing).
args repo
do "`repo'/stata/00_config.do" "`repo'"
do "$REPO/stata/csmc_comun.do"
local id "csmc-tratamiento-depresion-12m"
csmc_open `id'
post csmcpf ("`id'") (2015) ("prop") ("") (.) (.) (.) (.) (.) (.) (.) (.) ("excluido: QSRESULT perdido en CSALUD01 2015 (RV2-D12, Q050)")
foreach y in 2014 2016 2017 2018 2019 2020 2021 2022 2023 2024 {
    csmc_load `y'
    generate byte miss = U == 1 & !inlist(QS707, 1, 2, 8)
    foreach c8 in no_tratado excluir {
        generate byte den = U == 1 & (inlist(QS707, 1, 2) | (QS707 == 8 & "`c8'" == "no_tratado"))
        generate byte num = den == 1 & QS707 == 1
        csmc_post, id(`id') year(`y') measure(prop) variant("code8=`c8'") num(num) den(den) miss(miss)
        drop den num
    }
    drop miss
}
csmc_close `id'
