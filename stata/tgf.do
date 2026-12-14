* tgf.do — indicador tgf (fase 3, S2; cadena independiente, sin leer r/)
* spec.yaml: TGF = 5 × suma de las tasas por edad 15-19 a 45-49 (grupos 3 a 9). Tasa = nacimientos ÷ años-mujer en los
* meses 1-36 antes de la entrevista (sin el mes de la entrevista).
*   nacimientos: REC21 con 1 <= V008 - B3 <= 36; grupo = int((B3 - V011)/60) en 3..9  [V: guía DHS-8 p210]
*   años-mujer: meses de la ventana [V008-36, V008-1] que la mujer pasó en cada grupo ÷ 12  [V: guía DHS-8 p211]
*     (aquí como intersección de la ventana con [V011 + 60g, V011 + 60g + 59]; equivale al reparto de la guía)
* Salidas: cada año 2009-2024 y cada par de años consecutivos (pool_weights = "inei"), con las dos variantes de
* conglomerado del par (ver tasas_comun.do).
args repo
do "`repo'/stata/00_config.do" "`repo'"
do "$REPO/stata/tasas_comun.do"
local id "tgf"
global TAG "tgf"

capture program drop tgf_est
program define tgf_est
    args years cvar label
    * --- exposición por mujer y grupo, totalizada por conglomerado
    tasas_women "`years'"
    tasas_cluster `cvar'
    local nw = _N
    generate double L = V008 - 36
    generate double U = V008 - 1
    forvalues g = 3/9 {
        generate double E`g' = w * max(0, min(U, V011 + 60*`g' + 59) - max(L, V011 + 60*`g') + 1) / 12
    }
    local wy = 0
    forvalues g = 3/9 {
        quietly summarize E`g'
        local wy = `wy' + r(sum)
    }
    collapse (sum) E3-E9, by(CLUS)
    quietly save "$WORK/_tgf_e.dta", replace
    * --- nacimientos por conglomerado y grupo
    tasas_births "`years'"
    local nb3 = $TB_NB3
    tasas_cluster `cvar'
    generate double d = V008 - B3
    generate int g = floor((B3 - V011) / 60)
    quietly keep if inrange(d, 1, 36) & inrange(g, 3, 9)
    local nbirths = _N
    forvalues k = 3/9 {
        generate double N`k' = w * (g == `k')
    }
    quietly summarize w
    local wb = r(sum)
    collapse (sum) N3-N9, by(CLUS)
    quietly merge 1:1 CLUS using "$WORK/_tgf_e.dta", nogenerate
    forvalues k = 3/9 {
        quietly replace N`k' = 0 if missing(N`k')
    }
    local k = _N
    quietly svyset CLUS, vce(jackknife) mse
    quietly svy jackknife tgf = (5 * (_b[r3] + _b[r4] + _b[r5] + _b[r6] + _b[r7] + _b[r8] + _b[r9])), mse nodots: ///
        ratio (r3: N3/E3) (r4: N4/E4) (r5: N5/E5) (r6: N6/E6) (r7: N7/E7) (r8: N8/E8) (r9: N9/E9)
    tempname b V
    matrix `b' = e(b)
    matrix `V' = e(V)
    local est = `b'[1,1]
    local se = sqrt(`V'[1,1])
    local df = e(df_r)
    local t = invttail(`df', 0.025)
    local nrep = e(N_reps)
    local nmiss = e(N_misreps)
    post taspf ("tgf") ("`=subinstr("`years'", " ", "-", .)'") ("3y") ("tgf") ("`label'") (`est') (`se') (`df') (`est' - `t'*`se') (`est' + `t'*`se') ///
        (`est' - 2*`se') (`est' + 2*`se') (`k') (`nw') (`nbirths') (`nb3') ($TW_NV011) (`wb') (`wy') ///
        ("réplicas `nrep', perdidas `nmiss'; births y women_years ponderados (w = V005/1e6)")
end

tasas_open `id'
forvalues y = 2009/2024 {
    tgf_est "`y'" year_V001 "pool=none;b3=exclude"
    display as text "TGF `y' listo"
}
forvalues y = 2009/2023 {
    local y2 = `y' + 1
    tgf_est "`y' `y2'" year_V001 "pool=inei;cluster=year_V001;b3=exclude"
    tgf_est "`y' `y2'" V001 "pool=inei;cluster=V001;b3=exclude"
    display as text "TGF `y'-`y2' listo"
}
tasas_close `id'
