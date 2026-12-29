# Weather shocks, child labour and child discipline: results

29 Dec 2026. MICS6 (2019) and MICS7 (2025). Design fixed beforehand in
[`children_shocks_design.md`](children_shocks_design.md). Computed in Python;
`do/09_children_shocks.do` has the same logic and has not been run in Stata.
Effects are in percentage points, SEs clustered by district in parentheses.

**In short.** No causal effect can be claimed. None of the six main tests
survives the checks set in advance. Two estimates look significant on ordinary
SEs, both pointing to *less* child labour, and each fails a check.

## Data
The labour and discipline questions match across waves. The definitions
reproduce the published rates: child labour 6.8% and 9.2%, violent discipline
88.8% in MICS6. Physical punishment is 64.6% and 59.0%.

## Six main tests

| | Estimate | Ordinary p | Placebo-weather p | Holm (6 tests) |
|---|---|---|---|---|
| **Design 1: monsoons from birth year to birth + 2** | | | | |
| Child labour, per dry monsoon | -0.46 (0.33) | 0.17 | 0.46 | 1.00 |
| Child labour, per wet monsoon | -1.84 (0.73) | 0.01 | 0.13 | 0.63 |
| Physical punishment, per dry | 0.64 (0.55) | 0.24 | 0.33 | 1.00 |
| Physical punishment, per wet | 0.75 (1.03) | 0.47 | 0.55 | 1.00 |
| **Design 2: last monsoon, per 1 SPEI drier** | | | | |
| Child labour | -2.59 (1.27) | 0.05 | 0.03 | 0.21 |
| Physical punishment | -6.04 (6.31) | 0.34 | 0.68 | 1.00 |

N = 76,095 (labour); 58,634 and 96,111 (punishment, Designs 1 and 2).

**Why placebo weather matters.** With weather from unrelated periods, ordinary
SEs call the labour estimates significant 23-25% of the time instead of 5%.
Intervals widened to correct for this:
labour per dry monsoon -1.6 to 0.6, per wet monsoon -4.1 to 0.4; punishment
per dry -0.6 to 1.9, per wet -1.7 to 3.2. So any **increase** in child labour
from an early-life dry monsoon is unlikely to exceed about 0.6 points.

## The two estimates that look significant

**Wet monsoons and less child labour (-1.84).** It comes only from MICS7 (-3.43 (1.16)
against -0.11 (0.68) in MICS6). Exposure before conception shows nothing (0.84 (0.72)),
which is reassuring, but the placebo p is 0.13. Hazardous work and any work move
the other way (+1.3 each), so the pattern is not coherent.

**A drier last monsoon and less child labour (-2.59).** Not credible as causal.
In the same comparison, the share of children whose mother has no education
falls by 8.4 points (2.2), p < 0.001. The last monsoon cannot change that, so
districts with drier monsoons were changing in other ways. All 64 districts
were dry in 2018, so only degrees of dryness are compared.

## Checks on Design 1

| | Labour, dry | Labour, wet | Punishment, dry | Punishment, wet |
|---|---|---|---|---|
| Placebo: before conception | -0.06 (0.31) | 0.84 (0.72) | **-1.41 (0.56)** | -1.10 (0.85) |
| Division x birth-year FE | -0.55 (0.40) | -1.55 (0.76) | -0.43 (1.03) | 0.60 (1.20) |
| 1.5 cut-off | 0.25 (0.62) | -1.85 (1.04) | 0.10 (0.76) | 0.62 (1.37) |
| Annual SPEI | -0.01 (0.38) | -1.14 (0.76) | -0.21 (0.68) | 0.47 (0.91) |
| Ages 0-1 | -0.45 (0.41) | -1.46 (0.74) | 0.77 (0.56) | 1.36 (1.21) |
| MICS6 only | -0.73 (0.42) | -0.11 (0.68) | 0.21 (0.74) | 0.13 (1.34) |
| MICS7 only | 0.07 (0.77) | -3.43 (1.16) | 1.57 (1.22) | 1.68 (1.41) |
| Girls | -0.56 (0.40) | -1.13 (0.76) | 1.14 (0.82) | 1.95 (1.36) |
| Boys | -0.42 (0.39) | -2.39 (0.86) | 0.24 (0.57) | -0.81 (1.27) |

Punishment fails the pre-conception check for dry monsoons. Balance in Design
1: mother has no education 0.03 (0.37) dry, 0.64 (0.64) wet; Muslim 0.34
(0.23), -0.86 (0.47); male 0.14 (0.47), 1.85 (1.01).

## Secondary outcomes (ordinary SEs; read as description only)

| | Early dry | Early wet | Last monsoon drier |
|---|---|---|---|
| Economic work above threshold | -0.43 (0.29) | -1.75 (0.68) | -2.40 (1.08) |
| Any economic work | 0.66 (0.47) | 1.31 (0.62) | -6.37 (2.69) |
| Hazardous work | 0.83 (0.37) | 1.27 (0.55) | -2.93 (2.33) |
| 21+ hours of chores | -0.05 (0.11) | -0.13 (0.23) | -0.34 (0.77) |
| School attendance | -0.11 (0.48) | 0.43 (0.65) | 4.87 (1.59) |
| Any violent discipline | -0.37 (0.31) | 0.13 (0.56) | -3.66 (4.13) |
| Severe physical | 0.33 (0.57) | 0.66 (1.02) | 5.06 (5.48) |
| Psychological | -0.34 (0.34) | 0.06 (0.55) | -3.19 (3.87) |
| Violent acts (number, of 8) | 0.03 (0.03) | 0.04 (0.04) | 0.07 (0.32) |

Labour by age, early dry / early wet / last monsoon drier: 5-11: -1.08 (0.49) /
-0.85 (0.87) / -3.94 (1.62); 12-14: 1.56 (0.71) / 1.40 (1.21) / -0.84 (2.42);
15-17: 0.71 (0.51) / -0.72 (1.01) / -0.09 (2.00). Last monsoon by sex: labour
girls -1.82 (1.38), boys -3.07 (1.76); punishment girls -6.79 (6.42), boys
-5.33 (6.42). Earlier monsoons (one, two and three years before) on labour:
-0.80 (1.51), -0.02 (0.80), 0.36 (1.23).

## Mother's own exposure at ages 0-5

| | Per dry monsoon | Placebo p | Per wet monsoon | Placebo p |
|---|---|---|---|---|
| Child labour | -0.22 (0.29) | 0.75 | 0.24 (0.29) | 0.71 |
| Physical punishment | 0.71 (0.38) | 0.22 | 0.05 (0.47) | 1.00 |

Mothers born 1969 or later, children aged 5-17 (labour, 66,865) and 1-14
(punishment, 90,836). Only 22-23 placebo periods fit, so these p-values are coarse.

## Limits
- Weather is assigned by the child's current district; moves are not observed.
- Children who died, left home or were not in the household are missing.
- SPEI does not capture river floods (see `shocks_first_look.md`).
- Dry monsoons were very common in 2001-2024, so "dry" is close to normal for
  these children.

## Changes from the design
- Mother's exposure also includes the child's own district x wave FE, because
  mother's and child's districts differ in MICS7, and drops mothers born before 1969.
- Labour by age band and the earlier-monsoon check were added after the main results.
