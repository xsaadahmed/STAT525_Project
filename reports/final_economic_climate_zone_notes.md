# Final analysis notes — Economics and climate zone

**Research question.** How much additional variation in residential electricity use per person across U.S. counties do median household income and unemployment explain after accounting for climate zone?

## Data and the two coverage questions

The unit is a county or county equivalent, with every included county weighted equally. The outcome is NREL's historical **modeled** residential electricity use in MWh/person. Income is 2012–2016 ACS five-year county median household income (B19013, 2016 dollars), scaled in $10,000 increments. Unemployment is the 2016 BLS annual average in percentage points. The inputs are joined by five-character FIPS. The eight NREL climate codes enter as an unordered factor. The corrected workbook calls this field “DOE Building America Climate Zones.” No source reviewed supplied a verified crosswalk from its codes 1–8 to descriptive names. Indicators adjust for average differences among broad climate groups. Temperature and other climate conditions can still differ within a group. [Corrected workbook](https://data.openei.org/submissions/149) · [DOE Building America climate-zone guidance](https://www.energy.gov/cmei/buildings/climate-zones)

### Current categorical-zone sample

All 3,142 baseline counties have a response, income, population and a climate zone. The joint models use 3,133 counties (99.71%). These counties account for 314,969,501 of the 318,558,162 people recorded in the baseline (98.87%). The population figure describes coverage. The regressions weight counties equally.

| Characteristic | Included (3,133) | Excluded (9) |
| --- | ---: | ---: |
| Electricity use, mean / median (MWh/person) | 4.71 / 4.88 | 3.24 / 3.26 |
| County median household income, mean / median | $47,905 / $46,315 | $71,643 / $68,027 |
| County population, mean / median | 100,533 / 25,690 | 398,740 / 185,141 |
| County population, first / third quartile | 10,995 / 66,919 | 151,689 / 860,874 |
| Unemployment rate records available | 3,133 | 0 |

