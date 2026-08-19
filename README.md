# The account-usage gap in Gulf states

**Question.** Among Gulf adults who hold a financial account, how many are not
making digital payments, and does that gap close evenly across the population?

**Data.** World Bank Global Findex Database 2025, country-level file.
Saudi Arabia, UAE, Bahrain, Kuwait; waves 2014, 2017, 2021. Bahrain and Kuwait
have no 2021 wave for the payment indicator used here. Qatar and Oman are
excluded for lack of coverage.

**Indicator note.** The panel uses `g20.made` (any digital payment made from
an account: card, mobile, or internet, including bill payments), not
`merchant.pay` (in-store or online purchase specifically). `merchant.pay`
exists only in the 2024 wave, and only for Saudi Arabia and Oman. The UAE was
surveyed in 2024 on other indicators (`account.t.d` is present that year) but
not on `merchant.pay`. Because `g20.made` is broader than merchant purchasing,
the gap reported here is a lower bound on cash dependence at the till, not a
direct measurement of it.

## Findings

- Saudi Arabia's national gap fell from 23.9 points (2014) to 2.6 (2021), and
  nearly every subgroup converged to within 2 to 3 points of each other by
  2021. The exception is adults with primary education or less, still at 16.5
  points, the only subgroup that did not converge.
- The UAE shows the same pattern in reverse on that subgroup: 14.4 points in
  2014, rising to 19.4 by 2021, while every other subgroup improved.
- Income and gender stopped predicting the gap in both countries by 2021.
  Education did not.

## Reproducing

Requires R with `readxl`, `dplyr`, `tidyr`, `purrr`, `ggplot2`, `scales`, and
`png` (for viewing charts inside R; see `view_chart.R`). Place the Findex
workbook at `data/GlobalFindexDatabase2025.xlsx`, then from the project root:

```
Rscript scripts/01_coverage_audit.R
Rscript scripts/02_build_panel.R
Rscript scripts/03_shares.R
Rscript scripts/04_decomposition.R
Rscript scripts/05_charts.R
Rscript scripts/06_checks.R
```

## Method

Two gap measures are computed: in percentage points of all adults
(`gap_pp`), and as a share of account holders (`gap_share`). The second is
used when comparing subgroups, because it holds account ownership constant;
two groups can show the same `gap_pp` while meaning very different things if
their ownership rates differ.

Findex reports each subgroup's rate but never its size. Subgroup population
shares are recovered by solving the weighted-average identity
`national = w*A + (1-w)*B`, once using account ownership and once using
digital payments, giving two independent estimates of the same quantity. A
guard withholds the estimate where the two subgroups' rates are within 1
point of each other, since dividing by a near-zero denominator amplifies
ordinary survey rounding into an unstable answer (3 of 50 rows are withheld
this way).

The change in the national gap between 2014 and 2021 is decomposed into a
behavioural component (2014 shares, 2021 rates) and a compositional component
(2021 shares, 2014 rates), with the residual reported as an interaction term.
The decomposition is run under both share estimates and the swing between
them is reported directly, rather than judging in advance which estimate to
trust.

## Validation (`06_checks.R`)

This script is the pipeline's own check on itself, not a deliverable in the
way the charts or memo are, and it is included so the checking is visible
rather than asserted.

- **Income check.** The income split is defined as poorest 40 per cent, so
  the recovered share must land near 0.400. It returns 0.395 to 0.430 across
  all ten country-years, which is the basis for trusting the method at all.
- **Reconstruction check.** The account-derived share is solved to reconcile
  account ownership by construction. Applying it to gaps instead tests
  whether it also reconciles the *reported* national gap, an outcome it was
  never fit to. Eight of ten rows reconstruct to floating-point precision.
  Two do not: Saudi Arabia's education split is off by 0.61 percentage points
  (reconstructed 23.28 against a reported 23.89), and the UAE's by 0.30. Both
  are the rows where the two share-estimation routes disagree most, and the
  reconstruction error is the same disagreement expressed in the units of the
  finding.
- Other checks: no negative gaps found (0 of 480 rows); no subgroup value
  identical across waves, which would suggest a carried-forward figure (0
  found); which rows the denominator guard withheld, listed with their
  denominators.

## Limitations

No sample sizes or standard errors are published in this file, so no
confidence intervals are possible and no difference can be called
statistically significant. Recovered population shares are estimates from
rounded published aggregates, not official statistics, and are accurate to
within roughly 0.6 percentage points of the reported gap on the two rows
where the two estimation routes disagree most (see Validation above).
Demand-side data cannot separate unwillingness to pay digitally from a lack
of merchant acceptance. Education is a proxy; the dataset records no
nationality or migration status, and the hypothesis that the low-education
gap concentrates among migrant workers is untested here.
