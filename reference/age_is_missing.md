# Identify Missing Age Group Labels

Find categories representing missing, not stated, or `NA` values in age
group labels.

## Usage

``` r
age_is_missing(
  labels,
  interpret_fail = c("error", "warn", "silent"),
  x_arg = rlang::caller_arg(labels),
  call = rlang::current_env()
)
```

## Arguments

- labels:

  Vector of age group labels.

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

Logical vector with the same length as `labels`. If `labels` has names,
the result has the same names.

## See also

Related age functions

- [`age_is_total()`](https://bayesiandemography.github.io/agetime/reference/age_is_total.md):
  Find labels for totals.

- [`age_is_subtotal()`](https://bayesiandemography.github.io/agetime/reference/age_is_subtotal.md):
  Find labels for subtotals.

- [`age_is_open_right()`](https://bayesiandemography.github.io/agetime/reference/age_is_open_right.md):
  Find age groups with no upper limit.

- [`age_diagnose_levels()`](https://bayesiandemography.github.io/agetime/reference/age_diagnose_levels.md),
  [`age_assert_levels()`](https://bayesiandemography.github.io/agetime/reference/age_diagnose_levels.md):
  Check the levels of a factor, including unused levels.

- [`age_df_diagnose_values()`](https://bayesiandemography.github.io/agetime/reference/age_df_diagnose_values.md),
  [`age_df_assert_values()`](https://bayesiandemography.github.io/agetime/reference/age_df_diagnose_values.md):
  Check age labels in a data frame column, optionally within groups.

Period and cohort versions

- [`period_is_missing()`](https://bayesiandemography.github.io/agetime/reference/period_is_missing.md)

- [`cohort_is_missing()`](https://bayesiandemography.github.io/agetime/reference/cohort_is_missing.md)

## Examples

``` r
labels <- c("0-4", NA, "not stated", "Total", "missing")
age_is_missing(labels)
#> [1] FALSE  TRUE  TRUE FALSE  TRUE
```
