# Notes 15 Code Template

# Load packages for this set of notes

library(infer) # for simulation-based tests
library(ggplot2) # for box plot
library(dplyr) # for mutate()


# ANOVA Tests

# Read in tennis data and graph it

tennis <- read.csv("https://raw.githubusercontent.com/vank-stats/STS2300-Fall2026/refs/heads/main/Data/atp_matches_2023_analysis.csv") |>
  mutate(ace_rate = total_aces / total_ServiceGames)

ggplot(tennis, aes(x = surface, y = ace_rate, fill = surface)) +
  geom_boxplot(outliers = FALSE, alpha = 0.5) +
  geom_jitter(height = 0, width = 0.3, size = 1, alpha = 0.3) +
  theme_classic()






# Calculate an ANOVA F statistic (two options)

# Using infer

tennis |>
  specify(ace_rate ~ surface) |>
  calculate(stat = "F")

# Using chisq.test()

aov(ace_rate ~ surface, data = tennis) |>
  summary()





# Generate a null distribution and visualize with p-value

set.seed(152300)
tennis_null <- tennis |>
  specify(formula = ace_rate ~ surface) |>
  hypothesize(null = "independence") |>
  generate(reps = 1000, type = "permute") |>
  calculate(stat = "F")

visualize(tennis_null) +
  shade_pvalue(obs_stat = 237, direction = "right")

tennis_null |>
  get_pvalue(obs_stat = 237, direction = "right")
