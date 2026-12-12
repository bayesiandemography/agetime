# Use an Existing Set of Labels as Cohort Levels

Make the labels in `to` the levels of `labels`, without changing the
cohorts in `labels`.

## Usage

``` r
cohort_set_levels(
  labels,
  to,
  interpret_single = c("lower", "upper"),
  interpret_multi = NULL,
  interpret_fail = c("error", "warn", "silent"),
  x_arg = rlang::caller_arg(labels),
  to_arg = rlang::caller_arg(to),
  call = rlang::current_env()
)
```

## Arguments

- labels:

  Vector of cohort labels.

- to:

  Vector of cohort labels giving the target classification.

- interpret_single:

  How to interpret a label for a single year, such as `"2020"`. Choices
  are `"lower"` (the default) and `"upper"`. See below for details.

- interpret_multi:

  How to interpret a label that refers to multiple years, such as
  `"2020-2025"`. Choices are `NULL` (the default), `"at_upper"`, and
  `"below_upper"`. See below for details.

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

Use `cohort_set_levels()` to make tables show every cohort, including
cohorts with no observations.

Each label in `labels` must describe the same cohort as a label in `to`,
and takes the spelling used in `to`. To merge cohorts, use
[`cohort_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/cohort_coarsen_to.md).

If `to` is a factor, the levels are the levels of `to`, in the same
order, including levels that do not appear in `to`. Otherwise, the
levels are the unique values of `to`, in the order in which they first
appear.

## Rules for interpreting inputs

**Single-year**

Labels for single-year cohorts sometimes refer to the lower limits of
cohorts, and sometimes refer to upper limits. For instance, the label
`"2020"` is sometimes used to refer to the cohort that starts at
midnight on 1 January 2020 and ends at midnight on 1 January 2021, and
is sometimes used to refer to the cohort that starts at midnight on 1
July 2019 and ends at midnight on 1 July 2020.

The `interpret_single` argument can be used to distinguish between the
two conventions:

|                    |                  |                         |
|--------------------|------------------|-------------------------|
| `interpret_single` | *Rule*           | *Example*               |
| `"lower"`          | `"a" -> [a,a+1)` | `"2020" -> [2020,2021)` |
| `"upper"`          | `"a" -> [a-1,a)` | `"2020" -> [2019,2020)` |

**Multi-year**

In labels for multi-year cohorts, the second number is sometimes the
upper limit of the cohort, and sometimes the upper limit minus 1. For
instance, the cohort that starts at midnight on 1 January 2020 and ends
at midnight on 1 January 2025 is sometimes labelled `"2020-2025"` and is
sometimes labelled `"2020-2024"`.

The `interpret_multi` argument can be used to distinguish between the
two conventions:

|                   |                    |                              |
|-------------------|--------------------|------------------------------|
| `interpret_multi` | *Rule*             | *Example*                    |
| `"at_upper"`      | `"a-b" -> [a,b)`   | `"2020-2025" -> [2020,2025)` |
| `"below_upper"`   | `"a-b" -> [a,b+1)` | `"2020-2024" -> [2020,2025)` |

If `interpret_multi` is `NULL` (the default), then multi-year labels are
interpreted using the `"at_upper"` convention. If, however, the
`"at_upper"` convention leads to intervals with widths 4, 9, 14, ...,
then agetime emits a message. Supplying an explicit value for
`interpret_multi` silences this message.

**Open**

A cohort that is open on the left has no lower limit, and a cohort that
is open on the right has no upper limit. Labels for open cohorts are not
affected by `interpret_single` or `interpret_multi`.

Some examples of open cohorts:

|                                                |               |
|------------------------------------------------|---------------|
| *Label*                                        | *Interval*    |
| `"<2000"`, `"before 2000"`, `"under 2000"`     | `(-Inf,2000)` |
| `"2000 or earlier"`, `"up to 2000"`            | `(-Inf,2001)` |
| `"2000+"`, `"2000 or more"`, `"2000 or later"` | `[2000,Inf)`  |

Labels starting with `"-"`, such as `"-2000"`, are not accepted.

**Interval notation**

Labels can also be written in interval notation, as in `"[2020, 2025)"`
or `"(-Inf, 2000)"`, including the output of
[`cohort_interval()`](https://bayesiandemography.github.io/agetime/reference/cohort_lower.md).
Labels in interval notation are not affected by `interpret_single` or
`interpret_multi`.

Brackets are ignored. For instance, `"(2020, 2025)"` is read as
`[2020, 2025)`, and so are versions closed on the right, since, in
continuous time, the intervals differ only at their limits. When
brackets differ from `[a, b)`, agetime emits a message, since labels for
whole numbers, such as those created by
[`cut()`](https://rdrr.io/r/base/cut.html), can mean something
different.

## See also

Related cohort functions

- [`cohort_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/cohort_coarsen_to.md):
  Coarsen to an existing set of labels.

- [`cohort_set_order()`](https://bayesiandemography.github.io/agetime/reference/cohort_set_order.md):
  Order cohorts by lower limit.

Age and period versions

- [`age_set_levels()`](https://bayesiandemography.github.io/agetime/reference/age_set_levels.md)

- [`period_set_levels()`](https://bayesiandemography.github.io/agetime/reference/period_set_levels.md)

## Examples

``` r
## levels include cohorts with no observations
labels <- c("2000", "2002", "2000")
to <- cohort_labels_one(lower_first = 2000, lower_last = 2003)
cohort_set_levels(labels = labels, to = to)
#> [1] 2000 2002 2000
#> Levels: 2000 2001 2002 2003

## so tables show them
labels |>
  cohort_set_levels(to = to) |>
  table()
#> 
#> 2000 2001 2002 2003 
#>    2    0    1    0 

## cohorts are not merged
to <- c("2000-2005", "2005-2010")
try(cohort_set_levels(labels = labels, to = to))
#> Error in cohort_set_levels(labels = labels, to = to) : 
#>   Can't set levels of cohorts in `labels`.
#> ✖ Cohorts "2000" and "2002" are not in `to`.
#> • "2000" lies inside "2000-2005".
#> ℹ Use `cohort_coarsen_to()` to merge cohorts?
```
