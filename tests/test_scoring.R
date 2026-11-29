source("score_ratings.R")

prompts <- data.frame(vignette_id = c("X01", "X02", "X03"), vignette = c("First", "Second", "Third"))
rating_a <- data.frame(vignette_id = c("X03", "X02", "X01"), code = c("OBS", "PROC", "EVID"))
rating_b <- data.frame(vignette_id = c("X01", "X03", "X02"), code = c("EVID", "OBS", "PROC"))
joined <- join_rating_sheets(prompts, rating_a, rating_b)
stopifnot(identical(joined$vignette_id, prompts$vignette_id))
stopifnot(identical(joined$rater_a, c("EVID", "PROC", "OBS")))
stopifnot(identical(joined$rater_a, joined$rater_b))
full_a <- transform(rating_a, vignette = c("Third", "Second", "First"))
full_b <- transform(rating_b, vignette = c("First", "Third", "Second"))
stopifnot(identical(join_rating_sheets(prompts, full_a, full_b), joined))
edited <- full_b
edited$vignette[2] <- "A different third prompt"
error <- tryCatch(join_rating_sheets(prompts, full_a, edited), error = identity)
stopifnot(inherits(error, "error"), grepl("Rater B.*X03", conditionMessage(error)))
missing <- rating_b
missing$code[1] <- ""
duplicated <- rating_b
duplicated$vignette_id[1] <- duplicated$vignette_id[2]
foreign <- rating_b
foreign$vignette_id[1] <- "X99"
stopifnot(
  inherits(try(join_rating_sheets(prompts, rating_a, missing), silent = TRUE), "try-error"),
  inherits(try(join_rating_sheets(prompts, rating_a, duplicated), silent = TRUE), "try-error"),
  inherits(try(join_rating_sheets(prompts, rating_a, foreign), silent = TRUE), "try-error"),
  inherits(try(join_rating_sheets(prompts, rating_a, rating_b[-1, ]), silent = TRUE), "try-error")
)
template <- read.csv("data/rater-sheet.csv", colClasses = "character")
stopifnot(nrow(template) == 6L, all(template$code == ""))
cat("Independent rerun tests passed\n")
