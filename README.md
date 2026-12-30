# CLEVER: Covariate Adjustment for Binary Outcomes in Randomized Trials <img src="man/figures/logo.png" align="right" height="130" alt="CLEVER logo" />

<!-- badges: start -->
[![Release](https://img.shields.io/github/v/release/fl81224/CLEVER?color=2B5C8F)](https://github.com/fl81224/CLEVER/releases/latest)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE.md)
<!-- badges: end -->

**CLEVER** (**C**alibrated **LE**verage-based **V**ariance **E**stimato**R**) provides small-sample- and model-robust covariate-adjusted estimation and inference for marginal risk differences with binary outcomes in two-arm randomized clinical trials.

Aligned with the [2023 FDA Guidance on Adjusting for Covariates in Randomized Clinical Trials](https://www.fda.gov/regulatory-information/search-fda-guidance-documents/adjusting-covariates-randomized-clinical-trials-drugs-and-biological-products) and the [ICH E9(R1) Estimand Addendum](https://database.ich.org/sites/default/files/E9-R1_Step4_Guideline_2019_1203.pdf), `CLEVER` addresses three practical needs in clinical trial analysis:

1. **Finite-sample and model-robust inference**: Pairs standard logistic G-computation point estimation with sample-leverage residual calibration, mitigating small-sample variance underestimation and Type I error inflation without assuming the working logistic model is correctly specified.
2. **Conservative handling of informative missingness (MAR / MNAR)**: Integrates covariate adjustment with **placebo-washout multiple imputation** (`clever_mi()`), imputing missing responses from the observed control-arm distribution and pooling via Rubin's rules to guard against overstating treatment efficacy.
3. **Unified benchmarking interface**: Implements `CLEVER` alongside seven commonly used unadjusted, model-based, and model-robust estimators under one consistent API.

---

## Installation

Install the latest source release directly in R (no extra helper packages required, after installing CRAN dependencies `mice`, `PSweight`, `RobinCar`, `sandwich`, and `tmle`):

```r
install.packages(
  "https://github.com/fl81224/CLEVER/releases/download/v0.1.2/CLEVER_0.1.2.tar.gz",
  repos = NULL,
  type  = "source"
)
```

Or install the development version (along with dependencies automatically) via `remotes`:

```r
# install.packages("remotes")
remotes::install_github("fl81224/CLEVER")
```

---

## Quick Start

`CLEVER` ships with two simulated two-arm randomized trial datasets (`n = 200` participants with baseline `body_weight` and `female` covariates):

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

Adjusting for baseline covariates cuts the standard error in half (`0.0703` to `0.0347`) without relying on correct specification of the logistic working model.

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

Missing outcomes in both arms are imputed from the control-arm covariate-outcome model and combined across `m = 20` imputations via Rubin's rules, preserving the precision gain from baseline covariates while avoiding inflated treatment-effect estimates.

### 3. Comparing All Competing Methods (`methods = "all"`)

Pass `methods = "all"` (or any subset of method names) to evaluate `CLEVER` alongside existing approaches on the same dataset:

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

You can also run the built-in package demonstration from any R session via:

```r
demo("clever", package = "CLEVER", ask = FALSE)
```

---

## Implemented Methods

| `methods` Option | Description | Point Estimate Robust | Inference Robust | Reference |
|:---|:---|:---:|:---:|:---|
| `"CLEVER"` | Logistic G-computation with calibrated leverage-based variance estimator (δ = 1.5) | Yes | Yes | Luo et al. (2026) |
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
| `p.value` | Two-sided Wald *p*-value testing zero risk difference (empirical tail probability for `Boot_P`) |

See `?clever`, `?clever_mi`, and `?dataset_complete` for full documentation.

---

## Citation

If you use `CLEVER` in your research or clinical trial analyses, please cite:

> Luo, F., Christensen, J. C., Banerjee, A., Wisemandle, W. A., and Wang, S. (2026). Covariate Adjustment for Binary Outcomes in Randomized Clinical Trials. *R package version 0.1.2*. <https://github.com/fl81224/CLEVER>

```r
citation("CLEVER")
```

## Maintainer

Developed and maintained by **Fangzhi Luo** (<Fangzhi.Luo@uga.edu>), Department of Epidemiology and Biostatistics, University of Georgia, in collaboration with Jared C. Christensen, Anindita Banerjee, Wayne A. Wisemandle, and Shuai Wang.

## License

This package is released under the [MIT License](LICENSE.md).
