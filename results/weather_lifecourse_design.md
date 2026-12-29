# Weather through the life course, without the stipend: design

29 Dec 2026. Written and committed **before** estimating any of the tests below. Question from Nuz: can weather alone
carry a causal paper on women's schooling, marriage, fertility and employment, and children's education, discipline
and child labour?

## Already known when this was written
- Weather at ages 0-5 on women's schooling, and children's own exposure on child labour and punishment, were tested
  earlier (`robustness.md`, `children_shocks_results.md`). They are reported there and not searched again.
- Published on Bangladesh: weather and marriage timing in the DHS (Tsaneva 2020; Ortensi, Tosi and Rettaroli 2025, who drop
  women who moved before marrying; Carrico et al. 2020 for nine south-western communities). The marriage effect itself is not new. What MICS7 adds is
  **district of birth**, so women who moved at marriage keep their own childhood weather, and month of marriage for 93%.
- Only frequencies of dry and wet monsoons, dates and district codes were looked at beforehand, no weather-outcome estimates.

## Weather
June-September SPEI by district. Dry = -1 or lower, wet = +1 or higher. Dry and wet always enter together.
District and year effects are always included, so estimates compare districts in the same year.

## Main tests: six outcomes x dry and wet = 12
A "weather year" t runs from October t-1 to September t, so it starts just after monsoon t-1.

| | Outcome | Sample | Exposure | Fixed effects |
|---|---|---|---|---|
| W1 | First marriage during the year | MICS7, unmarried girls aged 11-16 at the start (marriage before 18) | monsoon t-1, birth district | birth district, age, year |
| W2 | First birth during the year | MICS7, childless, aged 13-18 at the start | number among monsoons t-1 and t-2, birth district | same |
| W3 | Years of schooling | MICS7 women 20-49 | number of monsoons at ages 11-17, birth district | birth district, birth year |
| W4 | Currently working (v714) | DHS 2004 and 2011, ever-married women 20-49 | number at ages 11-17, current district | district x round, birth year x round |
| K1 | Attending school this year | MICS6 and MICS7, all household children 11-17 | number at ages 6-10, current district | district x wave, birth year x wave |
| K2 | Grades completed | same | same | same |

Survey weights. SEs clustered by district. DHS 2007 has no district and is left out.

## Inference
Ordinary clustered SEs reject too often with SPEI. The p-value used is from **placebo weather**: 999 random
reorderings of the actual years in three-year blocks, the same for all districts, which keeps the spatial pattern.
Holm correction within women (8 tests) and within children (4), and across all 12.

A result counts only if: (1) Holm p < 0.05 in its family; (2) weather *after* the event shows no similar effect; and
(3) for W1-W3, MICS6 with current district has the same sign.

## Checks and secondary results, all reported
Division x year effects; continuous SPEI; cut-offs of 1.5; MICS7 by current district; women who never left; ages 11-13 and 14-16;
rural and urban; births by 20 and total births; schooling exposure at 6-10; ever and in the last 12 months working is skipped because coding differs by round.

**Children through their mothers** (mother's exposure at 11-17 on children's schooling, labour and punishment) is run only if
W1 or W3 passes, because it needs a first step.

## Added after the 12 main tests, before estimating this check
No main test passed (see the results note). Published DHS work finds that both dry and wet spells raise marriage hazards.
Ortensi et al. (2025) use the 36-month SPEI and describe years at risk, birth year and division but no calendar-year effects.
Check: repeat an approximation of their model (marriage before 18, girls at risk from age 10, calendar years 1990-2016, five
SPEI36 categories, December value, district effects, years at risk, linear birth year), in the MICS and in DHS 2004 and 2011,
**without and with calendar-year effects**, with ordinary and placebo-weather p-values. This is a linear approximation, not a replication.

## Extras, added after all results above were known and before estimating these
A literature check found no Bangladesh study that compares ages of exposure for women's schooling, or follows mothers' own childhood
weather to their children's schooling. These are labelled extras, not main tests, and use no first-step condition.
- X1: women's schooling on dry and wet monsoons at 0-5, 6-10 and 11-17 **together** (6 estimates), MICS7 birth district; MICS6 current district as a check.
- X2: children's grades completed (6 estimates) and attendance (6), ages 6-17, on their **mother's** exposure at the same three ages, MICS7, mother's birth district;
  effects for mother's birth district, mother's birth year, and child age x sex.
- Checks: rural x birth-year effects (the stipend began in 1994 and hit the same cohorts), and the main tests W1-W3 with rural x year effects.
Placebo p-values; Holm within X1 (6) and X2 (12).
