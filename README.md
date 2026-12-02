# Coding agreement for science-learning tasks

Codex created this work sample, including the synthetic prompts, ratings, and analysis.

This R work sample shows how paired coding can reveal an unclear decision rule. It uses 16 original synthetic classroom vignettes and two deliberately scripted rating columns. The modeled disagreements are a teaching fixture. There were no human raters, students, or classroom observations.

## Result

The two simulated columns agree on **12 of 16 vignettes (75%)**. Agreement expected from the two marginal distributions is **25%**, so unweighted Cohen’s **κ = 0.667**.

| Simulated A ↓ / B → | OBS | PROC | EVID | MECH |
| --- | ---: | ---: | ---: | ---: |
| OBS | 4 | 0 | 0 | 0 |
| PROC | 0 | 4 | 0 | 0 |
| EVID | 0 | 0 | 2 | 2 |
| MECH | 0 | 0 | 2 | 2 |

The four disagreements all fall between evidence-to-claim reasoning and causal modeling. In S09 and S11, a claim supported with data is the main product and a tentative explanation is an add-on. In S13 and S15, the data support a required causal account. The [revised guide](codebook.md) asks coders to look for that required causal deliverable. The [six fresh practice prompts](data/revised-rule-practice.csv) apply the rule to new examples and provide a rationale for each reference code.

## Try the revised rule on two prompts

From the repository root, print the light-intensity and thermal-energy prompts. For each one, decide what a student must produce to earn credit. Choose **EVID** for a claim justified with evidence or **MECH** for a required causal model.

```sh
Rscript --vanilla -e '
  x <- read.csv("data/revised-rule-practice.csv")
  cases <- subset(x, id %in% c("R01", "R02"))
  writeLines(paste(cases$id, cases$vignette, sep = "  "))
'
```

After choosing, reveal the reference decisions and their rationales.

```sh
Rscript --vanilla -e '
  x <- read.csv("data/revised-rule-practice.csv")
  cases <- subset(x, id %in% c("R01", "R02"))
  writeLines(paste(cases$id, cases$reference_code, cases$reason, sep = "  "))
'
```

## Rebuild

Requires Bash and base R 4.2 or later. Verified with R 4.5.2. The script runs offline.

```sh
bash verify.sh
```

- [Round 1 fixture](data/round1.csv) contains the paired simulation.
- [Confusion matrix](output/confusion-matrix.csv) contains the count for each labeled pair.
- [Agreement summary](output/agreement.csv) reports pair count, observed agreement, expected agreement, and kappa.
- [Disagreement extract](output/disagreements.csv) preserves the exact prompts and both scripted codes for review.

The calculations use the diagonal share for observed agreement and sum the products of the category marginals for expected agreement. Kappa is `(observed - expected) / (1 - expected)`. The implementation returns a missing kappa when expected agreement equals one and rejects missing, invalid, or unpaired ratings. [Cohen, 1960](https://doi.org/10.1177/001316446002000104)

The fixture is small and balanced by construction, so the figures describe the simulation only. The practice answer key demonstrates the revision. Its effect on inter-rater reliability remains unmeasured.

## Score a new set of ratings

Give each rater a separate copy of the [blank rating sheet](data/rater-sheet.csv) and the [codebook](codebook.md). Keep the reference decisions separate until both first-pass sheets are returned. Each rater fills the `code` column with one of OBS, PROC, EVID, or MECH. To use new prompts, prepare the same three columns with unique `vignette_id` values and give both raters a copy.

```sh
cp data/rater-sheet.csv rater-a.csv
cp data/rater-sheet.csv rater-b.csv
# Fill the code column in the two files independently, then run:
Rscript --vanilla score_ratings.R data/rater-sheet.csv rater-a.csv rater-b.csv rerun-output
```

The scorer pairs rows by ID, so row order may differ. It verifies any returned `vignette` text against the canonical prompt for that ID. A minimal returned sheet may contain only `vignette_id` and `code`. Both sheets must contain exactly one completed rating per expected vignette. The results use the same three CSV formats as the simulation and identify the rating source as provided sheets.