The exclusions have lower modeled use per person, higher county median incomes, and larger populations by both mean and median. They are concentrated geographically: all eight historical Connecticut counties and Kalawao County, Hawaii. All are missing a matched unemployment rate. The supplied BLS file lists Connecticut's nine planning regions instead of the eight historical county identifiers, consistent with BLS's published geography change. Kalawao has no matching record in the supplied file. No boundary crosswalk or imputation was used. Connecticut is absent from the model, so near-complete nationwide county coverage does not imply coverage in every state. See [sample description](../outputs/final_economic_climate_zone/sample_description.csv) and [BLS geography change](https://www.bls.gov/lau/geography-and-data-changes-in-2025.htm).

### Historical degree-day sample

The [committed CSV supplied by Aidan](../data/external/nanda_degree_days_2016.csv) reproduced the progress-report counts. Of 3,142 baseline counties, 141 had no weather match, 1,064 matched but lacked complete annual weather, and eight had complete weather but lacked matched economic data. The original joint sample retained 1,929 counties (61.4%). All 29 Alaska and five Hawaii counties had no match because the NaNDA source covers the contiguous United States and Washington, D.C. All eight historical Connecticut counties had complete weather and were excluded from the joint sample because they lacked matched unemployment rates. The annual CSV does not show how many daily observations are missing for each county. [Sample accounting](../outputs/final_economic_climate_zone/degree_day_sample_accounting.csv) · [ICPSR dataset 14](https://www.icpsr.umich.edu/sites/nanda/view/studies/38858/datasets/14)

The original FIPS join counted Oglala Lakota County, South Dakota (`46102`), as unmatched. The NaNDA file has complete annual totals under the county's former code, `46113` (Shannon County). Both economic predictors are available for `46102`, so mapping this code alone would increase the joint sample to 1,930. The audit retains the original join to reproduce the 1,929-county progress-report sample. [Census Bureau geography changes](https://www.census.gov/programs-surveys/acs/technical-documentation/table-and-geography-changes/2015/geography-changes.html)

| County characteristic | Original joint sample (1,929) | Excluded (1,213) |
| --- | ---: | ---: |
| Median modeled electricity use (MWh/person) | 4.57 | 5.26 |
| Median of county median household incomes | $47,396 | $43,923 |
| Median unemployment rate | 4.8% | 5.3% |
| Median county population | 34,813 | 18,542 |

The excluded-group unemployment median uses the 1,204 available rates. Joint coverage ranged from 27% in Kentucky and 31% in Georgia to 100% in Oregon, Utah and Wyoming. It was 82% in climate zone 6 and 0% in zone 8 (nine baseline counties). The geographic and descriptive differences limit generalization of the earlier degree-day results. They do not establish what the degree-day slopes would have been in the excluded counties. The categorical-zone analysis covers more counties and gives up continuous heating and cooling information. [Descriptive comparisons](../outputs/final_economic_climate_zone/degree_day_coverage_comparison.csv) · [State coverage](../outputs/final_economic_climate_zone/degree_day_coverage_by_state_abbr.csv) · [Zone coverage](../outputs/final_economic_climate_zone/degree_day_coverage_by_climate_zone.csv)

As a descriptive sensitivity check, the same income-and-unemployment regression was fitted separately on two non-overlapping samples:

| Economics-only model | Original joint sample (1,929) | Excluded with complete economics (1,204) |
| --- | ---: | ---: |
| Income slope (MWh/person per $10,000) | −0.292 | −0.320 |
| Unemployment slope (MWh/person per percentage point) | −0.080 | −0.123 |
| In-sample R² | 7.3% | 11.8% |

Both slopes are negative in both groups. The unemployment slope is more negative among the excluded counties. These are descriptive comparisons without a formal test of differences between groups. The combined 3,133-county fit is also available and includes both groups. The progress report's 16.6-point gain measured what degree days added after economics in the historical sample. The final 6.38-point gain measures what economics adds after climate zone in the revised sample. The predictor block, conditioning variables, and counties differ. [Economic-only refits](../outputs/final_economic_climate_zone/degree_day_economic_sample_sensitivity.csv)

## Exploration and initial models

[Distributions](../outputs/final_economic_climate_zone/distributions.png) and [marginal relationships](../outputs/final_economic_climate_zone/exploration.png) use the common sample. Income is right-skewed and high unemployment rates are sparse. Climate-zone groups differ in typical electricity use and size. Zones 1 and 8 have just seven and nine counties, so their estimates can be imprecise. The one-predictor income slope is −0.263 MWh/person per $10,000 (R² = 0.0766). The one-predictor unemployment slope is +0.010 MWh/person per percentage point (R² = 0.00025, classical p = 0.377). The adjusted unemployment slope is negative. The raw comparison mixes counties with different climate zones and incomes, whereas the adjusted slope compares at the same zone and income under the model. Income and unemployment are negatively correlated (r = −0.438). Their full-model VIFs of 1.30 and 1.37 suggest modest variance inflation.

## Primary nested OLS comparison

The reduced model uses climate indicators alone. The full model retains those indicators and adds income and unemployment with a common slope for each. The models are nested because setting both economic slopes to zero yields the reduced model. On the identical sample, test **H₀: both economic slopes are zero** against **Hₐ: at least one differs from zero**, conditional on the zone indicators.

| Model | Counties | Model df | Residual df | RSS | R² | Adjusted R² | Residual SE (MWh/person) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Climate zone | 3,133 | 7 | 3,125 | 3,566.65 | 0.1984 | 0.1966 | 1.068 |
| Climate zone + income + unemployment | 3,133 | 9 | 3,123 | 3,282.72 | 0.2622 | 0.2601 | 1.025 |

The nested general linear test gives **F(2, 3123) = 135.06**, nominal p < 0.001. The reference F distribution assumes independent, constant-variance normal errors under the classical model. Both economic variables together add **6.38 percentage points of total observed variation explained** after climate zone alone. Their partial R² is **7.96% of the variation the climate-only model left unexplained**, using the reduced-model residual sum of squares as denominator. Both are in-sample descriptions. About 74% of the observed variation remains unexplained.

| Predictor increment | Adjusted difference (MWh/person) | OLS SE | t | 95% OLS CI | Nominal p |
| --- | ---: | ---: | ---: | ---: | ---: |
| $10,000 higher median household income | −0.254 | 0.0167 | −15.24 | [−0.287, −0.221] | <0.001 |
| 1 percentage point higher unemployment | −0.136 | 0.0114 | −11.88 | [−0.158, −0.113] | <0.001 |

Each comparison holds the other economic predictor and climate zone fixed. These are associations between county-level quantities. Treat the p-values and classical intervals as qualified by the diagnostics. See [fit table](../outputs/final_economic_climate_zone/model_fit.csv), [nested test](../outputs/final_economic_climate_zone/economic_block.csv) and [coefficient table](../outputs/final_economic_climate_zone/economic_slopes.csv).

## Diagnostics and state sensitivity

The [diagnostic panel](../outputs/final_economic_climate_zone/diagnostics.png) shows mild structure in residuals versus fitted values, unequal spread (residual SD from 0.77 to 1.22 MWh/person across fitted quartiles) and departures from the Q–Q line in the tails. Leverage and Cook's distance examine unusual predictor combinations and effects on the fit. Cook's 4/n screening threshold flags 165 observations. Monroe County, Florida has the largest distance (0.094). In a refit without it and a separate refit without the two smallest zones, both slopes remain within 0.001 MWh/person of the primary slopes. The primary fits retain all complete cases. The [partial-residual plots](../outputs/final_economic_climate_zone/partial_residuals.png) show limited curvature once predictors and zone are accounted for. Adding unemployment squared yields only about **0.10 percentage points** of additional R². Its classical p-value of 0.042 is sensitive to model assumptions. The additive fit is a parsimonious pooled description, with the quadratic available as a check. Nearby counties may share omitted conditions. The plots alone do not establish the size or range of geographic dependence.

| Adjustment in both models | Reduced R² | With economics | Additional R² (percentage points) |
| --- | ---: | ---: | ---: |
| Climate zone | 19.84% | 26.22% | 6.38 |
| Climate zone and state indicators | 66.89% | 67.05% | 0.16 |

On the same counties, using state indicators in both nested models reduces the slope magnitudes to −0.051 and −0.013 in the same units. Income and unemployment added 6.4 percentage points of explained variation after climate zone and 0.2 points when state was also included. Much of the economics block's explanatory contribution overlaps with variation captured by state differences. Conditioning on state changes the comparison. Infrastructure, prices, policy, housing, finer climate differences and estimate construction are possible contributors.

### Supporting checks

- HC3 yields 95% intervals of [−0.290, −0.218] for income and [−0.162, −0.109] for unemployment in the climate-adjusted model. It allows unequal variance under independent observations. State-clustered CR1 allows errors to covary within 50 clusters (49 states plus Washington, D.C.) and assumes independence across clusters. Its intervals are [−0.410, −0.098] and [−0.245, −0.027] with climate zone alone, and [−0.108, +0.005] and [−0.039, +0.014] with state indicators. Both checks change uncertainty for a given model. The individual intervals do not test the economic block jointly. The secondary classical state-adjusted joint F-test has nominal p = 0.00064.
- The interaction model adds 14 terms, raising in-sample R² to 29.71% (classical F(14, 3109) = 11.00, nominal p < 0.001). Signs vary: income in zone 2 (+0.060, n = 242) and unemployment in zone 4 (+0.024, n = 832) are positive point estimates. The pooled negative slopes need not hold in every zone. Keep zone-specific results exploratory given added complexity, small categories and uncertainty.

## What the modeled response measures

Ma et al. describe how residential estimates use 2012–2016 ACS tract margins and PUMA microdata to estimate household counts by tenure, vintage, housing size, heating fuel, household size and income. Table 1 (report p. 4) lists income inputs B25118 and HINCP. The methodology groups households by income relative to area median income and uses expenditure estimates by household type and regional energy information in building residential consumption estimates (section 2.1, pp. 3–5). The regression's county ACS B19013 median is a distinct but related variable. The income association may partly reflect construction of the modeled outcome. Its direction and magnitude from this mechanism are unknown. The report explicitly describes a Building America climate-zone input for **commercial** energy intensity (section 2.2.1, pp. 6–8). Those pages do not establish direct use of the workbook's climate code or degree days as inputs to residential estimates.

The methodology also describes EIA-based calibration, including utility geography and a state-average electricity rate where no electric utility is assigned (section 3.1, pp. 15–16). It distinguishes state- and local-calibrated estimates in its results (section 4.1, pp. 18–19). The workbook documentation reviewed did not establish which calibration variant the response column represents. Geographic construction could contribute to the state indicators' explanatory power. The regression does not quantify a construction effect or distinguish it from actual state differences. The results describe historical modeled county consumption and cannot establish household behavior or causal economic effects. [Ma et al., NREL/TP-7A40-72748 (2019), §2.1 onward](https://docs.nlr.gov/docs/fy19osti/72748.pdf#page=12)

## Presentation and individual report outline

1. **Question and motivation.** Ask how much income and unemployment add jointly after broad climate adjustment.
2. **Data and sample.** Define the outcome, units and FIPS join. Summarize who was excluded from the historical joint sample separately from the nine current exclusions.
3. **Exploration.** Use the three-panel marginal-relationships figure, with emphasis on the nearly flat raw unemployment slope. Use the distributions as supporting material.
4. **Nested models.** Put both formulas on one slide or in one short section and explain climate indicators.
5. **General linear test and explanatory power.** Use the two-row fit table and give both R² denominators. Highlight 6.38 percentage points.
6. **Coefficients and diagnostics.** Give the slopes and increments. Use the residuals-versus-fitted and Q–Q panels for the OLS caveats. Put detailed influence and curvature results in supporting material.
7. **State sensitivity.** Put 6.38 and 0.16 percentage points side by side, and explain the changed conditioning set. Keep HC3, CR1 and interaction details in supporting material.
8. **Generalizability and conclusion.** Mention the modeled response, the historical sample differences and limits to generalization, the current geographic exclusions and the limits of observational county data. Leave the original fuel and price analyses out of the final narrative.

For the written report, use the required three main sections. Put items 1–2 in the Introduction, 3–7 in Methods and Results, and 8 in the Conclusion.

The course materials schedule group presentations on December 10 and 15 with 15 minutes including questions, and the individual report is due December 23. The individual report has a 12-page limit excluding references and appendices. Follow the separate guidelines for the title and all group members' names on the first page, numbered pages, figure and table captions, code submission and the 5 MB file limit. Use the course documents for exact submission requirements.

## AI assistance and decisions for the student

AI assisted with the branch's analysis code, validation and analytical notes, and with this revision's source investigation, sample summaries, exploratory figures, adjusted curvature check, validation changes and recommendations for reporting. AI ran the scripts and inspected figures. These notes are preparation material. The student should write the final report and record which AI suggestions were used, revised or declined and the statistical reason, in accordance with the syllabus. The items below are pending student judgment.

| Decision to review | Evidence and tradeoff |
| --- | --- |
| Keep additive economic slopes central? | They make the joint question clear. The interaction fit captures variation by zone but introduces 14 terms and uneven group sizes. The simple quadratic adds little fit after adjustment. |
| How prominent should the state comparison be? | It changes the gain from 6.38 to 0.16 points. Keeping it adjacent clarifies interpretation. Making it primary would change what the group is asking. |
| How should uncertainty appear? | Classical F and OLS intervals show course methods. Residual behavior and possible dependence limit their calibration. Clustered intervals illustrate sensitivity, conditional on how clusters were defined. |
| What can be said about the outcome and coverage? | The methodology supports a possible income-construction link. The verified historical sample differed in geography and observed characteristics. Review how to describe the limits of coverage and the income-construction caveat. |

## Reproduce

From the repository root, run `Rscript R/validate_cleaned_data.R`, `Rscript R/04_final_economic_climate_zone.R`, then `Rscript R/validate_final_economic_climate_zone.R`. The primary workflow uses base R. The final validator reconstructs key calculations using the committed CSV inputs and a separate model implementation. It checks numerical reproducibility, rather than the merits of the model specification or source authenticity.

The baseline validator, primary script and final-analysis validator passed under R 4.5.2 on Windows. R emitted startup locale warnings for `C.UTF-8`. The historical sample guard rejected an existing two-county synthetic fixture with the expected count mismatch. The historical audit subsequently ran on Aidan's committed derived CSV. The validator independently reproduced county membership, coverage, descriptive comparisons and the three economic-only fits. The original daily-temperature TSV was not rerun. The four generated PNGs were inspected.
