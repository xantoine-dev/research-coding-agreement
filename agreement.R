category_codes <- c("OBS", "PROC", "EVID", "MECH")

paired_agreement <- function(a, b, codes) {
  if (length(a) == 0L || length(a) != length(b)) {
    stop("Supply nonempty paired ratings of equal length.")
  }
  if (length(codes) == 0L || anyNA(codes) || anyDuplicated(codes) ||
      anyNA(a) || anyNA(b) || !all(c(a, b) %in% codes)) {
    stop("Ratings must use the declared codes. Missing values are invalid.")
  }

  counts <- table(
    rater_a = factor(a, levels = codes),
    rater_b = factor(b, levels = codes)
  )
  n <- sum(counts)
  observed <- sum(diag(counts)) / n
  expected <- sum((rowSums(counts) / n) * (colSums(counts) / n))
  kappa <- if (expected == 1) NA_real_ else (observed - expected) / (1 - expected)

  list(counts = counts, n = n, observed = observed, expected = expected, kappa = kappa)
}

write_agreement_outputs <- function(ratings, a_column, b_column, output_dir, data_source) {
  result <- paired_agreement(ratings[[a_column]], ratings[[b_column]], category_codes)
  dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
  write.csv(
    data.frame(rater_a = rownames(result$counts), as.matrix(result$counts)),
    file.path(output_dir, "confusion-matrix.csv"), row.names = FALSE
  )
  write.csv(
    data.frame(
      rating_source = data_source,
      paired_vignettes = result$n,
      matching_pairs = sum(diag(result$counts)),
      observed_agreement = result$observed,
      expected_agreement = result$expected,
      cohens_kappa = result$kappa
    ),
    file.path(output_dir, "agreement.csv"), row.names = FALSE
  )
  write.csv(
    ratings[ratings[[a_column]] != ratings[[b_column]], ],
    file.path(output_dir, "disagreements.csv"), row.names = FALSE
  )
  result
}
