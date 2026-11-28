# Notes 14 Code

# Load packages for this set of notes

library(infer) # for simulation-based hypothesis tests
library(ggplot2) # for stacked bar graph
library(dplyr) # for mutate()


# Hypothesis test for p1 - p2

# Read in Pew Research data

library(readr)
ACA_survey <- read_delim("https://www.openintro.org/data/tab-delimited/healthcare_law_survey.txt", "\t", 
                         escape_double = FALSE, 
                         trim_ws = TRUE) |>
  mutate(response = ifelse(response == "approve", "approve", "dont"))


# Recreate the graph of the data
# Hint: geom_bar(position) + labs(title, subtitle, x, y)

ggplot(ACA_survey, aes(x = order, fill = response)) +
  geom_bar(position = "fill") +
  labs(title = "Survey of ACA Approval",
       subtitle = "Comparing Question Wording",
       x = "Ending question with",
       y = "Proportion")


# Calculate sample difference in proportions

ACA_obsphatdiff <- ACA_survey |>
  specify(formula = response ~ order, success = "approve") |>
  calculate(stat = "diff in props", order = c("cannot_afford_second", "penalty_second"))
ACA_obsphatdiff


# Generate a null distribution

set.seed(100731)
ACA_null <- ACA_survey |>
  specify(formula = response ~ order, success = "approve") |>
  hypothesize(null = "independence") |>
  generate(reps = 1000, type = "permute") |>
  calculate(stat = "diff in props", order = c("cannot_afford_second", "penalty_second"))



# Visualize with p-value shaded and calculate the p-value

visualize(ACA_null) +
  shade_pvalue(obs_stat = ACA_obsphatdiff$stat, direction = "both")

ACA_null |>
  get_pvalue(obs_stat = ACA_obsphatdiff$stat, direction = "both")



# Hypothesis test for mu1 - mu2

# Read in ESP data

esp <- read.csv("https://raw.githubusercontent.com/vank-stats/STS2300-Fall2026/refs/heads/main/Data/esp.csv")


# Calculate the difference in sample means (Hint: use infer)

esp_stat <- esp |>
  specify(formula = Matches ~ Group) |>
  calculate("diff in means", order = c("believer", "skeptic"))


# Generate a null distribution (template below)
# Shade the p-value on it and calculate the p-value

esp_null <- esp |>
  specify(formula = Matches ~ Group) |>
  hypothesize(null = "independence") |>
  generate(reps = 1000, type = "permute") |>
  calculate(stat = "diff in means", order = c("believer", "skeptic"))

visualize(esp_null) +
  shade_pvalue(obs_stat = esp_stat,
               direction = "right")

esp_null |>
  get_pvalue(obs_stat = esp_stat,
             direction = "right")



# Theory-based test for difference in proportions

table(ACA_survey$order, ACA_survey$response)

prop.test(x = c(365, 249), 
          n = c(365 + 406, 249 + 483), 
          alternative = "two.sided")



# Theory-based test for difference in means

t.test(Matches ~ Group, data = esp, alternative = "greater")
