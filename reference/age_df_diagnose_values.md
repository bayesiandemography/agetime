# Check Observed Age Labels in a Data Frame

Check age labels in the column of a data frame. Checking can occur one
group at a time.

- `age_df_diagnose_values()` returns a tibble.

- `age_df_assert_values()` returns the original data frame, or an error
  if a check fails.

## Usage

``` r
age_df_diagnose_values(
  data,
  age,
  by = NULL,
  no_overlap = FALSE,
  no_gap = FALSE,
  no_total = FALSE,
  no_subtotal = FALSE,
  no_missing = FALSE,
  no_open_right = FALSE,
  has_total = FALSE,
  has_subtotal = FALSE,
  has_missing = FALSE,
  has_open_right = FALSE,
  has_zero = FALSE,
  valid_life = FALSE,
  valid_tree = FALSE,
  interpret_fail = c("error", "warn", "silent"),
  data_arg = rlang::caller_arg(data),
  call = rlang::current_env()
)

age_df_assert_values(
  data,
  age,
  by = NULL,
  no_overlap = FALSE,
  no_gap = FALSE,
  no_total = FALSE,
  no_subtotal = FALSE,
  no_missing = FALSE,
  no_open_right = FALSE,
  has_total = FALSE,
  has_subtotal = FALSE,
  has_missing = FALSE,
  has_open_right = FALSE,
  has_zero = FALSE,
  valid_life = FALSE,
  valid_tree = FALSE,
  interpret_fail = c("error", "warn", "silent"),
  data_arg = rlang::caller_arg(data),
  call = rlang::current_env()
)
```

## Arguments

- data:

  A data frame or tibble with unique, nonempty column names.

