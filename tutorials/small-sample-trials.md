[← Back to CLEVER Home](../README.md)

# 2. Small-Sample Early-Phase Trials: Benchmarking Robust Variance Estimators




## Why Small-Sample Calibration Matters in Early-Phase Trials

Phase Ib and Phase IIa randomized proof-of-concept trials frequently enroll only **$n = 40$ to $80$ participants**. In this regime:

- Conventional asymptotic variance estimators for G-computation (such as the model-based delta method `"Delta"` or uncalibrated influence-function variance `"RobinCar"`) ignore **in-sample residual shrinkage** and **finite-sample chance covariate imbalance**, often underestimating standard errors and inflating Type I error rates.
- Conversely, uncentered HC3 sandwich hybrids (`"LIU"`) can over-inflate variance in small samples and sacrifice statistical power.

`CLEVER` bridges this gap by applying a sample-leverage calibration factor $(1 - \widehat{\ell}_i)^{-\delta/2}$ ($\delta = 1.5$) directly inside the empirical i.i.d. representation of the G-computation estimator, and makes it effortless to benchmark all **8 competing methods** on the same trial dataset via `methods = "all"`.

---

## Step 1: Construct an Early-Phase Trial ($n = 50$)

We draw a balanced $n = 50$ early-phase trial subset (`25` placebo, `25` active treatment) from `dataset_complete`:


``` r
library(CLEVER)

data("dataset_complete", package = "CLEVER")

set.seed(2)
idx_ctrl <- sample(which(dataset_complete$treatment == 0), 25)
idx_trt  <- sample(which(dataset_complete$treatment == 1), 25)
early_phase_trial <- dataset_complete[c(idx_ctrl, idx_trt), ]

nrow(early_phase_trial)
#> [1] 50
table(Treatment = early_phase_trial$treatment, Outcome = early_phase_trial$outcome)
#>          Outcome
#> Treatment  0  1
#>         0 11 14
#>         1 10 15
```

---

## Step 2: Compare All Implemented Methods Side by Side

Set `methods = "all"` (with `seed` and bootstrap replicates `B = 500` for reproducible stratified bootstrap inference):


``` r
fit_small <- clever(
  data       = early_phase_trial,
  outcome    = "outcome",
  treatment  = "treatment",
  covariates = c("body_weight", "female"),
  methods    = "all",
  B          = 500,
  seed       = 2026
)

print(fit_small, digits = 4)
#>     method     p0     p1 estimate std.error conf.low conf.high p.value
#> 1    Unadj 0.5600 0.6000   0.0400   0.13948 -0.23339    0.3134  0.7743
#> 2    Delta 0.5157 0.6359   0.1202   0.07600 -0.02873    0.2692  0.1137
#> 3      LIU 0.5157 0.6359   0.1202   0.10603 -0.08758    0.3280  0.2568
#> 4   Boot_N 0.5157 0.6359   0.1202   0.08521 -0.04678    0.2872  0.1582
#> 5   Boot_P 0.5157 0.6359   0.1202   0.08521 -0.05829    0.2752  0.1680
#> 6       OW 0.5530 0.6034   0.0504   0.08987 -0.12574    0.2265  0.5749
#> 7 RobinCar 0.5157 0.6359   0.1202   0.08267 -0.04180    0.2823  0.1458
#> 8     TMLE 0.5150 0.6408   0.1259   0.09045 -0.05142    0.3032  0.1641
#> 9   CLEVER 0.5157 0.6359   0.1202   0.10048 -0.07671    0.3172  0.2315
```

### What to Look For Across Methods

1. **Identical G-computation point estimates, distinct finite-sample SEs**:
   `"Delta"`, `"LIU"`, `"Boot_N"`, `"Boot_P"`, `"RobinCar"`, and `"CLEVER"` all share the exact same logistic G-computation risk difference (`estimate`), allowing a pure apples-to-apples comparison of uncertainty quantification.
2. **Small-sample SE ordering**:
   - Model-based `"Delta"` and asymptotic `"RobinCar"` typically yield smaller standard errors in $n = 50$ samples because in-sample logistic residuals are shrunk toward zero.
   - `"CLEVER"` inflates high-leverage residuals via $(1 - \widehat{\ell}_i)^{-0.75}$ and retains the empirical information matrix to account for finite-sample covariate imbalance—producing better-calibrated confidence intervals while remaining sharper than `"LIU"` and far more precise than `"Unadj"`.

---

## Step 3: Forest Plot Across Competing Estimators


``` r
old_par <- par(mar = c(4.2, 7.2, 2.4, 1.5))
k <- nrow(fit_small)
y_pos <- rev(seq_len(k))
is_clever <- fit_small$method == "CLEVER"
cols <- ifelse(is_clever, "#C44E52", ifelse(fit_small$method == "Unadj", "#6F6F6F", "#2B5C8F"))

xr <- range(c(fit_small$conf.low, fit_small$conf.high, 0))
pad <- 0.05 * diff(xr)

plot(
  fit_small$estimate, y_pos,
  xlim = c(xr[1] - pad, xr[2] + pad), ylim = c(0.5, k + 0.5),
  pch = ifelse(is_clever, 18, 16), cex = ifelse(is_clever, 1.6, 1.2), col = cols,
  yaxt = "n", ylab = "",
  xlab = "Estimated Marginal Risk Difference (95% CI)",
  main = "Method Comparison in an Early-Phase Trial (n = 50)"
)
abline(v = 0, lty = 2, col = "gray65")
abline(v = fit_small$estimate[is_clever], lty = 3, col = "#C44E52")
segments(fit_small$conf.low, y_pos, fit_small$conf.high, y_pos,
         col = cols, lwd = ifelse(is_clever, 2.8, 1.8))
axis(2, at = y_pos, labels = fit_small$method, las = 1,
     font = ifelse(is_clever, 2, 1))
```

![plot of chunk unnamed-chunk-4](figures/small-sample-trials-unnamed-chunk-4-1.png)

``` r
par(old_par)
```

---

## Practical Recommendation for Trial SAPs

- **Pre-specified primary / supportive analysis**: Use `methods = "CLEVER"` for deterministic, fast, model-robust inference without Monte Carlo resampling variability.
- **Sensitivity check**: Run `methods = c("Unadj", "RobinCar", "Boot", "CLEVER")` in design simulations or exploratory analyses to verify how sensitive small-sample confidence limits are to finite-sample leverage calibration.

---

[← Back to CLEVER Home](../README.md)
