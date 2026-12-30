library(CLEVER)
set.seed(15)
d <- data.frame(y = rbinom(200, 1, .4), a = rep(0:1, 100),
                age = rnorm(200), z = rbinom(200, 1, .5), unused = NA)
run <- function(data, fun = clever, ...) {
  fun(data, "y", "a", c("age", "z"), ...)
}
fit <- run(d, methods = "all", seed = 11, B = 10)
stopifnot(nrow(fit) == 9L, all(fit$p1 - fit$p0 == fit$estimate),
          isTRUE(all.equal(fit$p0[1], mean(d$y[d$a == 0]))),
          isTRUE(all.equal(fit$p1[1], mean(d$y[d$a == 1]))),
          identical(run(d), suppressMessages(run(d, clever_mi))))
d$y[1:20] <- NA
fails <- function(x) inherits(try(x, silent = TRUE), "try-error")
stopifnot(fails(run(d)), fails(run(d, clever_mi, m = 0)),
          fails(run(transform(d, age = NA), clever_mi)),
          fails(run(transform(d, a = NA), clever_mi)))
mi <- run(d, clever_mi, methods = "all", m = 3, seed = 11, B = 10)
stopifnot(nrow(mi) == 8L, all(mi$p1 - mi$p0 == mi$estimate),
          all(is.finite(mi$std.error)), !("Boot_P" %in% mi$method))
