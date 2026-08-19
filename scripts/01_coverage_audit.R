# 01_coverage_audit.R
# Purpose: find out which indicators actually exist for which country and year,
# BEFORE designing anything around them. This is what determines the sample.

library(readxl)
library(dplyr)
library(tidyr)

raw <- read_excel("data/GlobalFindexDatabase2025.xlsx", sheet = "Data")

gcc <- c("ARE", "SAU", "QAT", "KWT", "BHR", "OMN")

# The Data sheet contains one stray label row where year is the text "Year".
# Remove it BEFORE converting year to a number, or that conversion turns it to NA
# and, worse, the whole column arrives as text and every later comparison fails.
audit <- raw |>
  filter(codewb %in% gcc, year != "Year") |>
  mutate(year = as.integer(year)) |>
  select(codewb, year, account.t.d, g20.made, merchant.pay) |>
  pivot_longer(
    cols      = c(account.t.d, g20.made, merchant.pay),
    names_to  = "indicator",
    values_to = "value"
  ) |>
  # sum(!is.na(value)) counts how many subgroup rows actually carry a number.
  # TRUE counts as 1, FALSE as 0, so summing TRUE/FALSE gives a count.
  group_by(indicator, codewb, year) |>
  summarise(n_subgroups_with_data = sum(!is.na(value)), .groups = "drop") |>
  pivot_wider(names_from = year, values_from = n_subgroups_with_data) |>
  arrange(indicator, codewb)

print(as.data.frame(audit))

# What you should see:
#  - merchant.pay:  only 2024, only SAU and OMN. ARE not surveyed in 2024 at all.
#  - g20.made:      2014, 2017, 2021 for ARE, SAU, BHR, KWT. Nothing for QAT/OMN.
#  - No payment indicator runs to the latest wave, so the panel must use
#    g20.made and must end in 2021. QAT and OMN are excluded entirely.

write.csv(audit, "output/coverage_audit.csv", row.names = FALSE)
