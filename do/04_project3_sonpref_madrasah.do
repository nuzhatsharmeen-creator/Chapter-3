/*==============================================================================
04_project3_sonpref_madrasah.do
PROJECT 3: First-born boys, son preference and madrasah schooling.

Run after 01_ and 03_ (uses p2_births.dta from 03_).

Three tests:
  T1  Does the first-born-boy -> madrasah link depend on SON PREFERENCE?
      Interact first-born sex with son-preference proxies:
        sp_lastson  district share of LAST births that are boys, women 40-49
                    (revealed stopping after a son; leave-own-household-out)
        sp_stopgap  district gap in "wants no more children" between parity-2
                    mothers with >= 1 son and with 2 daughters
        relig_dist  district madrasah share among attending children 5-17
                    (religiosity / madrasah supply; leave-own-household-out)
        plus Muslim, rural, division (Sylhet and Chattogram are the usual
        conservative regions)
      MICS asks NO "ideal sex composition" question in either wave, so
      son preference is measured from behaviour and stated stopping desire.
  T2  The stopping rule: after a first-born GIRL vs BOY, how many more births,
      how fast (interval 1st->2nd), and how many want to stop.
  T3  Daughters: schooling and school type of girls who have an OLDER
      BROTHER. Conditional on birth order and the number of older siblings,
      the sex of older siblings is as good as random (no sign of sex-
      selective abortion in Bangladesh: first-born male share 51.5%).

Cautions built in:
  - Madrasah coding: ED11 = 2 share doubles between waves. Every madrasah
    regression is also run by wave, and the pooled ones use wave FE and
    wave x treatment interactions.
  - Married-out girls: first-born girls 13-17 are 13 pp less likely to still
    be at home. Main school-type samples use ages 5-12; ages 13-17 are shown
    separately, and co-residence of daughters is itself an outcome in T3.

Outputs: data/derived/p3_mothers.dta (one row per mother),
         data/derived/p3_children.dta (births with outcomes + proxies)
==============================================================================*/
version 15
clear all
set more off
capture log close

global OUT "data/derived"
* 1 = run the tests (sections 4-6) on Muslim households only
global MUSLIM_ONLY 0
log using "$OUT/04_project3.log", replace text

* women's file keyed like the birth history (LN = mother's line = mline)
use wave HH1 HH2 LN w_age district wants_nomore using_fp sterilised ///
    using "$OUT/mics67_wm.dta", clear
rename LN mline
tempfile wmk
save `wmk'

/*------------------------------------------------------------------------------
1. SON-PREFERENCE PROXIES (district x wave)
------------------------------------------------------------------------------*/
* (a) last-birth sex among women near the end of childbearing (40-49)
use "$OUT/mics67_bh.dta", clear
bysort wave HH1 HH2 mline (BHLN): keep if _n == _N         // last birth
merge 1:1 wave HH1 HH2 mline using `wmk', keepusing(w_age district) keep(3) nogen
keep if inrange(w_age, 40, 49)
collapse (mean) sp_lastson_all = male, by(wave district)
label var sp_lastson_all "District share of last births male (women 40-49)"
* [GUESS] no own-household leave-out here: districts have 150-700 such women
* per wave, so one woman barely moves the mean.
tempfile sp1
save `sp1'

* (b) stated stopping desire at parity 2, by whether she has a son
use "$OUT/mics67_bh.dta", clear
bysort wave HH1 HH2 mline: gen byte _ceb = _N
bysort wave HH1 HH2 mline: egen byte _sons = total(male)
by wave HH1 HH2 mline: keep if _n == 1
keep if _ceb == 2
merge 1:1 wave HH1 HH2 mline using `wmk', ///
      keepusing(wants_nomore district) keep(3) nogen
