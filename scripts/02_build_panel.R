# 02_build_panel.R
# Purpose: turn the raw file into a clean panel, one row per
# country-year-subgroup, and compute the two gap measures.

library(readxl)
library(dplyr)

raw <- read_excel("data/GlobalFindexDatabase2025.xlsx", sheet = "Data")

panel <- raw |>
  # Order matters: drop the label row while year is still text, THEN convert.
  filter(year != "Year",
         codewb %in% c("ARE", "SAU", "BHR", "KWT")) |>
  mutate(year = as.integer(year)) |>
  filter(year %in% c(2014, 2017, 2021)) |>
  select(
    country   = countrynewwb,
    iso3      = codewb,
    year,
    dimension = group,
    subgroup  = group2,
    account   = account.t.d,   # broad account measure (incl. mobile money)
    digital   = g20.made       # any digital payment made FROM an account
  ) |>
  mutate(across(c(account, digital), as.numeric)) |>
  # Dropping rows missing either indicator is a real choice, not housekeeping:
  # it is what removes BHR and KWT from 2021, since g20.made is absent there.
  filter(!is.na(account), !is.na(digital)) |>
  mutate(
    # Points of the WHOLE adult population. Answers: how big is this segment?
    gap_pp    = account - digital,
    # Share of ACCOUNT HOLDERS who are inactive. Answers: given an account,
    # how likely is non-use? Use this one when comparing subgroups, because it
    # holds ownership constant.
    gap_share = 1 - (digital / account)
  ) |>
  arrange(iso3, year, dimension, subgroup)

# Expect 11 subgroup rows per country-year, and no 2021 row for BHR or KWT.
print(panel |> count(iso3, year))

cat("\nSaudi Arabia, gap in points of all adults, by subgroup and year:\n")
print(
  panel |>
    filter(iso3 == "SAU") |>
    select(subgroup, year, gap_pp) |>
    tidyr::pivot_wider(names_from = year, values_from = gap_pp) |>
    as.data.frame()
)

saveRDS(panel, "output/panel.rds")
write.csv(panel, "output/panel.csv", row.names = FALSE)
