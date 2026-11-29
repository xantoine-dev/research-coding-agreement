source("agreement.R")

labels <- c("A", "B")
picked <- paired_agreement(c("A", "A", "B", "B"), c("A", "B", "B", "B"), labels)
stopifnot(
  all(picked$counts == matrix(c(1, 0, 1, 2), nrow = 2)),
  identical(picked$observed, 0.75),
  identical(picked$expected, 0.5),
  identical(picked$kappa, 0.5)
)
stopifnot(is.na(paired_agreement(c("A", "A"), c("A", "A"), labels)$kappa))
stopifnot(inherits(try(paired_agreement("A", "C", labels), silent = TRUE), "try-error"))
stopifnot(inherits(try(paired_agreement("A", c("A", "B"), labels), silent = TRUE), "try-error"))
stopifnot(inherits(try(paired_agreement(NA, "A", labels), silent = TRUE), "try-error"))

data <- read.csv("data/round1.csv")
fresh <- read.csv("data/revised-rule-practice.csv")
metrics <- paired_agreement(data$simulated_rater_a, data$simulated_rater_b, category_codes)
stopifnot(length(unique(data$id)) == 16L, nrow(data) == 16L)
stopifnot(metrics$n == 16, metrics$observed == 0.75, abs(metrics$kappa - 2/3) < 1e-10)
stopifnot(metrics$counts["EVID", "MECH"] == 2, metrics$counts["MECH", "EVID"] == 2)
stopifnot(
  length(unique(fresh$id)) == 6L, nrow(fresh) == 6L,
  setequal(fresh$reference_code, category_codes),
  !any(fresh$id %in% data$id), !any(fresh$vignette %in% data$vignette)
)
cat("Agreement tests passed\n")