gen byte anyson = (_sons >= 1)
collapse (mean) wn = wants_nomore, by(wave district anyson)
reshape wide wn, i(wave district) j(anyson)
gen sp_stopgap = wn1 - wn0
label var sp_stopgap "District: P(no more | parity 2, >=1 son) - P(no more | 2 girls)"
keep wave district sp_stopgap
tempfile sp2
save `sp2'

* (c) district madrasah share (religiosity / supply)
use "$OUT/mics67_hl.dta", clear
keep if inrange(age, 5, 17) & attend == 1 & madrasah < .
bysort wave district: egen double _s = total(madrasah)
bysort wave district: gen  double _n = _N
bysort wave HH1 HH2:  egen double _sh = total(madrasah)
bysort wave HH1 HH2:  gen  double _nh = _N
gen double relig_lo = (_s - _sh) / (_n - _nh)
* district mean, for households with no attending child of their own
preserve
collapse (mean) relig_dmean = madrasah, by(wave district)
tempfile sp3d
save `sp3d'
restore
* household-level leave-out value
collapse (mean) relig_dist = relig_lo, by(wave HH1 HH2)
label var relig_dist "District madrasah share of attenders 5-17 (own HH left out)"
tempfile sp3
save `sp3'

/*------------------------------------------------------------------------------
2. MOTHER-LEVEL FILE (T2: stopping rule)
------------------------------------------------------------------------------*/
use "$OUT/p2_births.dta", clear
keep if p2_sample

* interval first -> second birth (months), from the CMC birth dates
gen c2_ = BH4C if border == 2
gen c1_ = BH4C if border == 1
bysort wave HH1 HH2 mline: egen int cmc2 = max(c2_)
bysort wave HH1 HH2 mline: egen int cmc1 = max(c1_)
drop c1_ c2_
gen int int12 = cmc2 - cmc1
bysort wave HH1 HH2 mline: egen byte n_sons = total(male)
gen byte n_daus = ceb_bh - n_sons
* first two both girls (for the 3rd-birth progression)
gen byte two_girls = (fb_male == 0 & sb_male == 0) if ceb_bh >= 2

keep if border == 1
gen int  months_since_fb = WDOI - cmc1
gen byte had2 = (ceb_bh >= 2)
gen byte had3 = (ceb_bh >= 3) if ceb_bh >= 2
gen byte int12_24 = (int12 < 24) if int12 < .
label var int12   "Months between 1st and 2nd birth"
label var had2    "Had a second birth"
label var had3    "Had a third birth | 2 births"

merge 1:1 wave HH1 HH2 mline using `wmk', ///
      keepusing(wants_nomore using_fp sterilised) keep(1 3) nogen
merge m:1 wave district using `sp1', keep(1 3) nogen
merge m:1 wave district using `sp2', keep(1 3) nogen
merge m:1 wave HH1 HH2  using `sp3', keep(1 3) nogen
merge m:1 wave district using `sp3d', keep(1 3) nogen
replace relig_dist = relig_dmean if missing(relig_dist)
foreach v in sp_lastson_all sp_stopgap relig_dist {
    egen z_`v' = std(`v')
}
compress
save "$OUT/p3_mothers.dta", replace

/*------------------------------------------------------------------------------
3. CHILD-LEVEL FILE (T1, T3)
------------------------------------------------------------------------------*/
use "$OUT/p2_births.dta", clear
keep if p2_sample
* number of older brothers / sisters (earlier births of the same mother)
bysort wave HH1 HH2 mline (border): gen byte older_bro = sum(male) - male
bysort wave HH1 HH2 mline (border): gen byte older_n   = border - 1
gen byte has_older_bro = (older_bro > 0) if border >= 2
label var has_older_bro "Has at least one older brother"

merge m:1 wave district using `sp1', keep(1 3) nogen
merge m:1 wave district using `sp2', keep(1 3) nogen
merge m:1 wave HH1 HH2  using `sp3', keep(1 3) nogen
merge m:1 wave district using `sp3d', keep(1 3) nogen
replace relig_dist = relig_dmean if missing(relig_dist)
foreach v in sp_lastson_all sp_stopgap relig_dist {
    egen z_`v' = std(`v')
}
gen byte age512  = inrange(c_age, 5, 12)  & in_roster
gen byte age1317 = inrange(c_age, 13, 17) & in_roster
compress
save "$OUT/p3_children.dta", replace

/*------------------------------------------------------------------------------
4. T1: first-born sex x son preference -> madrasah
------------------------------------------------------------------------------*/
use "$OUT/p3_children.dta", clear
if $MUSLIM_ONLY keep if muslim == 1
local C "i.m_byear w_edu_years i.rural##i.muslim i.windex5 i.division i.wave"

