* mortalidad_infantil.do — indicador mortalidad-infantil (fase 3, S2; cadena independiente, sin leer r/)
* spec.yaml y knowledge/facts/fecundidad-mortalidad-ninez-dhs.md §2 [V: guía DHS-8 p347-350]:
*   tabla de vida de cohorte sintética; segmentos [0,1), [1,3), [3,6), [6,12) meses;
*   periodo 0-4: t1 = V008 - 60, t2 = V008;  periodo 5-9: t1 = V008 - 120, t2 = V008 - 60 (sin el mes de la entrevista);
*   cohortes del segmento [a1, a2): A nacidos en [t1-a2, t1-a1) (½), B en [t1-a1, t2-a2) (1), C en [t2-a2, t2-a1) (½);
*   numerador: muertes con B5 == 0 y a1 <= B7 < a2, ponderadas ½/1/½; en el periodo 0-4 las muertes de C cuentan enteras
*     (SC-1: texto de la guía, p349); el denominador de C sigue en ½;
*   denominador: sobrevivientes a a1 (B5 == 1 o B7 >= a1), ponderados ½/1/½;
*   neonatal = 1000 q0; infantil = 1000 (1 - Π(1 - q)); posneonatal = infantil - neonatal.
*   Un fallecido sin B7 no cuenta como muerte ni como expuesto (spec, missing): se excluye.
* Peso: V005/1e6 de la madre; conglomerado V001 de la madre. Jackknife MSE (tasas_comun.do).
* Salidas: cada año 2009-2024 y cada par de años consecutivos (pool_weights = "inei", dos variantes de conglomerado).
args repo
do "`repo'/stata/00_config.do" "`repo'"
do "$REPO/stata/tasas_comun.do"
local id "mortalidad-infantil"
global TAG "mort"

capture program drop mort_est
program define mort_est
    args years cvar label
    tasas_births "`years'"
    local nb3 = $TB_NB3
    tasas_cluster `cvar'
    * fallecidos sin edad al morir: fuera
    quietly drop if B5 == 0 & missing(B7)
    quietly drop if !inlist(B5, 0, 1)
    preserve
    use "$WORK/_tw_${TAG}.dta", clear
    local nw = _N
    restore
    foreach p in 0 5 {
        local t2off = cond(`p' == 0, 0, 60)
        preserve
        generate double t2 = V008 - `t2off'
        generate double t1 = t2 - 60
        local s = 0
        foreach seg in "0 1" "1 3" "3 6" "6 12" {
            local ++s
            local a1 : word 1 of `seg'
            local a2 : word 2 of `seg'
            generate double cA = (B3 >= t1 - `a2') & (B3 < t1 - `a1')
            generate double cB = (B3 >= t1 - `a1') & (B3 < t2 - `a2')
            generate double cC = (B3 >= t2 - `a2') & (B3 < t2 - `a1')
            generate double surv = (B5 == 1) | (B5 == 0 & B7 >= `a1')
            generate double death = (B5 == 0) & (B7 >= `a1') & (B7 < `a2')
            local cN = cond(`p' == 0, 1, 0.5)
            generate double D`s' = w * surv * (0.5 * cA + cB + 0.5 * cC)
            generate double N`s' = w * death * (0.5 * cA + cB + `cN' * cC)
            drop cA cB cC surv death
        }
        egen double _inper = rowmax(D1 D2 D3 D4)
        quietly count if _inper > 0
        local nch = r(N)
        collapse (sum) N1 N2 N3 N4 D1 D2 D3 D4, by(CLUS)
        local k = _N
        quietly svyset CLUS, vce(jackknife) mse
        quietly svy jackknife ///
            neonatal = (1000 * _b[q1]) ///
            infantil = (1000 * (1 - (1 - _b[q1]) * (1 - _b[q2]) * (1 - _b[q3]) * (1 - _b[q4]))) ///
            posneonatal = (1000 * (1 - (1 - _b[q1]) * (1 - _b[q2]) * (1 - _b[q3]) * (1 - _b[q4])) - 1000 * _b[q1]) ///
            , mse nodots: ratio (q1: N1/D1) (q2: N2/D2) (q3: N3/D3) (q4: N4/D4)
        tempname b V
        matrix `b' = e(b)
        matrix `V' = e(V)
        local df = e(df_r)
        local t = invttail(`df', 0.025)
        local nrep = e(N_reps)
        local nmiss = e(N_misreps)
        local per = cond(`p' == 0, "0-4", "5-9")
        local j = 0
        foreach m in neonatal infantil posneonatal {
            local ++j
            local est = `b'[1,`j']
            local se = sqrt(`V'[`j',`j'])
            post taspf ("mortalidad-infantil") ("`=subinstr("`years'", " ", "-", .)'") ("`per'") ("`m'") ("`label'") ///
                (`est') (`se') (`df') (`est' - `t'*`se') (`est' + `t'*`se') (`est' - 2*`se') (`est' + 2*`se') ///
                (`k') (`nw') (`nch') (`nb3') ($TW_NV011) (.) (.) ("réplicas `nrep', perdidas `nmiss'; por 1000 nacidos vivos")
        }
        restore
    }
end

tasas_open `id'
forvalues y = 2009/2024 {
    mort_est "`y'" year_V001 "pool=none;b3=exclude"
    display as text "mortalidad `y' lista"
}
forvalues y = 2009/2023 {
    local y2 = `y' + 1
    mort_est "`y' `y2'" year_V001 "pool=inei;cluster=year_V001;b3=exclude"
    mort_est "`y' `y2'" V001 "pool=inei;cluster=V001;b3=exclude"
    display as text "mortalidad `y'-`y2' lista"
}
tasas_close `id'
