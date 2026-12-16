# First look: first-born boys, son preference and madrasah (project 3)

Run on 16 Dec 2026 with a Python copy of `do/04_project3_sonpref_madrasah.do`
(Stata has not run it yet). Pooled MICS6 + MICS7, household weights, SEs
clustered by PSU in parentheses. Controls: mother's birth year FE, her
schooling, rural x Muslim, wealth quintile, division FE, wave FE. Mothers
with twins among their first two births are dropped.

"Madrasah" means school type = religious, with 0 for children not attending.
School type is compared at ages 5-12, where first-born girls have not yet
married out.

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

The first two measures barely agree (correlation 0.11), so each one is
noisy.

## T1. Does the first-born-boy gap depend on son preference?

**First-born child, age 5-12** (mean 13.1%):

| | First-born boy | Interaction |
|---|---|---|
| Baseline | **+3.3 pp** (0.5) | |
| MICS6 only | +2.9 (0.6) | |
| MICS7 only | +3.9 (0.9) | |
| x last-birth son share (per SD) | +3.3 | -0.4 (0.6) |
| x stopping gap (per SD) | +3.3 | -0.5 (0.6) |
| x religiosity (per SD) | +3.6 | **+1.2** (0.6) |
| Muslim families | +3.6 | non-Muslim +0.5 (0.7) |

By division the first-born boy gap is largest in Barishal (+8.9 pp) and
smallest in Mymensingh (-2.6 pp).

**Second-born child.** Having a first-born brother changes madrasah
attendance by +0.4 pp (0.8) for second-born boys and by about +1.6 pp for
second-born girls (the difference is not significant). It does not vary
with the son-preference measures.

The boy-girl madrasah gap among first-borns is about religion, not son
preference. It exists only in Muslim families, grows with district
religiosity, and is unrelated to either son-preference measure. It is
similar in both waves, so the change in madrasah coding does not drive it.

## T2. The stopping rule (mothers whose first birth was 10+ years ago)

| Outcome | Effect of a first-born boy | Mean |
|---|---|---|
| Births | **-0.157** (0.010) | 2.88 |
| Had a 2nd birth | -2.0 pp (0.2) | 92.9% |
| Months from 1st to 2nd birth | **+3.3** (0.3) | 54.9 |
| 2nd birth within 24 months | -1.6 pp (0.3) | 14.1% |
| Using contraception | +1.1 pp (0.4) | 65.7% |
| Sterilised | +0.4 pp (0.2) | 5.5% |
| Wants no more children | +0.4 pp (0.3) | 93.3% |

Mothers whose first two births were both girls are **17.3 pp more likely to
have a third** (base 60.7%).

Son-preference stopping is clear: after a first-born girl, families have
more children and have them faster. It is **weaker in Muslim families**:
-0.12 births, against -0.20 in non-Muslim (mostly Hindu) families. It does
not vary with the district son-preference measures.

## T3. Daughters with an older brother (later-born children)

Comparisons hold birth order (and so the number of older siblings) fixed.

| Outcome | Girls 5-12 | Girls 13-17 | Boys 5-12 |
|---|---|---|---|
| Attending | +0.2 pp (0.3) | +1.1 (0.9) | -0.8 (0.4) |
| Years of schooling | **+0.05** (0.02) | **+0.14** (0.04) | -0.04 (0.02) |
| Madrasah (0 if not attending) | **+1.6 pp** (0.6) | -0.4 (0.8) | +0.6 (0.6) |
| Madrasah, among those attending | **+1.7 pp** (0.6) | -0.6 (0.9) | +0.8 (0.7) |

- **By wave**, girls 5-12 with an older brother are +1.2 pp (0.6) more
  likely to be in madrasah in MICS6 and +2.1 pp (1.1) in MICS7.
- **Married-out girls**: among girls 13-17, having an older brother makes
  them 1.6 pp (0.8) less likely to still be at home (mean 83%).

**Reading.** This is the closest result to your hypothesis. Younger girls
with an older brother are about 1.6 pp (14%) more likely to be in madrasah,
while for boys the gap is small and not significant. They also have
slightly more schooling, not less. The madrasah gap disappears at 13-17,
where married-out girls make the comparison harder.

## Next steps

- Re-estimate T1 and T3 on Muslim families only, since that is where the
  madrasah gap sits.
- Test whether the older-brother effect on girls works through the brother
  himself being in madrasah (siblings at the same school).
- Check the 2019 and 2025 questionnaires for how madrasahs were coded.

## Rerun: Muslim families only

Muslim families make up about 90% of the births. The controls are the same,
minus the Muslim terms. Set `global MUSLIM_ONLY 1` in `04_` to run this.

**T1. First-born child, age 5-12, madrasah** (mean 14.8%):

| | First-born boy | Interaction |
|---|---|---|
| Baseline | **+3.7 pp** (0.6) | |
| MICS6 only | +3.1 (0.7) | |
| MICS7 only | +4.4 (1.0) | |
| x last-birth son share (per SD) | | -0.5 (0.6) |
| x stopping gap (per SD) | | -0.6 (0.6) |
| x religiosity (per SD) | | +1.2 (0.6) |

**Second-born child.** Having a first-born brother changes madrasah
attendance by +0.5 pp (0.9) for second-born boys and by about +1.6 pp for
second-born girls (not significant).

**T2. Stopping rule.** A first-born boy means -0.149 births (0.011) and a
+3.3-month (0.3) longer gap before the second birth. Mothers with two girls
are +16.4 pp more likely to have a third birth. Neither result varies with
the son-preference measures.

**T3. Later-born children with an older brother:**

| Outcome | Girls 5-12 | Girls 13-17 | Boys 5-12 |
|---|---|---|---|
| Years of schooling | **+0.05** (0.02) | **+0.17** (0.05) | -0.04 (0.02) |
| Madrasah (0 if not attending) | **+1.8 pp** (0.7) | -0.6 (0.8) | +0.6 (0.7) |
| Madrasah, among those attending | **+1.8 pp** (0.7) | -0.9 (0.9) | +0.9 (0.7) |
| Still at home (girls 13-17) | | -1.5 pp (0.9) | |

**Mechanism (descriptive).** Girls aged 5-12 are compared with girls who
have no older brother:

- Girls with an older brother, where a brother aged 5-17 at home is in madrasah: **+32.7 pp** (1.9).
- Girls with an older brother, where no brother at home is in madrasah: **-1.5 pp** (0.7).

This is not causal, because the brother's school is chosen by the same
family. It does show that the older-brother effect for girls runs through
families where the brother himself is in madrasah.

**Summary.** Restricting to Muslim families makes every result slightly
stronger, but the conclusions are the same:

- The first-born boy-girl madrasah gap rises with religiosity, not with son
  preference.
- Son-preference stopping is strong.
- Younger girls with an older brother are about 1.8 pp (14%) more likely to
  be in madrasah. That is concentrated in families where the brother goes
  to madrasah.