* first-born, ages 5-12 (no marriage selection)
foreach z in z_sp_lastson_all z_sp_stopgap z_relig_dist {
    regress madrasah_u i.fb_male##c.`z' `C' i.c_age ///
        if border == 1 & age512 [pw = hhweight], vce(cluster psu_id)
}
regress madrasah_u i.fb_male##(i.muslim i.rural i.division) w_edu_years ///
    i.m_byear i.windex5 i.wave i.c_age if border == 1 & age512 ///
    [pw = hhweight], vce(cluster psu_id)
* by wave (madrasah coding change) and with wave interaction
forvalues w = 6/7 {
    regress madrasah_u i.fb_male `C' i.c_age if border == 1 & age512 & ///
        wave == `w' [pw = hhweight], vce(cluster psu_id)
}
* later-born (2nd), by own sex, interacted with son preference
foreach z in z_sp_lastson_all z_relig_dist {
    regress madrasah_u i.fb_male##i.female##c.`z' `C' i.c_age ///
        if border == 2 & age512 [pw = hhweight], vce(cluster psu_id)
}

/*------------------------------------------------------------------------------
5. T2: stopping rule
------------------------------------------------------------------------------*/
use "$OUT/p3_mothers.dta", clear
if $MUSLIM_ONLY keep if muslim == 1
local C "i.m_byear w_edu_years i.rural##i.muslim i.windex5 i.division i.wave"

* mothers whose first birth was 10+ years ago (most of the stopping decided)
gen byte old_fb = (months_since_fb >= 120)
foreach y in ceb_bh had2 int12 int12_24 wants_nomore using_fp sterilised {
    regress `y' fb_male `C' if old_fb [pw = hhweight], vce(cluster psu_id)
}
* third birth after two girls vs at least one boy
regress had3 two_girls `C' if old_fb & ceb_bh >= 2 [pw = hhweight], ///
        vce(cluster psu_id)
* stopping by son preference
foreach z in z_sp_lastson_all z_sp_stopgap z_relig_dist {
    regress ceb_bh i.fb_male##c.`z' `C' if old_fb [pw = hhweight], ///
            vce(cluster psu_id)
}
regress ceb_bh i.fb_male##(i.muslim i.rural i.division) w_edu_years ///
        i.m_byear i.windex5 i.wave if old_fb [pw = hhweight], vce(cluster psu_id)

/*------------------------------------------------------------------------------
6. T3: daughters with an older brother
------------------------------------------------------------------------------*/
use "$OUT/p3_children.dta", clear
if $MUSLIM_ONLY keep if muslim == 1
local C "i.m_byear w_edu_years i.rural##i.muslim i.windex5 i.division i.wave"

* later-born girls; birth-order x number-of-older-siblings FE make the
* older-brother comparison random
foreach y in attend c_edu_years madrasah_u madrasah {
    regress `y' has_older_bro `C' i.c_age i.border ///
        if female & border >= 2 & age512 [pw = hhweight], vce(cluster psu_id)
    regress `y' has_older_bro `C' i.c_age i.border ///
        if female & border >= 2 & age1317 [pw = hhweight], vce(cluster psu_id)
}
* same for later-born boys (is it daughters only?)
foreach y in attend madrasah_u {
    regress `y' i.has_older_bro##i.female `C' i.c_age i.border ///
        if border >= 2 & age512 [pw = hhweight], vce(cluster psu_id)
}
* mechanism (descriptive, brother's school is a choice too): girls 5-12 who have
* an older brother, by whether ANY brother aged 5-17 at home is in madrasah
bysort wave HH1 HH2 mline: egen byte bro_madr = max(cond(male == 1, madrasah_u, .))
gen byte ob_madr   = (has_older_bro == 1 & bro_madr == 1)
gen byte ob_nomadr = (has_older_bro == 1 & bro_madr != 1)
regress madrasah_u ob_madr ob_nomadr `C' i.c_age i.border ///
    if female & border >= 2 & age512 [pw = hhweight], vce(cluster psu_id)

* married-out: is a 13-17 year-old daughter still at home?
regress coresident has_older_bro `C' i.age_child i.border ///
    if female & border >= 2 & alive == 1 & inrange(age_child, 13, 17) ///
    [pw = hhweight], vce(cluster psu_id)

log close
