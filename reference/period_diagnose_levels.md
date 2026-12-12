# Diagnostics and Assertions for Periods

Check whether period labels meet conditions. The `diagnose` functions
report on each condition, and the `assert` functions throw an error if a
condition is not met.

`period_diagnose_levels()` and `period_assert_levels()` check the levels
of `labels`, including any unused levels. Both functions require
`labels` to be a factor.

Conditions include:

- Not overlapping

- Not having gaps

- Having, or not having, totals, subtotals, or missing values

- Having, or not having, open periods

## Usage

``` r
period_diagnose_levels(
  labels,
  no_overlap = FALSE,
  no_gap = FALSE,
  no_total = FALSE,
  no_subtotal = FALSE,
  no_missing = FALSE,
  no_open_left = FALSE,
  no_open_right = FALSE,
  has_total = FALSE,
  has_subtotal = FALSE,
  has_missing = FALSE,
  has_open_left = FALSE,
  has_open_right = FALSE,
  valid_tree = FALSE,
  interpret_single = c("lower", "upper"),
  interpret_multi = NULL,
  interpret_fail = c("error", "warn", "silent"),
  x_arg = rlang::caller_arg(labels)
)

period_assert_levels(
  labels,
  no_overlap = FALSE,
  no_gap = FALSE,
  no_total = FALSE,
  no_subtotal = FALSE,
  no_missing = FALSE,
  no_open_left = FALSE,
  no_open_right = FALSE,
  has_total = FALSE,
  has_subtotal = FALSE,
  has_missing = FALSE,
  has_open_left = FALSE,
  has_open_right = FALSE,
  valid_tree = FALSE,
  interpret_single = c("lower", "upper"),
  interpret_multi = NULL,
  interpret_fail = c("error", "warn", "silent"),
  x_arg = rlang::caller_arg(labels),
  call = rlang::current_env()
)
```

## Arguments

- labels:

  Vector of period labels.

