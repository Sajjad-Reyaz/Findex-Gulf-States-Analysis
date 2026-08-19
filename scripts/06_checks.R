# 06_checks.R
# Six checks. Run these before writing anything. Finding one real error here
# is worth more than another chart.

library(dplyr)
library(tidyr)

panel  <- readRDS("output/panel.rds")
shares <- readRDS("output/shares.rds")
dec    <- readRDS("output/decomposition.rds")

cat("=== 1. Negative gaps (should be none) ===\n")
neg <- panel |> filter(gap_pp < 0)
cat("rows:", nrow(neg), "\n")
if (nrow(neg) > 0) print(as.data.frame(neg))

cat("\n=== 2. Income validation (should be near 0.400) ===\n")
inc <- shares |> filter(dimension == "income") |>
  select(iso3, year, w_account, w_digital)
print(as.data.frame(inc))
cat("range:", round(min(inc$w_account), 4), "to", round(max(inc$w_account), 4), "\n")

cat("\n=== 3. National 2021 figures (check against published Findex) ===\n")
print(panel |> filter(subgroup == "all", year == 2021) |>
        select(country, account, digital, gap_pp) |> as.data.frame())

cat("\n=== 4. Values identical across waves (possible carried-forward figure) ===\n")
carried <- panel |>
  group_by(iso3, dimension, subgroup) |>
  filter(n() > 1, n_distinct(account) == 1) |>
  ungroup()
cat("rows:", nrow(carried), "\n")
if (nrow(carried) > 0) print(as.data.frame(carried))

cat("\n=== 5. Rows dropped by the near-zero denominator guard ===\n")
cat("w_account NA:", sum(is.na(shares$w_account)),
    " w_digital NA:", sum(is.na(shares$w_digital)), "\n")
print(shares |> filter(is.na(w_account) | is.na(w_digital)) |>
        select(iso3, year, dimension, denom_account, denom_digital) |>
        as.data.frame())

# This one is the strongest check available and is easy to miss.
# The recovered share w is solved so that it reconciles ACCOUNT OWNERSHIP
# exactly. It is then applied to GAPS. If w is the true population share it
# should reconcile both. Where the reconstructed 2014 national gap does not
# match the gap Findex actually reports, the recovered share is not quite
# right for that row, and the decomposition built on it inherits that error.
cat("\n=== 6. Does the recovered share reproduce the reported national gap? ===\n")
recon <- dec |>
  select(iso3, dimension, reconstructed = check_A, reported = nat_2014) |>
  mutate(error = reconstructed - reported) |>
  arrange(desc(abs(error)))
print(as.data.frame(recon))
cat("\nLargest reconstruction error:",
    round(max(abs(recon$error)), 5),
    "on", recon$iso3[1], recon$dimension[1], "\n")
