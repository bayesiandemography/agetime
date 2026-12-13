# Cookbook

This vignette shows how to use `agetime` to carry out tasks involving
age, period, and cohort labels. It consists of a set of recipes, each
with a problem and a solution.

``` r

library(agetime)
library(dplyr, warn.conflicts = FALSE)
library(ggplot2)
set.seed(0)
```

## Create and modify labels

### Create labels from scratch

#### Problem

You need a new set of age group, period, or cohort labels.

#### Solution

For labels with regular widths, use functions such as
[`age_labels_ten()`](https://bayesiandemography.github.io/agetime/reference/age_labels.md)
or
[`period_labels_five()`](https://bayesiandemography.github.io/agetime/reference/period_labels.md).

``` r

age_labels_ten()
#>  [1] "0-9"   "10-19" "20-29" "30-39" "40-49" "50-59" "60-69" "70-79" "80-89"
#> [10] "90-99" "100+"
period_labels_five(
  lower_first = 2001,
  lower_last = 2031
)
#> [1] "2001-2006" "2006-2011" "2011-2016" "2016-2021" "2021-2026" "2026-2031"
#> [7] "2031-2036"
```

For labels with irregular widths, use
[`age_labels()`](https://bayesiandemography.github.io/agetime/reference/age_labels.md),
[`period_labels()`](https://bayesiandemography.github.io/agetime/reference/period_labels.md),
or
[`cohort_labels()`](https://bayesiandemography.github.io/agetime/reference/cohort_labels.md),
and specify the breaks.

``` r

age_labels(
  breaks = c(0, 20, 65, 100)
)
#> [1] "0-19"  "20-64" "65-99" "100+"
cohort_labels(
  breaks = c(2000, 2010, 2030),
  open_left = TRUE
)
#> [1] "<2000"     "2000-2010" "2010-2030"
```

#### Discussion

Data producers follow a variety of different conventions for formatting
age, period, and cohort labels. `agetime` tries to reflect common
practices in demography and official statistics.

#### See Also

- The help pages for
  [`age_labels()`](https://bayesiandemography.github.io/agetime/reference/age_labels.md),
  [`period_labels()`](https://bayesiandemography.github.io/agetime/reference/period_labels.md),
  and
  [`cohort_labels()`](https://bayesiandemography.github.io/agetime/reference/cohort_labels.md)
  describe `agetime` formatting rules

### Standardize labels

#### Problem

Your age, period, or cohort labels come in a mix of formats, such as
`"5to9"`, `"10--14"`, and `"100plus"`, and you want them all in one
consistent format.

#### Solution

Use
[`age_standard()`](https://bayesiandemography.github.io/agetime/reference/age_standard.md),
[`period_standard()`](https://bayesiandemography.github.io/agetime/reference/period_standard.md),
or
[`cohort_standard()`](https://bayesiandemography.github.io/agetime/reference/cohort_standard.md).

``` r

df <- tribble(
       ~age, ~count,
     "5to9",     11,
   "10--14",      9,
  "100plus",      2,
  "infants",     22
)

df |>
  mutate(age = age_standard(age))
#> # A tibble: 4 × 2
#>   age   count
#>   <chr> <dbl>
#> 1 5-9      11
#> 2 10-14     9
#> 3 100+      2
#> 4 0        22
```

The `standard` functions recognize the formats commonly found in
published tables, including totals and not-stated categories.

``` r

age_standard(c("All ages", "Under 1", "1-4 years", "Age 5 to 9",
               "10-14yrs", "85 years and over", "Not stated"))
#> [1] "Total"   "0"       "1-4"     "5-9"     "10-14"   "85+"     "Missing"
```

#### Discussion

If the `labels` argument is a factor, then the `standard` functions
standardize the factor levels along with the values.

Not-stated categories become `"Missing"`. To remove them, see [Drop “Not
stated” categories from a dataset](#drop-missing).

`agetime` functions can interpret a wide variety of age, period, and
cohort labels, so you don’t necessarily need to convert your labels into
the `agetime` format to use the package.

#### See Also

- The help pages for
  [`age_standard()`](https://bayesiandemography.github.io/agetime/reference/age_standard.md),
  [`period_standard()`](https://bayesiandemography.github.io/agetime/reference/period_standard.md),
  and
  [`cohort_standard()`](https://bayesiandemography.github.io/agetime/reference/cohort_standard.md)
  describe `agetime` formatting rules

### Convert lower limits to age group labels

#### Problem

Your data store age groups as numbers, such as `0`, `5`, `10`, …, `85`,
where each number is the lower limit of a five-year age group, and `85`
is the lower limit of an open age group. You want age group labels such
as `"0-4"` and `"85+"`.

#### Solution

Treat the numbers as single years, coarsen them to five-year groups, and
then make the last group open.

``` r

age <- c(0, 5, 10, 80, 85)
age |>
  age_coarsen_five() |>
  age_set_open_right(at = 85)
#> [1] 0-4   5-9   10-14 80-84 85+  
#> Levels: 0-4 5-9 10-14 80-84 85+
```

For life-table age groups, where the numbers are `0`, `1`, `5`, `10`, …,
use
[`age_coarsen_life()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen_five.md)
in place of
[`age_coarsen_five()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen_five.md).

#### Discussion

`agetime` reads a number on its own as a single year of age. Without
coarsening, `5` is the interval from age 5 up to age 6, not age 5 up to
age 10.

``` r

age_interval(age)
#> [1] "[0, 1)"   "[5, 6)"   "[10, 11)" "[80, 81)" "[85, 86)"
```

#### See Also

- [Aggregate to broader age groups](#aggregate-to-broader-age-groups)
- [Specify an open-ended age group, period, or
  cohort](#specify-an-open-ended-age-group-period-or-cohort)

### Adopt coarser age groups from another age variable

#### Problem

You have two age variables, one with a coarser classification than the
other. You want to use the coarser classification for both variables.

#### Solution

Use
[`age_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen_to.md)
to recode the variable with the finer classification.

``` r

age_narrow <- c("0", "1", "5", "10", "11")
age_wide <- c("0-4", "5-14")
age_coarsen_to(age_narrow, to = age_wide)
#> [1] 0-4  0-4  5-14 5-14 5-14
#> Levels: 0-4 5-14
```

#### Discussion

Every age group in `labels` must lie inside exactly one age group in
`to`. Otherwise
[`age_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen_to.md)
throws an error:

``` r

age_coarsen_to(c("0-4", "5-9", "20"), to = c("0-6", "7-14"))
#> Error in `age_coarsen_to()`:
#> ! Can't coarsen age groups in `c("0-4", "5-9", "20")`.
#> ✖ Age group "5-9" would be split by the labels in `c("0-6", "7-14")`.
#> ✖ "5-9" overlaps "0-6" and "7-14".
#> ✖ Age group "20" is not fully covered by the labels in `c("0-6", "7-14")`.
#> • Add labels to `c("0-6", "7-14")` that cover it?
```

#### See Also

- [Aggregate to broader age groups](#aggregate-to-broader-age-groups)
- [Build a mapping between age
  groups](#build-a-mapping-between-age-groups)
- [Coarsen and aggregate before joining datasets](#coarsen-before-join)
- [`period_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/period_coarsen_to.md),
  [`cohort_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/cohort_coarsen_to.md)

### Create labels for a forecast

#### Problem

You have labels for past periods and you need labels for future periods
to use in a forecast.

#### Solution

Use
[`period_extend()`](https://bayesiandemography.github.io/agetime/reference/period_extend.md).

``` r

recent <- c("2015-2025", "2025-2030")
period_extend(recent, n = 2)
#> [1] "2015-2025" "2025-2030" "2030-2035" "2035-2040"
```

#### Discussion

By default
[`period_extend()`](https://bayesiandemography.github.io/agetime/reference/period_extend.md)
gives future periods the same width as the most recent past period. To
override the default, use the `width` argument.

``` r

period_extend(recent, n = 2, width = 10)
#> [1] "2015-2025" "2025-2030" "2030-2040" "2040-2050"
```

#### See Also

- [`age_extend()`](https://bayesiandemography.github.io/agetime/reference/age_extend.md)
  extends age groups and
  [`cohort_extend()`](https://bayesiandemography.github.io/agetime/reference/cohort_extend.md)
  extends cohorts.

### Specify an open-ended age group, period, or cohort

#### Problem

You want an open interval at one end of your labels. The current
intervals are all closed, or the open interval starts in the wrong
place.

An open interval is an interval with no lower limit (e.g. `"<2000"`) or
no upper limit (e.g. `"85+"`).

#### Solution

Use

- [`age_set_open_right()`](https://bayesiandemography.github.io/agetime/reference/age_set_open_right.md),
- [`period_set_open_left()`](https://bayesiandemography.github.io/agetime/reference/period_set_open_left.md),
- [`period_set_open_right()`](https://bayesiandemography.github.io/agetime/reference/period_set_open_left.md),
- [`cohort_set_open_left()`](https://bayesiandemography.github.io/agetime/reference/cohort_set_open_left.md),
  or
- [`cohort_set_open_right()`](https://bayesiandemography.github.io/agetime/reference/cohort_set_open_left.md).

``` r

labels_age <- c("0-4", "60-64", "90+")
age_set_open_right(labels_age, at = 80)
#> [1] 0-4   60-64 80+  
#> Levels: 0-4 60-64 80+
```

#### Discussion

The `set_open` functions always return factors. If you would prefer a
character vector, call
[`as.character()`](https://rdrr.io/r/base/character.html) on the result,

``` r

labels_age |>
  age_set_open_right(at = 80) |>
  as.character()
#> [1] "0-4"   "60-64" "80+"
```

#### See Also

- Use
  - [`age_is_open_right()`](https://bayesiandemography.github.io/agetime/reference/age_is_open_right.md),
  - [`period_is_open_left()`](https://bayesiandemography.github.io/agetime/reference/period_is_open_left.md),
  - [`period_is_open_right()`](https://bayesiandemography.github.io/agetime/reference/period_is_open_left.md),
  - [`cohort_is_open_left()`](https://bayesiandemography.github.io/agetime/reference/cohort_is_open_left.md),
    or
  - [`cohort_is_open_right()`](https://bayesiandemography.github.io/agetime/reference/cohort_is_open_left.md)

  to identify open intervals.
- The `coarsen`, `set_levels`, and `set_order` functions, like the
  `set_open` functions, always return factors.

### Create an age variable that sorts properly

#### Problem

Raw age group labels sort in alphabetical order:

``` r

df <- tribble(
     ~age, ~count,
  "10-14",     33,
    "0-4",      7,
    "5-9",     15
)

df |>
  arrange(age) ## "10-14" comes before "5-9"!!
#> # A tibble: 3 × 2
#>   age   count
#>   <chr> <dbl>
#> 1 0-4       7
#> 2 10-14    33
#> 3 5-9      15
```

You want an age variable that sorts properly.

#### Solution

Function
[`age_set_order()`](https://bayesiandemography.github.io/agetime/reference/age_set_order.md)
creates a factor with levels in the right order.

``` r

labels_unordered <- c("10-14", "0-4", "5-9")
age_set_order(labels_unordered)
#> [1] 10-14 0-4   5-9  
#> Levels: 0-4 5-9 10-14
```

#### Discussion

If `labels` is not a factor,
[`age_set_order()`](https://bayesiandemography.github.io/agetime/reference/age_set_order.md)
turns it into one.

[`age_set_order()`](https://bayesiandemography.github.io/agetime/reference/age_set_order.md)
orders age labels by lower limits. If two intervals have the same lower
limit, the narrower one comes first. Missing values come next, then
totals.

#### See Also

- Use
  [`age_is_missing()`](https://bayesiandemography.github.io/agetime/reference/age_is_missing.md)
  and
  [`age_is_total()`](https://bayesiandemography.github.io/agetime/reference/age_is_total.md)
  to identify missing values and totals in age labels.
- Use
  [`period_set_order()`](https://bayesiandemography.github.io/agetime/reference/period_set_order.md)
  and
  [`cohort_set_order()`](https://bayesiandemography.github.io/agetime/reference/cohort_set_order.md)
  to make period and cohort labels sort in the right order.
- [Order by age when working interactively](#sort-age-interactive)

## Check labels

### Check for gaps, overlaps, and other problems

#### Problem

You want to check that a set of labels fulfills conditions such as
having no gaps.

#### Solution

Use the `df_diagnose_values` functions to report checks on observed
labels in a data frame. Use the `df_assert_values` functions to stop a
pipeline when a condition is violated.

``` r

dat <- tribble(
      ~period,
  "2020-2025",
  "2025-2030",
  "2030-2035"
)
period_df_diagnose_values(
  dat,
  period = period,
  no_gap = TRUE,
  no_overlap = TRUE
)
#> # A tibble: 2 × 3
#>   condition  passed comment
#>   <chr>      <lgl>  <chr>  
#> 1 no_overlap TRUE   NA     
#> 2 no_gap     TRUE   NA

pop <- tribble(
     ~age, ~count,
    "0-4",    100,
    "5-9",    110,
  "10-14",    105
)

pop |>
  age_df_assert_values(
    age = age,
    has_zero = TRUE,
    no_gap = TRUE
  ) |>
  mutate(
    exposure = 5 * count
  )
#> # A tibble: 3 × 3
#>   age   count exposure
#>   <chr> <dbl>    <dbl>
#> 1 0-4     100      500
#> 2 5-9     110      550
#> 3 10-14   105      525
```

#### Discussion

[`age_df_diagnose_values()`](https://bayesiandemography.github.io/agetime/reference/age_df_diagnose_values.md),
[`period_df_diagnose_values()`](https://bayesiandemography.github.io/agetime/reference/period_df_diagnose_values.md),
and
[`cohort_df_diagnose_values()`](https://bayesiandemography.github.io/agetime/reference/cohort_df_diagnose_values.md)
return tibbles reporting on successes and failures. Use
`filter(!passed)` to find the failures.

[`age_df_assert_values()`](https://bayesiandemography.github.io/agetime/reference/age_df_diagnose_values.md),
[`period_df_assert_values()`](https://bayesiandemography.github.io/agetime/reference/period_df_diagnose_values.md),
and
[`cohort_df_assert_values()`](https://bayesiandemography.github.io/agetime/reference/cohort_df_diagnose_values.md)
invisibly return the original data frame, making them suitable for
pipelines.

Both sets of functions only check values or levels that appear in the
data. Any factor levels that do not appear in the data are ignored.

#### See Also

- [`?age_df_diagnose_values`](https://bayesiandemography.github.io/agetime/reference/age_df_diagnose_values.md),
  [`?period_df_diagnose_values`](https://bayesiandemography.github.io/agetime/reference/period_df_diagnose_values.md),
  or
  [`?cohort_df_diagnose_values`](https://bayesiandemography.github.io/agetime/reference/cohort_df_diagnose_values.md)
  for the full set of conditions
- [Check labels within groups of a data frame](#validate-labels-groups)
- [Check the levels of a factor](#validate-labels-levels)

### Check labels within groups of a data frame

#### Problem

You have data classified by age and sex, and you want to check age group
labels separately for each sex. Some checks fail if you check all age
group labels together.

``` r

df <- tribble(
   ~age, ~sex, ~count,
  "0-4",  "F",     51,
  "5-9",  "F",     49,
  "0-4",  "M",     53,
  "5-9",  "M",     50
)

df |>
  age_df_diagnose_values(
    age = age,
    no_overlap = TRUE,
    has_zero = TRUE
  )
#> # A tibble: 2 × 3
#>   condition  passed comment                                                    
#>   <chr>      <lgl>  <chr>                                                      
#> 1 no_overlap FALSE  "Example of overlap among values: \"0-4\" appears 2 times."
#> 2 has_zero   TRUE    NA
```

#### Solution

Group the data using
[`group_by()`](https://dplyr.tidyverse.org/reference/group_by.html), and
then call
[`age_df_diagnose_values()`](https://bayesiandemography.github.io/agetime/reference/age_df_diagnose_values.md):

``` r

df |>
  group_by(sex) |>
  age_df_diagnose_values(
    age = age,
    no_overlap = TRUE,
    has_zero = TRUE
  )
#> # A tibble: 4 × 4
#>   sex   condition  passed comment
#>   <chr> <chr>      <lgl>  <chr>  
#> 1 F     no_overlap TRUE   NA     
#> 2 F     has_zero   TRUE   NA     
#> 3 M     no_overlap TRUE   NA     
#> 4 M     has_zero   TRUE   NA
```

Alternatively, group data using the `by` argument to
[`age_df_diagnose_values()`](https://bayesiandemography.github.io/agetime/reference/age_df_diagnose_values.md):

``` r

df |>
  age_df_diagnose_values(
    age = age,
    by = sex,
    no_overlap = TRUE,
    has_zero = TRUE
  )
#> # A tibble: 4 × 4
#>   sex   condition  passed comment
#>   <chr> <chr>      <lgl>  <chr>  
#> 1 F     no_overlap TRUE   NA     
#> 2 F     has_zero   TRUE   NA     
#> 3 M     no_overlap TRUE   NA     
#> 4 M     has_zero   TRUE   NA
```

#### Discussion

Supplying `by` overrides existing groups. Explicit `by = NULL` checks
all rows together, even for a grouped data frame.

The label and grouping columns use tidyselect: use bare names such as
`age`, combinations such as `c(country, year, sex)`, or helpers such as
[`starts_with()`](https://tidyselect.r-lib.org/reference/starts_with.html).
For names stored in character vectors, use
[`all_of()`](https://tidyselect.r-lib.org/reference/all_of.html):

``` r

label_column <- "age"
group_columns <- "sex"
df |>
  age_df_diagnose_values(
    age = all_of(label_column),
    by = all_of(group_columns),
    no_overlap = TRUE
  )
#> # A tibble: 2 × 4
#>   sex   condition  passed comment
#>   <chr> <chr>      <lgl>  <chr>  
#> 1 F     no_overlap TRUE   NA     
#> 2 M     no_overlap TRUE   NA
```

#### See Also

- [Check for gaps, overlaps, and other problems](#validate-labels)
- Troubleshooting: [Overlaps in a data frame with repeated age
  groups](https://bayesiandemography.github.io/agetime/articles/troubleshooting.html#overlap-df)

### Check labels with varying levels of detail

#### Problem

Your data have varying levels of detail. Some records use 5-year age
groups, some use broader groups such as `"15-64"`, and some have no age
information at all. You want to check that the labels fit together
consistently.

``` r

df <- tribble(
       ~age, ~count,
      "0-4",     12,
      "5-9",      9,
    "10-14",     11,
     "0-14",      3,
    "15-64",     40,
      "65+",      7,
      "15+",      2,
  "Missing",      1
)

df |>
  age_df_diagnose_values(
    age = age,
    no_overlap = TRUE
  )
#> # A tibble: 1 × 3
#>   condition  passed comment                                                
#>   <chr>      <lgl>  <chr>                                                  
#> 1 no_overlap FALSE  "Example of overlap among values: \"0-4\" and \"0-14\""
```

#### Solution

`agetime` describes varying levels of detail using a *reporting tree*.
In a reporting tree, broad age groups such as `"0-14"` divide exactly
into narrower ones, such as `"0-4"`, `"5-9"`, and `"10-14"`: for details
see
[`?reporting_trees`](https://bayesiandemography.github.io/agetime/reference/reporting_trees.md).

To check that labels form a reporting tree, use a function such as
[`age_df_diagnose_values()`](https://bayesiandemography.github.io/agetime/reference/age_df_diagnose_values.md)
with `valid_tree = TRUE`.

``` r

df |>
  age_df_diagnose_values(
    age = age,
    valid_tree = TRUE
  )
#> # A tibble: 1 × 3
#>   condition  passed comment
#>   <chr>      <lgl>  <chr>  
#> 1 valid_tree TRUE   NA
```

#### Discussion

Unlike `no_overlap`, `valid_tree` allows repeated labels.

The `valid_tree` check ignores totals, and does not check where the age
groups start or end. To check those too, add `no_total`, `has_zero`, or
`has_open_right`:

``` r

df |>
  age_df_diagnose_values(
    age = age,
    valid_tree = TRUE,
    no_total = TRUE,
    has_zero = TRUE,
    has_open_right = TRUE
  )
#> # A tibble: 4 × 3
#>   condition      passed comment
#>   <chr>          <lgl>  <chr>  
#> 1 no_total       TRUE   NA     
#> 2 has_open_right TRUE   NA     
#> 3 has_zero       TRUE   NA     
#> 4 valid_tree     TRUE   NA
```

#### See Also

- [`?reporting_trees`](https://bayesiandemography.github.io/agetime/reference/reporting_trees.md)
  for how reporting trees work
- [Check for gaps, overlaps, and other problems](#validate-labels)
- [Drop totals from a dataset](#drop-totals)

### Check the levels of a factor

#### Problem

Your labels are a factor, and you want to check the levels, including
levels that do not appear in the data.

#### Solution

Use the `diagnose_levels` or `assert_levels` functions.

``` r

cohort <- factor(
  c("2000-2005", "2005-2010"),
  levels = c("<2000", "2000-2005", "2005-2010")
)

cohort_diagnose_levels(
  cohort,
  no_overlap = TRUE,
  has_open_left = TRUE
)
#> $ok
#> [1] TRUE
#> 
#> $details
#> # A tibble: 2 × 3
#>   condition     passed comment
#>   <chr>         <lgl>  <chr>  
#> 1 no_overlap    TRUE   NA     
#> 2 has_open_left TRUE   NA
```

#### Discussion

The `diagnose_levels` and `assert_levels` functions throw an error if
`labels` is not a factor.

#### See Also

- [Check for gaps, overlaps, and other problems](#validate-labels)
- [Ensure that all age groups appear in a table](#all-levels)

### See the intervals implied by a set of labels

#### Problem

You are not sure how `agetime` is interpreting a set of labels. For
instance, does `"2020"` refer to the year starting in 2020 or the year
ending in 2020, and does `"2020-2024"` include 2024?

#### Solution

Use the `interval` functions, which describe each label using interval
notation.

``` r

age_interval(c("0", "1-4", "5-9", "100+"))
#> [1] "[0, 1)"     "[1, 5)"     "[5, 10)"    "[100, Inf)"

period_interval(c("2018", "2019", "2020-2025"))
#> [1] "[2018, 2019)" "[2019, 2020)" "[2020, 2025)"
```

To see how the interpretation changes, vary `interpret_single` and
`interpret_multi`.

``` r

## "2020" is the year ending in 2020
period_interval(
  c("2019", "2020"),
  interpret_single = "upper"
)
#> [1] "[2018, 2019)" "[2019, 2020)"

## "2020-2024" includes 2024
cohort_interval(
  c("2015-2019", "2020-2024"),
  interpret_multi = "below_upper"
)
#> [1] "[2015, 2020)" "[2020, 2025)"
```

#### Discussion

In interval notation, a square bracket means that the interval includes
the limit, and a round bracket means that the interval excludes it. Age
`"5-9"`, for instance, is `"[5, 10)"`, which includes people who have
reached their 5th birthday but not their 10th. The limit of an open
interval is written `-Inf` or `Inf`, as in `"[100, Inf)"`.

`agetime` functions can also read labels written in interval notation.

#### See Also

- [`?age_interval`](https://bayesiandemography.github.io/agetime/reference/age_lower.md),
  [`?period_interval`](https://bayesiandemography.github.io/agetime/reference/period_lower.md),
  and
  [`?cohort_interval`](https://bayesiandemography.github.io/agetime/reference/cohort_lower.md)
- The `lower`, `upper`, `width`, and `mid` functions
  (e.g. [`period_lower()`](https://bayesiandemography.github.io/agetime/reference/period_lower.md))
  return the limits, widths, and midpoints of intervals as numbers
- [Check for gaps, overlaps, and other problems](#validate-labels)
- Troubleshooting: [Labels created by
  `cut()`](https://bayesiandemography.github.io/agetime/articles/troubleshooting.html#cut-labels)

## Analyse data

### Filter rows by age, period, or cohort

#### Problem

You want to keep rows from your dataset for certain ages, periods, or
cohorts, and discard the rest. But the age, period, and cohort labels
are strings, so you can’t compare them with numbers.

#### Solution

Filter on lower or upper limits.

``` r

df <- tribble(
     ~age,     ~period, ~count,
   "0-14",      "2017",    100,
  "15-64",      "2033",    200,
    "65+",     "2050+",     50,
  "Total", "2020-2030",    350
)

df |>
  filter(
    age_lower(age) >= 15
  )
#> # A tibble: 2 × 3
#>   age   period count
#>   <chr> <chr>  <dbl>
#> 1 15-64 2033     200
#> 2 65+   2050+     50

df |>
  filter(
    period_upper(period) <= 2030
  )
#> # A tibble: 2 × 3
#>   age   period    count
#>   <chr> <chr>     <dbl>
#> 1 0-14  2017        100
#> 2 Total 2020-2030   350
```

#### See Also

- Use
  - [`age_is_total()`](https://bayesiandemography.github.io/agetime/reference/age_is_total.md),
  - [`period_is_total()`](https://bayesiandemography.github.io/agetime/reference/period_is_total.md),
    or
  - [`cohort_is_total()`](https://bayesiandemography.github.io/agetime/reference/cohort_is_total.md)

  to filter out totals, and use
  - [`age_is_missing()`](https://bayesiandemography.github.io/agetime/reference/age_is_missing.md),
  - [`period_is_missing()`](https://bayesiandemography.github.io/agetime/reference/period_is_missing.md),
    or
  - [`cohort_is_missing()`](https://bayesiandemography.github.io/agetime/reference/cohort_is_missing.md)

  to filter out not-stated or missing values.

### Drop totals from a dataset

#### Problem

Your dataset includes rows for totals, such as `"All ages"`, which you
want to remove.

#### Solution

Use
[`age_is_total()`](https://bayesiandemography.github.io/agetime/reference/age_is_total.md),
[`period_is_total()`](https://bayesiandemography.github.io/agetime/reference/period_is_total.md),
or
[`cohort_is_total()`](https://bayesiandemography.github.io/agetime/reference/cohort_is_total.md)
to identify rows with totals, and then filter.

``` r

df <- tribble(
     ~age, ~count,
   "0-14",     10,
  "15-64",     20,
    "65+",      5,
    "All",     35
)

df |>
  filter(
    !age_is_total(age)
  )
#> # A tibble: 3 × 2
#>   age   count
#>   <chr> <dbl>
#> 1 0-14     10
#> 2 15-64    20
#> 3 65+       5
```

#### Discussion

[`age_is_total()`](https://bayesiandemography.github.io/agetime/reference/age_is_total.md),
[`period_is_total()`](https://bayesiandemography.github.io/agetime/reference/period_is_total.md),
and
[`cohort_is_total()`](https://bayesiandemography.github.io/agetime/reference/cohort_is_total.md)
recognize synonyms for totals (e.g. `"all"`) and ignore case
(e.g. `"tOTaL"`).

#### See Also

- [Drop “Not stated” categories from a dataset](#drop-missing)

### Drop “Not stated” categories from a dataset

#### Problem

Your dataset includes rows where age, period, or cohort is not stated or
missing, and you want to remove them.

#### Solution

Use
[`age_is_missing()`](https://bayesiandemography.github.io/agetime/reference/age_is_missing.md),
[`period_is_missing()`](https://bayesiandemography.github.io/agetime/reference/period_is_missing.md),
or
[`cohort_is_missing()`](https://bayesiandemography.github.io/agetime/reference/cohort_is_missing.md)
to identify rows with not stated or missing and then filter.

``` r

df <- tribble(
        ~time, ~count,
       "2005",    100,
    "unknown",      2,
  "2005-2010",     55,
           NA,     12
)

df |>
  filter(
    !period_is_missing(time)
  )
#> # A tibble: 2 × 2
#>   time      count
#>   <chr>     <dbl>
#> 1 2005        100
#> 2 2005-2010    55
```

#### Discussion

[`age_is_missing()`](https://bayesiandemography.github.io/agetime/reference/age_is_missing.md),
[`period_is_missing()`](https://bayesiandemography.github.io/agetime/reference/period_is_missing.md),
and
[`cohort_is_missing()`](https://bayesiandemography.github.io/agetime/reference/cohort_is_missing.md)
look for `NA`s, but also for text equivalents, such as `"Not stated"`,
`"Don't know"` or `"n/a"`.

#### See Also

- [Drop totals from a dataset](#drop-totals)
- Troubleshooting: [Labels that can’t be interpreted end up as
  “Missing”](https://bayesiandemography.github.io/agetime/articles/troubleshooting.html#unparsed-missing)

### Order by age when working interactively

#### Problem

You are exploring a dataset interactively, and you want to sort on age,
but the age labels are sorted in alphabetical order.

``` r

df <- tribble(
  ~age_group, ~count,
       "5-9",     33,
       "0-4",      7,
     "10-14",     15
)

df |>
  arrange(age_group) ## "10-14" comes before "5-9"
#> # A tibble: 3 × 2
#>   age_group count
#>   <chr>     <dbl>
#> 1 0-4           7
#> 2 10-14        15
#> 3 5-9          33
```

#### Solution

Sort on lower limits.

``` r

df |>
  arrange(
    age_lower(age_group)
  )
#> # A tibble: 3 × 2
#>   age_group count
#>   <chr>     <dbl>
#> 1 0-4           7
#> 2 5-9          33
#> 3 10-14        15
```

#### Discussion

If you want to make the sorting behavior permanent, or if you need more
careful treatment of ties, missing values, and totals, then use
[`age_set_order()`](https://bayesiandemography.github.io/agetime/reference/age_set_order.md),
[`period_set_order()`](https://bayesiandemography.github.io/agetime/reference/period_set_order.md),
or
[`cohort_set_order()`](https://bayesiandemography.github.io/agetime/reference/cohort_set_order.md).

#### See Also

- [Create an age variable that sorts properly](#sort-age-permanently)

### Ensure that all age groups appear in a table

#### Problem

You are building a table. You want the table to show every age group,
including age groups with no observations.

``` r

df <- tribble(
     ~age, ~respondents,
    "0-4",           10,
  "10-14",           20,
    "0-4",            5
)

## omits "5-9" and "15-19"
df |>
  count(age, wt = respondents)
#> # A tibble: 2 × 2
#>   age       n
#>   <chr> <dbl>
#> 1 0-4      15
#> 2 10-14    20
```

#### Solution

Create the full set of age groups with a `labels` function, such as
[`age_labels_five()`](https://bayesiandemography.github.io/agetime/reference/age_labels.md),
and supply these labels to
[`age_set_levels()`](https://bayesiandemography.github.io/agetime/reference/age_set_levels.md).

``` r

all_ages <- age_labels_five(
  lower_first = 0,
  lower_last = 15,
  open_right = FALSE
)

df |>
  mutate(
    age = age_set_levels(age, to = all_ages)
  ) |>
  count(
    age,
    wt = respondents,
    .drop = FALSE
  )
#> # A tibble: 4 × 2
#>   age       n
#>   <fct> <dbl>
#> 1 0-4      15
#> 2 5-9       0
#> 3 10-14    20
#> 4 15-19     0
```

If your data already have one row per age group, use
[`complete()`](https://tidyr.tidyverse.org/reference/complete.html) from
the `tidyr` package to add rows for the missing age groups.

``` r

library(tidyr)

totals <- tribble(
     ~age, ~respondents,
    "0-4",           15,
  "10-14",           20
)

totals |>
  mutate(
    age = age_set_levels(age, to = all_ages)
  ) |>
  complete(
    age,
    fill = list(respondents = 0)
  )
#> # A tibble: 4 × 2
#>   age   respondents
#>   <fct>       <dbl>
#> 1 0-4            15
#> 2 5-9             0
#> 3 10-14          20
#> 4 15-19           0
```

By default,
[`complete()`](https://tidyr.tidyverse.org/reference/complete.html) puts
`NA` in the new rows. Supply zeros through `fill` only when a missing
row really means zero.

#### Discussion

Tidyverse functions such as
[`count()`](https://dplyr.tidyverse.org/reference/count.html) and
[`summarise()`](https://dplyr.tidyverse.org/reference/summarise.html)
drop unused levels by default.

``` r

df |>
  mutate(
    age = age_set_levels(age, to = all_ages)
  ) |>
  count(
    age,
    wt = respondents
  )
#> # A tibble: 2 × 2
#>   age       n
#>   <fct> <dbl>
#> 1 0-4      15
#> 2 10-14    20
```

To keep them, use `.drop = FALSE`, as in the Solution, or, with
[`summarise()`](https://dplyr.tidyverse.org/reference/summarise.html),
`group_by(.drop = FALSE)`.

The `to` argument in
[`age_set_levels()`](https://bayesiandemography.github.io/agetime/reference/age_set_levels.md)
can be a column from another dataset. Repeated labels in `to` are
ignored.

#### See Also

- [`period_set_levels()`](https://bayesiandemography.github.io/agetime/reference/period_set_levels.md)
  and
  [`cohort_set_levels()`](https://bayesiandemography.github.io/agetime/reference/cohort_set_levels.md)
  do the same for periods and cohorts
- [Create labels from scratch](#create-labels)
- [Adopt coarser age groups from another age
  variable](#recode-into-classification)

### Aggregate to broader age groups

#### Problem

Your data use one-year age groups, and you want to aggregate to
five-year age groups.

#### Solution

Convert to coarser labels, then aggregate.

``` r

deaths <- tribble(
  ~age, ~n,
   "0",  3,
   "1",  1,
   "2",  2,
   "5",  4,
   "6",  5,
  "10",  6,
  "11",  7
)

deaths |>
  mutate(age = age_coarsen_five(age)) |>
  count(age, wt = n)
#> # A tibble: 3 × 2
#>   age       n
#>   <fct> <dbl>
#> 1 0-4       6
#> 2 5-9       9
#> 3 10-14    13
```

#### Discussion

For irregular age groups, use
[`age_coarsen()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen.md).
To borrow categories from another set of labels, use
[`age_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen_to.md).
To aggregate to abridged life table ages, use
[`age_coarsen_life()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen_five.md).

#### See Also

- [Adopt coarser age groups from another age
  variable](#recode-into-classification)
- [`period_coarsen_five()`](https://bayesiandemography.github.io/agetime/reference/period_coarsen_five.md),
  [`cohort_coarsen_five()`](https://bayesiandemography.github.io/agetime/reference/cohort_coarsen_five.md)
- [`period_coarsen()`](https://bayesiandemography.github.io/agetime/reference/period_coarsen.md),
  [`cohort_coarsen()`](https://bayesiandemography.github.io/agetime/reference/cohort_coarsen.md)
- [`age_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen_to.md),
  [`period_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/period_coarsen_to.md),
  [`cohort_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/cohort_coarsen_to.md)

### Coarsen and aggregate before joining datasets

#### Problem

You have a deaths dataset and a population dataset. You want to join the
two datasets by country and age. There are two challenges:

1.  some of the age groups used in the population data are coarser
    (wider) than the age groups used in the deaths data, and
2.  age classifications vary across countries.

``` r

deaths <- tribble(
  ~country,    ~age, ~deaths,
       "A",   "0-4",       1,
       "A",   "5-9",       2,
       "A", "10-14",       3,
       "A", "15-19",       4,
       "B",   "0-9",       5,
       "B", "10-19",       6
)

population <- tribble(
  ~country,    ~age, ~population,
       "A",   "0-9",        2000,
       "A", "10-19",        1800,
       "B",   "0-9",        2200,
       "B", "10-19",        2100
)
```

#### Solution

Use
[`age_df_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/age_df_coarsen_to.md)
to recode the death age groups to match population age groups, within
each country. Then aggregate and join.

``` r

deaths |>
  age_df_coarsen_to(
    to = population,
    age = "age",
    by = "country"
  ) |>
  summarise(
    deaths = sum(deaths),
    .by = c(country, age)
  ) |>
  inner_join(
    population,
    by = c("country", "age")
  )
#> # A tibble: 4 × 4
#>   country age   deaths population
#>   <chr>   <chr>  <dbl>      <dbl>
#> 1 A       0-9        3       2000
#> 2 A       10-19      7       1800
#> 3 B       0-9        5       2200
#> 4 B       10-19      6       2100
```

#### Discussion

[`age_df_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/age_df_coarsen_to.md)
checks that, within each country, every death age group lies inside a
population age group, and that the death age groups within each
population age group cover it completely, so that, for instance, a
missing `"15-19"` row for country A gives an error, not an undercount
for `"10-19"`.

[`age_df_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/age_df_coarsen_to.md)
changes only the age labels. Death counts are not aggregated until the
call to
[`summarise()`](https://dplyr.tidyverse.org/reference/summarise.html).

#### See Also

- [Adopt coarser age groups from another age
  variable](#recode-into-classification)
- [Aggregate to broader age groups](#aggregate-to-broader-age-groups)
- [`period_df_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/period_df_coarsen_to.md),
  [`cohort_df_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/cohort_df_coarsen_to.md)
  perform the equivalent operations on period and cohort columns
- [`?age_df_coarsen_to`](https://bayesiandemography.github.io/agetime/reference/age_df_coarsen_to.md)
  explains how to match columns with different names, such as `"age"`
  and `"age_group"`

### Build a mapping between age groups

#### Problem

You have two age classifications, and you want a lookup table showing
how the age groups in one classification relate to the age groups in the
other.

#### Solution

Use
[`age_mapping()`](https://bayesiandemography.github.io/agetime/reference/age_mapping.md).

``` r

classif_fine <- age_labels_ten(
  lower_last = 60
)
classif_broad <- age_labels(
  breaks = c(0, 20, 60),
  open_right = TRUE
)

classif_fine
#> [1] "0-9"   "10-19" "20-29" "30-39" "40-49" "50-59" "60+"

classif_broad
#> [1] "0-19"  "20-59" "60+"

age_mapping(
  labels_x = classif_fine,
  labels_y = classif_broad,
  relation = "is_contained_in"
)
#> # A tibble: 7 × 2
#>   x     y    
#>   <chr> <chr>
#> 1 0-9   0-19 
#> 2 10-19 0-19 
#> 3 20-29 20-59
#> 4 30-39 20-59
#> 5 40-49 20-59
#> 6 50-59 20-59
#> 7 60+   60+
```

#### Discussion

Other possible values for `relation` are `"equals"`, `"contains"`, and
`"overlaps_with"`.

To represent the mapping as a matrix rather than a data frame, set
`format` to `"matrix"`.

``` r

age_mapping(
  labels_x = classif_fine,
  labels_y = classif_broad,
  relation = "is_contained_in",
  format = "matrix"
)
#>        y
#> x       0-19 20-59 60+
#>   0-9      1     0   0
#>   10-19    1     0   0
#>   20-29    0     1   0
#>   30-39    0     1   0
#>   40-49    0     1   0
#>   50-59    0     1   0
#>   60+      0     0   1
```

Totals and missing values are treated as categories in their own right.
A total contains, and overlaps with, every other category, including
missing values. A missing value matches other missing values, under
every relation, but is unrelated to any age group.

``` r

age_mapping(
  labels_x = c("0-4", "Not stated", "Total"),
  labels_y = c("0-9", "Missing", "Total"),
  relation = "is_contained_in"
)
#> # A tibble: 5 × 2
#>   x          y      
#>   <chr>      <chr>  
#> 1 0-4        0-9    
#> 2 Not stated Missing
#> 3 0-4        Total  
#> 4 Not stated Total  
#> 5 Total      Total
```

#### See Also

- [Adopt coarser age groups from another age
  variable](#recode-into-classification)
- [Aggregate to broader age groups](#aggregate-to-broader-age-groups)
- [`period_mapping()`](https://bayesiandemography.github.io/agetime/reference/period_mapping.md),
  [`cohort_mapping()`](https://bayesiandemography.github.io/agetime/reference/cohort_mapping.md)
- [`age_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen_to.md)
  converts labels to a coarser classification

### Use age, period, or cohort on the x-axis of a plot

#### Problem

You want to construct a plot with age, period, or cohort on the x-axis.
But plots that use non-numeric age, period, or cohort labels on the
x-axis often look terrible, and get categories in the wrong order.

``` r

df <- tibble(
  age = age_labels_five(),
  rate = 10 + 0.1 * (1:21)^2 + rnorm(21)
)

ggplot(df, aes(x = age, y = rate)) +
  geom_point()
```

![](cookbook_files/figure-html/mid-plot-problem-1.png)

#### Solution

Convert age, period, or cohort to a continuous variable by using
[`age_mid()`](https://bayesiandemography.github.io/agetime/reference/age_lower.md),
[`period_mid()`](https://bayesiandemography.github.io/agetime/reference/period_lower.md),
or
[`cohort_mid()`](https://bayesiandemography.github.io/agetime/reference/cohort_lower.md).

``` r

ggplot(df, aes(x = age_mid(age), y = rate)) +
  geom_line()
```

![](cookbook_files/figure-html/mid-plot-solution-1.png)

#### See Also

- [Create an age variable that sorts properly](#sort-age-permanently)
- [`period_mid()`](https://bayesiandemography.github.io/agetime/reference/period_lower.md),
  [`cohort_mid()`](https://bayesiandemography.github.io/agetime/reference/cohort_lower.md)

### Calculate annual rates

#### Problem

Your data use multi-year periods, and you want annual rates.

#### Solution

Use
[`period_width()`](https://bayesiandemography.github.io/agetime/reference/period_lower.md).

``` r

df <- tribble(
      ~period, ~departures,
  "2010-2020",        2000,
  "2020-2023",          50,
  "2023-2030",        3000
)

df |>
  mutate(
    n_year = period_width(period),
    annual_rate = departures / n_year
  )
#> # A tibble: 3 × 4
#>   period    departures n_year annual_rate
#>   <chr>          <dbl>  <dbl>       <dbl>
#> 1 2010-2020       2000     10       200  
#> 2 2020-2023         50      3        16.7
#> 3 2023-2030       3000      7       429.
```

#### Discussion

The width of an open interval is `Inf`.

#### See Also

- [Use age, period, or cohort on the x-axis of a plot](#plot-nicer)
- [`age_width()`](https://bayesiandemography.github.io/agetime/reference/age_lower.md),
  [`cohort_width()`](https://bayesiandemography.github.io/agetime/reference/cohort_lower.md)

## Write functions that use agetime

### Check labels inside your own function

#### Problem

You are writing a function, possibly for your own package, that takes a
data frame and uses an `agetime` function to check its age group labels.
You want error messages to refer to your function and your user’s data
frame. You do not want error messages to refer to `agetime` functions
and their arguments, since your users do not interact with these
functions directly.

#### Solution

Pass the column on with `{{ }}`, and supply `data_arg` and `call`.

``` r

check_deaths <- function(data, age, by) {
  data_arg <- rlang::caller_arg(data)
  call <- rlang::current_env()
  if (missing(by)) {
    age_df_assert_values(
      data,
      age = {{ age }},
      no_overlap = TRUE,
      data_arg = data_arg,
      call = call
    )
  } else {
    age_df_assert_values(
      data,
      age = {{ age }},
      by = {{ by }},
      no_overlap = TRUE,
      data_arg = data_arg,
      call = call
    )
  }
  invisible(data)
}

deaths <- tribble(
   ~age, ~sex, ~count,
  "0-4",  "F",      3,
  "5-9",  "F",      1,
  "0-4",  "M",      4,
  "5-9",  "M",      2
)
```

Errors refer to `check_deaths()` and to `deaths`:

``` r

check_deaths(deaths, age)
#> Error in `check_deaths()`:
#> ! Age group labels in `deaths$age` overlap.
#> ✖ Example of overlap among values: "0-4" appears 2 times.
```

Grouping works through `by` or through
[`group_by()`](https://dplyr.tidyverse.org/reference/group_by.html):

``` r

check_deaths(deaths, age, by = sex)

deaths |>
  group_by(sex) |>
  check_deaths(age)
```

#### Discussion

When you supply `call`, error messages name your function and omit hints
about `agetime` functions. When you supply `data_arg`, error messages
name your user’s data frame, rather than `data`.

Pass `by` on only when your user supplies it. Writing `by = {{ by }}`
when `by` is missing counts as supplying `by`, so groups created with
[`group_by()`](https://dplyr.tidyverse.org/reference/group_by.html) are
ignored.

#### See Also

- [Check labels within groups of a data frame](#validate-labels-groups)
- [`age_df_assert_values()`](https://bayesiandemography.github.io/agetime/reference/age_df_diagnose_values.md),
  [`period_df_assert_values()`](https://bayesiandemography.github.io/agetime/reference/period_df_diagnose_values.md),
  [`cohort_df_assert_values()`](https://bayesiandemography.github.io/agetime/reference/cohort_df_diagnose_values.md)

### Check that data suit a calculation

#### Problem

You are writing a function that carries out a calculation, such as
converting mortality rates to probabilities of dying. You want your
function to check its inputs before calculating.

#### Solution

Call
[`age_df_assert_values()`](https://bayesiandemography.github.io/agetime/reference/age_df_diagnose_values.md)
to check that the data meet the conditions required by the calculations.

``` r

add_qx <- function(data, age, mx) {
  age_df_assert_values(
    data,
    age = {{ age }},
    no_total = TRUE,
    no_missing = TRUE,
    data_arg = rlang::caller_arg(data),
    call = rlang::current_env()
  )
  n <- age_width(pull(data, {{ age }}))
  mutate(
    data,
    qx = ifelse(is.finite(n), n * {{ mx }} / (1 + 0.5 * n * {{ mx }}), 1)
  )
}

rates <- tribble(
     ~age,     ~mx,
      "0",   0.005,
    "1-4",  0.0003,
   "5-64",   0.002,
    "65+",    0.05
)

add_qx(rates, age, mx)
#> # A tibble: 4 × 3
#>   age       mx      qx
#>   <chr>  <dbl>   <dbl>
#> 1 0     0.005  0.00499
#> 2 1-4   0.0003 0.00120
#> 3 5-64  0.002  0.113  
#> 4 65+   0.05   1
```

If the data include a total, or a missing value for age, `add_qx()`
gives an error.

``` r

rates_total <- rates |>
  add_row(age = "Total", mx = 0.004)
add_qx(rates_total, age, mx)
#> Error in `add_qx()`:
#> ! Age group labels in `rates_total$age` include a total.
#> ✖ Example among values: "Total".
```

#### Discussion

Without the call to
[`age_df_assert_values()`](https://bayesiandemography.github.io/agetime/reference/age_df_diagnose_values.md),
`add_qx()` would give the total a probability of dying of 1, and nothing
would show that the result was wrong.

#### See Also

- [Check labels inside your own function](#check-in-function)
- [Check for gaps, overlaps, and other problems](#validate-labels)
- [`age_df_diagnose_values()`](https://bayesiandemography.github.io/agetime/reference/age_df_diagnose_values.md)
  reports on every check, without giving an error
- The `poputils` package does full life-table calculations

### Control how your function reads period labels

#### Problem

You are writing a function that reads period labels supplied by users. A
label such as `"2015-2019"` can be read in two ways, and you need to
decide how your function handles it.

``` r

annual_average <- function(count, period) {
  width <- period_width(
    period,
    x_arg = rlang::caller_arg(period),
    call = rlang::current_env()
  )
  count / width
}

deaths <- c(500, 520)
periods <- c("2015-2019", "2020-2024")

## four-year periods, or five-year periods?
annual_average(deaths, periods)
#> Interpreting "2015-2019" as [2015, 2019), which has width 4.
#> [1] 125 130
```

#### Solution

If users are guaranteed to follow a particular convention, then build
that convention into your function.

``` r

annual_average <- function(count, period) {
  interpret_multi <- "below_upper" # all our data use this convention
  width <- period_width(
    period,
    interpret_multi = interpret_multi,
    x_arg = rlang::caller_arg(period),
    call = rlang::current_env()
  )
  count / width
}

annual_average(deaths, periods)
#> [1] 100 104
```

Otherwise, give your function an `interpret_multi` argument, and pass it
on to
[`period_width()`](https://bayesiandemography.github.io/agetime/reference/period_lower.md).

``` r

annual_average <- function(count, period, interpret_multi = NULL) {
  width <- period_width(
    period,
    interpret_multi = interpret_multi,
    x_arg = rlang::caller_arg(period),
    call = rlang::current_env()
  )
  count / width
}

annual_average(deaths, periods, interpret_multi = "below_upper")
#> [1] 100 104
```

#### Discussion

If your users’ labels include single years, such as `"2020"`, consider
passing on `interpret_single` as well.

#### See Also

- [Check labels inside your own function](#check-in-function)
- [See the intervals implied by a set of labels](#see-intervals)
- Troubleshooting: [Labels that can’t be interpreted end up as
  “Missing”](https://bayesiandemography.github.io/agetime/articles/troubleshooting.html#unparsed-missing)
