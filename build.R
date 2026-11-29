source("agreement.R")
fixture <- read.csv("data/round1.csv", check.names = FALSE)
if (anyNA(fixture$id) || anyDuplicated(fixture$id)) {
  stop("Each vignette needs one unique ID.")
}
result <- write_agreement_outputs(
  fixture, "simulated_rater_a", "simulated_rater_b", "output", "scripted_simulation"
)
cat(sprintf("Built agreement outputs for %d synthetic pairs. Observed %.2f; kappa %.3f.\n",
            result$n, result$observed, result$kappa))
