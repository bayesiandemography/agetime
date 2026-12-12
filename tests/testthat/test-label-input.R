intervals_with_bounds <- function(label, lower, upper) {
  m <- matrix(
    c(lower, upper),
    nrow = length(label),
    ncol = 2L,
    dimnames = list(label, c("1", "2"))
  )
  i <- seq_along(label)
  out <- list(
    labels_unique = label,
    labels_unique_norm_unique = label,
    m = m,
    i = i,
    i_x_to_xu = i,
    i_xun_to_xunu = i
  )
  class(out) <- c("agetime_intervals_age", "agetime_intervals")
  out
}

test_that("is_life_abridged() accepts abridged age groups only", {
  intervals <- intervals_with_bounds(
    c("0", "1-4", "5-9", "85+", "1", "5-14", "7-12", "7+", "<5", "Total"),
    lower = c(0, 1, 5, 85, 1, 5, 7, 7, -Inf, NA),
    upper = c(1, 5, 10, Inf, 2, 15, 13, Inf, 5, NA)
  )
  expect_identical(
    agetime:::is_life_abridged(intervals),
    c(TRUE, TRUE, TRUE, TRUE, FALSE, FALSE, FALSE, FALSE, FALSE, TRUE)
  )
})

test_that("is_life_complete() accepts complete age groups only", {
  intervals <- intervals_with_bounds(
    c("0", "1", "99", "1+", "87+", "0+", "1-4", "<5", "Total"),
    lower = c(0, 1, 99, 1, 87, 0, 1, -Inf, NA),
    upper = c(1, 2, 100, Inf, Inf, Inf, 5, 5, NA)
  )
  expect_identical(
    agetime:::is_life_complete(intervals),
    c(TRUE, TRUE, TRUE, TRUE, TRUE, FALSE, FALSE, FALSE, TRUE)
  )
})

test_that("label_non_abridged() returns first unusable label, or NULL", {
  intervals <- intervals_with_bounds("10-13", lower = 10, upper = 14)
  expect_identical(agetime:::label_non_abridged(intervals), "10-13")
  intervals <- intervals_with_bounds("Total", lower = NA_real_, upper = NA_real_)
  expect_null(agetime:::label_non_abridged(intervals))
})

test_that("label_name() errors for an invalid label_type", {
  expect_error(
    agetime:::label_name("bogus"),
    '"bogus" is not a valid value for `label_type`.'
  )
})

test_that("to_character_or_factor() returns character labels unchanged", {
  x <- c("0-4", "5-9")
  expect_identical(agetime:::to_character_or_factor(x, "x", TRUE), x)
})

test_that("to_character_or_factor() coerces numeric labels to character", {
  expect_identical(
    agetime:::to_character_or_factor(c(0, 5), "x", TRUE),
    c("0", "5")
  )
})

test_that("to_character_or_factor() returns factors unchanged", {
  x <- factor(c("0-4", "5-9"), ordered = TRUE)
  expect_identical(agetime:::to_character_or_factor(x, "x", TRUE), x)
})

test_that("to_character_or_factor() allows length-0 input", {
  expect_identical(
    agetime:::to_character_or_factor(character(0), "x", TRUE),
    character(0)
  )
})

test_that("to_character_or_factor() errors when length_zero_ok is FALSE", {
  expect_error(
    agetime:::to_character_or_factor(character(0), "labels", FALSE),
    "`labels` has length 0."
  )
})

test_that("to_character_or_factor() errors for non-vector inputs", {
  expect_error(
    agetime:::to_character_or_factor(data.frame(a = "0-4"), "x", TRUE),
    "`x` is a data frame."
  )
  expect_error(
    agetime:::to_character_or_factor(list("0-4"), "x", TRUE),
    "`x` is a list."
  )
  expect_error(
    agetime:::to_character_or_factor(matrix("0-4"), "x", TRUE),
    "`x` is not a vector."
  )
})

test_that("to_character_or_factor() errors when labels cannot be coerced", {
  assign(
    "as.character.agetime_test_no_as_character",
    function(x, ...) stop("cannot coerce"),
    envir = .GlobalEnv
  )
  on.exit(
    try(
      rm("as.character.agetime_test_no_as_character", envir = .GlobalEnv),
      silent = TRUE
    ),
    add = TRUE
  )
  x <- structure(1L, class = "agetime_test_no_as_character")
  expect_error(
    agetime:::to_character_or_factor(x, "x", TRUE),
    "`x` is not a vector of labels"
  )
  expect_error(
    agetime:::to_character_or_factor(x, "x", TRUE),
    "class <agetime_test_no_as_character>"
  )
})

test_that("na_to_missing() replaces NA in character vectors", {
  expect_identical(na_to_missing(c("0-4", NA)), c("0-4", "Missing"))
  expect_identical(na_to_missing(c("0-4", "5-9")), c("0-4", "5-9"))
  expect_identical(na_to_missing(character()), character())
})

test_that("na_to_missing() replaces NA values and NA levels in factors", {
  expect_identical(
    na_to_missing(factor(c("0-4", NA))),
    factor(c("0-4", "Missing"), levels = c("0-4", "Missing"))
  )
  expect_identical(
    na_to_missing(factor(c("0-4", NA), exclude = NULL)),
    factor(c("0-4", "Missing"), levels = c("0-4", "Missing"))
  )
  expect_identical(
    na_to_missing(factor(c(NA, "Missing"), levels = "Missing")),
    factor(c("Missing", "Missing"))
  )
  x <- factor(c("0-4", "5-9"))
  expect_identical(na_to_missing(x), x)
  x <- factor(c("b", NA), levels = c("b", "a"), ordered = TRUE)
  expect_identical(
    na_to_missing(x),
    factor(c("b", "Missing"), levels = c("b", "a", "Missing"), ordered = TRUE)
  )
})
