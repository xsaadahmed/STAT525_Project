# Final report analysis: economic predictors after climate zone

**Research question.** How much additional variation in residential electricity
use per person across U.S. counties do median household income and unemployment
explain after accounting for climate zone?

## Methods draft

The unit of analysis was the county or county equivalent. The response was
modeled residential electricity consumption in MWh per person from the NREL
City and County Energy Profiles Corrected baseline. Median household income
came from the 2012–2016 ACS five-year B19013 estimates in 2016 dollars.
Unemployment came from the BLS 2016 annual county averages and was measured
in percentage points. County identifiers linked both sources to the NREL
baseline. Climate zone was modeled as an unordered factor with eight levels.
The source does not verify descriptive labels for these codes.

Both models used the same 3,133 counties with complete data, weighted equally.
Nine counties lacked an unemployment match: eight historical Connecticut
counties and Kalawao County, Hawaii. All baseline counties had income and a
climate zone. No outliers were removed from the main models. The reduced model
included climate zone alone. The full model added income in increments of
$10,000 and unemployment in percentage points, with common economic slopes
across zones as a modeling simplification. The increase in R² measures the improvement in in-sample fit
for the economic variables as a block.

## Results draft

| Model | Counties | R² | Adjusted R² | Residual SE (MWh/person) |
| --- | ---: | ---: | ---: | ---: |
| Climate zone | 3,133 | 0.1984 | 0.1966 | 1.068 |
| Climate zone + income + unemployment | 3,133 | 0.2622 | 0.2601 | 1.025 |

After adjusting for climate zone alone, adding income and unemployment raised
R² from 19.84% to 26.22%, a gain of 6.38 percentage points. With state indicators
in both models, the gain was 0.16 percentage points on the same counties.
The economic block explained 7.96% of the variation remaining after zone alone
(partial R² = 0.0796).
The classical nested test gave F(2, 3123) = 135.06, p < 0.001 under the usual
linear model assumptions. Nearly three quarters of the variation remained
unexplained by the full model.

| Difference in predictor | Adjusted difference (MWh/person) | 95% OLS CI | 95% HC3 CI |
| --- | ---: | ---: | ---: |
| $10,000 higher median income | −0.254 | [−0.287, −0.221] | [−0.290, −0.218] |
| 1 percentage point higher unemployment | −0.136 | [−0.158, −0.113] | [−0.162, −0.109] |

The income comparison holds unemployment and climate zone fixed. The unemployment
comparison holds income and zone fixed. The marginal unemployment trend is nearly
flat in the exploratory scatterplot, while the adjusted slope is negative.
Income and unemployment were moderately negatively correlated (r = −0.438),
and their full-model VIFs were 1.30 and 1.37. The joint contribution is the
primary answer. The slopes describe separate conditional associations.

## Follow-up analyses

Two follow-up comparisons used the same 3,133 counties as the primary models.
The first added state indicators to both models to account for differences in
average electricity use between states. The second allowed the economic slopes
to differ by climate zone, retaining both main terms. This uses 14 extra
interaction coefficients. A separate inference check used CR1 standard errors
clustered by state with a t reference on 49 degrees of freedom, allowing
correlated errors within 50 clusters covering 49 states and Washington, D.C.
All eight Connecticut counties in the baseline were excluded because their
unemployment rates were unavailable for the historical county identifiers.
The calculation assumes independence across clusters.

| Adjustment in both models | Reduced R² | R² after adding economics | Gain in R² |
| --- | ---: | ---: | ---: |
| Climate zone | 19.84% | 26.22% | 6.38 percentage points |
| Climate zone and state | 66.89% | 67.05% | 0.16 percentage points |

The economic variables added 6.38 percentage points after climate zone alone.
Most of the gain disappeared after also accounting for differences in state
averages. The income and unemployment slopes fell in magnitude from −0.254
and −0.136 to −0.051 and −0.013, respectively, in the same units. This suggests
that state-level differences account for much of the original association.
State indicators may capture energy policies, fuel use, prices, finer climate
differences, or features of the NREL estimates. The comparison cannot determine
which factors account for the change.

