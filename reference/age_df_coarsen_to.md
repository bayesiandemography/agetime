# Coarsen an Age Column Using Classifications in Another Data Frame

Recode an age column in `data` using classifications in `to`. The
classifications can differ between groups, as specified by `by`.

## Usage

``` r
age_df_coarsen_to(
  data,
  to,
  age,
  by,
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

- age:

  A name (in quotes) or a source-to-target mapping identifying the age
  columns in `data` and `to`. See section *Source-to-target mappings*.

- by:

  A vector of column names (in quotes) or a source-to-target mapping
  identifying groups in `data` and `to`. See section *Source-to-target
  mappings*. To use one classification for all of `data`, set `by` to
  `NULL`.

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

## See also

Related age functions

- [`age_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen_to.md):
  Coarsen to an existing set of labels.

Period and cohort versions

- [`period_df_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/period_df_coarsen_to.md)

- [`cohort_df_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/cohort_df_coarsen_to.md)

## Examples

``` r
deaths <- data.frame(
  country = c("A", "A", "B", "B"),
  age = c("0-4", "5-9", "0-4", "5-9"),
  deaths = c(1, 2, 3, 4)
)
target <- data.frame(
  code = c("A", "B", "B"),
  age_group = c("0-9", "0-4", "5-9")
)

## classifications differ by country
age_df_coarsen_to(
  data = deaths,
  to = target,
  age = c(age = "age_group"),
  by = c(country = "code")
)
#>   country age deaths
#> 1       A 0-9      1
#> 2       A 0-9      2
#> 3       B 0-4      3
#> 4       B 5-9      4

## one classification for all observations
age_df_coarsen_to(
  data = deaths,
  to = data.frame(age = "0-9"),
  age = "age",
  by = NULL
)
#>   country age deaths
#> 1       A 0-9      1
#> 2       A 0-9      2
#> 3       B 0-9      3
#> 4       B 0-9      4

## incomplete coverage is an error
try(age_df_coarsen_to(
  data = deaths[-2, ],
  to = target,
  age = c(age = "age_group"),
  by = c(country = "code")
))
#> Error in age_df_coarsen_to(data = deaths[-2, ], to = target, age = c(age = "age_group"),  : 
#>   Can't coarsen `deaths[-2, ]$age` to `target$age_group`.
#> • In group: country = A.
#> Caused by error in `age_df_coarsen_to()`:
#> ! Age group "0-9" in `target$age_group` is not fully covered by
#>   `deaths[-2, ]$age`.
#> ✖ "5-9" is missing from `deaths[-2, ]$age`.
#> • Are rows missing from `deaths[-2, ]`?
```
