# CLEVER <a href="https://fl81224.github.io/CLEVER/"><img src="man/figures/logo.png" align="right" height="142" alt="CLEVER website" /></a>

**Covariate Adjustment for Binary Outcomes in Randomized Clinical Trials**

<!-- badges: start -->
[![R-CMD-check](https://github.com/fl81224/CLEVER/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/fl81224/CLEVER/actions/workflows/R-CMD-check.yaml)
[![Website](https://github.com/fl81224/CLEVER/actions/workflows/pkgdown.yaml/badge.svg)](https://fl81224.github.io/CLEVER/)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)
<!-- badges: end -->

**CLEVER** (**C**alibrated **LE**verage-based **V**ariance **E**stimato**R**) is an R package for covariate-adjusted estimation and inference of marginal risk differences with binary endpoints in two-arm randomized clinical trials, aligned with the [2023 FDA Guidance on Adjusting for Covariates](https://www.fda.gov/regulatory-information/search-fda-guidance-documents/adjusting-covariates-randomized-clinical-trials-drugs-and-biological-products) and the [ICH E9(R1) Estimand Addendum](https://database.ich.org/sites/default/files/E9-R1_Step4_Guideline_2019_1203.pdf).

Documentation & interactive tutorials: **<https://fl81224.github.io/CLEVER/>**

---

## When to Use `CLEVER`: Three Clinical Trial Workflows

Each workflow has a self-contained **5-minute tutorial** that can be run directly without reading the full methodological paper first:

| Clinical Trial Scenario | Practical Value for Trial Statisticians | Entry Function | 5-Minute Tutorial |
|:---|:---|:---|:---|
| **1. Complete Binary Outcomes** | Obtain covariate-adjusted marginal event probabilities (`p0`, `p1`) and risk differences (`p1 - p0`) with model-robust inference | `clever()` | [Tutorial 1: Complete Outcomes](https://fl81224.github.io/CLEVER/articles/complete-outcomes.html) |
| **2. Small-Sample Early-Phase Trials** | Protect against finite-sample variance underestimation ($n = 40\text{--}100$) via leverage calibration and benchmark 8 competing estimators side by side | `clever(..., methods = "all")` | [Tutorial 2: Small-Sample Trials](https://fl81224.github.io/CLEVER/articles/small-sample-trials.html) |
| **3. Missing Binary Outcomes (MAR / MNAR)** | Conduct conservative ICH E9(R1)-aligned sensitivity analyses combining covariate adjustment with **placebo-washout multiple imputation** and Rubin's rules | `clever_mi()` | [Tutorial 3: Missing Outcomes & Placebo-Washout MI](https://fl81224.github.io/CLEVER/articles/missing-outcomes-washout.html) |

---

## Installation

Install `CLEVER` from GitHub using `remotes`:

```r
# install.packages("remotes")
remotes::install_github("fl81224/CLEVER")
```

---

## Quick Start

`CLEVER` includes two simulated two-arm randomized trial datasets (`n = 200` participants with baseline `body_weight` and `female` covariates):

- `dataset_complete`: Fully observed binary outcomes (`0` missing values).
- `dataset_incomplete`: The same trial with `33` missing binary outcomes (`20` in control, `13` in active treatment).

### 1. Complete-Data Covariate Adjustment (`clever()`)

```r
library(CLEVER)

data("dataset_complete", package = "CLEVER")

fit_complete <- clever(
  data       = dataset_complete,
  outcome    = "outcome",
  treatment  = "treatment",
  covariates = c("body_weight", "female"),
  methods    = c("Unadj", "CLEVER")
)
print(fit_complete)
#>   method        p0        p1  estimate  std.error    conf.low conf.high    p.value
#> 1  Unadj 0.4329897 0.5339806 0.1009909 0.07033430 -0.03686180 0.2388436 0.15103941
#> 2 CLEVER 0.4263466 0.5341031 0.1077565 0.03467098  0.03980267 0.1757104 0.00188374
```

### 2. Missing Outcomes via Placebo-Washout Multiple Imputation (`clever_mi()`)

```r
data("dataset_incomplete", package = "CLEVER")

fit_mi <- clever_mi(
  data       = dataset_incomplete,
  outcome    = "outcome",
  treatment  = "treatment",
  covariates = c("body_weight", "female"),
  methods    = c("Unadj", "CLEVER"),
  m          = 20,
  seed       = 123
)
print(fit_mi)
#>   method        p0        p1  estimate  std.error    conf.low conf.high     p.value
#> 1  Unadj 0.4273196 0.5368932 0.1095736 0.07329915 -0.03409008 0.2532373 0.134945115
#> 2 CLEVER 0.4207279 0.5371652 0.1164373 0.04268026  0.03278555 0.2000891 0.006369439
```

### 3. Benchmarking All Competing Methods (`methods = "all"`)

```r
fit_all <- clever(
  data       = dataset_complete,
  outcome    = "outcome",
  treatment  = "treatment",
  covariates = c("body_weight", "female"),
  methods    = "all",
  seed       = 123
)
print(fit_all)
#>     method        p0        p1   estimate  std.error    conf.low conf.high      p.value
#> 1    Unadj 0.4329897 0.5339806 0.10099089 0.07033430 -0.03686180 0.2388436 0.1510394106
#> 2    Delta 0.4263466 0.5341031 0.10775654 0.03253312  0.04399280 0.1715203 0.0009256179
#> 3      LIU 0.4263466 0.5341031 0.10775654 0.03561239  0.03795754 0.1775555 0.0024796296
#> 4   Boot_N 0.4263466 0.5341031 0.10775654 0.03316375  0.04275678 0.1727563 0.0011571939
#> 5   Boot_P 0.4263466 0.5341031 0.10775654 0.03316375  0.04631359 0.1753726 0.0000000000
#> 6       OW 0.4525623 0.5173272 0.06476498 0.04433521 -0.02213044 0.1516604 0.1440697286
#> 7 RobinCar 0.4263466 0.5341031 0.10775654 0.03413035  0.04086228 0.1746508 0.0015928888
#> 8     TMLE 0.4239570 0.5368518 0.11289475 0.03631580  0.04171709 0.1840724 0.0018791553
#> 9   CLEVER 0.4263466 0.5341031 0.10775654 0.03467098  0.03980267 0.1757104 0.0018837402
```

---

## Implemented Methods

| `methods` Option | Description | Point Estimate Robust | Inference Robust | Reference |
|:---|:---|:---:|:---:|:---|
| `"CLEVER"` | Logistic G-computation with calibrated leverage-based variance estimator ($\delta = 1.5$) | Yes | Yes | Luo et al. (2026) |
| `"Unadj"` | Unadjusted difference in sample proportions | Yes | Yes | Standard |
| `"Delta"` | Logistic G-computation with model-based delta-method variance | Yes | No | Ge et al. (2011) |
| `"LIU"` | Logistic G-computation with HC3 sandwich + covariate variance | Yes | No | Liu and Xi (2024) |
| `"RobinCar"` | Logistic G-computation with influence-function variance (`RobinCar`) | Yes | Yes | Ye et al. (2023) |
| `"TMLE"` | Targeted maximum likelihood estimation (`tmle`) | Yes | Yes | Moore and van der Laan (2009) |
| `"OW"` | Propensity-score overlap weighting (`PSweight`) | Yes | Yes | Zeng et al. (2021) |
| `"Boot"` | Treatment-stratified nonparametric bootstrap (`Boot_N` normal & `Boot_P` percentile CIs) | Yes | Yes | Steingrimsson et al. (2017) |

---

## Output Format

Both `clever()` and `clever_mi()` return a tidy `data.frame` with one row per requested method:

| Column | Description |
|:---|:---|
| `method` | Method identifier (`Boot` returns `Boot_N` and `Boot_P` on complete data, and pooled `Boot_N` under `clever_mi()`) |
| `p0`, `p1` | Estimated marginal event probabilities in the control (`0`) and active treatment (`1`) arms |
| `estimate` | Estimated marginal risk difference (`p1 - p0`) |
| `std.error` | Estimated standard error of the risk difference |
| `conf.low`, `conf.high` | Two-sided confidence interval limits (default `conf.level = 0.95`) |
| `p.value` | Two-sided Wald $p$-value testing zero risk difference (empirical tail probability for `Boot_P`) |

See `?clever`, `?clever_mi`, and `?dataset_complete` (or the [online Reference manual](https://fl81224.github.io/CLEVER/reference/index.html)) for full documentation.

---

## Citation

If you use `CLEVER` in your research or clinical trial analyses, please cite:

> Luo, F., Christensen, J. C., Banerjee, A., Wisemandle, W. A., and Wang, S. (2026). Covariate Adjustment for Binary Outcomes in Randomized Clinical Trials. *R package version 0.1.2*. <https://github.com/fl81224/CLEVER>

```r
citation("CLEVER")
```

## License

This package is released under the [MIT License](LICENSE.md).