- age:

  The name of the column of `data` holding age labels, e.g. `age`. Uses
  [tidy-select](https://tidyselect.r-lib.org/reference/language.html).

- by:

  The names of the columns defining groups, e.g.
  `c(country, year, sex)`. Uses
  [tidy-select](https://tidyselect.r-lib.org/reference/language.html).
  See section *Grouping* for details.

- no_overlap:

  Check that no age groups overlap. Different labels that describe the
  same interval, such as `"0"` and `"infant"`, count as overlapping.
  Totals and missing values, as defined by
  [`age_is_total()`](https://bayesiandemography.github.io/agetime/reference/age_is_total.md)
  and
  [`age_is_missing()`](https://bayesiandemography.github.io/agetime/reference/age_is_missing.md),
  are removed before checks for overlaps are performed. Default is
  `FALSE` (don't check).

- no_gap:

  Check that all ages between the youngest and oldest age groups are
  included. Default is `FALSE` (don't check).

- no_total:

  Check that there is no "total" category, as defined by
  [`age_is_total()`](https://bayesiandemography.github.io/agetime/reference/age_is_total.md).
  Default is `FALSE` (don't check).

- no_subtotal:

  Check that there are no subtotals, as defined by
  [`age_is_subtotal()`](https://bayesiandemography.github.io/agetime/reference/age_is_subtotal.md).
  Subtotals are distinct from grand totals checked by `no_total`.
  Default is `FALSE` (don't check).

- no_missing:

  Check that there is no "missing" category, as defined by
  [`age_is_missing()`](https://bayesiandemography.github.io/agetime/reference/age_is_missing.md).
  Default is `FALSE` (don't check).

- no_open_right:

  Check that no age group is open on the right (has no upper limit), as
  defined by
  [`age_is_open_right()`](https://bayesiandemography.github.io/agetime/reference/age_is_open_right.md).
  Default is `FALSE` (don't check).

- has_total:

  Check that there is at least one "total" category, as defined by
  [`age_is_total()`](https://bayesiandemography.github.io/agetime/reference/age_is_total.md).
  Default is `FALSE` (don't check).

- has_subtotal:

  Check that there is at least one subtotal, as defined by
  [`age_is_subtotal()`](https://bayesiandemography.github.io/agetime/reference/age_is_subtotal.md).
  Default is `FALSE` (don't check).

- has_missing:

  Check that there is at least one "missing" category, as defined by
  [`age_is_missing()`](https://bayesiandemography.github.io/agetime/reference/age_is_missing.md),
  including `NA` values. Default is `FALSE` (don't check).

- has_open_right:

  Check that at least one age group is open on the right (has no upper
  limit), as defined by
  [`age_is_open_right()`](https://bayesiandemography.github.io/agetime/reference/age_is_open_right.md).
  Default is `FALSE` (don't check).

- has_zero:

  Check that at least one age group has a lower limit of zero. Default
  is `FALSE` (don't check).

- valid_life:

  Check that the age groups form a full classification for a complete or
  abridged [life
  table](https://bayesiandemography.github.io/agetime/reference/life_table_ages.md).
  Default is `FALSE` (don't check).

- valid_tree:

  Check that age groups form a [reporting
  tree](https://bayesiandemography.github.io/agetime/reference/reporting_trees.md).
  Default is `FALSE` (don't check).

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

- `age_df_diagnose_values()` returns an ungrouped tibble containing
  grouping columns followed by `condition` (character), `passed`
  (logical), and `comment` (character, `NA` on success).

- `age_df_assert_values()` returns `data` identically and invisibly if
  all checks pass, or raises an error.

## Grouping

If `by` is supplied, then `by` defines the groups. If `by` is omitted
and `data` has been grouped with
[`dplyr::group_by()`](https://dplyr.tidyverse.org/reference/group_by.html),
those groups are used. To turn off grouping, set `by = NULL`. Rowwise
tibbles are checked one row at a time.

## Values versus levels

Only observed values are checked. Factor levels, if present, are
ignored. To check factor levels, use
[`age_diagnose_levels()`](https://bayesiandemography.github.io/agetime/reference/age_diagnose_levels.md)
or
[`age_assert_levels()`](https://bayesiandemography.github.io/agetime/reference/age_diagnose_levels.md).

## See also

Related age functions

- [`age_diagnose_levels()`](https://bayesiandemography.github.io/agetime/reference/age_diagnose_levels.md),
  [`age_assert_levels()`](https://bayesiandemography.github.io/agetime/reference/age_diagnose_levels.md):
  Check the levels of a factor, including unused levels.

- [`age_is_total()`](https://bayesiandemography.github.io/agetime/reference/age_is_total.md):
  Find labels for totals.

- [`age_is_subtotal()`](https://bayesiandemography.github.io/agetime/reference/age_is_subtotal.md):
  Find labels for subtotals.

- [`age_is_missing()`](https://bayesiandemography.github.io/agetime/reference/age_is_missing.md):
  Find labels for missing values.

- [`age_is_open_right()`](https://bayesiandemography.github.io/agetime/reference/age_is_open_right.md):
  Find age groups with no upper limit.

Period and cohort versions

- [`period_df_diagnose_values()`](https://bayesiandemography.github.io/agetime/reference/period_df_diagnose_values.md),
  [`period_df_assert_values()`](https://bayesiandemography.github.io/agetime/reference/period_df_diagnose_values.md)

- [`cohort_df_diagnose_values()`](https://bayesiandemography.github.io/agetime/reference/cohort_df_diagnose_values.md),
  [`cohort_df_assert_values()`](https://bayesiandemography.github.io/agetime/reference/cohort_df_diagnose_values.md)

## Examples

``` r
dat <- data.frame(
  country = c("A", "A", "B", "B"),
  age = c("0-4", "10-14", "0-4", "5-9")
)
report <- age_df_diagnose_values(
  dat,
  age = age,
  by = country,
  no_gap = TRUE,
  no_overlap = TRUE
)
report[!report$passed, ]
#> # A tibble: 1 × 4
#>   country condition passed comment                                    
#>   <chr>   <chr>     <lgl>  <chr>                                      
#> 1 A       no_gap    FALSE  "Example: gap among values below \"10-14\""

dat$age <- c("0-4", "5-9", "0-4", "5-9")
dat |>
  age_df_assert_values(
    age = age,
    by = country,
    no_gap = TRUE
  )

## check a full life-table age classification within each country
dat <- data.frame(
  country = rep(c("A", "B"), each = 4),
  age = rep(c("0", "1-4", "5-9", "10+"), 2)
)
age_df_assert_values(
  dat,
  age = age,
  by = country,
  valid_life = TRUE
)

## use 'group_by' to define groups
library(dplyr, warn.conflicts = FALSE)
dat |>
  group_by(country) |>
  age_df_diagnose_values(
    age = age,
    no_overlap = TRUE
  )
#> # A tibble: 2 × 4
#>   country condition  passed comment
#>   <chr>   <chr>      <lgl>  <chr>  
#> 1 A       no_overlap TRUE   NA     
#> 2 B       no_overlap TRUE   NA     
```
