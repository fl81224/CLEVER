library(CLEVER)
demo("clever", package = "CLEVER", ask = FALSE, echo = FALSE)
observed <- !is.na(dataset_incomplete$outcome)
stopifnot(
  !anyNA(dataset_complete), sum(!observed) == 33L,
  identical(dataset_complete[1:4], dataset_incomplete[1:4]),
  identical(dataset_complete$outcome[observed], dataset_incomplete$outcome[observed]),
  identical(fit_complete$method, c("Unadj", "CLEVER")),
  identical(fit_complete$method, fit_mi$method),
  all(is.finite(c(fit_complete$estimate, fit_mi$estimate))),
  all(fit_complete$p1 - fit_complete$p0 == fit_complete$estimate),
  all(fit_mi$p1 - fit_mi$p0 == fit_mi$estimate)
)
