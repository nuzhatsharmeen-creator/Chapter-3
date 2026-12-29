/*==============================================================================
06_first_stage_by_wave.do
Why is the stipend effect on women's schooling weaker in MICS7 than MICS6?
Run after 02. Results and reading: results/first_stage_by_wave.md

  A. Residence questions: were moves recorded the same way in both waves?
  B. Same birth cohorts, two surveys: whose schooling changed?
  C. First stage by wave and rural definition
  D. Did the urban category widen, and is the gap in those districts?

Specification in C and D: C1xRural, C2xRural, Rural, birth-year FE, district
FE, women's weights, SEs clustered by district. No wealth controls (wealth is
measured after the program and could itself be an outcome).
==============================================================================*/
version 15
clear all
set more off
capture log close

global OUT "data/derived"
log using "$OUT/06_first_stage_by_wave.log", replace text

/*------------------------------------------------------------------------------
0. DISTRICT URBAN SHARE IN EACH WAVE (household population)
   MICS6 was drawn from the 2011 census, MICS7 from the 2022 census.
------------------------------------------------------------------------------*/
use "$OUT/mics67_hh.dta", clear
gen byte urban = 1 - rural
gen double popw = hhweight * hhsize
tabstat urban [aw = popw], by(wave) stat(mean)
collapse (mean) urban [aw = popw], by(district wave)
reshape wide urban, i(district) j(wave)
gen urb_change = urban7 - urban6
summarize urb_change, detail
gen byte urb_grew = (urb_change > r(p50)) if urb_change < .
label var urb_change "Change in district urban share, MICS6 to MICS7"
label var urb_grew   "Urban share grew by more than the median district"
tempfile urbsh
save `urbsh'

* district -> division map, for MICS7's previous district
use "$OUT/mics67_hh.dta", clear
keep district division
duplicates drop
isid district
rename (district division) (prev_d64 prev_div7)
tempfile dmap
save `dmap'

use "$OUT/p1_mothers.dta", clear
merge m:1 district using `urbsh', assert(3) nogen

/*------------------------------------------------------------------------------
A. RESIDENCE QUESTIONS
------------------------------------------------------------------------------*/
gen int prev_d64 = prev_district
replace prev_d64 = 15 if prev_district == 16                 // city corporations
replace prev_d64 = 26 if inlist(prev_district, 20, 25)
merge m:1 prev_d64 using `dmap', keep(1 3) nogen
replace prev_division = prev_div7 if wave == 7
replace prev_division = 96 if wave == 7 & prev_district == 96   // abroad

gen byte movetype = .
replace  movetype = 0 if always_here == 1
replace  movetype = 1 if always_here == 0 & prev_division == division
replace  movetype = 2 if always_here == 0 & prev_division != division & prev_division < .
label define mv_l 0 "Always here" 1 "Moved within division" 2 "Moved from elsewhere"
label values movetype mv_l
* long moves match across waves; local moves do not
tab movetype wave [aw = wmweight], col nofreq
* the gap is among women who have married: compare never-married women
preserve
use "$OUT/mics67_wm.dta", clear
tab MSTATUS wave, summarize(always_here) means
restore

/*------------------------------------------------------------------------------
B. SAME BIRTH COHORTS, TWO SURVEYS
------------------------------------------------------------------------------*/
gen byte cohort4 = 1 if inrange(w_byear, 1971, 1975)
replace  cohort4 = 2 if inrange(w_byear, 1976, 1979)
replace  cohort4 = 3 if inrange(w_byear, 1980, 1982)
replace  cohort4 = 4 if inrange(w_byear, 1983, 1988)
label define c4_l 1 "1971-75" 2 "1976-79" 3 "1980-82" 4 "1983-88"
label values cohort4 c4_l
gen byte w7 = (wave == 7)
forvalues r = 0/1 {
    display as text _n "rural = `r'"
    table cohort4 wave if rural == `r' [aw = wmweight], contents(mean w_edu_years)
    * change between waves within cohort; should be zero for a fixed population
    forvalues c = 2/4 {
        regress w_edu_years w7 if rural == `r' & cohort4 == `c' ///
                [pw = wmweight], vce(cluster psu_id)
    }
}

/*------------------------------------------------------------------------------
C. FIRST STAGE BY WAVE AND RURAL DEFINITION
------------------------------------------------------------------------------*/
capture program drop fstage
program define fstage
    syntax [if], Rural(varname) Title(string)
    tempvar c1r c2r
    gen byte `c1r' = c1 * `rural'
    gen byte `c2r' = c2 * `rural'
    forvalues w = 6/7 {
        preserve
        if `"`if'"' != "" keep `if'
        quietly regress w_edu_years `c1r' `c2r' `rural' i.w_byear i.district ///
                if wave == `w' [pw = wmweight], vce(cluster district)
        display as result "`title' | `rural' | MICS`w': C1xRural = " ///
            %5.2f _b[`c1r'] " (" %4.2f _se[`c1r'] ")   C2xRural = " ///
            %5.2f _b[`c2r'] " (" %4.2f _se[`c2r'] ")   N = " e(N)
        restore
    }
end

foreach r in rural rural_school {
    fstage,                    rural(`r') title("Born 1971-88")
    * common cohorts: births before 1976 have mostly aged out of MICS7
    fstage if w_byear >= 1976, rural(`r') title("Born 1976-88")
}

/*------------------------------------------------------------------------------
D. THE URBAN COMPARISON GROUP (born 1976-88)
------------------------------------------------------------------------------*/
foreach r in rural rural_school {
    fstage if w_byear >= 1976 & urb_grew == 0, rural(`r') title("Urban share stable")
    fstage if w_byear >= 1976 & urb_grew == 1, rural(`r') title("Urban share grew")
}
* urban controls from the two big-city districts only (15 Chattogram, 26 Dhaka)
* against all other urban areas; rural women from every district in both
fstage if w_byear >= 1976 & (rural == 1 |  inlist(district, 15, 26)), ///
       rural(rural) title("Urban: Dhaka+Chattogram")
fstage if w_byear >= 1976 & (rural == 1 | !inlist(district, 15, 26)), ///
       rural(rural) title("Urban: elsewhere")

* is the MICS6-MICS7 gap larger where the urban share grew? (triple interaction)
regress w_edu_years i.c1##i.rural##i.w7##i.urb_grew ///
        i.c2##i.rural##i.w7##i.urb_grew ///
        i.w_byear#i.w7#i.urb_grew i.district#i.w7 ///
        if w_byear >= 1976 [pw = wmweight], vce(cluster district)
lincom 1.c1#1.rural#1.w7                    // gap, stable districts
lincom 1.c1#1.rural#1.w7#1.urb_grew         // extra gap where urban grew

log close
