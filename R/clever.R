clever <- function(data, outcome, treatment, covariates, methods = "CLEVER",
                   conf.level = 0.95, B = 500, seed = NULL) {
  analyze(data, outcome, treatment, covariates, methods, conf.level, B, seed, NULL)
}

clever_mi <- function(data, outcome, treatment, covariates, methods = "CLEVER",
                      m = 20, conf.level = 0.95, B = 500, seed = NULL) {
  if (!count(m, 2)) stop("m must be an integer of at least 2.")
  analyze(data, outcome, treatment, covariates, methods, conf.level, B, seed, m)
}

count <- function(x, minimum) {
  is.numeric(x) && length(x) == 1L && is.finite(x) &&
    x >= minimum && x <= .Machine$integer.max && x == floor(x)
}

prepare_data <- function(data, outcome, treatment, covariates, mi) {
  if (!is.data.frame(data)) stop("data must be a data frame.")
  if (!is.character(outcome) || length(outcome) != 1 ||
      !is.character(treatment) || length(treatment) != 1 ||
      !is.character(covariates) || !length(covariates))
    stop("Supply outcome, treatment and covariates as column names.")
  vars <- c(outcome, treatment, covariates)
  if (anyNA(vars) || any(!nzchar(vars)) || anyDuplicated(vars) ||
      anyDuplicated(names(data)) || !all(vars %in% names(data)))
    stop("Select distinct, existing columns with unique names.")
  d <- as.data.frame(data)[, vars, drop = FALSE]
  missing <- vars[vapply(d, anyNA, logical(1))]
  if (length(setdiff(missing, outcome)))
    stop("Missing values in: ", paste(setdiff(missing, outcome), collapse = ", "))
  if (!mi && anyNA(d[[1]]))
    stop("Missing outcome in ", outcome, ". Use clever_mi() for placebo washout.")
  if (!all(vapply(d, function(x) is.null(dim(x)) &&
        (is.numeric(x) || is.logical(x)) && all(is.finite(x[!is.na(x)])),
        logical(1)))) stop("Use finite numeric or logical analysis variables.")
  d[] <- lapply(d, as.numeric)
  names(d) <- c("Y", "A", paste0("X", seq_along(covariates)))
  if (!setequal(d$A, 0:1)) stop("Treatment must include both 0 and 1.")
  if (!setequal(d$Y[!is.na(d$Y)], 0:1))
    stop("Observed outcome must include both 0 and 1.")
  if (anyNA(d$Y) && length(unique(d$Y[d$A == 0 & !is.na(d$Y)])) < 2)
    stop("Imputation needs both outcomes among observed controls.")
  d
}

analyze <- function(data, outcome, treatment, covariates, methods, level, B, seed, m) {
  choices <- c("Unadj", "Delta", "LIU", "Boot", "OW", "RobinCar", "TMLE", "CLEVER")
  if (identical(methods, "all")) methods <- choices
  if (!is.character(methods) || !length(methods) || !all(methods %in% choices))
    stop("Choose methods from: ", paste(choices, collapse = ", "), ", all.")
  if (!is.numeric(level) || length(level) != 1 || !is.finite(level) ||
      level <= 0 || level >= 1) stop("conf.level must be between 0 and 1.")
  if ("Boot" %in% methods && !count(B, 2)) stop("B must be an integer of at least 2.")
  d <- prepare_data(data, outcome, treatment, covariates, !is.null(m))
  if (!is.null(seed)) {
    if (!count(seed, 0)) stop("seed must be a non-negative integer.")
    set.seed(seed)
  }
  if (!is.null(m) && !anyNA(d$Y)) message("No missing outcomes. Using complete data.")
  datasets <- if (anyNA(d$Y)) washout(d, m, seed) else list(d)
  results <- lapply(unique(methods), function(method) {
    rows <- lapply(datasets, function(x) switch(method,
      OW = overlap(x, level), RobinCar = robincar(x, level),
      TMLE = targeted(x, level), gcomp(x, method, level, B)))
    if (length(rows) == 1) return(rows[[1]])
    # Bootstrap rows share the same point estimate and SE.
    estimates <- do.call(rbind, lapply(rows, function(r) r[1, , drop = FALSE]))
    total <- mean(estimates$std.error^2) + (1 + 1/m) * var(estimates$estimate)
    rd_row(estimates$method[1], mean(estimates$p0), mean(estimates$p1),
           sqrt(total), level)
  })
  out <- do.call(rbind, results)
  rownames(out) <- NULL
  out
}

rd_row <- function(method, p0, p1, se, level) {
  if (length(p0) != 1 || length(p1) != 1 || length(se) != 1 ||
      !all(is.finite(c(p0, p1, se))) || se <= 0)
    stop("Invalid event probability or standard error for ", method, ".")
  rd <- p1 - p0
  margin <- qnorm(1 - (1 - level)/2) * se
  data.frame(method = method, p0 = p0, p1 = p1, estimate = rd,
             std.error = se, conf.low = rd - margin, conf.high = rd + margin,
             p.value = 2 * pnorm(-abs(rd/se)), row.names = NULL)
}
