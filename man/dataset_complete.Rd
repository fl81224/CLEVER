\name{dataset_complete}
\alias{dataset_complete}
\alias{dataset_incomplete}
\docType{data}
\title{Simulated Two-Arm Trial With and Without Missing Outcomes}
\description{
Two versions of one simulated randomized trial. In \code{dataset_complete}
all 200 outcomes are available. In \code{dataset_incomplete}, 20 of 97 control
outcomes and 13 of 103 active-treatment outcomes are missing. The dropout
probability depends on treatment assignment. Neither dataset contains patient data.
}
\usage{
dataset_complete
dataset_incomplete
}
\format{Each data frame has 200 rows and five columns.
\describe{
  \item{id}{Participant identifier, identical across the two datasets.}
  \item{treatment}{Treatment assignment, 0 for placebo and 1 for active treatment.}
  \item{body_weight}{Baseline body weight.}
  \item{female}{Binary indicator, 1 for female and 0 for male.}
  \item{outcome}{Binary response, 1 for an event and 0 otherwise.
  Missing responses are recorded as \code{NA}.}
}}
\seealso{\code{\link{clever}}, \code{\link{clever_mi}}.
Run \code{demo("clever", package = "CLEVER", ask = FALSE)} for both analyses.}
\examples{
data("dataset_complete", package = "CLEVER")
data("dataset_incomplete", package = "CLEVER")
clever(dataset_complete, "outcome", "treatment", c("body_weight", "female"))
clever_mi(dataset_incomplete, "outcome", "treatment", c("body_weight", "female"),
          m = 20, seed = 123)
}
\keyword{datasets}
