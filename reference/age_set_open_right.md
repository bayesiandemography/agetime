# Specify Open Age Group

Define a factor level representing an age group with no upper limit.
Replace existing age groups where necessary.

## Usage

``` r
age_set_open_right(
  labels,
  at,
  interpret_fail = c("error", "warn", "silent"),
  x_arg = rlang::caller_arg(labels),
  call = rlang::current_env()
)
```

## Arguments

- labels:

  Vector of age group labels.

- at:

  Point at which intervals become open, e.g. `80` in `80+`.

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

Factor with the same length as `labels`.

## See also

Related age functions

- [`age_is_open_right()`](https://bayesiandemography.github.io/agetime/reference/age_is_open_right.md):
  Find age groups with no upper limit.

- [`age_coarsen()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen.md):
  Coarsen to age groups defined by break points.

Period and cohort versions

- [`period_set_open_left()`](https://bayesiandemography.github.io/agetime/reference/period_set_open_left.md),
  [`period_set_open_right()`](https://bayesiandemography.github.io/agetime/reference/period_set_open_left.md)

- [`cohort_set_open_left()`](https://bayesiandemography.github.io/agetime/reference/cohort_set_open_left.md),
  [`cohort_set_open_right()`](https://bayesiandemography.github.io/agetime/reference/cohort_set_open_left.md)

## Examples

``` r
labels <- c("20-24", "80-84", "100+")
age_set_open_right(labels, at = 80)
#> [1] 20-24 80+   80+  
#> Levels: 20-24 80+
age_set_open_right(labels, at = 50)
#> [1] 20-24 50+   50+  
#> Levels: 20-24 50+
age_set_open_right(c("0-4", "60-64"), at = 70)
#> [1] 0-4   60-64
#> Levels: 0-4 60-64 70+
```
