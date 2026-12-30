\name{clever}
\alias{clever}
\alias{clever_mi}
\title{Event Probabilities and Risk Differences in Two-Arm Trials}
\description{Estimate arm-specific probabilities and their difference with complete
data or placebo-washout multiple imputation.}
\usage{
clever(data, outcome, treatment, covariates, methods = "CLEVER",
       conf.level = 0.95, B = 500, seed = NULL)

clever_mi(data, outcome, treatment, covariates, methods = "CLEVER",
          m = 20, conf.level = 0.95, B = 500, seed = NULL)
}
\arguments{
\item{data}{Data frame with one row per participant.}
\item{outcome}{Name of a binary outcome column, coded 0 or 1.}
\item{treatment}{Name of the treatment column, coded 0 for control and 1 for active treatment.}
\item{covariates}{Character vector of baseline column names. Use numeric or logical columns.}
\item{methods}{One or more of \code{"Unadj"}, \code{"Delta"}, \code{"LIU"},
\code{"Boot"}, \code{"OW"}, \code{"RobinCar"}, \code{"TMLE"} and
\code{"CLEVER"}, or \code{"all"}.}
\item{conf.level}{Confidence level for the risk difference, strictly between 0 and 1.}
\item{B}{Number of treatment-stratified bootstrap replicates for Boot, at least 2.}
\item{seed}{Optional nonnegative integer random seed. Sets the R random number stream.}
\item{m}{Number of imputations, at least 2.}
}
\details{
Treatment and baseline covariates must be complete. Only selected columns are checked.
\code{clever} rejects missing outcomes. To reproduce a complete-case analysis,
select complete cases before calling it.
\code{clever_mi} fits a logistic imputation model using observed controls
and the specified baseline covariates. It imputes missing outcomes in both arms,
averages each arm probability across completed datasets, and combines risk differences
and variances using Rubin's rules with normal inference. Complete data skip imputation.

CLEVER uses leverage exponent parameter 1.5. OW targets the overlap population.
TMLE assumes a known allocation probability of 0.5. RobinCar uses simple randomization.
Boot returns normal (Boot_N) and percentile (Boot_P) intervals on complete data.
With imputation only the normal interval is reported using pooled bootstrap variances.
}
\value{A data frame with columns \code{method}, \code{p0} (control probability),
\code{p1} (active probability), \code{estimate} (p1 minus p0), \code{std.error},
\code{conf.low}, \code{conf.high} and \code{p.value}. Inference refers to the risk difference.}
\seealso{\code{\link{dataset_complete}} and \code{\link{dataset_incomplete}}.
Run \code{demo("clever", package = "CLEVER", ask = FALSE)} for both analyses.}
