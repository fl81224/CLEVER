# Installation and loading
# Set the working directory to the folder containing install_clever.R
# and CLEVER_0.1.2.tar.gz. For the first installation, uncomment the next
# line and run it once. Leave it commented for subsequent analyses.
# source("install_clever.R")

library(CLEVER)

# Example 1. Complete-data analysis
data("dataset_complete", package = "CLEVER")
print(sum(is.na(dataset_complete$outcome)))  # 0 missing outcomes

fit_complete <- clever(
  data = dataset_complete,
  outcome = "outcome",
  treatment = "treatment",
  covariates = c("body_weight", "female"),
  methods = c("Unadj", "CLEVER")
)
print(fit_complete)

# Example 2. Placebo-washout multiple imputation for the same trial
data("dataset_incomplete", package = "CLEVER")
print(sum(is.na(dataset_incomplete$outcome)))  # 33 missing outcomes

fit_mi <- clever_mi(
  data = dataset_incomplete,
  outcome = "outcome",
  treatment = "treatment",
  covariates = c("body_weight", "female"),
  methods = c("Unadj", "CLEVER"),
  m = 20,
  seed = 123
)
print(fit_mi)
