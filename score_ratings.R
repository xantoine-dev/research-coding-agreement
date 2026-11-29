source("agreement.R")

join_rating_sheets <- function(prompts, sheet_a, sheet_b) {
  ids <- prompts$vignette_id
  vignettes <- prompts[["vignette"]]
  if (is.null(ids) || is.null(vignettes) ||
      length(ids) == 0L || anyNA(ids) || any(!nzchar(ids)) || anyDuplicated(ids) ||
      anyNA(vignettes) || any(!nzchar(vignettes))) {
    stop("The prompt sheet needs vignette text and a unique nonempty vignette_id for every row.")
  }

  align <- function(sheet, name) {
    sheet_ids <- sheet$vignette_id
    if (!all(c("vignette_id", "code") %in% names(sheet)) ||
        anyDuplicated(sheet_ids) || !setequal(ids, sheet_ids)) {
      stop(sprintf("%s must have exactly one row per expected vignette_id.", name))
    }
    row_order <- match(ids, sheet_ids)
    if ("vignette" %in% names(sheet)) {
      returned_text <- sheet$vignette[row_order]
      mismatched <- which(is.na(returned_text) | returned_text != vignettes)
      if (length(mismatched)) {
        stop(sprintf("%s vignette text differs from the canonical prompt for %s.",
                     name, ids[mismatched[1L]]))
      }
    }
    codes <- trimws(sheet$code[row_order])
    if (anyNA(codes) || !all(codes %in% category_codes)) {
      stop(sprintf("%s has blank or invalid ratings.", name))
    }
    codes
  }

  data.frame(
    vignette_id = ids, vignette = vignettes,
    rater_a = align(sheet_a, "Rater A"), rater_b = align(sheet_b, "Rater B")
  )
}

if (sys.nframe() == 0L) {
  args <- commandArgs(trailingOnly = TRUE)
  if (length(args) != 4L) {
    stop("Usage: Rscript score_ratings.R prompts.csv rater-a.csv rater-b.csv output-directory")
  }
  inputs <- lapply(args[1:3], read.csv, colClasses = "character")
  ratings <- do.call(join_rating_sheets, inputs)
  result <- write_agreement_outputs(ratings, "rater_a", "rater_b", args[[4]], "provided_rater_sheets")
  cat(sprintf("Scored %d completed rating pairs.\n", result$n))
}
