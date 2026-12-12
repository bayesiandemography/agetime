test_that("age_set_levels() gives levels from 'to', keeping unused ones", {
  to <- c("0-4", "5-9", "10-14", "15+")
  ans <- age_set_levels(c("0-4", "10-14", "0-4"), to)
  expect_identical(
    ans,
    factor(c("0-4", "10-14", "0-4"), levels = to)
  )
})

test_that("age_set_levels() uses the spelling in 'to'", {
  ans <- age_set_levels(c("5 to 9", "0-4"), c("0-4", "05-09"))
  expect_identical(as.character(ans), c("05-09", "0-4"))
  expect_identical(levels(ans), c("0-4", "05-09"))
})

test_that("age_set_levels() follows the order of 'to'", {
  ans <- age_set_levels("0-4", c("5-9", "0-4", "5-9"))
  expect_identical(levels(ans), c("5-9", "0-4"))
  to <- factor("0-4", levels = c("10-14", "0-4", "5-9"))
  ans <- age_set_levels("0-4", to)
  expect_identical(levels(ans), c("10-14", "0-4", "5-9"))
})

test_that("age_set_levels() accepts gaps in 'to'", {
  ans <- age_set_levels(c("0-4", "20-24"), c("0-4", "10-14", "20-24"))
  expect_identical(levels(ans), c("0-4", "10-14", "20-24"))
})

test_that("age_set_levels() handles open age groups, totals and missing values", {
  to <- c("0-84", "85+", "All ages", NA)
  ans <- age_set_levels(c("85+", "Total", NA, "Not stated"), to)
  expect_identical(
    as.character(ans),
    c("85+", "All ages", "Missing", "Missing")
  )
  expect_identical(levels(ans), c("0-84", "85+", "All ages", "Missing"))
})

test_that("age_set_levels() errors when a label lies inside a label in 'to'", {
  to <- age_labels_five(lower_first = 0, lower_last = 20, open_right = FALSE)
  expect_error(
    age_set_levels(c("0", "1-4"), to),
    regexp = "Can't set levels of age groups"
  )
  expect_error(
    age_set_levels(c("0", "1-4"), to),
    regexp = "\"0\" lies inside \"0-4\""
  )
  expect_error(
    age_set_levels("90+", c("0-84", "85+")),
    regexp = "\"90\\+\" is not in"
  )
})

test_that("age_set_levels() drops the hint when called from another function", {
  f <- function(x) {
    age_set_levels(x, "0-4", x_arg = "x", call = rlang::current_env())
  }
  err <- tryCatch(f("1-4"), error = function(e) e)
  expect_false(grepl("age_coarsen_to", conditionMessage(err)))
  err <- tryCatch(age_set_levels("1-4", "0-4"), error = function(e) e)
  expect_true(grepl("age_coarsen_to", conditionMessage(err)))
})

test_that("age_set_levels() errors when a label is not covered by 'to'", {
  expect_error(
    age_set_levels("20-24", c("0-4", "5-9")),
    regexp = "Can't set levels of age groups.*\"20-24\" is not in"
  )
  expect_error(
    age_set_levels("3-7", c("0-4", "5-9")),
    regexp = "\"3-7\" is not in.*\"3-7\" overlaps \"0-4\" and \"5-9\""
  )
  expect_error(
    age_set_levels(c("0-4", NA), c("0-4", "5-9")),
    regexp = "no category"
  )
})

test_that("age_set_levels() checks 'to' as age_coarsen_to() does", {
  expect_error(
    age_set_levels("0-4", c("0-4", "0-9")),
    regexp = "overlapping"
  )
  expect_error(
    age_set_levels("0-4", c("0-4", "Total", "All ages")),
    regexp = "two labels for totals"
  )
  expect_error(
    age_set_levels("0-4", character()),
    regexp = "has no labels.*Supply at least one label\\?"
  )
})

test_that("age_set_levels() handles factors, ordered factors, names and length 0", {
  x <- factor(c("0-4", "5-9"), levels = c("5-9", "0-4", "10-14"))
  ans <- age_set_levels(x, c("0-4", "5-9", "10-14"))
  expect_identical(ans, factor(c("0-4", "5-9"), levels = c("0-4", "5-9", "10-14")))
  ## unused levels are checked too, as in age_coarsen_to()
  x <- factor("0-4", levels = c("0-4", "1-4"))
  expect_error(age_set_levels(x, c("0-4", "5-9")), regexp = "\"1-4\" is not in")
  x <- factor("0-4", ordered = TRUE)
  expect_true(is.ordered(age_set_levels(x, c("0-4", "5-9"))))
  ans <- age_set_levels(c(a = "0-4"), c("0-4", "5-9"))
  expect_null(names(ans))
  ans <- age_set_levels(character(), c("0-4", "5-9"))
  expect_identical(ans, factor(character(), levels = c("0-4", "5-9")))
  ans <- age_set_levels(character(), character())
  expect_identical(ans, factor(character()))
})

test_that("period_set_levels() and cohort_set_levels() work", {
  to <- period_labels_one(lower_first = 2020, lower_last = 2023)
  ans <- period_set_levels(c("2020", "2022"), to)
  expect_identical(ans, factor(c("2020", "2022"), levels = to))
  to <- cohort_labels_one(lower_first = 2000, lower_last = 2003)
  ans <- cohort_set_levels(c("2000", "2002"), to)
  expect_identical(ans, factor(c("2000", "2002"), levels = to))
  expect_error(
    period_set_levels("2020", c("2020-2025", "2025-2030")),
    regexp = "Can't set levels of periods"
  )
  expect_error(
    cohort_set_levels("2000", c("2000-2005", "2005-2010")),
    regexp = "Can't set levels of cohorts"
  )
})

test_that("period_set_levels() passes on interpret_multi", {
  to <- c("2020-2021", "2022-2023")
  ans <- period_set_levels("2022-2023", to, interpret_multi = "below_upper")
  expect_identical(ans, factor("2022-2023", levels = to))
})
