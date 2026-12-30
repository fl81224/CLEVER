[← Back to CLEVER Home](../README.md)

# 1. Complete Binary Outcomes: Covariate-Adjusted Risk Differences




## Clinical Trial Scenario

In two-arm randomized clinical trials with binary endpoints (such as clinical response or achieving $\ge 7\%$ weight loss at Week 28), the primary estimand is often the **unconditional (marginal) risk difference** between active treatment ($Z = 1$) and control ($Z = 0$):

$$\Delta = \Pr\{Y(1) = 1\} - \Pr\{Y(0) = 1\}.$$

While an unadjusted difference in sample proportions is unbiased under randomization, adjusting for prognostic baseline covariates (e.g., baseline body weight and sex) via **logistic G-computation** can substantially improve precision and statistical power—provided variance estimation remains valid even when the working logistic regression model is misspecified ([FDA, 2023](https://www.fda.gov/regulatory-information/search-fda-guidance-documents/adjusting-covariates-randomized-clinical-trials-drugs-and-biological-products)).

This 5-minute tutorial shows how to obtain covariate-adjusted marginal event probabilities, risk differences, calibrated standard errors, confidence intervals, and $p$-values using `clever()`.

---

## Step 1: Inspect the Trial Dataset

We load `CLEVER` and inspect the built-in simulated trial `dataset_complete` ($n = 200$ participants randomized 1:1 to placebo `0` or active treatment `1`):


``` r
library(CLEVER)

data("dataset_complete", package = "CLEVER")
head(dataset_complete)
#>   id treatment body_weight female outcome
#> 1  1         1   113.06486      1       1
#> 2  2         1    68.34093      1       0
#> 3  3         0   112.39147      0       1
#> 4  4         0    79.60935      1       0
#> 5  5         1   117.82467      0       1
#> 6  6         1    80.47493      1       0

# Arm sizes and unadjusted event rates
table(Treatment = dataset_complete$treatment, Outcome = dataset_complete$outcome)
#>          Outcome
#> Treatment  0  1
#>         0 55 42
#>         1 48 55
```

Check that treatment, outcome, and baseline covariates have no missing values (if outcomes are missing, see [Tutorial 3: Missing Binary Outcomes & Placebo-Washout Sensitivity Analysis](missing-outcomes-washout.md)):


``` r
colSums(is.na(dataset_complete))
#>          id   treatment body_weight      female     outcome 
#>           0           0           0           0           0
```

---

## Step 2: Estimate the Marginal Risk Difference with `clever()`

Call `clever()` with the outcome column, treatment indicator (`0` = control, `1` = active), and baseline covariate names. Comparing `"Unadj"` and `"CLEVER"` side by side immediately quantifies the precision gain from baseline adjustment:


``` r
fit_primary <- clever(
  data       = dataset_complete,
  outcome    = "outcome",
  treatment  = "treatment",
  covariates = c("body_weight", "female"),
  methods    = c("Unadj", "CLEVER"),
  conf.level = 0.95
)

print(fit_primary, digits = 4)
#>   method     p0     p1 estimate std.error conf.low conf.high  p.value
#> 1  Unadj 0.4330 0.5340   0.1010   0.07033 -0.03686    0.2388 0.151039
#> 2 CLEVER 0.4263 0.5341   0.1078   0.03467  0.03980    0.1757 0.001884
```

### Interpreting the Output

- **`p0` and `p1`**: Marginal event probabilities in the control (`0.4263`) and active (`0.5341`) arms standardized across all trial participants' baseline covariates.
- **`estimate`**: Marginal risk difference `p1 - p0` (`0.1078`, i.e., a **10.8 percentage-point** increase in response probability).
- **`std.error` and Efficiency Gain**: Adjusting for `body_weight` and `female` cuts the standard error from `0.0703` (`Unadj`) down to `0.0347` (`CLEVER`)—a **75.7% variance reduction**!


``` r
var_reduction <- 1 - (fit_primary$std.error[2]^2) / (fit_primary$std.error[1]^2)
sprintf("Variance reduction from covariate adjustment: %.1f%%", 100 * var_reduction)
#> [1] "Variance reduction from covariate adjustment: 75.7%"
```

---

## Step 3: Customizing Confidence Levels

For Phase II screening trials using two-sided 90% confidence intervals (corresponding to one-sided $\alpha = 0.05$), pass `conf.level = 0.90`:


``` r
fit_90 <- clever(
  data       = dataset_complete,
  outcome    = "outcome",
  treatment  = "treatment",
  covariates = c("body_weight", "female"),
  methods    = c("Unadj", "CLEVER"),
  conf.level = 0.90
)

print(fit_90, digits = 4)
#>   method     p0     p1 estimate std.error conf.low conf.high  p.value
#> 1  Unadj 0.4330 0.5340   0.1010   0.07033 -0.01470    0.2167 0.151039
#> 2 CLEVER 0.4263 0.5341   0.1078   0.03467  0.05073    0.1648 0.001884
```

---

## Step 4: Visualizing Unadjusted vs. CLEVER Confidence Intervals

The returned `data.frame` can be piped directly into trial tables or forest plots:


``` r
old_par <- par(mar = c(4.2, 6.5, 2.2, 1.5))
y_pos <- c(2, 1)
cols  <- c("#6F6F6F", "#C44E52")

plot(
  fit_primary$estimate, y_pos,
  xlim = c(-0.08, 0.28), ylim = c(0.5, 2.5),
  pch = c(16, 18), cex = 1.5, col = cols,
  yaxt = "n", ylab = "",
  xlab = "Marginal Risk Difference (95% CI)",
  main = "Precision Gain from Covariate Adjustment (n = 200)"
)
abline(v = 0, lty = 2, col = "gray60")
segments(fit_primary$conf.low, y_pos, fit_primary$conf.high, y_pos, col = cols, lwd = 2.6)
arrows(fit_primary$conf.low, y_pos, fit_primary$conf.high, y_pos,
       code = 3, angle = 90, length = 0.06, col = cols, lwd = 2.2)
axis(2, at = y_pos, labels = c("Unadjusted", "CLEVER"), las = 1, font = 2)
```

![plot of chunk unnamed-chunk-7](figures/complete-outcomes-unnamed-chunk-7-1.png)

``` r
par(old_par)
```

---

[← Back to CLEVER Home](../README.md)
