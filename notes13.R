# Notes 13 Code

# Load packages for this set of notes

library(infer) # for simulation-based hypothesis tests
library(dplyr) # for mutate()
library(ggplot2) # to visualize data


# Hypothesis test for p


# Load in tree cover data and create variable

tree_sample <- read.csv("https://raw.githubusercontent.com/vank-stats/STS2300-Fall2026/refs/heads/main/Data/treecover_sample.csv") |>
  mutate(increase = ifelse(Change_5years > 0, "yes", "no"))


# Calculate sample proportion with increased tree cover

cover_phat <- tree_sample |>
  specify(increase ~ NULL, success = "yes") |>
  calculate(stat = "prop")


# Create a null distribution (template below)

set.seed(31928)

cover_null <- tree_sample |>
  specify(formula = increase ~ NULL, success = "yes") |>
  hypothesize(null = "point", p = 0.5) |>
  generate(reps = 1000, type = "draw") |>
  calculate(stat = "prop")

visualize(cover_null) +
  shade_pvalue(obs_stat = cover_phat, direction = "right")



# Calculate a p-value

cover_pval <- cover_null |>
  get_pvalue(obs_stat = cover_phat, direction = "right")
cover_pval



# Hypothesis test for mu


# Read in body temperature data

bodytemps <- data.frame(temperature = c(97.39, 97.45, 97.96, 97.35, 96.74,
                                        99.66, 98.21, 99.02, 96.78, 97.70, 
                                        96.90, 97.29, 97.99, 97.73, 98.18, 
                                        97.78, 97.17, 97.34, 97.56, 98.13, 
                                        97.77, 97.07, 97.13, 96.74, 99.10, 
                                        96.76, 96.19, 97.84, 96.80, 98.09))


# Calculate x-bar and generate a graph of the data

temp_xbar <- bodytemps |>
  specify(temperature ~ NULL) |>
  calculate(stat = "mean")

ggplot(bodytemps, aes(x = temperature)) +
  geom_histogram(binwidth = 1, boundary = 98.5, color = "white") +
  geom_vline(xintercept = 98.6, color = "lightblue", linewidth = 2)



# Create a null distribution (template below)

set.seed(4719)

temp_null <- bodytemps |>
  specify(formula = temperature ~ NULL) |>
  hypothesize(null = "point", mu = 98.6) |>
  generate(reps = 1000, type = "bootstrap") |>
  calculate(stat = "mean")

visualize(temp_null) +
  shade_pvalue(obs_stat = temp_xbar, direction = "both")


# Calculate the p-value

temp_pval <- temp_null |>
  get_pvalue(obs_stat = temp_xbar, direction = "both")



# Theory-based hypothesis test code

# Test for p

table(tree_sample$increase) # to find values for x and n

prop.test(x = 64, n = 100, p = 0.5, alternative = "greater")


# Test for mu

t.test(bodytemps$temperature, mu = 98.6, alternative = "two.sided")
