/*==============================================================================
01_harmonise_append.do
Bangladesh MICS6 (2019) + MICS7 (2025): harmonise each module and APPEND the
two waves. Output (data/derived/), one file per unit of observation:

  mics67_hh.dta  household           key: wave HH1 HH2
  mics67_hl.dta  household member    key: wave HH1 HH2 HL1   (+ HH vars)
  mics67_wm.dta  woman 15-49         key: wave HH1 HH2 LN    (+ HH vars,
                                          + her own schooling from HL)
  mics67_bh.dta  birth (full history) key: wave HH1 HH2 LN BHLN
  mics67_ch.dta  child under 5       key: wave HH1 HH2 LN
  mics67_fs.dta  child 5-17          key: wave HH1 HH2 LN

Both projects (02_, 03_) start from these files.

Verified against the SPSS files (both waves) before writing:
  - all keys above are unique; BH8 (child's line no.) links to HL for 100%
    of co-resident births and child sex agrees in >99.9%
  - BHLN = BH0 = birth order; BH4C (CMC date of birth) is non-decreasing in
    BHLN for 100% of mothers in both waves
  - HH6 (1 urban, 2 rural), HH7 division codes, HL4 sex, HC1A religion,
    ED4/ED6/ED9/ED11 codes are identical across waves
  - ED5B (highest grade attended) is a CUMULATIVE grade in both waves
    (primary 1-5, lower sec 6-8, sec 9-10, higher sec 11-12, higher 13+),
    but the LEVEL variable ED5A/ED10A was recoded in MICS7 (MICS6 lumps
    9-12 in one level). So schooling is harmonised from ED5B, never ED5A.
  - MICS7 WM has NO WB schooling questions (MICS6 does). A woman's schooling
    is therefore taken from her own HL record in both waves (same question)

[GUESS] marks a design choice you may want to change.
==============================================================================*/
version 15
clear all
set more off
capture log close

global DTA  "data/raw/dta"
global OUT  "data/derived"
cap mkdir "$OUT"
log using "$OUT/01_harmonise_append.log", replace text

/*------------------------------------------------------------------------------
1. HOUSEHOLD
------------------------------------------------------------------------------*/
foreach w in 6 7 {
    use "$DTA/MICS`w'_hh.dta", clear
    keep if HH46 == 1                         // completed interviews only
    gen byte wave = `w'
    keep wave HH1 HH2 HH5Y HH5M HH6 HH7 HH7A HC1A HHSEX HHAGE HH48 ///
         wscore windex5 hhweight PSU stratum
    tempfile hh`w'
    save `hh`w''
}
use `hh6', clear
append using `hh7'

gen int  survey_year = HH5Y
gen byte rural    = (HH6 == 2)
gen byte division = HH7
* religion of household head: 1 Muslim (MICS6 'MUSLIM', MICS7 'ISLAM')
gen byte muslim   = (HC1A == 1) if inrange(HC1A, 1, 7)
gen byte hh_femalehead = (HHSEX == 2) if inlist(HHSEX, 1, 2)
gen byte hhsize   = HH48

* District: MICS7 splits three city corporations out of their districts.
* [GUESS] map them back so the district codes match MICS6.
gen int district = HH7A
replace district = 15 if wave == 7 & HH7A == 16   // Chattogram City Corp.
replace district = 26 if wave == 7 & inlist(HH7A, 20, 25) // Dhaka N/S City Corp.

* pooled survey design: PSU and strata numbers restart in each wave
gen long psu_id    = wave*10000  + PSU
gen long strata_id = wave*100000 + stratum
* windex5 is a WITHIN-wave quintile (separate wealth index per survey)
label var windex5 "Wealth quintile (within wave)"

label define wave_l 6 "MICS6 2019" 7 "MICS7 2025"
label values wave wave_l
label var wave      "MICS wave"
label var rural     "Rural residence (current)"
label var muslim    "Household head is Muslim"
label var district  "District (MICS7 city corporations merged into parent)"
label var psu_id    "PSU, unique across waves"
label var strata_id "Stratum, unique across waves"

isid wave HH1 HH2
compress
save "$OUT/mics67_hh.dta", replace

* small copy for merging onto other files
keep wave HH1 HH2 survey_year rural division district muslim hh_femalehead ///
     hhsize windex5 wscore hhweight psu_id strata_id
tempfile hhvars
save `hhvars'

/*------------------------------------------------------------------------------
2. HOUSEHOLD MEMBERS (roster + education module)
------------------------------------------------------------------------------*/
foreach w in 6 7 {
    use "$DTA/MICS`w'_hl.dta", clear
    gen byte wave = `w'
    keep wave HH1 HH2 HL1 HL3 HL4 HL5M HL5Y HL6 MLINE FLINE schage ///
         ED4 ED5A ED5B ED6 ED7 ED9 ED10A ED10B ED11 ED15 ED16A ED16B
    tempfile hl`w'
    save `hl`w''
}
use `hl6', clear
append using `hl7'
* ED5A/ED10A/ED16A value labels differ by wave (MICS7 has 6 levels): drop
* the labels so MICS7 codes are not shown with MICS6 names
label values ED5A ED10A ED16A

