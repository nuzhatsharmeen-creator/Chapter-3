/*==============================================================================
08_floods_stipend_schooling.do
Same questions as 07, with floods instead of SPEI. MICS6 only. Run after 01.
Results and reading: results/shocks_first_look.md, section 5

Input: data/flood/*.csv, built by py/build_flood_exposure.py

Exposure = (sum over ages 0-5 of the share of Bangladesh flooded that year)
           x (share of her greater district open to >90 cm in a normal flood)
This is EXPECTED exposure: no source gives flooded area by district and year
for 1971-93. It varies by 20 greater districts, so SEs are clustered there.
[GUESS] 1979 and 1981 have no published figure: set to 7% (a low-flood year).
==============================================================================*/
version 15
clear all
set more off
capture log close
global OUT "data/derived"
log using "$OUT/08_floods_stipend_schooling.log", replace text

import delimited "data/flood/flood_prone_district.csv", clear case(preserve)
keep district greater_id prone_share
tempfile prone
save `prone'

capture program drop natflood
program define natflood
    args name a b fill                          // sums national floods over ages a-b
    preserve
    import delimited "data/flood/flood_national_year.csv", clear case(preserve)
    replace flooded_share = `fill' if missing(flooded_share)
    expand 18
    bysort year: gen int w_byear = 1970 + _n
    keep if inrange(year - w_byear, `a', `b')
    collapse (sum) nat`name' = flooded_share, by(w_byear)
    tempfile n
    save `n'
    restore
    merge m:1 w_byear using `n', assert(3) nogen
    gen F`name' = nat`name' * prone_share
end

use "$OUT/mics67_wm.dta", clear
keep if wave == 6 & inrange(w_byear, 1971, 1988)
keep if w_edu_years < . & rural_school < .
merge m:1 district using `prone', assert(3) nogen
gen byte c1 = inrange(w_byear, 1983, 1988)
gen byte c2 = inrange(w_byear, 1980, 1982)
gen byte rs = rural_school
gen byte C1R = c1*rs
gen byte C2R = c2*rs
gen trend_prone = (w_byear - 1980)*prone_share
egen long dby  = group(district w_byear)
egen int  drs  = group(district rs)
egen int  divy = group(division w_byear)

natflood _05  0  5 .07
natflood _02  0  2 .07
natflood _35  3  5 .07
natflood _pre -6 -1 .07                         // placebo: before birth
natflood _lo  0  5 0                            // missing years set to 0
natflood _hi  0  5 .20                          // missing years set to 20%

* national floods hardly vary within the stipend cohort: born 1983-87 all
* lived through both 1987 and 1988 by age 5; born 1988 saw the 1988 flood
tabstat nat_05 nat_02, by(w_byear) stat(mean)

foreach k in _05 _02 _35 _pre _lo _hi {
    display as text _n "exposure: `k'"
    * A. floods and schooling
    areg w_edu_years F`k' i.w_byear [pw = wmweight], ///
         absorb(district) vce(cluster greater_id)
    areg w_edu_years F`k' trend_prone i.w_byear [pw = wmweight], ///
         absorb(district) vce(cluster greater_id)
    areg w_edu_years F`k' i.district [pw = wmweight], ///
         absorb(divy) vce(cluster greater_id)
    areg w_edu_years F`k' i.w_byear if rs == 1 [pw = wmweight], ///
         absorb(district) vce(cluster greater_id)
    * B. did the stipend cushion them? Cushioning = POSITIVE FC1R
    capture drop FR FC1R FC2R
    gen FR   = F`k'*rs
    gen FC1R = FR*c1
    gen FC2R = FR*c2
    areg w_edu_years C1R C2R FR FC1R FC2R i.drs [pw = wmweight], ///
         absorb(dby) vce(cluster greater_id)
    areg w_edu_years C1R C2R FR FC1R FC2R i.drs if w_byear >= 1976 ///
         [pw = wmweight], absorb(dby) vce(cluster greater_id)
}
log close
