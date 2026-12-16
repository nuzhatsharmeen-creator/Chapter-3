# First look at both projects (pooled MICS6 + MICS7)

Run on 16 Dec 2026 with a Python copy of the do-files' logic. Updated the
same day after fixing two coding errors: children who never attended
school had a missing attendance value instead of 0, and children in early
childhood education had a missing madrasah value (Stata has not
run these yet, so expect small differences). Weighted, SEs in parentheses.
Project 1 clusters by mother's birth year x rural; project 2 clusters by PSU.
Controls follow the do-files.

## Project 1: mother's stipend exposure and children

**Sample.** 51,560 women born 1971-1988 (MICS6 29,920; MICS7 21,640).

| Mother's years of schooling | Rural | Urban |
|---|---|---|
| C1 born 1983-88 (5 yrs stipend) | 5.65 | 7.12 |
| C2 born 1980-82 (2 yrs) | 4.42 | 6.56 |
| C3 born 1971-79 (none) | 3.37 | 5.66 |

**First stage and mothers' own outcomes** (C1 x Rural, C2 x Rural):

| Outcome | C1 x Rural | C2 x Rural |
|---|---|---|
| Years of schooling | **0.73** (0.10) | 0.00 (0.08) |
| ... MICS6 only | **1.00** (0.11) | 0.01 (0.13) |
| ... MICS7 only | **0.47** (0.16) | -0.04 (0.12) |
| ... rural origin instead of current | **0.63** (0.18) | 0.11 (0.16) |
| Age at first union | 0.03 (0.11) | -0.22 (0.10) |
| Children ever born | **-0.16** (0.03) | -0.07 (0.03) |

The cohort 1 effect (0.7 to 1.0 years) is close to the paper's 0.7 to 1.5.
Cohort 2 shows nothing, so the instrument is in practice cohort 1 x rural.
The effect is smaller in MICS7, where the comparison cohort is only born
1976-79.

**Children aged 6-17 living with their mother** (63,900 children;
first-stage F = 39.7):

| Child outcome | Reduced form C1 x Rural | 2SLS per year of mother's schooling | OLS |
|---|---|---|---|
| Years of schooling | **0.15** (0.04) | **0.15** (0.03) | 0.10 (0.003) |
| Grades behind for age | **-0.11** (0.04) | **-0.11** (0.03) | |
| Attending school | 0.008 (0.006) | 0.008 (0.007) | |
| In madrasah (0 if not attending) | 0.004 (0.006) | 0.013 (0.006) | |

Each extra year of mother's schooling raises her children's schooling by
about 0.15 years, a little above the OLS association.

## Project 2: first-born son and madrasah

**Sample.** 96,970 mothers; first-born male share 51.5%. Mothers with twins
among their first two births are dropped.

**Design checks.**
- A first-born boy means 0.11 fewer births (0.007). Son-biased stopping is
  strong, so the set of later-born children depends on first-born sex.
- Among first-borns aged 13-17, boys are 13 pp more likely than girls to
  still live at home (0.006). At ages 5-12 there is no gap (0.002). Older
  first-born girls have often married and left, so restrict to ages 5-12 or
  model this.

**Share of 5-17 year-olds in madrasah** (0 if not attending), raw:

| Child | First-born girl | First-born boy |
|---|---|---|
| First-born | 9.1% | 9.9% |
| Second-born boy | 9.4% | 9.3% |
| Second-born girl | 8.3% | 9.5% |
| 3rd+ boy | 10.2% | 11.0% |
| 3rd+ girl | 9.1% | 10.2% |

**Regressions.**
- **First-born child.** Boys are 1.2 pp (0.3) more likely to be in madrasah
  (mean 9.5%); among those attending, 2.7 pp more. Among Muslim families it
  is 3.3 pp in urban areas and about 0.5 pp in rural areas. First-born boys
  are also 6.7 pp less likely to attend school at all. Among first-borns this compares
  boys with girls, so it is a gender gap, not yet a spillover.
- **Second-born child.** Having a first-born brother changes madrasah
  attendance by 0.0 pp (0.5) for second-born boys and by about +0.9 pp for
  second-born girls (the difference is not significant). The results for
  all later-born children are similar.
- **IV, sibling on first-born's madrasah.** The instrument is useless here:
  first-born sex barely moves the first-born's madrasah status in the
  sample where both children are observed (F = 0.0). Siblings' madrasah
  attendance is strongly correlated (OLS 0.32), but that is family
  background, not a causal spillover.

**So far.** Boys are somewhat more likely to be in madrasah. There is no
clear sign that a first-born son pulls later children into madrasah. The
only hint is for later-born girls: about +1 pp, not significant. Possible
next steps: restrict to ages 5-12, split by Muslim, rural and region, and
check the change in madrasah coding between the two waves.