gen byte male = (HL4 == 1) if inlist(HL4, 1, 2)
gen int  age  = HL6 if HL6 < 98                 // 95 = 95+
gen int  byear_hl = HL5Y if HL5Y < 9000
gen int  age_sy = schage if schage < 900        // age at start of school year
gen byte mline = MLINE if inrange(MLINE, 1, 89) // co-resident mother's line
gen byte fline = FLINE if inrange(FLINE, 1, 89)

* --- years of schooling (harmonised from the cumulative grade ED5B) ---------
gen byte grade_att = ED5B if ED5B < 90 & inrange(ED5A, 1, 5)
gen byte edu_years = .
replace  edu_years = 0 if ED4 == 2                    // never attended
replace  edu_years = 0 if ED4 == 1 & ED5A == 0        // early childhood only
replace  edu_years = grade_att     if ED6 == 1 & grade_att < .
* [GUESS] grade not completed, or DK whether completed -> grade - 1
replace  edu_years = grade_att - 1 if inlist(ED6, 2, 8, 9) & grade_att < .
replace  edu_years = 0 if edu_years < 0
label var edu_years "Completed years of schooling (from ED5B/ED6)"

* harmonised level, from the highest grade attended
gen byte edu_level = .
replace  edu_level = 0 if edu_years == 0 & grade_att == .
replace  edu_level = 1 if inrange(grade_att, 1, 5)
replace  edu_level = 2 if inrange(grade_att, 6, 8)
replace  edu_level = 3 if inrange(grade_att, 9, 10)
replace  edu_level = 4 if inrange(grade_att, 11, 12)
replace  edu_level = 5 if grade_att >= 13 & grade_att < .
label define edu_l 0 "None/ECE" 1 "Primary" 2 "Lower secondary" ///
                   3 "Secondary" 4 "Higher secondary" 5 "Higher"
label values edu_level edu_l
label var edu_level "Highest level attended (harmonised from grade)"

gen byte sec_complete = (edu_years >= 10) if edu_years < .
label var sec_complete "Completed grade 10 (SSC level)"

* --- current attendance and school type -------------------------------------
gen byte attend = (ED9 == 1) if inlist(ED9, 1, 2)
* never attended: ED7 (age 3-24 check) is blank for them, so use age directly
replace  attend = 0 if ED4 == 2 & inrange(HL6, 3, 24)
label var attend "Attending school, current school year (age 3-24)"

gen byte cur_grade = ED10B if attend == 1 & ED10B < 90
gen byte school_type = ED11 if attend == 1 & inrange(ED11, 1, 6)
label define stype_l 1 "Govt/public" 2 "Religious (madrasah)" 3 "Private" ///
                     4 "NGO" 6 "Other"
label values school_type stype_l

* [GUESS] MICS has no separate madrasah code: ED11 = 2 "Religious/faith
* organisation" is used as madrasah. Whether government-recognised Aliya
* madrasahs are coded 2 or 1/3 is not documented in the data. The share of
* attending 5-17 year-olds coded 2 rises from ~8% (2019) to ~17% (2025):
* check the two questionnaires/manuals before treating this as real change.
gen byte ece_now = (attend == 1 & ED10A == 0)
label var ece_now "Attending early childhood education (school type not asked)"
gen byte madrasah = (school_type == 2) if school_type < .
gen byte madrasah_u = madrasah
replace  madrasah_u = 0 if attend == 0
* [GUESS] ED11 is not asked for children in early childhood education (ECE),
* mostly ages 4-6. Count them as not in madrasah; check results on ages 6-12.
replace  madrasah_u = 0 if ece_now == 1
label var madrasah   "In religious school | attending"
label var madrasah_u "In religious school (0 if not attending or in ECE)"

gen byte attend_prev = (ED15 == 1) if inlist(ED15, 1, 2)
label var attend_prev "Attended school, previous school year"

