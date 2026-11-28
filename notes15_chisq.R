# Notes 15 Code Template

# Load packages for this set of notes

library(infer) # for simulation-based tests
library(ggplot2) # for box plot
library(dplyr) # for mutate()


# Chi-Squared Tests

# Read in Elon Poll data on if college is "worth it"

college <- data.frame(
  worthit = factor(c(rep("def_yes", 263), rep("prob_yes", 197), 
                     rep("prob_no", 90), rep("def_no", 47),
                     rep("def_yes", 527), rep("prob_yes", 331),
                     rep("prob_no", 88), rep("def_no", 29)),
                   levels = c("def_yes", "prob_yes", "prob_no", "def_no")),
  firstgen = c(rep("yes", 263 + 197 + 90 + 47), 
               rep("no", 527 + 331 + 88 + 29)))

table(college$worthit, college$firstgen)



# Create an appropriate graph

ggplot(college, aes(x = firstgen, fill = worthit)) +
  geom_bar(position = "fill")



# Calculate a chi-squared statistic (two options)

# Using infer

college |>
  specify(worthit ~ firstgen) |>
  calculate(stat = "Chisq")

# Using chisq.test()

chisq.test(college$firstgen, college$worthit)





# Generate a null distribution and visualize with p-value

set.seed(152300)
college_null <- college |>
  specify(formula = worthit ~ firstgen) |>
  hypothesize(null = "independence") |>
  generate(reps = 1000, type = "permute") |>
  calculate(stat = "Chisq")

visualize(college_null) +
  shade_pvalue(obs_stat = 37.8, direction = "right")

college_null |>
  get_pvalue(obs_stat = 37.8, direction = "right")

