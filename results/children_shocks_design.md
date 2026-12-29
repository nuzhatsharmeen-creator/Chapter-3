# Weather shocks, child labour and child discipline: design

Written and committed on 29 Dec 2026 **before any effect was estimated**. Only
sample sizes, outcome means and the weather data had been looked at. Changes
made afterwards are listed at the end of `children_shocks_results.md`.

## Question
Do dry or wet monsoons change (a) child labour and (b) physical punishment of
children in Bangladesh? MICS6 (2019) and MICS7 (2025), children's own exposure.

## Main outcomes
- **Child labour**, ages 5-17, UNICEF definition: economic work of at least 1
  hour (ages 5-11), 14 hours (12-14) or 43 hours (15-17) in the past week, or
  21+ hours of chores (5-14). Reproduces the published 6.8% (2019) and 9.2% (2025).
- **Physical punishment** in the past month, ages 1-14 (any of six acts).
  Chosen over "any violent discipline", which is near its ceiling (89%, 86%).

## Weather
June-September SPEI by district (64 districts; MICS7 city corporations merged
back). Dry = at or below -1, wet = at or above +1.

## Design 1 (main): early-life exposure
Number of dry and of wet monsoons in the calendar years of birth to birth + 2.
Children aged 5-17 (labour) and 5-14 (punishment).

    Y = b1 Dry + b2 Wet + district x wave FE + birth-year x wave FE + male

Compares children of different birth years in the same district and survey,
net of what is common to that birth year nationally. Assumption: districts hit
by a shock in some year would otherwise have had the same birth-cohort
pattern as other districts.

## Design 2: the most recent monsoon
Dryness (-SPEI) in the monsoon before the survey (2018, 2024), ages 5-17 / 1-14.

    Y = b Dryness + district FE + wave FE + age FE + male

All 64 districts were dry in 2018 and none was wet in either year, so only the
degree of dryness varies, over two time points. Expected to be weak.

## Inference
- Survey weights, SEs clustered by district.
- **Placebo weather**: re-estimate with weather from other, non-overlapping
  periods back to 1901. p = share of placebo |t| at least as large as the real one.
  This is the p-value to rely on, because neighbouring districts share weather.
- **Six main tests** (Design 1: 2 outcomes x dry, wet; Design 2: 2 outcomes).
  Holm correction over the six. A result counts only if it survives.

## Checks
Placebo exposure before conception (birth - 4 to birth - 2); balance on mother's
education, religion and sex; division x birth-year FE; 1.5 cut-off;
annual SPEI; ages 0-1; each wave alone.

## Secondary (reported in full, not used to claim an effect)
- Labour: economic work, any work, hazardous work, long chores, attendance.
- Discipline: any violent, severe physical, psychological, number of violent acts.
- By sex.
- **Mother's own exposure** at ages 0-5 (dry, wet) on both main outcomes, with
  district x wave, mother's birth-year x wave and child-age FE. Mother's
  district: birth district in MICS7, current district in MICS6.
