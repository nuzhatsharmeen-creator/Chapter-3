/*==============================================================================
02_project1_maternal_education.do
PROJECT 1: Intergenerational effects of maternal education.
Identification follows Sara & Priyanka (2023, WBER 37(4)): exposure of the
MOTHER to the 1994 Female Secondary School Stipend Program (FSSSP), by birth
cohort x rural residence.

  Cohort 1  born 1983-1988  eligible for 5 years of stipend (rural)
  Cohort 2  born 1980-1982  eligible for 2 years
  Cohort 3  born 1971-1979  not eligible (comparison)
  Urban women of the same cohorts are the second comparison group.

  Y = a + b0 Rural + b1 C1xRural + b2 C2xRural + (X x Rural)
      + cohort (birth-year) FE + division FE + wave FE + e
  X = Muslim, wealth quintile, each interacted with Rural (as in the paper)
  SEs clustered by mother's birth year x rural (the treatment level).

Here the program is used as an instrument for MOTHER's schooling, and the
outcomes are her CHILDREN's. Builds:
  data/derived/p1_mothers.dta   one row per woman born 1971-1988
  data/derived/p1_children.dta  one row per birth of those women, with
                                schooling (5-24, co-resident), anthropometry
                                (under 5) and mortality outcomes

Coverage by wave (completed interviews, women born 1971-88):
  MICS6 2019: ages 31-48 -> all three cohorts (C3 ~12,000 women)
  MICS7 2025: ages 37-49 -> C3 only born 1976-79 (~5,100 women)
So cohort 3 is mostly MICS6. Birth-year FE absorb this, but check the
results wave by wave.

Differences from the paper you should be aware of:
  - The paper used DHS 2007 women aged 18-36. Here mothers are 31-49, so
    their children are older and fertility is nearly complete.
  - No placebo cohorts born 1957-1970 (MICS women are 15-49). [GUESS] use
    the MICS7 men file, an earlier MICS (2006/2012-13), or a pseudo-cohort
    placebo (e.g. treat 1974-76 as "treated" within cohort 3) instead.
  - Rural is CURRENT residence, as in the paper. rural_school (residence at
    school age, see 01_) is the better measure of eligibility in MICS6. In
    MICS7 neither definition is clean: see 06_ and
    results/first_stage_by_wave.md before pooling the waves.
==============================================================================*/
version 15
clear all
set more off
capture log close

global OUT "data/derived"
log using "$OUT/02_project1.log", replace text

/*------------------------------------------------------------------------------
1. MOTHER-LEVEL FILE
------------------------------------------------------------------------------*/
use "$OUT/mics67_wm.dta", clear
keep if inrange(w_byear, 1971, 1988)

gen byte cohort = .
replace  cohort = 1 if inrange(w_byear, 1983, 1988)
replace  cohort = 2 if inrange(w_byear, 1980, 1982)
replace  cohort = 3 if inrange(w_byear, 1971, 1979)
label define coh_l 1 "C1 1983-88 (5 yrs)" 2 "C2 1980-82 (2 yrs)" 3 "C3 1971-79 (none)"
label values cohort coh_l

gen byte c1 = (cohort == 1)
gen byte c2 = (cohort == 2)
gen byte c1_rural = c1 * rural
gen byte c2_rural = c2 * rural
* same, with rural ORIGIN (robustness)
gen byte c1_rorig = c1 * rural_origin
gen byte c2_rorig = c2 * rural_origin
* same, with rural at SCHOOL AGE
gen byte c1_rsch = c1 * rural_school
gen byte c2_rsch = c2 * rural_school

egen int cl_byr = group(w_byear rural)        // paper's cluster
egen int cl_byr_s = group(w_byear rural_school) // same, school-age residence
egen int cl_byr_w = group(wave w_byear rural) // [GUESS] alternative: by wave too

gen byte mline = LN                            // key used by the BH file
label var c1_rural "Cohort 1 x Rural"
label var c2_rural "Cohort 2 x Rural"

compress
save "$OUT/p1_mothers.dta", replace

/*------------------------------------------------------------------------------
2. CHILD-LEVEL FILE (every birth of these mothers)
------------------------------------------------------------------------------*/
use "$OUT/mics67_bh.dta", clear
rename male c_male
merge m:1 wave HH1 HH2 mline using "$OUT/p1_mothers.dta", ///
      keepusing(w_byear cohort c1 c2 c1_rural c2_rural c1_rorig c2_rorig ///
                c1_rsch c2_rsch cl_byr_s rural_school ///
                rural rural_origin w_edu_years w_sec_complete w_age afu CEB ///
                muslim windex5 division district survey_year psu_id ///
                strata_id cl_byr cl_byr_w hhweight) ///
      keep(3) nogen
rename wmweight w_wmweight

