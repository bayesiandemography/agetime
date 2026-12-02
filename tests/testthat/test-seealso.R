## See also sections follow the conventions (spec/help-conventions.md),
## checked with dev/seealso/check-seealso.R. dev/ is not in the built
## package, so this test runs only from a source checkout.

test_that("See also sections follow the conventions", {
  skip_on_cran()
  root <- normalizePath(testthat::test_path("..", ".."))
  script <- file.path(root, "dev", "seealso", "check-seealso.R")
  skip_if_not(file.exists(script), "dev/seealso/check-seealso.R not found")
  man <- file.path(root, "man")
  skip_if_not(dir.exists(man), "man/ not found")
  env <- new.env()
  sys.source(script, envir = env)
  fails <- env$check_seealso(env$read_pages(man))
  expect_identical(
    sprintf("[%s] %s: %s", fails$check, fails$page, fails$detail),
    character()
  )
})