merge m:1 wave HH1 HH2 using `hhvars', keep(3) nogen
isid wave HH1 HH2 HL1
order wave HH1 HH2 HL1 mline fline male age
compress
save "$OUT/mics67_hl.dta", replace

/*------------------------------------------------------------------------------
3. WOMEN 15-49
------------------------------------------------------------------------------*/
use "$DTA/MICS6_wm.dta", clear
keep if WM17 == 1
gen byte wave = 6
* migration: WB15 years in current place (95 = always); WB16 previous place
gen byte always_here = (WB15 == 95) if WB15 < 99
gen byte yrs_here    = WB15 if WB15 < 95
gen byte prev_place  = WB16 if inlist(WB16, 1, 2, 3)   // 1 city 2 town 3 rural
gen byte prev_division = WB17 if inrange(WB17, 10, 96)  // 96 = abroad
gen int  prev_district = .                             // not asked in MICS6
gen int  birth_district = .
keep wave HH1 HH2 LN WB3Y WB4 WDOB WDOI WAGE MA1 MSTATUS MA11 CM1 CEB CSURV ///
     CDEAD WDOBFC WAGEM UN5 UN7 CP2 CP4A CP4B wmweight always_here yrs_here prev_place birth_district ///
     prev_division prev_district
tempfile wm6
save `wm6'

use "$DTA/MICS7_wm.dta", clear
keep if WM17 == 1
gen byte wave = 7
* WB8U unit (1 months, 2 years, 9 always/since birth/NO RESPONSE), WB8N number
* WB8U = 9 mixes "always" with no response, but WB8N separates them (95 =
* always, 99 = no response). Among women born 1971-88 only 1 is a no response.
gen byte always_here = (WB8U == 9 & WB8N == 95) if inlist(WB8U, 1, 2) | WB8N == 95
gen byte yrs_here    = cond(WB8U == 2, WB8N, cond(WB8U == 1, 0, .)) if WB8N < 90
gen byte prev_place  = WB9 if inlist(WB9, 1, 2, 3)     // 1 city corp 2 town 3 rural
gen int  birth_district = WB5A if WB5A < 98            // MICS7 only
gen int  prev_district  = WB10 if WB10 < 98            // 96 = abroad
gen byte prev_division  = .                            // filled in 06_
keep wave HH1 HH2 LN WB3Y WB4 WDOB WDOI WAGE MA1 MSTATUS MA11 CM1 CEB CSURV ///
     CDEAD WDOBFC WAGEM UN5 UN7 CP2 CP4A CP4B wmweight always_here yrs_here prev_place birth_district ///
     prev_division prev_district
tempfile wm7
save `wm7'

use `wm6', clear
append using `wm7'

* birth year: reported year, else from the imputed CMC date of birth
gen int w_byear = WB3Y if WB3Y < 9000
replace w_byear = 1900 + floor((WDOB - 1)/12) if missing(w_byear)
* WAGE is the 5-year age GROUP (1 = 15-19 ... 7 = 45-49); WB4 is age in years
gen byte w_age  = WB4 if WB4 < 98
replace  w_age  = floor((WDOI - WDOB)/12) if missing(w_age)
rename WAGE w_agegroup
* WAGEM = derived age at first union (from WDOM/WDOB); MA11 alone is only
* filled when the date of first union is unknown
gen byte afu    = WAGEM if WAGEM < 90
gen byte ever_married = inlist(MSTATUS, 1, 2) if MSTATUS < .
replace  CEB = 0 if CM1 == 2 & missing(CEB)
label var w_byear "Woman's year of birth"

* fertility preference (for the son-preference project, 04_)
* UN5 (pregnant) / UN7 (not pregnant): 1 wants another, 2 no more,
* 3 cannot get pregnant, 8 undecided. Sterilised women skip UN: count as no more.
gen byte sterilised   = (CP4A == "A" | CP4B == "B")
gen byte wants_nomore = .
replace  wants_nomore = 1 if UN5 == 2 | UN7 == 2 | sterilised
replace  wants_nomore = 0 if (UN5 == 1 | UN7 == 1) & !sterilised
gen byte using_fp     = (CP2 == 1) if inlist(CP2, 1, 2)
label var wants_nomore "Wants no more children (incl. sterilised)"
label var using_fp     "Currently using contraception"
drop UN5 UN7 CP2 CP4A CP4B
label var afu     "Age at first union"

merge m:1 wave HH1 HH2 using `hhvars', keep(3) nogen

* [GUESS] rural place of ORIGIN: current residence if she has always lived
* here, otherwise the type of place she lived in before moving. This is the
* place just before her LAST move (for most married women, the natal home),
* not necessarily where she lived at age 11-15. The "always lived here"
* share differs a lot by wave (32% MICS6 vs 72% MICS7), which suggests the
* question was asked differently; use it as a robustness check, and keep the
* paper's definition (current residence, `rural') as the main one.
gen byte rural_origin = rural if always_here == 1
replace  rural_origin = (prev_place == 3) if always_here == 0 & prev_place < .
gen byte age_at_move = w_age - yrs_here if always_here == 0 & yrs_here < .
label var rural_origin "Rural origin (current if never moved, else previous place)"
label var age_at_move  "Age when moved to current place"

