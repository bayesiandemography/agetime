# Coarsen to Specialised Age Groups

Define new age groups that contain existing age groups and that follow a
regular pattern:

- `age_coarsen_five()` Five-year age groups

- `age_coarsen_ten()` Ten-year age groups

- `age_coarsen_life()` Age groups used in [abridged life
  tables](https://bayesiandemography.github.io/agetime/reference/life_table_ages.md)

## Usage

``` r
age_coarsen_five(
  labels,
  open_right = NULL,
  interpret_fail = c("error", "warn", "silent"),
  x_arg = rlang::caller_arg(labels),
  call = rlang::current_env()
)

age_coarsen_ten(
  labels,
  open_right = NULL,
  interpret_fail = c("error", "warn", "silent"),
  x_arg = rlang::caller_arg(labels),
  call = rlang::current_env()
)

age_coarsen_life(
  labels,
  open_right = NULL,
  interpret_fail = c("error", "warn", "silent"),
  x_arg = rlang::caller_arg(labels),
  call = rlang::current_env()
)
```

## Arguments

- labels:

  Vector of age group labels.

- open_right:

  Whether to include an age group that is open on the right. Optional.
  See below for details.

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

## Details

The new age groups cannot split existing age groups.

If `labels` is a factor, its levels are modified along with its
elements.

## The `open_right` argument

An age group is open on the right if it has no upper limit, e.g.
`"100+"`.

By default, the return value has an open age group if and only if
`labels` does. The full range of options is:

|                  |                            |                                |
|------------------|----------------------------|--------------------------------|
| `open_right`     | `labels` has open on right | Return value has open on right |
| `NULL` (default) | Yes                        | Yes                            |
| `NULL` (default) | No                         | No                             |
| `TRUE`           | Yes                        | Yes                            |
| `TRUE`           | No                         | Yes                            |
| `FALSE`          | Yes                        | *Error*                        |
| `FALSE`          | No                         | No                             |

## See also

Related age functions

- [`age_coarsen()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen.md):
  Coarsen to age groups defined by break points.

- [`age_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen_to.md):
  Coarsen to an existing set of labels.

Period and cohort versions

- [`period_coarsen_five()`](https://bayesiandemography.github.io/agetime/reference/period_coarsen_five.md),
  [`period_coarsen_ten()`](https://bayesiandemography.github.io/agetime/reference/period_coarsen_five.md)

- [`cohort_coarsen_five()`](https://bayesiandemography.github.io/agetime/reference/cohort_coarsen_five.md),
  [`cohort_coarsen_ten()`](https://bayesiandemography.github.io/agetime/reference/cohort_coarsen_five.md)

## Examples

``` r
labels <- c("1-3", "16-19", "0", "31+", "total", "22")
age_coarsen_five(labels)
#> [1] 0-4   15-19 0-4   30+   Total 20-24
#> Levels: 0-4 15-19 20-24 30+ Total
age_coarsen_ten(labels)
#> [1] 0-9   10-19 0-9   30+   Total 20-29
#> Levels: 0-9 10-19 20-29 30+ Total
age_coarsen_life(labels)
#> [1] 1-4   15-19 0     30+   Total 20-24
#> Levels: 0 1-4 15-19 20-24 30+ Total

labels_no_open <- c("1-3", "16-19", "0", "total", "22")
age_coarsen_five(labels_no_open)
#> [1] 0-4   15-19 0-4   Total 20-24
#> Levels: 0-4 15-19 20-24 Total
age_coarsen_five(labels_no_open, open_right = TRUE)
#> [1] 0-4   15-19 0-4   Total 20+  
#> Levels: 0-4 15-19 20+ Total
```
