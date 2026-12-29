/*==============================================================================
10_children_stipend.do
Mothers' exposure to the 1994 stipend, child labour and child discipline.
MICS6 main, MICS7 check only. Run after 01 and 09 (uses children_outcomes.dta).
Design, fixed before estimation: results/children_stipend_design.md
Results: results/children_stipend_results.md
==============================================================================*/
version 15
clear all
set more off
set matsize 5000
capture log close
global OUT "data/derived"
log using "$OUT/10_children_stipend.log", replace text

/*------------------------------------------------------------------------------
1. MOTHERS
------------------------------------------------------------------------------*/
use "$OUT/mics67_wm.dta", clear
keep if inrange(w_byear, 1971, 1988)
gen byte R6 = rural_school if wave == 6         // main definition
gen byte R7 = rural                             // current residence
gen byte c1 = inrange(w_byear, 1983, 1988)
gen byte c2 = inrange(w_byear, 1980, 1982)
gen byte samediv = (always_here == 1 | prev_division == division) if wave == 6
gen byte m18  = (afu < 18) if afu < .
gen byte poor = (windex5 <= 2)
rename LN mline
tempfile mothers
save `mothers'

use "$OUT/children_outcomes.dta", clear
keep if src == 1 & mline < .
drop muslim
merge m:1 wave HH1 HH2 mline using `mothers', keep(3) nogen ///
      keepusing(w_byear R6 R7 c1 c2 samediv muslim w_edu_years)

capture program drop stip
program define stip
    * stip outcome [if], r(rural var) [fe(district|dr)]
    syntax varname [if], R(varname) [Cl(varname) DR]
    preserve
    if `"`if'"' != "" keep `if'
    keep if `r' < .
    gen C1R = c1*`r'
    gen C2R = c2*`r'
    egen int ar = group(age `r')                // child age x rural
    egen int dxr = group(district `r')
    if "`cl'" == "" local cl district
    local ab = cond("`dr'" == "", "district", "dxr")
    areg `varlist' C1R C2R male i.w_byear i.ar [pw = wt], absorb(`ab') vce(cluster `cl')
    restore
end

/*------------------------------------------------------------------------------
2. MAIN TESTS (labour, phys), SECONDARY OUTCOMES
------------------------------------------------------------------------------*/
egen int cohr = group(w_byear R6)
foreach y in labour phys econ works hazard chore viol sev psy nviol {
    display as text _n "=== `y'"
    stip `y' if wave == 6, r(R6)
    stip `y' if wave == 6, r(R6) cl(cohr)
}

/*------------------------------------------------------------------------------
3. CHECKS (also for viol and hazard: added after seeing the results)
------------------------------------------------------------------------------*/
foreach y in labour phys viol hazard {
    display as text _n "=== checks: `y'"
    stip `y' if wave == 6, r(R6) dr
    stip `y' if wave == 6 & age <= 12, r(R6)
    stip `y' if wave == 6 & samediv == 1, r(R6)
    stip `y' if wave == 6 & muslim == 1, r(R6)
    stip `y' if wave == 6, r(R7)                 // current rural
    stip `y' if wave == 6 & male == 0, r(R6)
    stip `y' if wave == 6 & male == 1, r(R6)
    preserve
    keep if wave == 6 & R6 < .
    egen int ar = group(age R6)
    * cohort bins, base 1977-79: 1971-73 and 1974-76 are pre-trends
    foreach b in 1971 1974 1980 1983 1986 {
        gen b`b' = inrange(w_byear, `b', `b' + 2)*R6
    }
    areg `y' b1971 b1974 b1980 b1983 b1986 male i.w_byear i.ar [pw = wt], ///
         absorb(district) vce(cluster district)
    test b1971 b1974
    * pseudo-cohort within the unexposed
    gen ps = inrange(w_byear, 1976, 1979)*R6
    areg `y' ps male i.w_byear i.ar if w_byear < 1980 [pw = wt], ///
         absorb(district) vce(cluster district)
    restore
}
* MICS7: current residence, born 1976-88, districts with little urban growth
preserve
use "$OUT/mics67_hh.dta", clear
gen byte urban = 1 - rural
gen double popw = hhweight*hhsize
collapse (mean) urban [aw = popw], by(district wave)
reshape wide urban, i(district) j(wave)
gen chg = urban7 - urban6
summarize chg, detail
gen byte stable = (chg <= r(p50))
keep district stable
tempfile st
save `st'
restore
merge m:1 district using `st', nogen
foreach y in labour phys viol {
    stip `y' if wave == 7 & w_byear >= 1976 & stable == 1, r(R7)
    stip `y' if wave == 6 & w_byear >= 1976 & stable == 1, r(R7)
}

/*------------------------------------------------------------------------------
4. SELECTION, BALANCE AND MECHANISMS (one row per woman)
------------------------------------------------------------------------------*/
use "$OUT/mics67_hl.dta", clear
keep if wave == 6 & inrange(age, 5, 17) & mline < .
collapse (count) n517 = age, by(wave HH1 HH2 mline)
tempfile n
save `n'
use `mothers', clear
keep if wave == 6 & R6 < .
merge 1:1 wave HH1 HH2 mline using `n', keep(1 3) nogen
replace n517 = 0 if n517 == .
gen byte any517 = (n517 > 0)
gen C1R = c1*R6
gen C2R = c2*R6
foreach y in any517 n517 muslim w_edu_years afu m18 CEB poor {
    areg `y' C1R C2R R6 i.w_byear [pw = wmweight], absorb(district) vce(cluster district)
}
log close
