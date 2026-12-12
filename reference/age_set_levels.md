# Use an Existing Set of Labels as Age Group Levels

Make the labels in `to` the levels of `labels`, without changing the age
groups in `labels`.

## Usage

``` r
age_set_levels(
  labels,
  to,
  interpret_fail = c("error", "warn", "silent"),
  x_arg = rlang::caller_arg(labels),
  to_arg = rlang::caller_arg(to),
  call = rlang::current_env()
)
```

## Arguments

- labels:

  Vector of age group labels.

- to:

  Vector of age group labels giving the target classification.

- interpret_fail:

  Action if an element of `labels` or `to` cannot be interpreted.
  Choices are `"error"` (the default), `"warn"`, and `"silent"`. Labels
  that can't be interpreted become `NA`, which other agetime functions
  read as missing.

- x_arg:

  For developers. Name of `labels` to use in error and warning messages.
  Defaults to the expression supplied for `labels`.

- to_arg:

  For developers. Name of `to` to use in error and warning messages.
  Defaults to the expression supplied for `to`.

- call:

  For developers. Environment of the function to name in error and
  warning messages.

## Value

Factor with the same length as `labels`.

## Details

Use `age_set_levels()` to make tables show every age group, including
age groups with no observations.

Each label in `labels` must describe the same age group as a label in
`to`, and takes the spelling used in `to`. To merge age groups, use
[`age_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen_to.md).

If `to` is a factor, the levels are the levels of `to`, in the same
order, including levels that do not appear in `to`. Otherwise, the
levels are the unique values of `to`, in the order in which they first
appear.

## See also

Related age functions

- [`age_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen_to.md):
  Coarsen to an existing set of labels.

- [`age_set_order()`](https://bayesiandemography.github.io/agetime/reference/age_set_order.md):
  Order age groups by lower limit.

Period and cohort versions

- [`period_set_levels()`](https://bayesiandemography.github.io/agetime/reference/period_set_levels.md)

- [`cohort_set_levels()`](https://bayesiandemography.github.io/agetime/reference/cohort_set_levels.md)

## Examples

``` r
## levels include age groups with no observations
labels <- c("0-4", "10-14", "0-4")
to <- age_labels_five(lower_first = 0, lower_last = 20, open_right = FALSE)
age_set_levels(labels = labels, to = to)
#> [1] 0-4   10-14 0-4  
#> Levels: 0-4 5-9 10-14 15-19 20-24

## so tables show them
labels |>
  age_set_levels(to = to) |>
  table()
#> 
#>   0-4   5-9 10-14 15-19 20-24 
#>     2     0     1     0     0 

## labels take the spelling used in 'to'
age_set_levels(labels = "5 to 9", to = c("0-4", "5-9"))
#> [1] 5-9
#> Levels: 0-4 5-9

## age groups are not merged
try(age_set_levels(labels = c("0", "1-4"), to = to))
#> Error in age_set_levels(labels = c("0", "1-4"), to = to) : 
#>   Can't set levels of age groups in `c("0", "1-4")`.
#> ✖ Age groups "0" and "1-4" are not in `to`.
#> • "0" lies inside "0-4".
#> ℹ Use `age_coarsen_to()` to merge age groups?
```
