# Coarsen Age Groups to a Target Classification

Recode age group labels so they match a second set of labels.

## Usage

``` r
age_coarsen_to(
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

Every interval in `labels` must lie in exactly one interval in `to`.
Intervals in `to` must not overlap. Gaps in `to` are allowed, provided
that no intervals in `labels` fall within them.

If `labels` is a factor, its levels are modified along with its
elements.

Levels of the return value come from `to`. If `to` is a factor, the
levels are the levels of `to`, in the same order, including levels that
do not appear in `to`. Otherwise, the levels are the unique values of
`to`, in the order in which they first appear.

## See also

Related age functions

- [`age_coarsen()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen.md):
  Coarsen to age groups defined by break points.

- [`age_df_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/age_df_coarsen_to.md):
  Coarsen an age column in a data frame, using target labels that can
  differ between groups.

- [`age_mapping()`](https://bayesiandemography.github.io/agetime/reference/age_mapping.md):
  Show how two sets of labels relate.

- [`age_set_levels()`](https://bayesiandemography.github.io/agetime/reference/age_set_levels.md):
  Use an existing set of labels as levels, without changing age groups.

- [`age_standard()`](https://bayesiandemography.github.io/agetime/reference/age_standard.md):
  Convert labels to the standard format.

Period and cohort versions

- [`period_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/period_coarsen_to.md)

- [`cohort_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/cohort_coarsen_to.md)

## Examples

``` r
labels <- c("0", "1", "5", "10", "11")
to <- c("0-4", "5-9", "10-14")
age_coarsen_to(labels, to)
#> [1] 0-4   0-4   5-9   10-14 10-14
#> Levels: 0-4 5-9 10-14

## unused labels in `to` are kept as levels
age_coarsen_to(c("0", "1"), to)
#> [1] 0-4 0-4
#> Levels: 0-4 5-9 10-14
```
