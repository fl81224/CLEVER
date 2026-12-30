[← Back to CLEVER Home](../README.md)

# 3. Missing Binary Outcomes: Sensitivity Analysis via Placebo-Washout Multiple Imputation




## Regulatory Context: Informative Dropout & ICH E9(R1)

Missing binary endpoints are pervasive in clinical trials (e.g., participant discontinuation prior to Week 28 in chronic weight-management or immunology studies). When non-responders are more likely to drop out—a **missing not at random (MNAR)** mechanism—naive complete-case analysis or standard MAR imputation can **overstate treatment efficacy** and risk false-positive conclusions.

Following the [ICH E9(R1) estimand guideline](https://database.ich.org/sites/default/files/E9-R1_Step4_Guideline_2019_1203.pdf), **placebo-washout multiple imputation** (`clever_mi()`) provides a principled, conservative reference-based approach:

1. Fit a logistic imputation model using **observed control-arm participants only** conditional on baseline covariates.
2. Multiply impute missing binary outcomes ($m$ completed datasets) in **both** the control and active treatment arms from this placebo reference distribution—reflecting loss ("washout") of incremental active-drug benefit after dropout.
3. Apply covariate-adjusted estimation (`CLEVER` or any competing estimator) to each completed dataset and combine point and variance estimates via **Rubin's rules**.

Theoretically, this procedure guarantees conservative attenuation of the estimated risk difference toward zero ($0 \le \text{plim}\,\widehat{\Delta}_{\text{PW-adj}} \le \Delta$) across a broad class of nonparametric MNAR mechanisms while preserving the precision gains of baseline covariate adjustment.

---

## Step 1: Inspect Missingness in `dataset_incomplete`

`dataset_incomplete` contains the same $n = 200$ trial participants as `dataset_complete`, with `33` missing outcomes (`20` of `97` in placebo `[20.6%]` and `13` of `103` in active treatment `[12.6%]`):


``` r
library(CLEVER)

data("dataset_incomplete", package = "CLEVER")

# Missingness summary by treatment arm
with(dataset_incomplete, table(
  Treatment = ifelse(treatment == 1, "Active (1)", "Placebo (0)"),
  Missing   = ifelse(is.na(outcome), "Missing", "Observed")
))
#>              Missing
#> Treatment     Missing Observed
#>   Active (1)       13       90
#>   Placebo (0)      20       77
```

Note that `clever()` intentionally rejects datasets with missing outcomes so missingness is never silently dropped:


``` r
clever(dataset_incomplete, "outcome", "treatment", c("body_weight", "female"))
#> Error in `prepare_data()`:
#> ! Missing outcome in outcome. Use clever_mi() for placebo washout.
```

---

## Step 2: Run Placebo-Washout Multiple Imputation with `clever_mi()`

Use `clever_mi()` with `m = 20` imputations (or `m = 50` for final regulatory reporting) and an explicit `seed` for exact reproducibility:


``` r
fit_pw <- clever_mi(
  data       = dataset_incomplete,
  outcome    = "outcome",
  treatment  = "treatment",
  covariates = c("body_weight", "female"),
  methods    = c("Unadj", "RobinCar", "CLEVER"),
  m          = 20,
  seed       = 123
)

print(fit_pw, digits = 4)
#>     method     p0     p1 estimate std.error conf.low conf.high  p.value
#> 1    Unadj 0.4273 0.5369   0.1096   0.07330 -0.03409    0.2532 0.134945
#> 2 RobinCar 0.4207 0.5372   0.1164   0.04202  0.03409    0.1988 0.005585
#> 3   CLEVER 0.4207 0.5372   0.1164   0.04268  0.03279    0.2001 0.006369
```

---

## Step 3: Compare Complete-Case Analysis vs. Placebo-Washout MI

To conduct a side-by-side sensitivity comparison against a naive complete-case analysis, subset to observed outcomes (`!is.na(outcome)`) before calling `clever()`:


``` r
cc_data <- dataset_incomplete[!is.na(dataset_incomplete$outcome), ]

fit_cc <- clever(
  data       = cc_data,
  outcome    = "outcome",
  treatment  = "treatment",
  covariates = c("body_weight", "female"),
  methods    = c("Unadj", "RobinCar", "CLEVER")
)

comparison <- rbind(
  cbind(analysis = "Complete Case", fit_cc[, c("method", "p0", "p1", "estimate", "std.error", "conf.low", "conf.high", "p.value")]),
  cbind(analysis = "Placebo-Washout MI (m = 20)", fit_pw[, c("method", "p0", "p1", "estimate", "std.error", "conf.low", "conf.high", "p.value")])
)

print(comparison, digits = 4, row.names = FALSE)
#>                     analysis   method     p0     p1 estimate std.error conf.low
#>                Complete Case    Unadj 0.4416 0.5556   0.1140   0.07711 -0.03713
#>                Complete Case RobinCar 0.4287 0.5519   0.1232   0.03721  0.05029
#>                Complete Case   CLEVER 0.4287 0.5519   0.1232   0.03950  0.04580
#>  Placebo-Washout MI (m = 20)    Unadj 0.4273 0.5369   0.1096   0.07330 -0.03409
#>  Placebo-Washout MI (m = 20) RobinCar 0.4207 0.5372   0.1164   0.04202  0.03409
#>  Placebo-Washout MI (m = 20)   CLEVER 0.4207 0.5372   0.1164   0.04268  0.03279
#>  conf.high   p.value
#>     0.2651 0.1393030
#>     0.1962 0.0009284
#>     0.2006 0.0018132
#>     0.2532 0.1349451
#>     0.1988 0.0055845
#>     0.2001 0.0063694
```

### Key Takeaways from the Sensitivity Comparison

- **Conservative treatment-effect attenuation**: Under `Placebo-Washout MI`, missing active-arm participants are imputed using the control-arm covariate-outcome relationship, attenuating the estimated risk difference from `0.1232` (Complete Case `CLEVER`) down to `0.1164` (`Placebo-Washout MI CLEVER`).
- **Substantial precision gain preserved**: Even after accounting for imputation uncertainty via Rubin's rules, `CLEVER` (`std.error = 0.0427`, $p = 0.0064$) achieves a **66.1% variance reduction** relative to unadjusted placebo-washout analysis (`std.error = 0.0733`, $p = 0.1349$).


``` r
old_par <- par(mar = c(4.2, 11.5, 2.2, 1.5))
labels <- paste(comparison$analysis, "-", comparison$method)
y_pos  <- rev(seq_len(nrow(comparison)))
cols   <- ifelse(comparison$method == "CLEVER", "#C44E52",
                 ifelse(comparison$method == "RobinCar", "#2B5C8F", "#6F6F6F"))

plot(
  comparison$estimate, y_pos,
  xlim = c(-0.06, 0.28), ylim = c(0.5, nrow(comparison) + 0.5),
  pch = ifelse(comparison$method == "CLEVER", 18, 16),
  cex = ifelse(comparison$method == "CLEVER", 1.5, 1.2), col = cols,
  yaxt = "n", ylab = "",
  xlab = "Estimated Marginal Risk Difference (95% CI)",
  main = "Complete Case vs. Placebo-Washout Multiple Imputation"
)
abline(v = 0, lty = 2, col = "gray60")
abline(h = 3.5, lty = 1, col = "gray85")
segments(comparison$conf.low, y_pos, comparison$conf.high, y_pos,
         col = cols, lwd = ifelse(comparison$method == "CLEVER", 2.6, 1.8))
axis(2, at = y_pos, labels = labels, las = 1, cex.axis = 0.85,
     font = ifelse(comparison$method == "CLEVER", 2, 1))
```

![plot of chunk unnamed-chunk-6](figures/missing-outcomes-washout-unnamed-chunk-6-1.png)

``` r
par(old_par)
```

---

## Practical Checklist for `clever_mi()`

- **Complete baseline covariates**: Baseline `treatment` and `covariates` must be fully observed; both `0` and `1` outcomes must appear among observed control-arm participants so the control logistic regression is estimable.
- **Choosing `m` and `seed`**: Use `m = 20` for rapid exploration and `m = 50` or `100` with a fixed `seed` in final statistical analysis plans to minimize Monte Carlo imputation error.

---

[← Back to CLEVER Home](../README.md)
