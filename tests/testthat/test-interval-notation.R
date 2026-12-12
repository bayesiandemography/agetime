## Reading labels written in interval notation (spec/interval-notation.md)

test_that("interval notation with [a, b) is read as written, without a message", {
  expect_no_message(
    ans <- age_standard(c("[0, 5)", "[5,10)", "[85, Inf)", "[0,1)"))
  )
  expect_identical(ans, c("0-4", "5-9", "85+", "0"))
  expect_no_message(
    ans <- period_standard(c("[2020, 2021)", "[2020,2025)", "(-Inf, 2000)"))
  )
  expect_identical(ans, c("2020", "2020-2025", "<2000"))
  expect_no_message(
    ans <- cohort_standard(c("[2000,2005)", "(-inf,2000)", "[2005,inf)"))
  )
  expect_identical(ans, c("2000-2005", "<2000", "2005+"))
})

test_that("interval notation handles spaces, case and leading zeros", {
  expect_identical(
    age_standard(c("[ 05 , 10 )", "[85,INF)")),
    c("5-9", "85+")
  )
})

test_that("all bracket forms are read as [a, b)", {
  x <- c("(0,5]", "[0,5]", "(0,5)", "[0,5)")
  ans <- suppressMessages(age_lower(x))
  expect_identical(unname(ans), c(0, 0, 0, 0))
  ans <- suppressMessages(age_upper(x))
  expect_identical(unname(ans), c(5, 5, 5, 5))
  expect_identical(
    suppressMessages(age_standard(c("(85,inf]", "[85,inf]", "(85,inf)"))),
    c("85+", "85+", "85+")
  )
  expect_identical(
    suppressMessages(period_standard(c("(-inf,2000]", "[-inf,2000)"))),
    c("<2000", "<2000")
  )
})

test_that("interval notation ignores interpret_single and interpret_multi", {
  for (single in c("lower", "upper")) {
    for (multi in c("at_upper", "below_upper")) {
      expect_identical(
        period_interval(
          c("[2020,2021)", "[2020,2025)"),
          interpret_single = single,
          interpret_multi = multi
        ),
        c("[2020, 2021)", "[2020, 2025)")
      )
    }
  }
})

test_that("interval notation does not trigger the interpret_multi message", {
  expect_no_message(period_standard(c("[2020,2024)", "[2024,2029)")))
  expect_message(
    period_standard(c("[2020,2024)", "2020-2024")),
    regexp = "Interpreting \"2020-2024\""
  )
})

test_that("interval notation mixes with other formats", {
  expect_identical(
    age_standard(c("0", "[1,5)", "5-9", "[10,inf)")),
    c("0", "1-4", "5-9", "10+")
  )
})

test_that("labels written by the interval functions can be read back", {
  x <- c("0", "1-4", "5-9", "85+")
  expect_identical(age_standard(age_interval(x)), age_standard(x))
  y <- c("2020", "2021-2026", "<2000", "2030+")
  expect_identical(
    period_standard(period_interval(y, interpret_multi = "at_upper")),
    period_standard(y, interpret_multi = "at_upper")
  )
  expect_identical(
    cohort_standard(cohort_interval(y, interpret_multi = "at_upper")),
    cohort_standard(y, interpret_multi = "at_upper")
  )
})

test_that("invalid interval notation cannot be interpreted", {
  expect_error(age_standard("(-inf,5)"), regexp = "Can't interpret label \"\\(-inf,5\\)\"")
  expect_error(age_standard("[0,2.5)"), regexp = "Can't interpret label")
  expect_error(age_standard("[1e+06,2e+06)"), regexp = "Can't interpret label")
  expect_error(period_standard("(-inf,inf)"), regexp = "Can't interpret label")
  expect_error(age_standard("[5,5)"), regexp = "Lower limit equals upper limit")
  expect_error(
    period_standard("[2025,2020)"),
    regexp = "Lower limit greater than upper limit"
  )
  err <- tryCatch(period_standard("[2025,2020)"), error = function(e) e)
  expect_false(grepl("interpret_multi", conditionMessage(err)))
})

test_that("brackets other than [a, b) give a message naming the first such label", {
  expect_message(
    age_standard(c("[0,5)", "(5,10]", "(10,15]")),
    regexp = "Reading \"\\(5,10\\]\" as \\[5, 10\\)"
  )
  expect_message(
    age_standard("(0,5]"),
    regexp = "covers 1 to 5"
  )
  expect_message(
    age_standard("[0,5]"),
    regexp = "covers 0 to 5"
  )
  expect_message(
    age_standard("(85,inf)"),
    regexp = "covers 86 and above"
  )
  expect_message(
    period_standard("(-inf,2000]"),
    regexp = "covers up to 2000"
  )
  expect_no_message(age_standard("[85,inf]"))
  expect_no_message(period_standard("[-inf,2000)"))
})

test_that("bracket message is given once per call", {
  df <- data.frame(
    age = c("(0,5]", "(5,10]", "(0,5]", "(5,10]"),
    sex = c("F", "F", "M", "M")
  )
  msgs <- character()
  withCallingHandlers(
    age_df_diagnose_values(df, age = age, by = sex, no_gap = TRUE),
    message = function(m) {
      msgs <<- c(msgs, conditionMessage(m))
      invokeRestart("muffleMessage")
    }
  )
  expect_length(msgs, 1L)
  msgs <- character()
  withCallingHandlers(
    age_coarsen_to("(0,5]", c("(0,5]", "(5,10]")),
    message = function(m) {
      msgs <<- c(msgs, conditionMessage(m))
      invokeRestart("muffleMessage")
    }
  )
  expect_length(msgs, 1L)
  ## a new call gives the message again
  expect_message(age_standard("(0,5]"), regexp = "Reading")
  expect_message(age_standard("(0,5]"), regexp = "Reading")
})

test_that("bracket message drops its hint when called from another function", {
  f <- function(x) {
    age_standard(x, x_arg = "x", call = rlang::current_env())
  }
  msg <- tryCatch(f("(0,5]"), message = function(m) conditionMessage(m))
  expect_match(msg, "Reading")
  expect_false(grepl("age_standard", msg))
})
