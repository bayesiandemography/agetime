# Set Order of Age Group Levels

Modify the `levels` attribute of `labels` so that age groups are ordered
by their lower limits.

## Usage

``` r
age_set_order(
  labels,
  decreasing = FALSE,
  interpret_fail = c("error", "warn", "silent"),
  x_arg = rlang::caller_arg(labels),
  call = rlang::current_env()
)
```

## Arguments

- labels:

  Vector of age group labels.

- decreasing:

  Whether order is increasing or decreasing. Default is `FALSE`.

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

`age_set_order()` fixes a common problem with age group labels, where
levels are ordered alphabetically rather than numerically, so that, for
instance, `"10-14"` comes before `"5-9"`. Calling `age_set_order()` on
age group labels makes the labels behave sensibly with functions such as
[`sort()`](https://rdrr.io/r/base/sort.html),
[`order()`](https://rdrr.io/r/base/order.html), and
[`arrange()`](https://dplyr.tidyverse.org/reference/arrange.html).

If `labels` is not a factor, and so does not have levels, it is
converted to a factor before the ordering is performed.

`age_set_order()` has no effect on the values of `labels`. Only the
levels are changed.

When two age groups have the same lower limit, the age group with the
smallest upper limit comes first. Labels for missing values come
second-to-last in the ordering, and totals come last.

## See also

Related age functions

- [`age_set_levels()`](https://bayesiandemography.github.io/agetime/reference/age_set_levels.md):
  Use an existing set of labels as levels, without changing age groups.

- [`age_set_order_tree()`](https://bayesiandemography.github.io/agetime/reference/age_set_order_tree.md):
  Order labels as a reporting tree.

- [`age_lower()`](https://bayesiandemography.github.io/agetime/reference/age_lower.md),
  [`age_mid()`](https://bayesiandemography.github.io/agetime/reference/age_lower.md),
  [`age_upper()`](https://bayesiandemography.github.io/agetime/reference/age_lower.md),
  [`age_width()`](https://bayesiandemography.github.io/agetime/reference/age_lower.md),
  [`age_interval()`](https://bayesiandemography.github.io/agetime/reference/age_lower.md):
  Extract limits, midpoints, widths, and intervals.

Period and cohort versions

- [`period_set_order()`](https://bayesiandemography.github.io/agetime/reference/period_set_order.md)

- [`cohort_set_order()`](https://bayesiandemography.github.io/agetime/reference/cohort_set_order.md)

## Examples

``` r
labels <- c("0-4", "50+", "Total", NA, "20-24")
age_set_order(labels)
#> [1] 0-4   50+   Total <NA>  20-24
#> Levels: 0-4 20-24 50+ <NA> Total
```
