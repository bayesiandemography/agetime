# Diagnostics and Assertions for Age Groups

Check whether age group labels meet conditions. The `diagnose` functions
report on each condition, and the `assert` functions throw an error if a
condition is not met.

`age_diagnose_levels()` and `age_assert_levels()` check the levels of
`labels`, including any unused levels. Both functions require `labels`
to be a factor.

Conditions include:

- Not overlapping

- Not having gaps

- Having, or not having, totals, subtotals, or missing values

- Having, or not having, open age groups

- Having an age group that starts at zero

- Forming a full age classification for a complete or abridged [life
  table](https://bayesiandemography.github.io/agetime/reference/life_table_ages.md)

## Usage

``` r
age_diagnose_levels(
  labels,
  no_overlap = FALSE,
  no_gap = FALSE,
  no_total = FALSE,
  no_subtotal = FALSE,
  no_missing = FALSE,
  no_open_right = FALSE,
  has_total = FALSE,
  has_subtotal = FALSE,
  has_missing = FALSE,
  has_open_right = FALSE,
  has_zero = FALSE,
  valid_life = FALSE,
  valid_tree = FALSE,
  interpret_fail = c("error", "warn", "silent"),
  x_arg = rlang::caller_arg(labels)
)

age_assert_levels(
  labels,
  no_overlap = FALSE,
  no_gap = FALSE,
  no_total = FALSE,
  no_subtotal = FALSE,
  no_missing = FALSE,
  no_open_right = FALSE,
  has_total = FALSE,
  has_subtotal = FALSE,
  has_missing = FALSE,
  has_open_right = FALSE,
  has_zero = FALSE,
  valid_life = FALSE,
  valid_tree = FALSE,
  interpret_fail = c("error", "warn", "silent"),
  x_arg = rlang::caller_arg(labels),
  call = rlang::current_env()
)
```

## Arguments

- labels:

  Vector of age group labels.

- no_overlap:

  Check that no age groups overlap. Different labels that describe the
  same interval, such as `"0"` and `"infant"`, count as overlapping.
  Totals and missing values, as defined by
  [`age_is_total()`](https://bayesiandemography.github.io/agetime/reference/age_is_total.md)
  and
  [`age_is_missing()`](https://bayesiandemography.github.io/agetime/reference/age_is_missing.md),
  are removed before checks for overlaps are performed. Default is
  `FALSE` (don't check).

- no_gap:

  Check that all ages between the youngest and oldest age groups are
  included. Default is `FALSE` (don't check).

- no_total:

  Check that there is no "total" category, as defined by
  [`age_is_total()`](https://bayesiandemography.github.io/agetime/reference/age_is_total.md).
  Default is `FALSE` (don't check).

- no_subtotal:

  Check that there are no subtotals, as defined by
  [`age_is_subtotal()`](https://bayesiandemography.github.io/agetime/reference/age_is_subtotal.md).
  Subtotals are distinct from grand totals checked by `no_total`.
  Default is `FALSE` (don't check).

- no_missing:

  Check that there is no "missing" category, as defined by
  [`age_is_missing()`](https://bayesiandemography.github.io/agetime/reference/age_is_missing.md).
  Default is `FALSE` (don't check).

- no_open_right:

  Check that no age group is open on the right (has no upper limit), as
  defined by
  [`age_is_open_right()`](https://bayesiandemography.github.io/agetime/reference/age_is_open_right.md).
  Default is `FALSE` (don't check).

- has_total:

  Check that there is at least one "total" category, as defined by
  [`age_is_total()`](https://bayesiandemography.github.io/agetime/reference/age_is_total.md).
  Default is `FALSE` (don't check).

- has_subtotal:

  Check that there is at least one subtotal, as defined by
  [`age_is_subtotal()`](https://bayesiandemography.github.io/agetime/reference/age_is_subtotal.md).
  Default is `FALSE` (don't check).

- has_missing:

  Check that there is at least one "missing" category, as defined by
  [`age_is_missing()`](https://bayesiandemography.github.io/agetime/reference/age_is_missing.md),
  including `NA` values. Default is `FALSE` (don't check).

- has_open_right:

  Check that at least one age group is open on the right (has no upper
  limit), as defined by
  [`age_is_open_right()`](https://bayesiandemography.github.io/agetime/reference/age_is_open_right.md).
  Default is `FALSE` (don't check).

- has_zero:

  Check that at least one age group has a lower limit of zero. Default
  is `FALSE` (don't check).

- valid_life:

  Check that the age groups form a full classification for a complete or
  abridged [life
  table](https://bayesiandemography.github.io/agetime/reference/life_table_ages.md).
  Default is `FALSE` (don't check).

- valid_tree:

  Check that age groups form a [reporting
  tree](https://bayesiandemography.github.io/agetime/reference/reporting_trees.md).
  Default is `FALSE` (don't check).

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

- `age_diagnose_levels()` returns a list with a logical `ok` flag and a
  `details` tibble containing `condition`, `passed`, and `comment`.

- `age_assert_levels()` returns `labels` invisibly, or raises an error.

## See also

Related age functions

- [`age_df_diagnose_values()`](https://bayesiandemography.github.io/agetime/reference/age_df_diagnose_values.md),
  [`age_df_assert_values()`](https://bayesiandemography.github.io/agetime/reference/age_df_diagnose_values.md):
  Check age labels in a data frame column, optionally within groups.

- [`age_is_total()`](https://bayesiandemography.github.io/agetime/reference/age_is_total.md):
  Find labels for totals.

- [`age_is_subtotal()`](https://bayesiandemography.github.io/agetime/reference/age_is_subtotal.md):
  Find labels for subtotals.

- [`age_is_missing()`](https://bayesiandemography.github.io/agetime/reference/age_is_missing.md):
  Find labels for missing values.

- [`age_is_open_right()`](https://bayesiandemography.github.io/agetime/reference/age_is_open_right.md):
  Find age groups with no upper limit.

Period and cohort versions

- [`period_diagnose_levels()`](https://bayesiandemography.github.io/agetime/reference/period_diagnose_levels.md),
  [`period_assert_levels()`](https://bayesiandemography.github.io/agetime/reference/period_diagnose_levels.md)

- [`cohort_diagnose_levels()`](https://bayesiandemography.github.io/agetime/reference/cohort_diagnose_levels.md),
  [`cohort_assert_levels()`](https://bayesiandemography.github.io/agetime/reference/cohort_diagnose_levels.md)

## Examples

``` r
fac <- factor(c("0-4", "5-9", "0-4", "5-9"))
age_diagnose_levels(fac, no_gap = TRUE, no_overlap = TRUE)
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
age_assert_levels(fac, no_gap = TRUE)

## unused levels are checked too
fac <- factor("0-4",
              levels = c("0-4", "5-9", "10-14"))
age_diagnose_levels(fac, no_gap = TRUE)
#> $ok
#> [1] TRUE
#> 
#> $details
#> # A tibble: 1 × 3
#>   condition passed comment
#>   <chr>     <lgl>  <chr>  
#> 1 no_gap    TRUE   NA     
#> 

## full abridged life-table classification
fac <- factor(c("0", "1-4", "5-9", "10+"))
age_assert_levels(fac, valid_life = TRUE)
```
