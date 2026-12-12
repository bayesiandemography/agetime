# Standardize Age Group Labels

Convert age group labels to the default agetime format for age.

## Usage

``` r
age_standard(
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

Character vector or factor with the same length as `labels`.

## Rules for formatting output

|                 |                          |                      |
|-----------------|--------------------------|----------------------|
| *Interval type* | *Rule*                   | *Example*            |
| single          | `[a,a+1) -> "a"`         | `[10,11) -> "10"`    |
| multi           | `[a,a+n) -> "a-<a+n-1>"` | `[10,15) -> "10-14"` |
| open on right   | `[a,Inf) -> "a+"`        | `[85,Inf) -> "85+"`  |

## See also

Related age functions

- [`age_labels()`](https://bayesiandemography.github.io/agetime/reference/age_labels.md),
  [`age_labels_one()`](https://bayesiandemography.github.io/agetime/reference/age_labels.md),
  [`age_labels_five()`](https://bayesiandemography.github.io/agetime/reference/age_labels.md),
  [`age_labels_ten()`](https://bayesiandemography.github.io/agetime/reference/age_labels.md),
  [`age_labels_life()`](https://bayesiandemography.github.io/agetime/reference/age_labels.md):
  Create age group labels.

- [`age_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen_to.md):
  Coarsen to an existing set of labels.

Period and cohort versions

- [`period_standard()`](https://bayesiandemography.github.io/agetime/reference/period_standard.md)

- [`cohort_standard()`](https://bayesiandemography.github.io/agetime/reference/cohort_standard.md)

## Examples

``` r
labels <- c("Under 5", "5to9", "10--14", "100plus", "all")
age_standard(labels)
#> [1] "0-4"   "5-9"   "10-14" "100+"  "Total"
```
