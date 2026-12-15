# Math 261A Project 2

**Author:** Gia Thy Le

## Research Question

Holding beneficiary health and socioeconomic factors constant, how does expected standardized Medicare spending per beneficiary differ between counties with more versus fewer primary care physicians and hospital beds?

## Project Structure

- `code/build_data.R`: Merges the raw files into `data/counties.csv`
- `paper/paper.qmd`: Quarto source file for the paper
- `paper/paper.pdf`: Rendered PDF report
- `paper/references.bib`: Bibliography file
- `data/`: Local data files, excluded from GitHub using `.gitignore`
- `Math261A-Project-2.Rproj`: RStudio project file

## Data

The unit is a U.S. county, 2024. Download these files and save them under the names shown:

| Save as                             | Source                                                                                                                                                                                                                                                                                                                    | Used for                                                                    |
| ----------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------- |
| `data/cms_geographic_variation.csv` | [CMS Medicare Geographic Variation, 2014-2024 CSV](https://data.cms.gov/summary-statistics-on-use-and-payments/medicare-geographic-comparisons/medicare-geographic-variation-by-national-state-county)                                                                                                                    | Spending, dual-eligible percent, Medicare Advantage rate, beneficiary count |
| `data/ahrf_main.csv`                | [HRSA AHRF county data, CY2024 CSV](https://data.hrsa.gov/data/download?data=AHRF): `Main County Files/ahrfcy2024.csv` in the zip                                                                                                                                                                                         | Hospital beds, population, county code crosswalk                            |
| `data/ahrf_legacy.csv`              | Same zip: `AMA Legacy Supplement/ahrfcy2024_legacy.csv`                                                                                                                                                                                                                                                                   | Primary care physicians                                                     |
| `data/cms_risk_scores.csv`          | [CMS County-level Aggregate Expenditure and Risk Score Data on Assignable Beneficiaries](https://data.cms.gov/medicare-shared-savings-program/county-level-aggregate-expenditure-and-risk-score-data-on-assignable-beneficiaries), 2024: `FFS_Data_for_SSP_CRB_PUF_2024_01_01_Cal_Year_Assignable_2025_2026_Starters.csv` | Risk score, percent disabled                                                |
| `data/rucc_2023.csv`                | [USDA 2023 Rural-Urban Continuum Codes, CSV](https://www.ers.usda.gov/data-products/rural-urban-continuum-codes)                                                                                                                                                                                                          | Rural indicator                                                             |
| `data/acs_income.csv`               | Created by `code/build_data.R` through `tidycensus`                                                                                                                                                                                                                                                                       | Median household income                                                     |

## External Resource

I used LLM as an external resource to help clean the data, and explain CMS data, make kabble tables, debug R/Quarto code, improve the organization and wording of the paper and check the reference. I selected the research question, conducted the analysis, verified the results, and made the final decisions about the code and report.
