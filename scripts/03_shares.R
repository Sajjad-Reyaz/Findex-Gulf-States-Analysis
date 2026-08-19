# 03_shares.R
# Purpose: recover each subgroup's SIZE, which Findex never reports.
#
# The problem: pop_adult is identical on every row of a country-year, so the
# file tells you the total population and nothing about how it splits.
#
# The insight: the national rate is the weighted mean of the two halves of a
# split, because every adult is in exactly one of them:
#     national = w*A + (1-w)*B
# One equation, one unknown, so:
#     w = (national - B) / (A - B)
#
# We solve it twice, once from account ownership and once from digital payments.
# Both estimate the SAME quantity, so disagreement is a diagnostic.

library(dplyr)
library(tidyr)
library(purrr)

panel <- readRDS("output/panel.rds")

# The two halves of each split. Order matters only in that w is the share of
# whichever subgroup is named first.
pairs <- tribble(
  ~dimension,    ~sub1,                ~sub2,
  "gender",      "women",              "men",
  "income",      "poorest 40%",        "richest 60%",
  "education",   "prim edu or less",   "secondary edu or more",
  "laborforce",  "out of laborforce",  "in laborforce",
  "age_cat",     "ages 15-24",         "age 25+"
)

# Long -> keyed lookup, so we can pull any one cell by name.
lookup <- panel |> select(iso3, year, subgroup, account, digital)

get_val <- function(i, y, s, col) {
  v <- lookup |> filter(iso3 == i, year == y, subgroup == s) |> pull({{ col }})
  if (length(v) == 0) NA_real_ else v[1]
}

shares <- panel |>
  distinct(iso3, year) |>
  tidyr::crossing(pairs) |>
  mutate(
    all_account  = pmap_dbl(list(iso3, year), \(i, y) get_val(i, y, "all", account)),
    all_digital  = pmap_dbl(list(iso3, year), \(i, y) get_val(i, y, "all", digital)),
    sub1_account = pmap_dbl(list(iso3, year, sub1), \(i, y, s) get_val(i, y, s, account)),
    sub2_account = pmap_dbl(list(iso3, year, sub2), \(i, y, s) get_val(i, y, s, account)),
    sub1_digital = pmap_dbl(list(iso3, year, sub1), \(i, y, s) get_val(i, y, s, digital)),
    sub2_digital = pmap_dbl(list(iso3, year, sub2), \(i, y, s) get_val(i, y, s, digital))
  ) |>
  mutate(
    denom_account = sub1_account - sub2_account,
    denom_digital = sub1_digital - sub2_digital,
    # Guard: dividing by a near-zero denominator amplifies ordinary survey
    # rounding into a wild answer. The 0.01 cutoff is a convention, not a
    # derived quantity, and should be described that way.
    w_account = if_else(abs(denom_account) < 0.01, NA_real_,
                        (all_account - sub2_account) / denom_account),
    w_digital = if_else(abs(denom_digital) < 0.01, NA_real_,
                        (all_digital - sub2_digital) / denom_digital),
    abs_disagreement = abs(w_account - w_digital),
    rel_disagreement = abs(w_account - w_digital) /
                       ((abs(w_account) + abs(w_digital)) / 2)
  ) |>
  arrange(iso3, year, dimension)

# VALIDATION. The income split is DEFINED as poorest 40 per cent, so w must
# come out near 0.400. This is a known answer to check the method against
# before trusting it on splits where the answer is not known in advance.
cat("Validation: income rows should land near 0.400\n")
print(
  shares |>
    filter(dimension == "income") |>
    select(iso3, year, w_account, w_digital) |>
    as.data.frame()
)

cat("\nLargest disagreements between the two routes:\n")
print(
  shares |>
    arrange(desc(abs_disagreement)) |>
    select(iso3, year, dimension, w_account, w_digital,
           abs_disagreement, rel_disagreement, denom_account, denom_digital) |>
    head(5) |>
    as.data.frame()
)

cat("\nRows dropped by the near-zero denominator guard:",
    sum(is.na(shares$w_account) | is.na(shares$w_digital)), "\n")

saveRDS(shares, "output/shares.rds")
write.csv(shares, "output/shares.csv", row.names = FALSE)
