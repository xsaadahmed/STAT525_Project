# STAT 525 county energy project

**Final research question:** How much additional variation in residential electricity use per person across U.S. counties do median household income and unemployment explain after accounting for climate zone?

The analysis uses the 3,142-county, 19-column [NREL corrected county baseline](https://data.openei.org/submissions/149), joined by five-character FIPS to the committed [2012–2016 ACS income and 2016 BLS unemployment files](data/external/README.md). The response is modeled electricity consumption (MWh/person). The predictors are eight unordered climate categories, median household income per $10,000, and unemployment in percentage points. Both primary models use the same 3,133 complete counties. Eight historical Connecticut counties and Kalawao County, Hawaii lack matched unemployment rates.

## Models and results

Compare climate-zone indicators alone with climate zone plus income and unemployment by nested OLS and the general linear F-test. The economic block adds 6.38 percentage points of R² after climate zone alone. In a secondary comparison with state indicators in both models, the block adds 0.16 points. Supporting checks examine residual behavior, influence, curvature, uncertainty under unequal variance or within-state dependence, and variation in slopes by zone. See the [analytical notes and report outline](reports/final_economic_climate_zone_notes.md) and the [generated tables and figures](outputs/final_economic_climate_zone/).

## Reproduce from the repository root

```sh
Rscript R/validate_cleaned_data.R
Rscript R/04_final_economic_climate_zone.R
Rscript R/validate_final_economic_climate_zone.R
```

The primary workflow uses base R and the committed data. The RDS preserves the unordered climate factor and character FIPS. Original workbook preparation is optional. See the [baseline data guide](data/README.md), [dictionary](docs/data_dictionary.md), [cleaning report](docs/cleaning_report.md), and [team setup](TEAM_SETUP.md).

## Historical degree-day coverage

The historical audit reproduced 3,001 weather matches, 1,937 complete annual weather records and 1,929 complete weather/economic cases out of 3,142 baseline counties. See the [sample accounting](outputs/final_economic_climate_zone/degree_day_sample_accounting.csv), [county comparisons](outputs/final_economic_climate_zone/degree_day_coverage_comparison.csv), [geographic coverage](outputs/final_economic_climate_zone/degree_day_coverage_by_state_abbr.csv), and [economic-only refits](outputs/final_economic_climate_zone/degree_day_economic_sample_sensitivity.csv). To reproduce the audit, supply the original derived CSV or prepare it from the original ICPSR dataset 14 TSV using the [external-data instructions](data/external/README.md). With the CSV available, both analysis and validation scripts include the historical audit.

## Earlier project work

The [proposal](docs/project_proposal.md), progress report, and original [fuel](R/01_energy_consumption.R), [economic and degree-day](R/02_economic_factors.R), and [price](R/03_electricity_prices.R) analyses are retained as historical work. The USDA rural–urban file supports the historical price analysis. The final analysis uses an in-memory join and does not require the shared enriched dataset.
