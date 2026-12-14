* csmc_tratamiento_minsa.do — indicador csmc-tratamiento-minsa (fase 3, S2; cadena independiente)
* spec.yaml: tratados por depresión (QS707 == 1) que lo recibieron en el MINSA (pregunta 708, respuesta múltiple).
* Almacenamiento (catalog/qs708_codes.csv): 2014-2022 QS708 texto de letras; 2023-2024 QS708_<código> 0/1.
* 2022 no se estima (spec: «2022 se detiene», Q036: EA ambiguo en el texto de letras).
* Reglas de armonización del spec (harmonization_options), todas estimadas:
*   minsa-amplio       A, E (+ EA desde 2022; + AA y AB desde 2023)
*   minsa-primer-nivel E (+ EA desde 2022)
*   csmc-solo          EA (solo 2023-2024)
* Denominador: all-15plus (universo) | tratados (QS707 == 1). code8 solo aplica a all-15plus.
* Lectura de esta cadena [P]: un tratado sin lugar registrado (texto vacío en 2014-2021; todos los QS708_* en 0 o
* perdidos en 2023-2024) no se puede clasificar y sale del denominador (n_missing). «Y» (no sabe) es respuesta: no MINSA.
* En 2014-2021 el texto solo trae letras sueltas (A-J, X, Y), así que «contiene A» y «contiene E» son inequívocos.
args repo
do "`repo'/stata/00_config.do" "`repo'"
do "$REPO/stata/csmc_comun.do"
local id "csmc-tratamiento-minsa"
csmc_open `id'
foreach r in minsa-amplio minsa-primer-nivel csmc-solo {
    post csmcpf ("`id'") (2015) ("prop") ("rule=`r'") (.) (.) (.) (.) (.) (.) (.) (.) ("excluido: QSRESULT perdido en CSALUD01 2015 (RV2-D12, Q050)")
    post csmcpf ("`id'") (2022) ("prop") ("rule=`r'") (.) (.) (.) (.) (.) (.) (.) (.) ("no estimado: EA ambiguo en el texto de 708 de 2022 (Q036)")
}
foreach y in 2014 2016 2017 2018 2019 2020 2021 2023 2024 {
    csmc_load `y'
    if `y' <= 2021 {
        generate str40 s708 = ustrupper(strtrim(QS708))
        generate byte answered = s708 != ""
        generate byte pA  = strpos(s708, "A") > 0
        generate byte pE  = strpos(s708, "E") > 0
        generate byte pEA = 0
        generate byte pAA = 0
        generate byte pAB = 0
    }
    else {
        egen byte _nplaces = rowtotal(QS708_A QS708_AA QS708_AB QS708_B QS708_C QS708_D QS708_E QS708_EA QS708_F QS708_G QS708_H QS708_I QS708_J QS708_X QS708_Y)
        generate byte answered = _nplaces > 0
        generate byte pA  = QS708_A == 1
        generate byte pE  = QS708_E == 1
        generate byte pEA = QS708_EA == 1
        generate byte pAA = QS708_AA == 1
        generate byte pAB = QS708_AB == 1
    }
    generate byte r_amplio  = pA | pE | pEA | pAA | pAB
    generate byte r_primer  = pE | pEA
    generate byte r_csmc    = pEA
    foreach r in minsa-amplio minsa-primer-nivel csmc-solo {
        local rv = cond("`r'" == "minsa-amplio", "r_amplio", cond("`r'" == "minsa-primer-nivel", "r_primer", "r_csmc"))
        if "`r'" == "csmc-solo" & `y' < 2023 {
            post csmcpf ("`id'") (`y') ("prop") ("rule=`r'") (.) (.) (.) (.) (.) (.) (.) (.) ("no aplica: EA solo existe desde 2022 (csmc-solo, solo 2023-2024)")
            continue
        }
        * denominador: universo (all-15plus)
        generate byte miss = U == 1 & (!inlist(QS707, 1, 2, 8) | (QS707 == 1 & !answered))
        foreach c8 in no_tratado excluir {
            generate byte den = U == 1 & !miss & (inlist(QS707, 1, 2) | (QS707 == 8 & "`c8'" == "no_tratado"))
            generate byte num = den == 1 & QS707 == 1 & `rv'
            csmc_post, id(`id') year(`y') measure(prop) variant("rule=`r';den=all-15plus;code8=`c8'") num(num) den(den) miss(miss)
            drop den num
        }
        drop miss
        * denominador: tratados
        generate byte miss = U == 1 & QS707 == 1 & !answered
        generate byte den = U == 1 & QS707 == 1 & answered
        generate byte num = den == 1 & `rv'
        csmc_post, id(`id') year(`y') measure(prop) variant("rule=`r';den=tratados;code8=na") num(num) den(den) miss(miss)
        drop den num miss
    }
    capture drop s708
    capture drop _nplaces
    drop answered pA pE pEA pAA pAB r_amplio r_primer r_csmc
}
csmc_close `id'