| Adjustment | Income, 95% state-cluster CI | Unemployment, 95% state-cluster CI |
| --- | ---: | ---: |
| Climate zone | [−0.410, −0.098] | [−0.245, −0.027] |
| Climate zone and state | [−0.108, +0.005] | [−0.039, +0.014] |

Clustering changes uncertainty while holding the fitted model fixed. Adding
state indicators changes the model and the slopes. In the model adjusted for climate zone alone, clustered intervals are
substantially wider than HC3 intervals. With state indicators, both clustered
intervals include zero, so the individual slopes are difficult to distinguish
from zero under that model and variance estimate. The classical joint test in
the model with state indicators gives F(2, 3074) = 7.37, p = 0.00064, under
independent, constant-variance errors.

Allowing both economic slopes to differ by climate zone raised in-sample R²
from 26.22% to 29.71% (classical F(14, 3109) = 11.00, p < 0.001).
This indicates better in-sample fit under a more flexible specification.
The classical test relies on independent, constant-variance errors.
Zone-specific estimates are exploratory, especially for zones with 7 and 9
counties. The income slope was positive in zone 2 (+0.060 MWh/person per
$10,000, n = 242), and the unemployment slope was positive in zone 4
(+0.024 MWh/person per percentage point, n = 832). These are point estimates.
The positive estimates highlight differences in direction across zones and
limit the interpretation of the pooled negative slopes as summaries across
all zones.

## Diagnostics and interpretation

Residual spread varied across fitted values, and the Q–Q plot departed from the
reference line in the tails. Residual SD ranged from 0.77 to 1.22 MWh/person across
fitted-value quartiles. The HC3 intervals allow unequal variance under independent
observations. The state-cluster check above measures sensitivity to dependence
within states. Dependence across states remains possible. The main claim is the observed increase in explained variation.

Monroe County, Florida had the largest Cook's distance (0.094). Removing it
changed the economic slopes by less than 0.001 MWh/person at their stated
increments. Zone codes 1 and 8 contain only 7 and 9 counties, respectively.
Omitting both small categories as a separate sensitivity check left the slopes
close to the main estimates (−0.253 and −0.136). Full models retain these counties.
The pooled slopes simplify the primary comparison. The figures suggest that
potential curvature warrants discussion, particularly for unemployment, with
sparse data at the highest rates.

The outcome is modeled historical electricity use, and this observational
county analysis supports associations. Housing, fuel availability, and
within-zone climate differences are possible omitted factors. Broad climate
categories provide wider coverage at the cost of temperature detail.
Associations among counties cannot establish effects for individual households.

## Follow-up on the degree-day sample

The progress report recorded 3,001 matched weather records, 1,937 counties
with complete weather, and 1,929 in its joint climate/economic models.
That implies 141 counties without a weather match, 1,064 matched counties
without complete weather, and 8 weather-complete counties lacking an economic
predictor. About 39% of baseline counties were outside the original joint
sample. Those counts come from the submitted report.

The main analysis uses the baseline categorical zones to preserve geographic
coverage. This changes the climate measure from the earlier degree-day analysis.
The actual included/excluded county comparison requires the original
NaNDA-derived county CSV or the original TSV used by the group. Neither is
committed on main or the original analysis branch. To complete it, place the
county summary at data/external/nanda_degree_days_2016.csv, or place the
original TSV at data/external/downloads/nanda_climate_data.tsv and run
Rscript R/prepare_nanda_climate.R first. The new script then verifies the old
sample sizes and exports coverage by state and zone, comparisons of population,
electricity use, income and unemployment, and an economics-only refit across
the two samples. The empirical direction and size of selection differences
remain open until this runs on the historical data.

## Reproduction

From the repository root run Rscript R/04_final_economic_climate_zone.R.
It uses base R and writes CSVs and two PNG figures to
outputs/final_economic_climate_zone. The exploratory figure shows marginal
patterns on the common analysis sample. The diagnostics figure describes the
full model. Source details are in docs/data_dictionary.md and
data/external/README.md. The companion validation script reproduces selected calculations from the same
committed inputs using a separate CSV join and QR regressions. It checks numerical
agreement. It does not adjudicate model choice or verify source authenticity.
Cite the NREL, Census ACS, and BLS sources and tailor
the AI assistance disclosure to cover analysis code, verification and drafting.
