# Fit the binary outcome model using observed controls only.
washout <- function(d, m, seed) {
  x <- d
  x$Y <- factor(x$Y, levels = 0:1)
  init <- mice::mice(x, maxit = 0, printFlag = FALSE)
  pred <- init$predictorMatrix
  pred[,] <- 0
  pred["Y", names(x)[-(1:2)]] <- 1
  meth <- init$method
  meth[] <- ""
  meth["Y"] <- "logreg"
  imp <- mice::mice(x, m = m, method = meth, predictorMatrix = pred,
    ignore = d$A != 0 | is.na(d$Y), where = is.na(x),
    maxit = 1, seed = if (is.null(seed)) NA_integer_ else seed, printFlag = FALSE)
  lapply(seq_len(m), function(i) {
    completed <- d
    completed$Y <- as.numeric(as.character(mice::complete(imp, i)$Y))
    if (anyNA(completed$Y)) stop("Missing outcomes remain after imputation.")
    completed
  })
}
