# CLEVER <a href="https://fl81224.github.io/CLEVER/"><img src="man/figures/logo.png" align="right" height="138" alt="CLEVER website" /></a>

<!-- badges: start -->
[![Website](https://img.shields.io/badge/docs-pkgdown-2B5C8F.svg)](https://fl81224.github.io/CLEVER/)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE.md)
<!-- badges: end -->

In randomized clinical trials with binary endpoints, adjusting for prognostic baseline covariates can noticeably sharpen treatment-effect estimates—**provided** the standard error holds up in small samples and missing outcomes do not inflate efficacy.

**CLEVER** (**C**alibrated **LE**verage-based **V**ariance **E**stimato**R**) estimates covariate-adjusted marginal risk differences in a single function call: `clever()` for complete outcomes, and `clever_mi()` when outcomes are missing and you want conservative placebo-washout multiple imputation.

## Install

```r
# install.packages("remotes")
remotes::install_github("fl81224/CLEVER")
```

## 30-Second Tour

Take a two-arm trial of $n = 200$ participants (`dataset_complete`) with a binary responder outcome and two baseline covariates (`body_weight` and `female`):

```r
library(CLEVER)
data("dataset_complete", package = "CLEVER")

clever(
  data       = dataset_complete,
  outcome    = "outcome",
  treatment  = "treatment",
  covariates = c("body_weight", "female"),
  methods    = c("Unadj", "CLEVER")
)
#>   method        p0        p1  estimate  std.error    conf.low conf.high    p.value
#> 1  Unadj 0.4329897 0.5339806 0.1009909 0.07033430 -0.03686180 0.2388436 0.15103941
#> 2 CLEVER 0.4263466 0.5341031 0.1077565 0.03467098  0.03980267 0.1757104 0.00188374
```

Same trial, half the standard error (`0.070` $\to$ `0.035`), without assuming the working logistic regression model is correctly specified. Here `p0` and `p1` are the covariate-standardized event rates in control and active treatment, and `estimate` is the marginal risk difference `p1 - p0`.

**Have missing outcomes?** Swap `clever()` for `clever_mi()`. Missing responses in both arms are multiply imputed from the observed control-arm distribution (placebo-washout MI) and pooled via Rubin's rules, guarding against overstated treatment benefit under informative dropout:

```r
data("dataset_incomplete", package = "CLEVER") # same trial, 33 missing outcomes

clever_mi(
  data       = dataset_incomplete,
  outcome    = "outcome",
  treatment  = "treatment",
  covariates = c("body_weight", "female"),
  methods    = c("Unadj", "CLEVER"),
  m          = 20,
  seed       = 123
)
#>   method        p0        p1  estimate  std.error    conf.low conf.high     p.value
#> 1  Unadj 0.4273196 0.5368932 0.1095736 0.07329915 -0.03409008 0.2532373 0.134945115
#> 2 CLEVER 0.4207279 0.5371652 0.1164373 0.04268026  0.03278555 0.2000891 0.006369439
```

## Five-Minute Guides

Short, copy-pasteable walkthroughs on the [documentation website](https://fl81224.github.io/CLEVER/)—no need to read the methodological paper first:

- **[Complete binary outcomes](https://fl81224.github.io/CLEVER/articles/complete-outcomes.html)** — obtaining marginal event probabilities, risk differences, custom confidence levels, and forest plots.
- **[Small-sample early-phase trials ($n \approx 50$)](https://fl81224.github.io/CLEVER/articles/small-sample-trials.html)** — why standard asymptotic SEs tend to underestimate uncertainty in small samples, and how to benchmark all 8 methods side by side.
- **[Missing outcomes & placebo-washout sensitivity analysis](https://fl81224.github.io/CLEVER/articles/missing-outcomes-washout.html)** — comparing complete-case analysis against ICH E9(R1)-aligned control-based multiple imputation.

## Available Estimators (`methods = ...`)

Pass any subset of method names—or `methods = "all"`—to run and compare approaches on the exact same dataset:

- **`"CLEVER"`** *(default)* — Logistic G-computation with leverage-calibrated variance ($\delta = 1.5$); model-robust and calibrated across small and large sample sizes.
- **`"Unadj"`** — Unadjusted difference in sample proportions.
- **Model-robust benchmarks** — **`"RobinCar"`** (influence-function SE; Ye et al., 2023), **`"TMLE"`** (targeted maximum likelihood; Moore & van der Laan, 2009), **`"OW"`** (propensity-score overlap weighting; Zeng et al., 2021), and **`"Boot"`** (treatment-stratified bootstrap returning normal `Boot_N` and percentile `Boot_P` intervals; Steingrimsson et al., 2017).
- **Model-based benchmarks** — **`"Delta"`** (delta-method SE; Ge et al., 2011) and **`"LIU"`** (HC3 sandwich hybrid; Liu & Xi, 2024).

See the [function reference](https://fl81224.github.io/CLEVER/reference/index.html) (or `?clever` and `?clever_mi` in R) for full argument details.

## Citation

> Luo, F., Christensen, J. C., Banerjee, A., Wisemandle, W. A., and Wang, S. (2026). Covariate Adjustment for Binary Outcomes in Randomized Clinical Trials. *R package version 0.1.2*. <https://github.com/fl81224/CLEVER>

Released under the [MIT License](LICENSE.md).