* child's own schooling, from the roster (alive + co-resident only)
preserve
use wave HH1 HH2 HL1 age age_sy edu_years edu_level attend cur_grade ///
    sec_complete school_type madrasah madrasah_u ///
    using "$OUT/mics67_hl.dta", clear
rename (HL1 age edu_years edu_level sec_complete) ///
       (child_line c_age c_edu_years c_edu_level c_sec_complete)
tempfile kidhl
save `kidhl'
restore
merge m:1 wave HH1 HH2 child_line using `kidhl', keep(1 3)
gen byte in_roster = (_merge == 3)
drop _merge

* under-5 anthropometry
preserve
use wave HH1 HH2 LN CAGE haz waz whz stunted underwt wasted chweight ///
    using "$OUT/mics67_ch.dta", clear
rename LN child_line
tempfile kidch
save `kidch'
restore
merge m:1 wave HH1 HH2 child_line using `kidch', keep(1 3)
gen byte has_ch = (_merge == 3)
drop _merge

* schooling gap: grades behind for age, school-age children (age at start of
* school year 7-17; official entry age 6)
gen c_grade_gap = (age_sy - 6) - c_edu_years if inrange(age_sy, 7, 17) & c_edu_years < .
label var c_grade_gap "Grades behind for age (age at school year start - 6 - years)"

* mother's age at the birth, child birth order
gen byte m_age_birth = c_byear - w_byear
rename BHLN border

compress
save "$OUT/p1_children.dta", replace

/*------------------------------------------------------------------------------
3. FIRST STAGE AND MOTHER-LEVEL OUTCOMES
------------------------------------------------------------------------------*/
use "$OUT/p1_mothers.dta", clear
local X "i.rural##(c.muslim i.windex5)"
local FE "i.w_byear i.division i.wave"

* (a) program -> mother's schooling (cf. paper Table S1.2, +0.7 to +1.5 years)
foreach y in w_edu_years w_sec_complete afu CEB {
    regress `y' c1_rural c2_rural `X' `FE' [pw = wmweight], vce(cluster cl_byr)
}
* by wave, to check the pooling
forvalues w = 6/7 {
    regress w_edu_years c1_rural c2_rural `X' `FE' if wave == `w' ///
            [pw = wmweight], vce(cluster cl_byr)
}
* robustness: rural origin instead of current residence
regress w_edu_years c1_rorig c2_rorig i.rural_origin##(c.muslim i.windex5) ///
        `FE' [pw = wmweight], vce(cluster cl_byr)
* rural at school age, pooled and by wave
local XS "i.rural_school##(c.muslim i.windex5)"
regress w_edu_years c1_rsch c2_rsch `XS' `FE' [pw = wmweight], vce(cluster cl_byr_s)
forvalues w = 6/7 {
    regress w_edu_years c1_rsch c2_rsch `XS' `FE' if wave == `w' ///
            [pw = wmweight], vce(cluster cl_byr_s)
}

/*------------------------------------------------------------------------------
4. INTERGENERATIONAL OUTCOMES: reduced form and 2SLS
------------------------------------------------------------------------------*/
use "$OUT/p1_children.dta", clear
local X  "i.rural##(c.muslim i.windex5)"
local FE "i.w_byear i.division i.wave"

* (a) schooling of children aged 6-17, co-resident
local S "inrange(c_age, 6, 17) & in_roster"
foreach y in c_edu_years c_grade_gap attend madrasah_u {
    * reduced form
    regress `y' c1_rural c2_rural `X' `FE' i.c_age##i.c_male i.border ///
            if `S' [pw = hhweight], vce(cluster cl_byr)
    * 2SLS: mother's schooling instrumented by program exposure
    ivregress 2sls `y' (w_edu_years = c1_rural c2_rural) `X' `FE' ///
            i.c_age##i.c_male i.border if `S' [pw = hhweight], vce(cluster cl_byr)
    estat firststage
}

* (b) daughters vs sons (does the effect differ by child sex?)
foreach s in 0 1 {
    ivregress 2sls c_edu_years (w_edu_years = c1_rural c2_rural) `X' `FE' ///
        i.c_age i.border if `S' & c_male == `s' [pw = hhweight], vce(cluster cl_byr)
}

* (c) under-5 height-for-age (children of these mothers born 2014+)
ivregress 2sls haz (w_edu_years = c1_rural c2_rural) `X' `FE' ///
    i.CAGE i.c_male i.border if has_ch [pw = chweight], vce(cluster cl_byr)

* (d) child mortality (all births with full exposure)
regress u5_death c1_rural c2_rural `X' `FE' i.c_byear i.c_male i.border ///
    [pw = w_wmweight], vce(cluster cl_byr)

* NOTE on clusters: 18 birth years x 2 = 36 clusters. With few clusters,
* report wild-cluster bootstrap p-values (ssc install boottest), e.g.
*   regress ... , vce(cluster cl_byr)
*   boottest c1_rural c2_rural, cluster(cl_byr) reps(9999)

log close
