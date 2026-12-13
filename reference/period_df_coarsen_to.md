# Coarsen a Period Column Using Classifications in Another Data Frame

Recode a period column in `data` using classifications in `to`. The
classifications can differ between groups, as specified by `by`.

## Usage

``` r
period_df_coarsen_to(
  data,
  to,
  period,
  by,
  interpret_single = c("lower", "upper"),
  interpret_multi = NULL,
  interpret_fail = c("error", "warn", "silent"),
  data_arg = rlang::caller_arg(data),
  to_arg = rlang::caller_arg(to),
  call = rlang::current_env()
)
```

## Arguments

- data:

  A source data frame or tibble.

- to:

  A data frame supplying target classifications.

- period:

  A name (in quotes) or a source-to-target mapping identifying the
  period columns in `data` and `to`. See section *Source-to-target
  mappings*.

- by:

  A vector of column names (in quotes) or a source-to-target mapping
  identifying groups in `data` and `to`. See section *Source-to-target
  mappings*. To use one classification for all of `data`, set `by` to
  `NULL`.

- interpret_single:

  How to interpret a label for a single year, such as `"2020"`. Choices
  are `"lower"` (the default) and `"upper"`. See below for details.

- interpret_multi:

  How to interpret a label that refers to multiple years, such as
  `"2020-2025"`. Choices are `NULL` (the default), `"at_upper"`, and
  `"below_upper"`. See below for details.

- interpret_fail:

  Action if a label cannot be interpreted: `"error"` (the default),
  `"warn"`, or `"silent"`. Labels that can't be interpreted become `NA`,
  which other agetime functions read as missing.

- data_arg, to_arg:

  For developers. Names of `data` and `to` used in error and warning
  messages.

- call:

  For developers. Environment of the function to name in error and
  warning messages.

## Value

A data frame of the same class and size as `data`, with the selected
column recoded as a factor.

## Details

Within each group, labels are matched as in
[`age_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen_to.md),
[`period_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/period_coarsen_to.md),
and
[`cohort_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/cohort_coarsen_to.md).
In addition, each target label that receives labels from `data` must be
fully covered by them, so that totals are not silently incomplete.

The levels of the result are the target labels for the groups in `data`.
If the target column is a factor, levels follow its order; otherwise
they follow order of first appearance. Grouping from
[`dplyr::group_by()`](https://dplyr.tidyverse.org/reference/group_by.html)
is kept in the output but is not used to match groups: only `by` is.

## Source-to-target mappings

A source-to-target mapping is a character vector where names point to
columns in `data` and values point to the associated columns in `to`.
For example, `c(age_gr = "age_group")` specifies that the `"age_gr"`
column in `data` maps to the `"age_group"` column in `to`. Giving a
value without a name implies that `data` and `to` call the column the
same thing. For instance, `c("region", sex = "gender")` specifies that
the `"region"` column in `data` maps to the `"region"` column of `to`,
while the `"sex"` column of `data` maps to the `"gender"` column of
`to`.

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

- [`period_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/period_coarsen_to.md):
  Coarsen to an existing set of labels.

Age and cohort versions

- [`age_df_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/age_df_coarsen_to.md)

- [`cohort_df_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/cohort_df_coarsen_to.md)

## Examples

``` r
data <- data.frame(
  region = c("A", "A", "B", "B"),
  period = rep(c("2000-2005", "2005-2010"), 2),
  count = 1:4
)
target <- data.frame(
  area = c("A", "B", "B"),
  years = c("2000-2010", "2000-2005", "2005-2010")
)

## classifications differ by region
period_df_coarsen_to(
  data = data,
  to = target,
  period = c(period = "years"),
  by = c(region = "area")
)
#>   region    period count
#> 1      A 2000-2010     1
#> 2      A 2000-2010     2
#> 3      B 2000-2005     3
#> 4      B 2005-2010     4

## inclusive upper endpoints
data <- data.frame(
  period = c("2000-2004", "2005-2009"),
  count = 1:2
)
period_df_coarsen_to(
  data = data,
  to = data.frame(period = "2000-2009"),
  period = "period",
  by = NULL,
  interpret_multi = "below_upper"
)
#>      period count
#> 1 2000-2009     1
#> 2 2000-2009     2
```
