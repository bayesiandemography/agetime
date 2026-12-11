## The tables of functions in the package help (R/agetime-package.R)
## and the Quick start vignette (vignettes/agetime.Rmd) agree with each
## other and with NAMESPACE, checked with
## dev/function-tables/check-function-tables.R. dev/ is not in the built
## package, so this test runs only from a source checkout.

test_that("tables of functions in help and vignette agree", {
  skip_on_cran()
  root <- normalizePath(testthat::test_path("..", ".."))
  script <- file.path(root, "dev", "function-tables", "check-function-tables.R")
  skip_if_not(file.exists(script), "dev/function-tables/check-function-tables.R not found")
  vignette <- file.path(root, "vignettes", "agetime.Rmd")
  skip_if_not(file.exists(vignette), "vignettes/agetime.Rmd not found")
  env <- new.env()
  sys.source(script, envir = env)
  fails <- env$check_function_tables(
    help = env$read_help_tables(file.path(root, "R", "agetime-package.R")),
    vignette = env$read_vignette_tables(vignette),
    exports = env$read_exports(file.path(root, "NAMESPACE"))
  )
  expect_identical(
    sprintf("[%s] %s", fails[["check"]], fails[["detail"]]),
    character()
  )
})
