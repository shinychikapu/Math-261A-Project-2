library(tidyverse)

year <- 2024  # most recent year in the CMS file

# FIPS keeps leading zeros
read_raw <- function(path) {
  if (!file.exists(path)) stop("Missing ", path, " (see README.md)", call. = FALSE)
  read_csv(path, col_types = cols(.default = "c"),
           locale = locale(encoding = "latin1"), show_col_types = FALSE)
}


to_num <- function(x) parse_number(x, na = c("", "NA", "*", "."))

## CMS data
cms <- read_raw("data/cms_geographic_variation.csv") |>
  filter(BENE_GEO_LVL == "County", YEAR == as.character(year), BENE_AGE_LVL == "All") |>
  transmute(
    fips     = str_pad(BENE_GEO_CD, 5, pad = "0"),
    county   = BENE_GEO_DESC,
    spending = to_num(TOT_MDCR_STDZD_PYMT_PC),
    dual     = 100 * to_num(BENE_DUAL_PCT),    # proportion
    ma       = 100 * to_num(MA_PRTCPTN_RATE),  # proportion
    m        = to_num(BENES_OM_CNT)
  ) |>
  # drop "XX-UNKNOWN" rows (county code 000) and us territories
  filter(!str_ends(fips, "000"), as.integer(str_sub(fips, 1, 2)) <= 56)

## HRSA data
#ahrf_main.csv has beds and population
ahrf_main <- read_raw("data/ahrf_main.csv") |>
  transmute(
    fips       = str_pad(fips_st_cnty, 5, pad = "0"),
    ssa        = ssa_benfcry,  # Social Security county code, used for risk
    bed_count  = to_num(hosp_beds_24),
    population = to_num(popn_est_24)
  )
# Non-federal primary care physicians in patient care, excluding residents.
ahrf_pcp <- read_raw("data/ahrf_legacy.csv") |>
  transmute(
    fips      = str_pad(fips_st_cnty, 5, pad = "0"),
    pcp_count = to_num(phys_nf_prim_care_pc_exc_rsdt_24)
  )
# Connecticut beds are listed under its old counties, but population and physicians under its planning regions, so beds is NA there after the merge.
ahrf <- full_join(ahrf_main, ahrf_pcp, by = "fips") |>
  transmute(
    fips,
    pcp  = 1e5 * pcp_count / population,
    beds = 1e3 * bed_count / population
  )

## rural-urban codes
rucc <- read_raw("data/rucc_2023.csv") |>
  filter(Attribute == "RUCC_2023") |>
  transmute(
    fips  = str_pad(FIPS, 5, pad = "0"),
    rural = as.integer(to_num(Value) >= 4)
  )

## ACS 5 year median household income (tidycensus) 
acs_path <- "data/acs_income.csv"
if (!file.exists(acs_path)) {
  tidycensus::get_acs(geography = "county", variables = "B19013_001",
                      year = year, survey = "acs5") |>
    write_csv(acs_path)
}
acs <- read_raw(acs_path) |>
  transmute(fips = str_pad(GEOID, 5, pad = "0"), income = to_num(estimate) / 1e4)

## CMS risk scores 
risk_long <- read_raw("data/cms_risk_scores.csv") |>
  transmute(
    ssa = paste0(str_pad(STATE_ID, 2, pad = "0"), str_pad(COUNTY_ID, 3, pad = "0")),
    across(matches("^(AVG_RISK_SCORE|PERSON_YEARS)_"), to_num)
  ) |>
  pivot_longer(-ssa, names_to = c(".value", "group"),
               names_pattern = "(AVG_RISK_SCORE|PERSON_YEARS)_(.*)")

risk <- risk_long |>
  # Groups too small to report are left out of the average.
  filter(!is.na(AVG_RISK_SCORE), !is.na(PERSON_YEARS)) |>
  summarise(
    risk      = weighted.mean(AVG_RISK_SCORE, PERSON_YEARS),
    risk_agnd = AVG_RISK_SCORE[match("AGND", group)],
    disabled  = 100 * PERSON_YEARS[match("DIS", group)] / sum(PERSON_YEARS),
    .by = ssa
  ) |>
  inner_join(ahrf_main |> filter(!is.na(ssa)) |> select(ssa, fips), by = "ssa") |>
  select(-ssa)

## merge by fips
for (d in list(cms, ahrf, rucc, acs, risk)) stopifnot(!anyDuplicated(d$fips))

counties <- cms |>
  left_join(ahrf, by = "fips") |>
  left_join(rucc, by = "fips") |>
  left_join(acs, by = "fips") |>
  left_join(risk, by = "fips")

cat("CMS counties:", nrow(cms), "\n")
cat("Missing values by variable:\n")
print(colSums(is.na(counties)))
model_vars <- c("spending", "risk", "pcp", "beds", "dual", "income", "ma", "rural", "m")
cat("Counties with every model variable:", sum(complete.cases(counties[model_vars])), "\n")

write_csv(counties, "data/counties.csv")
