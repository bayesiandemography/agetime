# Check Observed Period Labels in a Data Frame

Check period labels in the column of a data frame. Checking can occur
one group at a time.

- `period_df_diagnose_values()` returns a tibble.

- `period_df_assert_values()` returns the original data frame, or an
  error if a check fails.

## Usage

``` r
period_df_diagnose_values(
  data,
  period,
  by = NULL,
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
  data_arg = rlang::caller_arg(data),
  call = rlang::current_env()
)

period_df_assert_values(
  data,
  period,
  by = NULL,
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
  data_arg = rlang::caller_arg(data),
  call = rlang::current_env()
)
```

## Arguments

- data:

  A data frame or tibble with unique, nonempty column names.

- period:

  The name of the column of `data` holding period labels, e.g. `period`.
  Uses
  [tidy-select](https://tidyselect.r-lib.org/reference/language.html).

- by:

  The names of the columns defining groups, e.g.
  `c(country, year, sex)`. Uses
  [tidy-select](https://tidyselect.r-lib.org/reference/language.html).
  See section *Grouping* for details.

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

- data_arg:

  For developers. Name of `data` used in messages. Defaults to the
  supplied expression. Selected-column messages append the column name.

- call:

  For developers. Environment of the function to name in error and
  warning messages.

## Value

- `period_df_diagnose_values()` returns an ungrouped tibble containing
  grouping columns followed by `condition` (character), `passed`
  (logical), and `comment` (character, `NA` on success).

- `period_df_assert_values()` returns `data` identically and invisibly
  if all checks pass, or raises an error.

## Grouping

If `by` is supplied, then `by` defines the groups. If `by` is omitted
and `data` has been grouped with
[`dplyr::group_by()`](https://dplyr.tidyverse.org/reference/group_by.html),
those groups are used. To turn off grouping, set `by = NULL`. Rowwise
tibbles are checked one row at a time.

## Values versus levels

Only observed values are checked. Factor levels, if present, are
ignored. To check factor levels, use
[`period_diagnose_levels()`](https://bayesiandemography.github.io/agetime/reference/period_diagnose_levels.md)
or
[`period_assert_levels()`](https://bayesiandemography.github.io/agetime/reference/period_diagnose_levels.md).

## Interpretation messages

Default multi-year interpretation advice is emitted at most once per
call, considering observed labels rather than unused factor levels.

## Rules for interpreting inputs

**Single-year**

Labels for single-year periods sometimes refer to the lower limits of
periods, and sometimes refer to upper limits. For instance, the label
`"2020"` is sometimes used to refer to the period that starts at
midnight on 1 January 2020 and ends at midnight on 1 January 2021, and
is sometimes used to refer to the period that starts at midnight on 1
July 2019 and ends at midnight on 1 July 2020.

The `interpret_single` argument can be used to distinguish between the
two conventions:

|                    |                  |                         |
|--------------------|------------------|-------------------------|
| `interpret_single` | *Rule*           | *Example*               |
| `"lower"`          | `"a" -> [a,a+1)` | `"2020" -> [2020,2021)` |
| `"upper"`          | `"a" -> [a-1,a)` | `"2020" -> [2019,2020)` |

**Multi-year**

In labels for multi-year periods, the second number is sometimes the
upper limit of the period, and sometimes the upper limit minus 1. For
instance, the period that starts at midnight on 1 January 2020 and ends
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

A period that is open on the left has no lower limit, and a period that
is open on the right has no upper limit. Labels for open periods are not
affected by `interpret_single` or `interpret_multi`.

Some examples of open periods:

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
[`period_interval()`](https://bayesiandemography.github.io/agetime/reference/period_lower.md).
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

Related period functions

- [`period_diagnose_levels()`](https://bayesiandemography.github.io/agetime/reference/period_diagnose_levels.md),
  [`period_assert_levels()`](https://bayesiandemography.github.io/agetime/reference/period_diagnose_levels.md):
  Check the levels of a factor, including unused levels.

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

- [`age_df_diagnose_values()`](https://bayesiandemography.github.io/agetime/reference/age_df_diagnose_values.md),
  [`age_df_assert_values()`](https://bayesiandemography.github.io/agetime/reference/age_df_diagnose_values.md)

- [`cohort_df_diagnose_values()`](https://bayesiandemography.github.io/agetime/reference/cohort_df_diagnose_values.md),
  [`cohort_df_assert_values()`](https://bayesiandemography.github.io/agetime/reference/cohort_df_diagnose_values.md)

## Examples

``` r
dat <- data.frame(
  country = c("A", "A", "B", "B"),
  period = c("2020-2025", "2030-2035", "2020-2025", "2025-2030")
)
report <- period_df_diagnose_values(
  dat,
  period = period,
  by = country,
  no_gap = TRUE,
  no_overlap = TRUE
)
report[!report$passed, ]
#> # A tibble: 1 × 4
#>   country condition passed comment                                        
#>   <chr>   <chr>     <lgl>  <chr>                                          
#> 1 A       no_gap    FALSE  "Example: gap among values below \"2030-2035\""

dat$period <- c("2020-2025", "2025-2030", "2020-2025", "2025-2030")
dat |>
  period_df_assert_values(
    period = period,
    by = country,
    no_gap = TRUE
  )

## use 'group_by' to define groups
library(dplyr, warn.conflicts = FALSE)
dat |>
  group_by(country) |>
  period_df_diagnose_values(
    period = period,
    no_overlap = TRUE
  )
#> # A tibble: 2 × 4
#>   country condition  passed comment
#>   <chr>   <chr>      <lgl>  <chr>  
#> 1 A       no_overlap TRUE   NA     
#> 2 B       no_overlap TRUE   NA     
```
