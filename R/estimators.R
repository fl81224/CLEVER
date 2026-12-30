# Marginal predictions under each treatment assignment.
standardize <- function(d, adjusted = TRUE) {
  vars <- if (adjusted) names(d)[-1] else "A"
  model <- glm(reformulate(vars, "Y"), data = d, family = binomial())
  predict_arm <- function(a) {
    nd <- d
    nd$A <- a
    x <- model.matrix(reformulate(vars), nd)
    mu <- as.numeric(predict(model, nd, type = "response"))
    list(mu = mu, grad = colMeans(x * (mu * (1 - mu))))
  }
  zero <- predict_arm(0)
  one <- predict_arm(1)
  list(model = model, p0 = mean(zero$mu), p1 = mean(one$mu),
       grad = one$grad - zero$grad, diff = one$mu - zero$mu)
}

gcomp <- function(d, method, level, B) {
  fit <- standardize(d, method != "Unadj")
  n <- nrow(d)
  g <- fit$grad
  if (method == "Boot") return(bootstrap_rd(d, fit, level, B))
  if (method == "CLEVER") {
    x <- model.matrix(fit$model)
    mu <- fit$model$fitted.values
    info <- crossprod(x * sqrt(mu * (1 - mu))) / n
    delta <- 1.5
    b <- drop(x %*% solve(info, g)) * (d$Y - mu) /
      (1 - hatvalues(fit$model))^(delta / 2)
    variance <- var(b + fit$diff) / n
  } else if (method == "LIU") {
    v <- sandwich::vcovHC(fit$model, type = "HC3")
    variance <- drop(t(g) %*% v %*% g) + var(fit$diff) / n
  } else {
    variance <- drop(t(g) %*% vcov(fit$model) %*% g)
  }
  rd_row(method, fit$p0, fit$p1, sqrt(max(variance, 0)), level)
}

bootstrap_rd <- function(d, fit, level, B) {
  i0 <- which(d$A == 0)
  i1 <- which(d$A == 1)
  draw <- function(i) i[sample.int(length(i), length(i), replace = TRUE)]
  draws <- replicate(B, {
    db <- d[c(draw(i0), draw(i1)), , drop = FALSE]
    f <- standardize(db)
    f$p1 - f$p0
  })
  normal <- rd_row("Boot_N", fit$p0, fit$p1, sd(draws), level)
  pct <- normal
  pct$method <- "Boot_P"
  tail_prob <- (1 - level) / 2
  ci <- quantile(draws, c(tail_prob, 1 - tail_prob), names = FALSE)
  pct$conf.low <- ci[1]
  pct$conf.high <- ci[2]
  pct$p.value <- min(1, 2 * min(mean(draws <= 0), mean(draws >= 0)))
  rbind(normal, pct)
}

overlap <- function(d, level) {
  obj <- PSweight::PSweight(ps.formula = reformulate(names(d)[-(1:2)], "A"),
    yname = "Y", zname = "A", data = d, weight = "overlap",
    augmentation = FALSE, family = "binomial")
  est <- summary(obj)$estimates
  rd_row("OW", obj$muhat[["0"]], obj$muhat[["1"]], est[1, "Std.Error"], level)
}

robincar <- function(d, level) {
  d$A <- factor(d$A, levels = 0:1)
  fit <- RobinCar::robincar_glm(
    df = d, treat_col = "A", response_col = "Y",
    formula = reformulate(names(d)[-1], "Y"), car_scheme = "simple",
    g_family = binomial(), contrast_h = function(theta) theta[2] - theta[1],
    contrast_dh = function(theta) c(-1, 1), variance_type = 1)
  arms <- fit$main$result
  p <- arms$estimate[match(c("0", "1"), arms$treat)]
  rd_row("RobinCar", p[1], p[2], fit$contrast$result$se[1], level)
}

targeted <- function(d, level) {
  fit <- tmle::tmle(Y = d$Y, A = d$A, W = d[, -(1:2), drop = FALSE],
    family = "binomial", g1W = rep(0.5, nrow(d)),
    Qform = reformulate(names(d)[-1], "Y"))
  est <- fit$estimates
  rd_row("TMLE", est$EY0$psi, est$EY1$psi, sqrt(est$ATE$var.psi), level)
}
