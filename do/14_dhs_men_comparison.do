/*==============================================================================
14_dhs_men_comparison.do
The stipend against men in the DHS 2004, 2007 and 2011. Stands alone.
Design: results/dhs_men_design.md. Results: results/dhs_men_results.md

Put the household member files here (never commit them):
  data/raw/dhs/BDPR4JFL.DTA  BDPR51FL.DTA  BDPR61FL.DTA

Metropolitan areas, the only ones excluded from the stipend:
  2004, 2007  hv026 = 0 (statistical metropolitan area)
  2011        hv022 = 2-5 (Chittagong, Dhaka, Khulna, Rajshahi city corporations)
==============================================================================*/
version 15
clear all
set more off
capture log close
global DHS "data/raw/dhs"
global OUT "data/derived"
log using "$OUT/14_dhs_men.log", replace text

tempfile all
local i 0
foreach r in "2004 BDPR4JFL" "2007 BDPR51FL" "2011 BDPR61FL" {
    gettoken y f : r
    local f = trim("`f'")
    use hv001 hv002 hvidx hv005 hv007 hv022 hv024 hv025 hv026 hv102 hv104 hv105 hv108 ///
        hv110 hv270 using "$DHS/`f'.DTA", clear
    gen int round = `y'
    if `y' == 2011 gen byte metro = inlist(hv022, 2, 3, 4, 5)
    else           gen byte metro = (hv026 == 0)
    if `i' > 0 append using `all'
    save `all', replace
    local ++i
}
keep if hv105 < 97 & hv108 < 97
gen int by = hv007 - hv105
gen edu = hv108
foreach g in 5 6 8 10 14 {
    gen byte g`g' = (edu >= `g')
}
gen byte F = (hv104 == 2)
gen byte R = (hv025 == 2)
gen byte area = cond(R == 1, 1, cond(metro == 1, 2, 3))
label define a_l 1 "Rural" 2 "Metropolitan" 3 "Other urban"
label values area a_l
gen byte c1 = inrange(by, 1983, 1988)
gen byte c2 = inrange(by, 1980, 1982)
foreach k in 1 2 {
    gen F`k' = c`k'*F
    gen R`k' = c`k'*R
    gen T`k' = c`k'*F*R
}
gen RF = R*F
egen long cl = group(round hv001)
egen int b   = group(by round)
egen int v   = group(hv024 round)
egen int rb  = group(R by round)
egen int fb  = group(F by round)
egen int vf  = group(hv024 F round)
egen int bf  = group(by F)
egen int bR  = group(by R)
gen byte s = inrange(by, 1971, 1988)

* 1. Replicate Hahn et al., Table 10 panel A: rural only, N = 34,389
areg edu F1 F2 F i.b if s & R == 1 [pw = hv005], absorb(v) vce(cluster bf)
* 2. The same, by area
foreach y in edu g6 {
    forvalues a = 1/3 {
        areg `y' F1 F2 F i.b if s & area == `a' [pw = hv005], absorb(v) vce(cluster cl)
    }
}
* 3. MAIN: rural against metropolitan, women against men
foreach y in edu g6 g5 g8 g10 {
    areg `y' T1 T2 RF i.rb i.fb if s & area != 3 [pw = hv005], absorb(vf) vce(cluster cl)
    areg `y' T1 T2 RF i.rb i.fb if s & area != 2 [pw = hv005], absorb(vf) vce(cluster cl)
    areg `y' T1 T2 RF i.rb i.fb if s [pw = hv005], absorb(vf) vce(cluster cl)
}
foreach y in edu g6 {
    foreach r in 2004 2007 2011 {
        areg `y' T1 T2 RF i.rb i.fb if s & area != 3 & round == `r' [pw = hv005], ///
             absorb(vf) vce(cluster cl)
    }
    areg `y' T1 T2 RF i.rb i.fb if s & area != 3 & hv105 >= 20 [pw = hv005], absorb(vf) vce(cluster cl)
    areg `y' T1 T2 RF i.rb i.fb if s & area != 3 & hv110 != 1 [pw = hv005], absorb(vf) vce(cluster cl)
    * was the gap already moving differently?
    preserve
    gen P = inrange(by, 1976, 1979)*RF
    areg `y' P RF i.rb i.fb if inrange(by, 1971, 1979) & area != 3 [pw = hv005], ///
         absorb(vf) vce(cluster cl)
    gen trend = (by - 1970)*RF
    areg `y' trend RF i.rb i.fb if inrange(by, 1960, 1979) & area != 3 [pw = hv005], ///
         absorb(vf) vce(cluster cl)
    foreach k in 1971 1974 1980 1983 1986 {
        gen B`k' = inrange(by, `k', `k' + 2)*RF
    }
    areg `y' B1971 B1974 B1980 B1983 B1986 RF i.rb i.fb if s & area != 3 [pw = hv005], ///
         absorb(vf) vce(cluster cl)
    restore
}
* 4. Cohort x Rural by sex; Sara and Priyanka (2023) placebo on men
forvalues f = 0/1 {
    areg edu R1 R2 R i.b if s & F == `f' & area != 3 [pw = hv005], absorb(v) vce(cluster cl)
    areg edu R1 R2 R i.b if s & F == `f' [pw = hv005], absorb(v) vce(cluster cl)
    foreach y in edu g10 g14 {
        regress `y' R1 R2 i.R##i.hv270 i.by i.hv024 if s & F == `f' & round == 2007 ///
                [pw = hv005], vce(cluster bR)
    }
}
log close
