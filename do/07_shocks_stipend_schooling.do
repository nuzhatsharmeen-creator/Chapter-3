/*==============================================================================
07_shocks_stipend_schooling.do
Do dry or wet monsoons in early childhood reduce women's schooling, and did
the stipend cushion them? MICS6 only. Run after 01.
Results and reading: results/shocks_first_look.md

Input: data/spei/spei_district_year.csv, built by py/build_spei_district.py

Exposure (per woman, by CURRENT district: MICS6 has no birth district)
  dry = number of monsoons at ages 0-5 with June-Sept SPEI <= -1
  wet = same, SPEI >= +1. This is excess local wetness, NOT river flooding.
  [GUESS] ages 0-5, the 1 SD cut-offs and the 4-month SPEI are choices;
  part C varies them.
Rural = rural_school (residence at school age, see 01).
==============================================================================*/
version 15
clear all
set more off
set matsize 5000
capture log close

global OUT "data/derived"
log using "$OUT/07_shocks_stipend_schooling.log", replace text

/*------------------------------------------------------------------------------
0. SHOCK COUNTS BY DISTRICT AND BIRTH YEAR
   mkshock name spei_variable cutoff first_age last_age [shift in years]
------------------------------------------------------------------------------*/
capture program drop mkshock
program define mkshock
    args name var cut a b shift
    if "`shift'" == "" local shift 0
    preserve
    import delimited "data/spei/spei_district_year.csv", clear case(preserve)
    gen byte d_ = (`var' <= -`cut')
    gen byte w_ = (`var' >=  `cut')
    keep district year d_ w_
    expand 18                                   // birth years 1971-88
    bysort district year: gen int w_byear = 1970 + _n
    keep if inrange(year - `shift' - w_byear, `a', `b')
    collapse (sum) dry`name' = d_ wet`name' = w_ (count) n = d_, by(district w_byear)
    assert n == `b' - `a' + 1
    drop n
    tempfile s
    save `s'
    restore
    merge m:1 district w_byear using `s', assert(2 3) keep(3) nogen
end

use "$OUT/mics67_wm.dta", clear
keep if wave == 6 & inrange(w_byear, 1971, 1988)
keep if w_edu_years < . & rural_school < .
gen byte c1 = inrange(w_byear, 1983, 1988)      // five years of stipend
gen byte c2 = inrange(w_byear, 1980, 1982)      // two years
gen byte rs = rural_school
egen long dby  = group(district w_byear)
egen int  divy = group(division w_byear)
egen int  drs  = group(district rs)

mkshock ""    spei_monsoon 1    0  5
mkshock _15   spei_monsoon 1.5  0  5            // severe shocks
mkshock _ann  spei_annual  1    0  5            // calendar year
mkshock _02   spei_monsoon 1    0  2
mkshock _35   spei_monsoon 1    3  5
mkshock _pre  spei_monsoon 1   -6 -1            // placebo: before birth
summarize dry wet
tabstat dry wet, by(w_byear) stat(mean sd)

/*------------------------------------------------------------------------------
A. DO SHOCKS REDUCE SCHOOLING?
------------------------------------------------------------------------------*/
foreach s in "1" "rs == 1" "rs == 0" {
    display as text _n "sample: `s'"
    areg w_edu_years dry wet i.w_byear if `s' [pw = wmweight], ///
         absorb(district) vce(cluster district)
    * compare districts within the same division and birth year
    areg w_edu_years dry wet i.district if `s' [pw = wmweight], ///
         absorb(divy) vce(cluster district)
}
areg w_edu_years dry_pre wet_pre i.w_byear [pw = wmweight], ///
     absorb(district) vce(cluster district)

/*------------------------------------------------------------------------------
B. DID THE STIPEND CUSHION THEM? Cohort x Rural x Shock
   District x birth-year FE absorb the shock, the cohort and cohort x shock.
   Cushioning = POSITIVE coefficient on dryC1R / wetC1R.
------------------------------------------------------------------------------*/
capture program drop triple
program define triple
    syntax [if], [Suffix(string) Y(varname) R(varname)]
    if "`y'" == "" local y w_edu_years
    if "`r'" == "" local r rs
    preserve
    if `"`if'"' != "" keep `if'
    gen C1R = c1*`r'
    gen C2R = c2*`r'
    foreach v in dry wet {
        gen `v'R   = `v'`suffix'*`r'
        gen `v'C1R = `v'R*c1
        gen `v'C2R = `v'R*c2
    }
    egen int dxr = group(district `r')
    areg `y' C1R C2R dryR wetR dryC1R wetC1R dryC2R wetC2R i.dxr ///
         [pw = wmweight], absorb(dby) vce(cluster district)
    restore
end
triple

/*------------------------------------------------------------------------------
C. ROBUSTNESS
------------------------------------------------------------------------------*/
foreach k in _15 _ann _02 _35 _pre {
    display as text _n "shock definition: `k'"
    triple, suffix(`k')
}
triple if w_byear >= 1976                       // drop war and famine births
triple if always_here == 1 | prev_division == division
triple if !inlist(district, 15, 26)             // without Chattogram, Dhaka
triple, r(rural)
gen byte m18 = (afu < 18) if afu < .
triple, y(m18)
triple, y(afu)

* rural women only: cohort x shock. Not a stipend estimate, because anything
* else that changed between cohorts is in it too.
foreach v in dry wet {
    gen `v'_c1 = `v'*c1
    gen `v'_c2 = `v'*c2
}
areg w_edu_years dry wet dry_c1 wet_c1 dry_c2 wet_c2 i.w_byear if rs == 1 ///
     [pw = wmweight], absorb(district) vce(cluster district)
areg w_edu_years dry wet dry_c1 wet_c1 dry_c2 wet_c2 i.district if rs == 1 ///
     [pw = wmweight], absorb(divy) vce(cluster district)

/*------------------------------------------------------------------------------
D. PLACEBO WEATHER
   Give women the weather of 57 other periods that do not overlap their own
   (shifts -70..-23 and +23..+31 years). Neighbouring districts keep sharing
   weather, so this checks the clustered SEs. p = share of placebo |t| at
   least as large as the real |t|.
------------------------------------------------------------------------------*/
tempname pf
tempfile plac
postfile `pf' shift tA tAdiv tB using `plac'
drop dry wet
tempfile base
save `base'
forvalues s = -70/31 {
    if `s' != 0 & abs(`s') < 23 continue
    use `base', clear
    mkshock "" spei_monsoon 1 0 5 `s'
    quietly areg w_edu_years dry wet i.w_byear [pw = wmweight], ///
        absorb(district) vce(cluster district)
    local tA = _b[dry]/_se[dry]
    quietly areg w_edu_years dry wet i.district [pw = wmweight], ///
        absorb(divy) vce(cluster district)
    local tAdiv = _b[dry]/_se[dry]
    gen C1R = c1*rs
    gen C2R = c2*rs
    foreach v in dry wet {
        gen `v'R   = `v'*rs
        gen `v'C1R = `v'R*c1
        gen `v'C2R = `v'R*c2
    }
    quietly areg w_edu_years C1R C2R dryR wetR dryC1R wetC1R dryC2R wetC2R ///
        i.drs [pw = wmweight], absorb(dby) vce(cluster district)
    post `pf' (`s') (`tA') (`tAdiv') (_b[dryC1R]/_se[dryC1R])
}
postclose `pf'
use `plac', clear
foreach t in tA tAdiv tB {
    quietly summarize `t' if shift == 0
    local real = abs(r(mean))
    quietly count if shift != 0
    local n = r(N)
    quietly count if shift != 0 & abs(`t') >= `real'
    display as result "`t': real |t| = " %4.2f `real' "  placebo p = " %4.2f r(N)/`n'
}
log close
