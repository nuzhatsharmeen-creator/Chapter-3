# First look: first-born boys, son preference and madrasah (project 3)

Run on 16 Dec 2026 with a Python copy of `do/04_` and `do/05_` (Stata has
not run them yet). Pooled MICS6 + MICS7, household weights, SEs clustered by
PSU in parentheses. Controls: mother's birth year FE, her schooling, rural x
Muslim, wealth quintile, division FE, wave FE. Mothers with twins among
their first two births are dropped.

"Madrasah" means school type = religious, with 0 for children not attending
or in early childhood education. School type is compared at ages 5-12, where
first-born girls have not yet married out.

**Correction (same day).** Children who had never attended school had a
missing value for attendance and madrasah instead of 0, and children in
early childhood education had no madrasah value. Both are fixed in `01_`,
and every number below uses the fixed data. The first-born-boy gap is now
2.3 pp instead of 3.3 pp. The other conclusions hold, except that the
religiosity interaction is now weaker.

## Son-preference measures

MICS asks no question about ideal sex composition, so son preference is
measured three ways at district x wave level (64 districts x 2 waves):

- **Last-birth son share.** The share of last births that are boys among
  women 40-49. Mean 0.554, against a natural rate of 0.512; SD 0.04.
- **Stopping gap.** Among mothers with exactly 2 births, the share who want
  no more children if they have a son, minus the share with two daughters.
  Mean +21.7 pp, SD 10.6 pp.
- **Religiosity.** The district's madrasah share among children attending
  school, leaving out the child's own household.

The first two measures barely agree (correlation 0.11).

## T1. First-born boy x son preference -> madrasah (first-born, 5-12)

| | All families | Muslim families |
|---|---|---|
| Mean | 10.7% | 12.0% |
| **First-born boy** | **+2.3 pp** (0.4) | **+2.5 pp** (0.5) |
| MICS6 only | +2.1 (0.5) | +2.3 (0.5) |
| MICS7 only | +2.5 (0.7) | +2.8 (0.8) |
| x last-birth son share (per SD) | -0.3 (0.5) | -0.5 (0.5) |
| x stopping gap (per SD) | -0.6 (0.5) | -0.7 (0.5) |
| x religiosity (per SD) | +0.8 (0.5) | +0.8 (0.5) |
| Non-Muslim families | +0.6 (0.6) | |
| Muslim minus non-Muslim | **+1.9** (0.7) | |

By division (all families) the gap is largest in Barishal (+6.8 pp) and
smallest in Mymensingh (-2.5 pp).

**Second-born child.** Having a first-born brother changes madrasah
attendance by +0.3 pp (0.6) for second-born boys and by about +1.4 pp for
second-born girls (the difference is not significant). It does not vary
with the son-preference measures.

## T2. Stopping rule (mothers whose first birth was 10+ years ago)

| Effect of a first-born boy | All | Muslim | Mean |
|---|---|---|---|
| Births | **-0.157** (0.010) | **-0.149** (0.011) | 2.88 |
| Had a 2nd birth | -2.0 pp (0.2) | -1.5 pp (0.3) | 92.9% |
| Months from 1st to 2nd birth | **+3.3** (0.3) | **+3.3** (0.3) | 54.9 |
| 2nd birth within 24 months | -1.6 pp (0.3) | -1.8 pp (0.4) | 14.1% |
| Using contraception | +1.1 pp (0.4) | +1.2 pp (0.5) | 65.7% |
| Sterilised | +0.4 pp (0.2) | +0.5 pp (0.2) | 5.5% |

- Two girls first make a third birth **+17.3 pp** more likely among all
  families and +16.4 pp among Muslim families (base 61%).
- The stopping effect is weaker in Muslim families (-0.12 births) than in
  non-Muslim families (-0.20).
- It does not vary with the district son-preference measures.

## T3. Later-born children with an older brother (birth order held fixed)

| Outcome | Girls 5-12 | Girls 13-17 | Boys 5-12 |
|---|---|---|---|
| Attending | +1.1 pp (0.5) | +1.6 (0.9) | -1.3 (0.5) |
| Years of schooling | **+0.05** (0.02) | **+0.14** (0.04) | -0.04 (0.02) |
| Madrasah (0 if not attending) | **+1.5 pp** (0.5) | -0.3 (0.7) | +0.3 (0.5) |
| Madrasah, among those attending | **+1.7 pp** (0.6) | -0.6 (0.9) | +0.8 (0.7) |

- **Muslim families only.** Girls 5-12 with an older brother are **+1.6 pp**
  (0.5) more likely to be in madrasah (mean 10.3%), and +1.8 pp (0.7) among
  those attending. For boys the gap is +0.3 (0.6).
- **By wave** (girls 5-12, all families): +1.0 pp (0.5) in MICS6 and +2.0 pp
  (0.9) in MICS7.
- **Married-out girls.** Among girls 13-17, having an older brother makes
  them 1.6 pp (0.8) less likely to still be at home.
- **Mechanism (descriptive, Muslim families).** Compared with girls 5-12
  with no older brother, girls who have one are +24.7 pp (1.5) more likely
  to be in madrasah when a brother at home attends one, and -1.1 pp (0.5)
  less likely when no brother does. The brother's school is a family
  choice, so this is not causal.

## Causal checks (do/05_)

**C1. Balance: is first-born sex as good as random?**
- Among mothers whose first-born is 5-12 and at home (the T1 sample), the
  first-born male share is 0.510. Neither the mother's schooling, rural
  residence nor her age at first birth predicts it (each p > 0.5).
- Among ALL mothers, the share is 0.514 in MICS6 and 0.517 in MICS7. But it
  is 0.557 for first births in 1985-89 and 0.526 in 1990-94. Mother's age at
  first birth then predicts it weakly (joint F = 4.6).
- This is the usual sign that daughters who died young were left out of
  older women's birth histories. It affects old first births only, not the
  analysis sample.

**C2. Married-out girls.** Share of alive first-borns living at home:

| Age | Girls | Boys |
|---|---|---|
| 5-9 | 96.8% | 97.0% |
| 10-12 | 96.0% | 95.9% |
| 13-14 | 93.8% | 95.8% |
| 15-17 | **74.5%** | 95.2% |

A first-born boy means 0.036 fewer alive children aged 5-17 living away
from home (mean 0.086). Bounds on the first-born boy-girl madrasah gap:

| Ages | Raw gap | Lee bounds | Worst case |
|---|---|---|---|
| 5-12 | +2.0 pp | [+1.9, +2.0] | [-1.5, +5.3] |
| 13-17 | -1.3 pp | [-8.1, -0.2] | [-17.5, +4.4] |
| 5-17 | +0.8 pp | [-4.1, +1.3] | [-7.5, +5.0] |

(Muslim families: 5-12 Lee bounds [+2.2, +2.3].) At ages 5-12 almost no one
is missing, so the gap is robust. At 13-17 it cannot be signed, so keep the
main analysis at 5-12.

**C3. Family size.**
- With sibship-size FE the first-born-boy gap is slightly larger (+2.5 pp
  versus +2.3), so smaller families are not what makes first-born boys go
  to madrasah.
- Twins at the second birth add 0.97 births but change the first-born's
  madrasah attendance by only +0.3 pp (2.8). That is uninformative, with
  only about 190 twin families.
- Madrasah does rise with sibship size: +3 to +5 pp in families of 3-5
  children, compared with 1 child. That is a correlation, not an effect.