- no_overlap:

  Check that no periods overlap. Different labels that describe the same
  interval, such as `"2020-2025"` and `"2020 to 2025"`, count as
  overlapping. Totals and missing values, as defined by
  [`period_is_total()`](https://bayesiandemography.github.io/agetime/reference/period_is_total.md)
  and
  [`period_is_missing()`](https://bayesiandemography.github.io/agetime/reference/period_is_missing.md),
  are removed before checks for overlaps are performed. Default is
  `FALSE` (don't check).

- no_gap:

  Check that all periods between the earliest and latest periods are
  included. Default is `FALSE` (don't check).

- no_total:

  Check that there is no "total" category, as defined by
  [`period_is_total()`](https://bayesiandemography.github.io/agetime/reference/period_is_total.md).
  Default is `FALSE` (don't check).

- no_subtotal:

  Check that there are no subtotals, as defined by
  [`period_is_subtotal()`](https://bayesiandemography.github.io/agetime/reference/period_is_subtotal.md).
  Subtotals are distinct from grand totals checked by `no_total`.
  Default is `FALSE` (don't check).

- no_missing:

  Check that there is no "missing" category, as defined by
  [`period_is_missing()`](https://bayesiandemography.github.io/agetime/reference/period_is_missing.md).
  Default is `FALSE` (don't check).

- no_open_left:

  Check that no period is open on the left (has no lower limit), as
  defined by
  [`period_is_open_left()`](https://bayesiandemography.github.io/agetime/reference/period_is_open_left.md).
  Default is `FALSE` (don't check).

- no_open_right:

  Check that no period is open on the right (has no upper limit), as
  defined by
  [`period_is_open_right()`](https://bayesiandemography.github.io/agetime/reference/period_is_open_left.md).
  Default is `FALSE` (don't check).

- has_total:

  Check that there is at least one "total" category, as defined by
  [`period_is_total()`](https://bayesiandemography.github.io/agetime/reference/period_is_total.md).
  Default is `FALSE` (don't check).

- has_subtotal:

  Check that there is at least one subtotal, as defined by
  [`period_is_subtotal()`](https://bayesiandemography.github.io/agetime/reference/period_is_subtotal.md).
  Default is `FALSE` (don't check).

- has_missing:

  Check that there is at least one "missing" category, as defined by
  [`period_is_missing()`](https://bayesiandemography.github.io/agetime/reference/period_is_missing.md),
  including `NA` values. Default is `FALSE` (don't check).

- has_open_left:

  Check that at least one period is open on the left (has no lower
  limit), as defined by
  [`period_is_open_left()`](https://bayesiandemography.github.io/agetime/reference/period_is_open_left.md).
  Default is `FALSE` (don't check).

- has_open_right:

  Check that at least one period is open on the right (has no upper
  limit), as defined by
  [`period_is_open_right()`](https://bayesiandemography.github.io/agetime/reference/period_is_open_left.md).
  Default is `FALSE` (don't check).

- valid_tree:

  Check that periods form a [reporting
  tree](https://bayesiandemography.github.io/agetime/reference/reporting_trees.md).
  Default is `FALSE` (don't check).

- interpret_single:

  How to interpret a label for a single year, such as `"2020"`. Choices
  are `"lower"` (the default) and `"upper"`. See below for details.

- interpret_multi:

  How to interpret a label that refers to multiple years, such as
  `"2020-2025"`. Choices are `NULL` (the default), `"at_upper"`, and
  `"below_upper"`. See below for details.

- interpret_fail:

  Action if element of `labels` cannot be interpreted. Choices are
  `"error"` (the default), `"warn"`, and `"silent"`. Labels that can't
  be interpreted become `NA`, which other agetime functions read as
  missing.

- x_arg:

  For developers. Name of `labels` to use in error and warning messages.
  Defaults to the expression supplied for `labels`.

- call:

  For developers. Environment of the function to name in error and
  warning messages.

## Value

- `period_diagnose_levels()` returns a list with a logical `ok` flag and
  a `details` tibble containing `condition`, `passed`, and `comment`.

- `period_assert_levels()` returns `labels` invisibly, or raises an
  error.

## See also

Related period functions

- [`period_df_diagnose_values()`](https://bayesiandemography.github.io/agetime/reference/period_df_diagnose_values.md),
  [`period_df_assert_values()`](https://bayesiandemography.github.io/agetime/reference/period_df_diagnose_values.md):
  Check period labels in a data frame column, optionally within groups.

- [`period_is_total()`](https://bayesiandemography.github.io/agetime/reference/period_is_total.md):
  Find labels for totals.

- [`period_is_subtotal()`](https://bayesiandemography.github.io/agetime/reference/period_is_subtotal.md):
  Find labels for subtotals.

- [`period_is_missing()`](https://bayesiandemography.github.io/agetime/reference/period_is_missing.md):
  Find labels for missing values.

- [`period_is_open_left()`](https://bayesiandemography.github.io/agetime/reference/period_is_open_left.md),
  [`period_is_open_right()`](https://bayesiandemography.github.io/agetime/reference/period_is_open_left.md):
  Find periods that are open on the left or right.

Age and cohort versions

- [`age_diagnose_levels()`](https://bayesiandemography.github.io/agetime/reference/age_diagnose_levels.md),
  [`age_assert_levels()`](https://bayesiandemography.github.io/agetime/reference/age_diagnose_levels.md)

- [`cohort_diagnose_levels()`](https://bayesiandemography.github.io/agetime/reference/cohort_diagnose_levels.md),
  [`cohort_assert_levels()`](https://bayesiandemography.github.io/agetime/reference/cohort_diagnose_levels.md)

## Examples

``` r
fac <- factor(c("2020-2025", "2025-2030", "2020-2025", "2025-2030"))
period_diagnose_levels(fac, no_gap = TRUE, no_overlap = TRUE)
#> $ok
#> [1] TRUE
#> 
#> $details
#> # A tibble: 2 × 3
#>   condition  passed comment
#>   <chr>      <lgl>  <chr>  
#> 1 no_overlap TRUE   NA     
#> 2 no_gap     TRUE   NA     
#> 
period_assert_levels(fac, no_gap = TRUE)

## unused levels are checked too
fac <- factor("2020-2025",
              levels = c("2020-2025", "2025-2030", "2030-2035"))
period_diagnose_levels(fac, no_gap = TRUE)
#> $ok
#> [1] TRUE
#> 
#> $details
#> # A tibble: 1 × 3
#>   condition passed comment
#>   <chr>     <lgl>  <chr>  
#> 1 no_gap    TRUE   NA     
#> 
```
