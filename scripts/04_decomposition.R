# 04_decomposition.R
# Purpose: split the change in the national gap, 2014 to 2021, into the part
# driven by subgroups changing behaviour and the part driven by the population
# composition shifting.
#
# Method: build counterfactuals. Freeze one thing, let the other move.
#   behavioural   = [2014 shares, 2021 rates] - actual 2014
#   compositional = [2021 shares, 2014 rates] - actual 2014
#   interaction   = total - behavioural - compositional
#
# The whole thing is then run TWICE, once under each share estimate from
# script 03, and the swing between the two answers is reported. That is a
# real sensitivity check and it replaces guessing which share to trust.

library(dplyr)
library(tidyr)
library(purrr)

panel  <- readRDS("output/panel.rds")
shares <- readRDS("output/shares.rds")

decompose <- function(w0, A0, B0, w1, A1, B1) {
  actual_0 <- w0 * A0 + (1 - w0) * B0
  actual_1 <- w1 * A1 + (1 - w1) * B1
  behav    <- (w0 * A1 + (1 - w0) * B1) - actual_0   # 2014 shares, 2021 rates
  comp     <- (w1 * A0 + (1 - w1) * B0) - actual_0   # 2021 shares, 2014 rates
  total    <- actual_1 - actual_0
  tibble(
    actual_0      = actual_0,
    actual_1      = actual_1,
    total         = total,
    behavioural   = behav,
    compositional = comp,
    interaction   = total - behav - comp
  )
}

gap_of <- function(i, y, s) {
  v <- panel |> filter(iso3 == i, year == y, subgroup == s) |> pull(gap_pp)
  if (length(v) == 0) NA_real_ else v[1]
}
w_of <- function(i, y, d, col) {
  v <- shares |> filter(iso3 == i, year == y, dimension == d) |> pull({{ col }})
  if (length(v) == 0) NA_real_ else v[1]
}

# Only ARE and SAU: BHR and KWT have no 2021 wave to decompose against.
grid <- shares |>
  filter(iso3 %in% c("ARE", "SAU"), year == 2014) |>
  select(iso3, dimension, sub1, sub2)

dec <- grid |>
  mutate(
    wA0 = pmap_dbl(list(iso3, dimension), \(i, d) w_of(i, 2014, d, w_account)),
    wA1 = pmap_dbl(list(iso3, dimension), \(i, d) w_of(i, 2021, d, w_account)),
    wD0 = pmap_dbl(list(iso3, dimension), \(i, d) w_of(i, 2014, d, w_digital)),
    wD1 = pmap_dbl(list(iso3, dimension), \(i, d) w_of(i, 2021, d, w_digital)),
    A0  = pmap_dbl(list(iso3, sub1), \(i, s) gap_of(i, 2014, s)),
    B0  = pmap_dbl(list(iso3, sub2), \(i, s) gap_of(i, 2014, s)),
    A1  = pmap_dbl(list(iso3, sub1), \(i, s) gap_of(i, 2021, s)),
    B1  = pmap_dbl(list(iso3, sub2), \(i, s) gap_of(i, 2021, s)),
    nat_2014 = pmap_dbl(list(iso3), \(i) gap_of(i, 2014, "all")),
    nat_2021 = pmap_dbl(list(iso3), \(i) gap_of(i, 2021, "all"))
  ) |>
  mutate(
    acct = pmap(list(wA0, A0, B0, wA1, A1, B1), decompose),
    digi = pmap(list(wD0, A0, B0, wD1, A1, B1), decompose)
  ) |>
  mutate(
    total_A   = map_dbl(acct, "total"),
    behav_A   = map_dbl(acct, "behavioural"),
    comp_A    = map_dbl(acct, "compositional"),
    inter_A   = map_dbl(acct, "interaction"),
    check_A   = map_dbl(acct, "actual_0"),      # should equal nat_2014
    behav_D   = map_dbl(digi, "behavioural"),
    comp_D    = map_dbl(digi, "compositional"),
    comp_pct_A = comp_A / total_A,
    comp_pct_D = comp_D / total_A,
    comp_swing = abs(comp_A - comp_D),
    behav_swing = abs(behav_A - behav_D)
  ) |>
  select(-acct, -digi)

# CHECK: the recomputed 2014 national gap must match the one Findex reports.
# If it does not, something upstream is wrong and nothing below can be trusted.
cat("Check: recomputed 2014 national gap vs Findex reported\n")
print(dec |> select(iso3, dimension, check_A, nat_2014) |>
        mutate(diff = check_A - nat_2014) |> as.data.frame())

cat("\nDecomposition (account-based shares):\n")
print(dec |> select(iso3, dimension, total_A, behavioural = behav_A,
                    compositional = comp_A, interaction = inter_A,
                    comp_pct_A) |> as.data.frame())

cat("\nSensitivity: how far does the answer move under the other share estimate?\n")
print(dec |> select(iso3, dimension, comp_A, comp_D, comp_swing, behav_swing) |>
        arrange(desc(comp_swing)) |> as.data.frame())

saveRDS(dec, "output/decomposition.rds")
write.csv(dec, "output/decomposition.csv", row.names = FALSE)
