# Childhood weather shocks, the stipend and women's schooling: first look

29 Dec 2026. MICS6, 29,914 women born 1971-88, completed years of schooling,
women's weights, SEs clustered by district in parentheses. Computed in Python;
`do/07` (SPEI) and `do/08` (floods) have the same logic but have not been run in
Stata.

**In short.** There is no evidence that the stipend cushioned early-childhood
shocks, but the test is too imprecise to rule it out. Dry monsoons may lower
schooling, by 0.1 to 0.2 years each; the evidence is mixed. Wet monsoons show
no clear effect. SPEI wetness misses the 1988 flood, so section 5 uses a flood
measure instead, with the same answer.

## Set-up

- Dry / wet = number of monsoons at ages 0-5 with June-September SPEI at or
  below -1 / at or above +1, in the woman's **current** district (MICS6 has no
  birth district). Averages: 0.96 dry and 0.91 wet.
- C1 = born 1983-88 (five years of stipend), C2 = 1980-82, older = none.
- Rural = residence at school age.

## 1. Do shocks reduce schooling? (years per shock)

| | Dry | Wet |
|---|---|---|
| District and birth-year FE | -0.12 (0.07) | -0.06 (0.07) |
| District and division x birth-year FE | **-0.24 (0.09)** | -0.07 (0.07) |
| Plus district trends (birth-year FE) | -0.11 (0.07) | 0.05 (0.06) |
| Rural women, birth-year FE | -0.06 (0.06) | -0.07 (0.06) |
| Rural women, division x birth-year FE | -0.13 (0.07) | -0.05 (0.07) |
| Placebo: six monsoons before birth | 0.08 (0.08) | -0.07 (0.08) |

Neighbouring districts share weather, so ordinary SEs can mislead. As a check,
women were given the weather of 57 other periods. With birth-year FE, 19-25% of
these fake shocks look significant at 5%, and the dry effect is unremarkable
(placebo p = 0.23). With division x birth-year FE the check behaves (5% for
dry), and none of the 57 gives a t-statistic as large as the real one. The 57
periods overlap each other, so treat this as a guide, not an exact p-value.

## 2. Did the stipend cushion the shock?

Cohort x Rural x Shock, with district x birth-year and district x rural FE.
Cushioning would be a **positive** number.

| | Dry x C1 x Rural | Wet x C1 x Rural |
|---|---|---|
| Main | -0.32 (0.33) | -0.02 (0.31) |
| Severe shocks (1.5 SD) | -0.34 (0.43) | 0.07 (0.62) |
| Calendar-year SPEI | -0.55 (0.30) | -0.36 (0.28) |
| Ages 0-2 only | -0.32 (0.35) | -0.01 (0.45) |
| Ages 3-5 only | -0.34 (0.55) | -0.04 (0.41) |
| Born 1976-88 (no war or famine births) | 0.33 (0.38) | -0.09 (0.37) |
| Not moved across divisions | -0.34 (0.42) | 0.08 (0.37) |
| Without Dhaka and Chattogram | -0.50 (0.35) | 0.11 (0.34) |
| Current-residence rural | 0.20 (0.33) | 0.31 (0.33) |

None differs from zero at 5%, and the dry sign flips with the sample and the
rural definition. The stipend effect with no shock is 1.27 (0.60).
Effects on age at marriage and marriage before 18 are also not significant.

**Power.** With an SE of 0.33, only an effect of about 0.9 years per shock
would be detected reliably (80% power). That is three quarters of the whole
stipend effect (1.24). The limit is that only 14% of the women were urban at
school age, and that they share weather with rural women in the same district.

## 3. Exploratory: rural women only

Among rural women, each dry monsoon goes with lower schooling in the stipend
cohort relative to the older one: -0.58 (0.12) with birth-year FE, but -0.28
(0.17) with division x birth-year FE. Within the stipend cohort alone it is
-0.30 (0.15). This points **away** from cushioning. It compares cohorts, so
anything else that changed between them is in it, and it was found after
looking at the main result.

## 4. SPEI is not a flood measure here

| Year | Area flooded (Banglapedia) | Median district SPEI | Districts at +1 or more |
|---|---|---|---|
| 1987 | about 40% | 1.39 | 49 of 64 |
| 1988 | about 60% | 0.44 | 8 of 64 |
| 1998 | over two thirds | -0.11 | 0 of 64 |

Floods here also come from rain upstream, outside Bangladesh. A flood question
needs flood records or a river-based measure (section 5).

## 5. Floods

No source found gives flooded area by district and year for 1971-93. The best
available measure is **expected** exposure: the share of Bangladesh flooded in
each year (Flood Forecasting and Warning Centre, FFWC), summed over ages 0-5,
times the share of the woman's greater district open to flooding deeper than
90 cm in a normal flood (Rogers et al. 1989). SEs are clustered by the 20
greater districts. Below, estimates are scaled to one 1988-size flood (61% of
the country) in a district that is 60% flood-prone, such as Dhaka or Sylhet.

| Years of schooling, per 1988-size flood | Estimate |
|---|---|
| Floods at ages 0-5 | -0.17 (0.19) |
| Floods at ages 0-5, flood-prone trends | -0.12 (0.14) |
| Floods at ages 0-5, division x birth-year FE | 0.17 (0.13) |
| Floods at ages 0-2 | -0.24 (0.18) |
| Placebo: six years before birth | 0.19 (0.24) |
| Floods x C1 x Rural (positive = cushioning) | -0.36 (0.31) |
| Same, born 1976-88 | 0.14 (0.70) |

No clear effect of floods and no evidence of cushioning. Again only cushioning
of about 0.9 years per flood would be detected reliably.

**Why this cannot be fixed with these cohorts.** Every woman born 1983-87 lived
through both the 1987 and the 1988 flood by age 5, and those born in 1988 were
born in a flood year. "Stipend cohort" and
"flooded in childhood" therefore nearly coincide (correlation 0.79 for the
national flood measure), so the data can barely separate them.

Caveats: 1979 and 1981 have no published figure (set to 7%; using 0 or 20%
does not change the reading). The measure is not observed flooding, and
greater-district flood-proneness was read from the text of Banerjee (2006),
Table A.4, and should be checked against the page.

## Limits

- Current district stands in for childhood district. In MICS7, 81% of women
  born 1971-88 live in their birth district; error of this kind usually
  shrinks estimates.
- The older cohort's early years include the 1971 war and 1974 famine.
- Dry years are mostly national (63 of 64 districts in 1972, 57 in 1989, 56 in
  1992), so little variation is left once birth years are compared.

Sources: FFWC Annual Flood Report 2012, Table 1.1
(https://api.ffwc.gov.bd/assets/annual-reports/annual12.pdf); Banerjee (2006)
(https://economics.ucr.edu/wp-content/uploads/2019/11/LopamudraBanerjee12-8.06.pdf);
SPEIbase v2.11 (https://spei.csic.es/spei_database_2_11);
Banglapedia, "Flood" (https://en.banglapedia.org/index.php?title=Flood).