* rural at SCHOOL AGE, the residence that decided stipend eligibility:
*   always lived here, or moved here by age 10  -> current residence
*   moved here after age 10                     -> previous place
* [GUESS] women who moved at ages 11-15 get their previous place, because
* most of those moves are at marriage. Women who moved more than once may
* have grown up somewhere else: only the last move is recorded.
* WARNING, MICS7: most local (within-division) moves, typically at marriage,
* are recorded as "always lived here" (see 06_), so rural_school falls back
* on current residence for many movers. Use it as the main definition in
* MICS6 only.
gen byte rural_school = rural if always_here == 1 | (always_here == 0 & age_at_move <= 10)
replace  rural_school = rural_origin if always_here == 0 & age_at_move > 10 & age_at_move < .
label var rural_school "Rural at school age (moved after 10: previous place)"

* her own schooling, from her HL record (same question in both waves)
preserve
use wave HH1 HH2 HL1 edu_years edu_level grade_att sec_complete ///
    using "$OUT/mics67_hl.dta", clear
rename (HL1 edu_years edu_level grade_att sec_complete) ///
       (LN  w_edu_years w_edu_level w_grade_att w_sec_complete)
tempfile wedu
save `wedu'
restore
merge 1:1 wave HH1 HH2 LN using `wedu', keep(1 3)
assert _merge == 3        // every interviewed woman is on the roster
drop _merge
label var w_edu_years "Woman's completed years of schooling"

isid wave HH1 HH2 LN
compress
save "$OUT/mics67_wm.dta", replace

/*------------------------------------------------------------------------------
4. BIRTH HISTORY
------------------------------------------------------------------------------*/
foreach w in 6 7 {
    use "$DTA/MICS`w'_bh.dta", clear
    gen byte wave = `w'
    keep wave HH1 HH2 LN BHLN BH2 BH3 BH4C BH4Y BH5 BH6 BH7 BH8 BH9C ///
         WDOI magebrt birthint wmweight
    tempfile bh`w'
    save `bh`w''
}
use `bh6', clear
append using `bh7'
rename LN mline                      // LN in BH = mother's line number
gen byte twin   = (BH2 == 2) if inlist(BH2, 1, 2)
gen byte male   = (BH3 == 1) if inlist(BH3, 1, 2)
gen byte alive  = (BH5 == 1) if inlist(BH5, 1, 2)
gen byte age_child = BH6 if BH5 == 1 & BH6 < 99
gen byte coresident = (BH7 == 1) if BH5 == 1 & inlist(BH7, 1, 2)
gen byte child_line = BH8 if inrange(BH8, 1, 89)
gen int  c_byear = BH4Y
gen int  age_death_m = BH9C if BH5 == 2
gen int  exposure_m  = WDOI - BH4C
gen byte u5_death = (alive == 0 & age_death_m < 60) if exposure_m >= 60
gen byte inf_death = (alive == 0 & age_death_m < 12) if exposure_m >= 12
label var child_line "Child's HL line number (alive & co-resident)"
label var u5_death   "Died before age 5 (births 5+ years before survey)"
label var inf_death  "Died before age 1 (births 1+ years before survey)"
isid wave HH1 HH2 mline BHLN
compress
save "$OUT/mics67_bh.dta", replace

/*------------------------------------------------------------------------------
5. CHILDREN UNDER 5 (anthropometry)
------------------------------------------------------------------------------*/
foreach w in 6 7 {
    use "$DTA/MICS`w'_ch.dta", clear
    gen byte wave = `w'
    keep wave HH1 HH2 LN UF4 UF17 CAGE HAZ2 WAZ2 WHZ2 HAZFLAG WAZFLAG ///
         WHZFLAG chweight
    tempfile ch`w'
    save `ch`w''
}
use `ch6', clear
append using `ch7'
* WHO z-scores; 99.97-99.99 are out-of-range/not-measured codes
gen haz = HAZ2 if HAZFLAG == 0 & HAZ2 < 90
gen waz = WAZ2 if WAZFLAG == 0 & WAZ2 < 90
gen whz = WHZ2 if WHZFLAG == 0 & WHZ2 < 90
gen byte stunted = (haz < -2) if haz < .
gen byte underwt = (waz < -2) if waz < .
gen byte wasted  = (whz < -2) if whz < .
isid wave HH1 HH2 LN
compress
save "$OUT/mics67_ch.dta", replace

/*------------------------------------------------------------------------------
6. CHILDREN 5-17 (kept slim; foundational-learning items not yet harmonised)
------------------------------------------------------------------------------*/
foreach w in 6 7 {
    use "$DTA/MICS`w'_fs.dta", clear
    gen byte wave = `w'
    keep wave HH1 HH2 LN FS4 FS17 CB3 fsweight
    tempfile fs`w'
    save `fs`w''
}
use `fs6', clear
append using `fs7'
isid wave HH1 HH2 LN
compress
save "$OUT/mics67_fs.dta", replace

log close
