# The stipend against men in the DHS: design

Written and committed on 29 Dec 2026 **before estimating anything**. Only sample sizes, area
codes and the share still in school had been looked at. Written for 2004; the same code and tests are
to be applied to 2007 and 2011 when those files arrive.

## Starting point
Hahn et al. (EDCC), Table 10, panel A: **rural only**, women against men, DHS 2004, 2007 and 2011 pooled:
Cohort 1 x Female = 1.49 years (0.14). They do not show urban women against urban men.
Only metropolitan areas were excluded from the stipend.

## Data
DHS 2004 household member file, men and women born 1971-88 (survey year minus age), survey weights.
C1 = 1983-88, C2 = 1980-82, base = 1971-79. Current residence.
**Areas.** DHS 2004 records metropolitan areas (`hv026` = SMA). Groups: rural (11,285 adults), metropolitan
(787, in 17 survey clusters), other urban = small cities and towns (5,466, mostly eligible).

## Tests
1. Replicate: C1 x Female, rural only, birth-year and division FE.
2. The same within metropolitan areas and within other urban areas.
3. **Main:** C1 x Female x Rural, rural against metropolitan only, with rural x birth-year, female x birth-year
   and division x female FE. A stipend effect on girls predicts a positive number.

**Two main outcomes** for test 3, Holm over the two:
- years of schooling, as in Hahn et al.;
- **completed grade 6 or more**, because the youngest are 16 and 25-37% of the 1987-88 births are still in
  school in 2004, men more often than women. Years of schooling is therefore cut short, more for men, which
  can make girls' gain look larger than it is. Grade 6 is nearly always settled by 16.

SEs by survey cluster; also by birth year x female for the replication, close to the original.

## Expected power
Weak: 787 metropolitan adults. 2004 alone is unlikely to settle the question.

## Shown as description
C1 x Rural for women and for men, against metropolitan and against all urban; girl-boy gaps by five-year
birth group from 1955, to see whether the gap was already closing; without those still in school; metropolitan
areas in the four city districts only.

## Added before estimation, when the 2007 file arrived
DHS 2007 also codes metropolitan areas (`hv026` = 0). The **main tests pool 2004 and 2007** with all fixed
effects by round; each round is also shown alone. Births 1983-88 are 19-24 in 2007, so fewer are
still in school. Sara and Priyanka's (2023, footnote 8) placebo on men is tried on 2007 with their design:
C1, C2 x Rural, all urban as comparison, wealth x rural, cohort and division FE, clustered by birth
year x rural; outcomes grade 10 and grade 14. Religion is not in the household member file.

## Added when the 2011 file arrived: 2011 not yet estimated, 2004 and 2007 already seen
2011 has no metropolitan code but lists city corporations (`hv022`). Metropolitan = Dhaka, Chittagong,
Khulna and Rajshahi. Barisal and Sylhet, which became city corporations later, count as other urban;
including them is shown as a check. **The main tests now pool 2004, 2007 and 2011.** Because the 2004-07
results were known, 2011 alone is the only fresh test and is reported separately.
Checks of whether the girl-boy gap was already moving differently: pseudo-cohort (births 1976-79 against
1971-75) and births 1960-79 with a linear trend.
