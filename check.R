# Run from the repository root. Execute the notebook, then check its results.
results <- new.env()
rmarkdown::render(
  "prop_men.Rmd", output_format = rmarkdown::github_document(html_preview = FALSE),
  envir = results, quiet = TRUE
)

with(results, {
  stopifnot(
    all(abs(res$mean_male - .5) < .002),
    identical(sort(shuffled_caps), sort(family_caps)),
    round(cor(families$prop_male, pref), 3) == .084,
    round(cor(shuffled$prop_male, pref), 3) == .055,
    all(shuffled$n_kids <= shuffled_caps),
    all(families$n_kids <= family_caps),
    abs(mean(has_girl) - .5) < .02
  )

  # Enumerate every possible sequence of five independent births and every cap.
  births <- as.matrix(expand.grid(rep(list(0:1), 5)))
  natural <- apply(births, 1, function(path) min(which(c(path, 1) == 1)))
  caps <- rep(1:5, each = nrow(births))
  baseline <- simulate_selection(caps, rep(natural, 5), Inf)
  stopifnot(
    !any(baseline$selected), sum(baseline$n_male) == sum(baseline$n_female),
    abs(mean(baseline$n_male/baseline$n_kids) - .6325) < 1e-12
  )
  for (girls in 3:4) {
    exact <- simulate_selection(caps, rep(natural, 5), girls)
    observed <- if (girls == 3) after_three else after_four
    expected_ratio <- if (girls == 3) 33/31 else 65/64
    expected_reach <- if (girls == 3) .05 else .0125
    expected_share <- if (girls == 3) .6375 else .63375
    stopifnot(
      all(exact$n_kids[exact$selected] == girls + 1),
      all(exact$n_male[exact$selected] == 1),
      mean(exact$selected) == expected_reach,
      abs(mean(exact$n_male/exact$n_kids) - expected_share) < 1e-12,
      sum(exact$n_male) / sum(exact$n_female) == expected_ratio,
      abs(mean(observed$selected) - expected_reach) < .001,
      abs(sum(observed$n_male) / sum(observed$n_female) - expected_ratio) < .005
    )
  }

  # Resampling the columns separately would give this ratio nonzero variance.
  twins <- data.frame(n_male = 1:4, n_female = 2 * (1:4))
  stopifnot(ratio_se(twins, 100) == 0, nrow(sample_500) == 500)
  no_girls <- data.frame(n_male = 1, n_female = 0)
  stopifnot(inherits(try(ratio_se(no_girls, 2), silent = TRUE), "try-error"))
})
