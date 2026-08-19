# 05_charts.R
# Three charts. One establishes the headline, one shows the trajectory,
# one carries the argument. More than three is decoration.

library(dplyr)
library(tidyr)
library(ggplot2)
library(scales)

panel <- readRDS("output/panel.rds")
dec   <- readRDS("output/decomposition.rds")

# A clean, explicit theme: white background (plot AND panel, not just one),
# a light grey grid so it doesn't compete with the bars, and enough contrast
# that this doesn't just inherit RStudio's default grey plotting device.
theme_report <- theme_minimal(base_size = 12) +
  theme(
    plot.background   = element_rect(fill = "white", colour = NA),
    panel.background  = element_rect(fill = "white", colour = NA),
    panel.grid.minor  = element_blank(),
    panel.grid.major  = element_line(colour = "grey88", linewidth = 0.3),
    strip.background  = element_rect(fill = "grey95", colour = NA),
    strip.text        = element_text(face = "bold", colour = "grey20"),
    plot.title        = element_text(face = "bold", size = 13),
    plot.subtitle     = element_text(colour = "grey35", size = 10),
    axis.text         = element_text(colour = "grey20")
  )
theme_set(theme_report)

# ---- Chart 1: subgroup gaps in each country's latest available wave ----
latest <- panel |>
  filter(subgroup != "all") |>
  group_by(iso3) |>
  filter(year == max(year)) |>
  ungroup()

p1 <- ggplot(latest,
             aes(x = reorder(subgroup, gap_share), y = gap_share)) +
  geom_col(fill = "#2E5C8A", width = 0.7) +
  coord_flip() +
  facet_wrap(~ iso3, scales = "free_x") +
  scale_y_continuous(labels = percent, expand = expansion(mult = c(0, 0.08))) +
  labs(
    title    = "Share of account holders not making digital payments",
    subtitle = "Latest available wave: 2021 for UAE and Saudi Arabia, 2017 for Bahrain and Kuwait",
    x = NULL, y = NULL
  )
ggsave("output/chart1_gaps_latest.png", p1, width = 9, height = 5, dpi = 150, bg = "white")

# ---- Chart 2: the gap over time, by subgroup ----
# A fixed, high-contrast 11-colour palette instead of ggplot's default hue
# wheel, which produces several near-identical pastel colours side by side.
subgroup_colours <- c(
  "men" = "#2E5C8A", "women" = "#C0504D",
  "poorest 40%" = "#E8A33D", "richest 60%" = "#4C8C4A",
  "prim edu or less" = "#8E44AD", "secondary edu or more" = "#17A2A2",
  "ages 15-24" = "#B5651D", "age 25+" = "#5A6ACF",
  "in laborforce" = "#D6428E", "out of laborforce" = "#6B8E23",
  "urban" = "#333333"
)

p2 <- ggplot(panel |> filter(subgroup != "all"),
             aes(x = year, y = gap_share, colour = subgroup, group = subgroup)) +
  geom_line(linewidth = 0.9) +
  geom_point(size = 2) +
  facet_wrap(~ iso3) +
  scale_colour_manual(values = subgroup_colours) +
  scale_x_continuous(breaks = c(2014, 2017, 2021),
                      limits = c(2013.5, 2021.5)) +
  scale_y_continuous(labels = percent) +
  labs(
    title    = "Usage gap by subgroup, 2014 to 2021",
    subtitle = "Every subgroup converges except adults with primary education or less",
    x = NULL, y = NULL, colour = NULL
  ) +
  theme(legend.position = "bottom") +
  guides(colour = guide_legend(nrow = 3))
ggsave("output/chart2_gaps_over_time.png", p2, width = 10, height = 6.5, dpi = 150, bg = "white")

# ---- Chart 3: the decomposition ----
# Behavioural and compositional are on very different scales (roughly -0.21
# vs -0.02 on most rows). Stacking them puts one as a sliver against the
# other and they visually merge. Dodging puts them as two clearly separate
# bars per dimension instead.
dec_long <- dec |>
  select(iso3, dimension,
         Behavioural = behav_A, Compositional = comp_A) |>
  pivot_longer(c(Behavioural, Compositional),
               names_to = "component", values_to = "value")

p3 <- ggplot(dec_long, aes(x = dimension, y = value, fill = component)) +
  geom_col(position = position_dodge(width = 0.75), width = 0.65) +
  geom_hline(yintercept = 0, colour = "grey50", linewidth = 0.4) +
  coord_flip() +
  facet_wrap(~ iso3) +
  scale_y_continuous(labels = percent) +
  scale_fill_manual(values = c(Behavioural = "#2E5C8A", Compositional = "#C0504D")) +
  labs(
    title    = "What drove the change in the national gap, 2014 to 2021",
    subtitle = "Behaviour and composition shown as separate bars, not stacked, since one is roughly ten times the other",
    x = NULL, y = "Change in gap (percentage points)", fill = NULL
  ) +
  theme(legend.position = "bottom")
ggsave("output/chart3_decomposition.png", p3, width = 9, height = 5, dpi = 150, bg = "white")

cat("Charts written to output/\n")
