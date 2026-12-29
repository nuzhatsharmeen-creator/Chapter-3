/*==============================================================================
13_metropolitan_comparison.do
Only METROPOLITAN areas were excluded from the stipend, so girls in smaller towns
could get it (Hahn et al., p. 390). Repeats the girl-boy and men's comparisons
with a metropolitan-only urban group. Run after 01 and 09.
Results: results/metropolitan_check.md

metro is a PROXY.
  MICS7: Dhaka North, Dhaka South, Chattogram city corporations (HH7A 20 25 16),
         at today's boundaries
  MICS6: urban clusters in Dhaka, Chattogram, Khulna and Rajshahi districts;
         city corporations are not identified, so other towns are mixed in
==============================================================================*/
version 15
clear all
set more off
capture 
* D. children: mothers' stipend exposure with city-only urban controls, MICS6.
*    City at school age: urban in the four districts if not moved after age 10,
*    else previous place = city
use "$OUT/mics67_wm.dta", clear
keep if wave == 6 & inrange(w_byear, 1971, 1988) & rural_school < .
gen byte stayed = (always_here == 1 | age_at_move <= 10)
gen byte city = (rural_school == 0) & cond(stayed, inlist(district, 15, 26, 47, 81), prev_place == 1)
gen byte c1 = inrange(w_byear, 1983, 1988)
gen byte c2 = inrange(w_byear, 1980, 1982)
gen C1R = c1*rural_school
gen C2R = c2*rural_school
forvalues k = 0/1 {
    areg w_edu_years C1R C2R rural_school i.w_byear if rural_school == 1 | city == `k' ///
         [pw = wmweight], absorb(division) vce(cluster psu_id)
}
rename LN mline
keep wave HH1 HH2 mline w_byear rural_school city C1R C2R division psu_id
tempfile m
save `m'
use "$OUT/children_outcomes.dta", clear
keep if wave == 6 & src == 1 & mline < .
merge m:1 wave HH1 HH2 mline using `m', keep(3) nogen
foreach y in labour phys viol {
    forvalues k = 0/1 {
        areg `y' C1R C2R male i.w_byear i.age#i.rural_school if rural_school == 1 | city == `k' ///
             [pw = wt], absorb(division) vce(cluster psu_id)
    }
}
log close
global OUT "data/derived"
log using "$OUT/13_metropolitan.log", replace text

use "$OUT/mics67_hl.dta", clear
merge m:1 wave HH1 HH2 using "$OUT/mics67_hh.dta", keepusing(HH7A) keep(3) nogen
gen int by = byear_hl
replace by = survey_year - age if missing(by)
keep if inrange(by, 1971, 1988) & edu_years < . & (wave == 6 | by >= 1976)
gen byte metro = (rural == 0 & wave == 7 & inlist(HH7A, 16, 20, 25)) ///
               | (rural == 0 & wave == 6 & inlist(district, 15, 26, 47, 81))
gen byte area = cond(rural == 1, 1, cond(metro == 1, 2, 3))
label define a_l 1 "Rural" 2 "Metropolitan" 3 "Other urban"
label values area a_l
gen byte F  = 1 - male
gen byte c1 = inrange(by, 1983, 1988)
gen byte c2 = inrange(by, 1980, 1982)
gen cF1 = c1*F
gen cF2 = c2*F
gen C1R = c1*rural
gen C2R = c2*rural
egen int dF = group(district F)
egen int bF = group(by F)
egen int vF = group(division F)
egen int rb = group(rural by)

* A. girls minus boys, by area. SEs by cluster: there are few metropolitan districts
foreach w in 6 7 {
    forvalues a = 1/3 {
        display as text _n "MICS`w', area `a'"
        areg edu_years cF1 cF2 i.by if wave == `w' & area == `a' [pw = hhweight], ///
             absorb(dF) vce(cluster psu_id)
    }
    * B. rural against metropolitan only
    forvalues f = 0/1 {
        areg edu_years C1R C2R rural i.by if wave == `w' & F == `f' & area != 3 ///
             [pw = hhweight], absorb(division) vce(cluster psu_id)
    }
    areg edu_years 1.F#1.C1R 1.F#1.C2R 1.F#1.rural i.bF i.rb ///
         if wave == `w' & area != 3 [pw = hhweight], absorb(vF) vce(cluster psu_id)
}
* C. rural-urban gap: slope before and from birth year 1980, MICS6
gen t1 = min(by - 1980, 0)*rural
gen t2 = max(by - 1980, 0)*rural
forvalues f = 0/1 {
    areg edu_years t1 t2 rural i.by if wave == 6 & F == `f' [pw = hhweight], ///
         absorb(district) vce(cluster district)
    areg edu_years t1 t2 rural i.by if wave == 6 & F == `f' & area != 3 [pw = hhweight], ///
         absorb(district) vce(cluster district)
}

* D. children: mothers' stipend exposure with city-only urban controls, MICS6.
*    City at school age: urban in the four districts if not moved after age 10,
*    else previous place = city
use "$OUT/mics67_wm.dta", clear
keep if wave == 6 & inrange(w_byear, 1971, 1988) & rural_school < .
gen byte stayed = (always_here == 1 | age_at_move <= 10)
gen byte city = (rural_school == 0) & cond(stayed, inlist(district, 15, 26, 47, 81), prev_place == 1)
gen byte c1 = inrange(w_byear, 1983, 1988)
gen byte c2 = inrange(w_byear, 1980, 1982)
gen C1R = c1*rural_school
gen C2R = c2*rural_school
forvalues k = 0/1 {
    areg w_edu_years C1R C2R rural_school i.w_byear if rural_school == 1 | city == `k' ///
         [pw = wmweight], absorb(division) vce(cluster psu_id)
}
rename LN mline
keep wave HH1 HH2 mline w_byear rural_school city C1R C2R division psu_id
tempfile m
save `m'
use "$OUT/children_outcomes.dta", clear
keep if wave == 6 & src == 1 & mline < .
merge m:1 wave HH1 HH2 mline using `m', keep(3) nogen
foreach y in labour phys viol {
    forvalues k = 0/1 {
        areg `y' C1R C2R male i.w_byear i.age#i.rural_school if rural_school == 1 | city == `k' ///
             [pw = wt], absorb(division) vce(cluster psu_id)
    }
}
log close
