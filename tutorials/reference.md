[← Back to CLEVER Home](../README.md)

# Function & Dataset Reference

## `clever()` — Complete-Data Covariate Adjustment

```r
clever(
  data,
  outcome,
  treatment,
  covariates,
  methods    = "CLEVER",
  conf.level = 0.95,
  B          = 500,
  seed       = NULL
)
```

Estimates marginal arm-specific event probabilities (`p0`, `p1`) and the unconditional risk difference (`estimate = p1 - p0`) for a fully observed binary endpoint in a two-arm randomized trial.

### Arguments

- **`data`** — A `data.frame` with one row per randomized participant.
- **`outcome`** — Name of the binary outcome column (`0` or `1`). Missing outcomes are rejected; use `clever_mi()` for placebo-washout multiple imputation, or subset to complete cases first for a complete-case sensitivity benchmark.
- **`treatment`** — Name of the binary treatment indicator column (`0` = control / placebo, `1` = active treatment).
- **`covariates`** — Character vector of baseline covariate column names (numeric or logical, with no missing values).
- **`methods`** — Character vector selecting one or more of `"CLEVER"`, `"Unadj"`, `"Delta"`, `"LIU"`, `"Boot"`, `"OW"`, `"RobinCar"`, `"TMLE"`, or `"all"`.
- **`conf.level`** — Two-sided confidence level strictly between `0` and `1` (default `0.95`).
- **`B`** — Number of treatment-stratified bootstrap replicates when `"Boot"` is requested (default `500`, minimum `2`).
- **`seed`** — Optional non-negative integer random seed.

---

## `clever_mi()` — Placebo-Washout Multiple Imputation for Missing Outcomes

```r
clever_mi(
  data,
  outcome,
  treatment,
  covariates,
  methods    = "CLEVER",
  m          = 20,
  conf.level = 0.95,
  B          = 500,
  seed       = NULL
)
```

Handles missing binary outcomes by fitting a logistic imputation model on **observed control-arm participants only** given `covariates`, generating `m` completed datasets for both trial arms, applying the selected covariate-adjustment method(s) to each completed dataset, and combining point estimates and variances via **Rubin's rules**.

- **`m`** — Number of placebo-washout multiple imputations (default `20`, minimum `2`). If `outcome` has no missing values, imputation is skipped with a message and complete-data results are returned.
- All other arguments match `clever()`.

### Returned Value (`clever()` and `clever_mi()`)

A tidy `data.frame` with columns:

- **`method`** — Estimator name (`"Boot"` returns `"Boot_N"` and `"Boot_P"` on complete data, and pooled `"Boot_N"` under `clever_mi()`).
- **`p0`**, **`p1`** — Estimated marginal event probabilities in control (`0`) and active treatment (`1`).
- **`estimate`** — Marginal risk difference `p1 - p0`.
- **`std.error`** — Standard error of `estimate`.
- **`conf.low`**, **`conf.high`** — Two-sided confidence limits at `conf.level`.
- **`p.value`** — Two-sided $p$-value testing zero risk difference.

---

## Built-In Simulated Trial Datasets

```r
data("dataset_complete", package = "CLEVER")
data("dataset_incomplete", package = "CLEVER")
```

Two versions of a simulated two-arm randomized trial ($n = 200$ participants: `97` control, `103` active treatment) with 5 columns:

- **`id`** — Participant identifier (`1` to `200`, identical across both datasets).
- **`treatment`** — Treatment assignment (`0` = placebo, `1` = active treatment).
- **`body_weight`** — Baseline body weight.
- **`female`** — Binary sex indicator (`1` = female, `0` = male).
- **`outcome`** — Binary clinical response (`1` = responder, `0` = non-responder; fully observed in `dataset_complete`, and `33` `NA`s in `dataset_incomplete`: `20` in placebo and `13` in active treatment).

---

[← Back to CLEVER Home](../README.md)
