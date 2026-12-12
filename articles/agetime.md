# Get started

`agetime` makes it easier to work with age, period, and cohort labels.
It helps with tasks such as sorting, manipulating, and checking.

## Infer intervals from labels

Given a vector of age group labels, extract lower limits, upper limits,
midpoints, and widths:

``` r

library(agetime)

x <- c("0", "1-4", "5-9", "10+")
age_lower(x)
#> [1]  0  1  5 10
age_upper(x)
#> [1]   1   5  10 Inf
age_mid(x)
#> [1]  0.5  3.0  7.5 12.5
age_width(x)
#> [1]   1   4   5 Inf
```

Use the lower limit to filter rows:

``` r

library(dplyr, warn.conflicts = FALSE)

df <- tibble(
  age   = c("0-14", "15-64", "65+"),
  count = c(100, 200, 50)
)

df |>
  filter(age_lower(age) >= 15)
#> # A tibble: 2 × 2
#>   age   count
#>   <chr> <dbl>
#> 1 15-64   200
#> 2 65+      50
```

## Find special labels

`agetime` knows about totals, subtotals, missing values, and open
intervals.

``` r

df <- tibble(
  period = c("<2000", "2000-2010", "2010-2015", "2015+", "Missing", "Total"),
  count  = c(5, 2, 6, 4, 1, 18)
)

df |>
  filter(!period_is_total(period), !period_is_missing(period))
#> # A tibble: 4 × 2
#>   period    count
#>   <chr>     <dbl>
#> 1 <2000         5
#> 2 2000-2010     2
#> 3 2010-2015     6
#> 4 2015+         4

df |>
  filter(period_is_open_left(period) | period_is_open_right(period))
#> # A tibble: 2 × 2
#>   period count
#>   <chr>  <dbl>
#> 1 <2000      5
#> 2 2015+      4
```

## Standardize messy labels

[`age_standard()`](https://bayesiandemography.github.io/agetime/reference/age_standard.md)
converts labels to a standard format, including labels for totals and
missing values:

``` r

x <- c("5to9", "10--14", "Infants", "100plus", "Not stated", "ALL AGES")
age_standard(x)
#> [1] "5-9"     "10-14"   "0"       "100+"    "Missing" "Total"
```

## Create a regular series of labels

The `cohort_labels` functions generate labels from scratch.

``` r

cohort_labels_five(lower_first = 2000, lower_last = 2015)
#> [1] "2000-2005" "2005-2010" "2010-2015" "2015-2020"
```

## Manipulate levels

Use the `age_coarsen` functions to convert to wider age groups.

``` r

x <- c("0-4", "5-9", "10-14", "50-54")
age_coarsen(x, breaks = c(0, 15, 55))
#> [1] 0-14  0-14  0-14  15-54
#> Levels: 0-14 15-54
age_coarsen_ten(x)
#> [1] 0-9   0-9   10-19 50-59
#> Levels: 0-9 10-19 50-59
```

[`age_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen_to.md)
coarsens to an existing set of labels:

``` r

age_coarsen_to(x, to = c("0-14", "15-64", "65+"))
#> [1] 0-14  0-14  0-14  15-64
#> Levels: 0-14 15-64 65+
```

[`age_set_levels()`](https://bayesiandemography.github.io/agetime/reference/age_set_levels.md)
makes an existing set of labels the levels, so that tables show age
groups with no observations:

``` r

all_ages <- age_labels_ten(lower_last = 50, open_right = FALSE)
x |>
  age_coarsen_ten() |>
  age_set_levels(to = all_ages) |>
  table()
#> 
#>   0-9 10-19 20-29 30-39 40-49 50-59 
#>     2     1     0     0     0     1
```

Use functions such as
[`age_coarsen_life()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen_five.md)
to work with age groups used in abridged life tables (`"0"`, `"1-4"`,
`"5-9"`, …).

## Check and assert

Check observed period labels in a data frame, optionally within groups:

``` r

lab <- period_labels_five(
  lower_first = 2000,
  lower_last = 2020
)
period_df_diagnose_values(
  data.frame(period = lab),
  period = period,
  no_overlap = TRUE,
  no_gap = TRUE,
  no_open_right = TRUE
)
#> # A tibble: 3 × 3
#>   condition     passed comment
#>   <chr>         <lgl>  <chr>  
#> 1 no_overlap    TRUE   NA     
#> 2 no_gap        TRUE   NA     
#> 3 no_open_right TRUE   NA
```

## Reporting trees

Datasets often mix together data with varying levels of detail.

``` r

df <- tribble(
  ~age,      ~count,
  "Total",      925,
  "15+",        750,
  "0-4",         50,
  "Missing",     10,
  "0-14",       165,
  "10-14",       60,
  "15-64",      600,
  "5-9",         55,
  "65+",        150
)
```

`agetime` calls mixed labels a ‘reporting tree’ and contains functions
for working with them. For instance,

``` r

df |>
  mutate(age = age_set_order_tree(age)) |>
  arrange(age)
#> # A tibble: 9 × 2
#>   age     count
#>   <fct>   <dbl>
#> 1 0-4        50
#> 2 5-9        55
#> 3 10-14      60
#> 4 15-64     600
#> 5 65+       150
#> 6 0-14      165
#> 7 15+       750
#> 8 Missing    10
#> 9 Total     925

df |>
  filter(age_is_subtotal(age))
#> # A tibble: 2 × 2
#>   age   count
#>   <chr> <dbl>
#> 1 15+     750
#> 2 0-14    165
```

## Create mappings

[`age_mapping()`](https://bayesiandemography.github.io/agetime/reference/age_mapping.md)
builds a mapping between sets of labels.

``` r

labels_x <- c("10--14", "0--9")
labels_y <- c("0-4", "5-9", "10-14")
age_mapping(
  labels_x,
  labels_y,
  relation = "contains",
  format = "matrix"
)
#>         y
#> x        0-4 5-9 10-14
#>   10--14   0   0     1
#>   0--9     1   1     0
```

## Complete list of functions in agetime

**Extract lower limits, upper limits, widths, midpoints, intervals**

| Age | Period | Cohort |
|----|----|----|
| [`age_lower()`](https://bayesiandemography.github.io/agetime/reference/age_lower.md) | [`period_lower()`](https://bayesiandemography.github.io/agetime/reference/period_lower.md) | [`cohort_lower()`](https://bayesiandemography.github.io/agetime/reference/cohort_lower.md) |
| [`age_upper()`](https://bayesiandemography.github.io/agetime/reference/age_lower.md) | [`period_upper()`](https://bayesiandemography.github.io/agetime/reference/period_lower.md) | [`cohort_upper()`](https://bayesiandemography.github.io/agetime/reference/cohort_lower.md) |
| [`age_width()`](https://bayesiandemography.github.io/agetime/reference/age_lower.md) | [`period_width()`](https://bayesiandemography.github.io/agetime/reference/period_lower.md) | [`cohort_width()`](https://bayesiandemography.github.io/agetime/reference/cohort_lower.md) |
| [`age_mid()`](https://bayesiandemography.github.io/agetime/reference/age_lower.md) | [`period_mid()`](https://bayesiandemography.github.io/agetime/reference/period_lower.md) | [`cohort_mid()`](https://bayesiandemography.github.io/agetime/reference/cohort_lower.md) |
| [`age_interval()`](https://bayesiandemography.github.io/agetime/reference/age_lower.md) | [`period_interval()`](https://bayesiandemography.github.io/agetime/reference/period_lower.md) | [`cohort_interval()`](https://bayesiandemography.github.io/agetime/reference/cohort_lower.md) |

**Identify open intervals, totals, and missing values**

| Age | Period | Cohort |
|----|----|----|
|  | [`period_is_open_left()`](https://bayesiandemography.github.io/agetime/reference/period_is_open_left.md) | [`cohort_is_open_left()`](https://bayesiandemography.github.io/agetime/reference/cohort_is_open_left.md) |
| [`age_is_open_right()`](https://bayesiandemography.github.io/agetime/reference/age_is_open_right.md) | [`period_is_open_right()`](https://bayesiandemography.github.io/agetime/reference/period_is_open_left.md) | [`cohort_is_open_right()`](https://bayesiandemography.github.io/agetime/reference/cohort_is_open_left.md) |
| [`age_is_total()`](https://bayesiandemography.github.io/agetime/reference/age_is_total.md) | [`period_is_total()`](https://bayesiandemography.github.io/agetime/reference/period_is_total.md) | [`cohort_is_total()`](https://bayesiandemography.github.io/agetime/reference/cohort_is_total.md) |
| [`age_is_missing()`](https://bayesiandemography.github.io/agetime/reference/age_is_missing.md) | [`period_is_missing()`](https://bayesiandemography.github.io/agetime/reference/period_is_missing.md) | [`cohort_is_missing()`](https://bayesiandemography.github.io/agetime/reference/cohort_is_missing.md) |
| [`age_is_subtotal()`](https://bayesiandemography.github.io/agetime/reference/age_is_subtotal.md) | [`period_is_subtotal()`](https://bayesiandemography.github.io/agetime/reference/period_is_subtotal.md) | [`cohort_is_subtotal()`](https://bayesiandemography.github.io/agetime/reference/cohort_is_subtotal.md) |

**Use `agetime` default format**

| Age | Period | Cohort |
|----|----|----|
| [`age_standard()`](https://bayesiandemography.github.io/agetime/reference/age_standard.md) | [`period_standard()`](https://bayesiandemography.github.io/agetime/reference/period_standard.md) | [`cohort_standard()`](https://bayesiandemography.github.io/agetime/reference/cohort_standard.md) |

**Coarsen intervals**

| Age | Period | Cohort |
|----|----|----|
| [`age_coarsen()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen.md) | [`period_coarsen()`](https://bayesiandemography.github.io/agetime/reference/period_coarsen.md) | [`cohort_coarsen()`](https://bayesiandemography.github.io/agetime/reference/cohort_coarsen.md) |
| [`age_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen_to.md) | [`period_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/period_coarsen_to.md) | [`cohort_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/cohort_coarsen_to.md) |
| [`age_coarsen_five()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen_five.md) | [`period_coarsen_five()`](https://bayesiandemography.github.io/agetime/reference/period_coarsen_five.md) | [`cohort_coarsen_five()`](https://bayesiandemography.github.io/agetime/reference/cohort_coarsen_five.md) |
| [`age_coarsen_ten()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen_five.md) | [`period_coarsen_ten()`](https://bayesiandemography.github.io/agetime/reference/period_coarsen_five.md) | [`cohort_coarsen_ten()`](https://bayesiandemography.github.io/agetime/reference/cohort_coarsen_five.md) |
| [`age_coarsen_life()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen_five.md) |  |  |

**Coarsen a column in a data frame**

| Age | Period | Cohort |
|----|----|----|
| [`age_df_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/age_df_coarsen_to.md) | [`period_df_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/period_df_coarsen_to.md) | [`cohort_df_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/cohort_df_coarsen_to.md) |

**Continue series**

| Age | Period | Cohort |
|----|----|----|
| [`age_extend()`](https://bayesiandemography.github.io/agetime/reference/age_extend.md) | [`period_extend()`](https://bayesiandemography.github.io/agetime/reference/period_extend.md) | [`cohort_extend()`](https://bayesiandemography.github.io/agetime/reference/cohort_extend.md) |

**Define open intervals**

| Age | Period | Cohort |
|----|----|----|
|  | [`period_set_open_left()`](https://bayesiandemography.github.io/agetime/reference/period_set_open_left.md) | [`cohort_set_open_left()`](https://bayesiandemography.github.io/agetime/reference/cohort_set_open_left.md) |
| [`age_set_open_right()`](https://bayesiandemography.github.io/agetime/reference/age_set_open_right.md) | [`period_set_open_right()`](https://bayesiandemography.github.io/agetime/reference/period_set_open_left.md) | [`cohort_set_open_right()`](https://bayesiandemography.github.io/agetime/reference/cohort_set_open_left.md) |

**Use an existing set of labels as levels**

| Age | Period | Cohort |
|----|----|----|
| [`age_set_levels()`](https://bayesiandemography.github.io/agetime/reference/age_set_levels.md) | [`period_set_levels()`](https://bayesiandemography.github.io/agetime/reference/period_set_levels.md) | [`cohort_set_levels()`](https://bayesiandemography.github.io/agetime/reference/cohort_set_levels.md) |

**Put levels in order**

| Age | Period | Cohort |
|----|----|----|
| [`age_set_order()`](https://bayesiandemography.github.io/agetime/reference/age_set_order.md) | [`period_set_order()`](https://bayesiandemography.github.io/agetime/reference/period_set_order.md) | [`cohort_set_order()`](https://bayesiandemography.github.io/agetime/reference/cohort_set_order.md) |
| [`age_set_order_tree()`](https://bayesiandemography.github.io/agetime/reference/age_set_order_tree.md) | [`period_set_order_tree()`](https://bayesiandemography.github.io/agetime/reference/period_set_order_tree.md) | [`cohort_set_order_tree()`](https://bayesiandemography.github.io/agetime/reference/cohort_set_order_tree.md) |

**Create new labels**

| Age | Period | Cohort |
|----|----|----|
| [`age_labels()`](https://bayesiandemography.github.io/agetime/reference/age_labels.md) | [`period_labels()`](https://bayesiandemography.github.io/agetime/reference/period_labels.md) | [`cohort_labels()`](https://bayesiandemography.github.io/agetime/reference/cohort_labels.md) |
| [`age_labels_one()`](https://bayesiandemography.github.io/agetime/reference/age_labels.md) | [`period_labels_one()`](https://bayesiandemography.github.io/agetime/reference/period_labels.md) | [`cohort_labels_one()`](https://bayesiandemography.github.io/agetime/reference/cohort_labels.md) |
| [`age_labels_five()`](https://bayesiandemography.github.io/agetime/reference/age_labels.md) | [`period_labels_five()`](https://bayesiandemography.github.io/agetime/reference/period_labels.md) | [`cohort_labels_five()`](https://bayesiandemography.github.io/agetime/reference/cohort_labels.md) |
| [`age_labels_ten()`](https://bayesiandemography.github.io/agetime/reference/age_labels.md) | [`period_labels_ten()`](https://bayesiandemography.github.io/agetime/reference/period_labels.md) | [`cohort_labels_ten()`](https://bayesiandemography.github.io/agetime/reference/cohort_labels.md) |
| [`age_labels_life()`](https://bayesiandemography.github.io/agetime/reference/age_labels.md) |  |  |
| [`age_labels_tree()`](https://bayesiandemography.github.io/agetime/reference/age_labels_tree.md) | [`period_labels_tree()`](https://bayesiandemography.github.io/agetime/reference/period_labels_tree.md) | [`cohort_labels_tree()`](https://bayesiandemography.github.io/agetime/reference/cohort_labels_tree.md) |

**Check factor levels**

| Age | Period | Cohort |
|----|----|----|
| [`age_diagnose_levels()`](https://bayesiandemography.github.io/agetime/reference/age_diagnose_levels.md) | [`period_diagnose_levels()`](https://bayesiandemography.github.io/agetime/reference/period_diagnose_levels.md) | [`cohort_diagnose_levels()`](https://bayesiandemography.github.io/agetime/reference/cohort_diagnose_levels.md) |
| [`age_assert_levels()`](https://bayesiandemography.github.io/agetime/reference/age_diagnose_levels.md) | [`period_assert_levels()`](https://bayesiandemography.github.io/agetime/reference/period_diagnose_levels.md) | [`cohort_assert_levels()`](https://bayesiandemography.github.io/agetime/reference/cohort_diagnose_levels.md) |

**Check observed values in a data frame**

| Age | Period | Cohort |
|----|----|----|
| [`age_df_diagnose_values()`](https://bayesiandemography.github.io/agetime/reference/age_df_diagnose_values.md) | [`period_df_diagnose_values()`](https://bayesiandemography.github.io/agetime/reference/period_df_diagnose_values.md) | [`cohort_df_diagnose_values()`](https://bayesiandemography.github.io/agetime/reference/cohort_df_diagnose_values.md) |
| [`age_df_assert_values()`](https://bayesiandemography.github.io/agetime/reference/age_df_diagnose_values.md) | [`period_df_assert_values()`](https://bayesiandemography.github.io/agetime/reference/period_df_diagnose_values.md) | [`cohort_df_assert_values()`](https://bayesiandemography.github.io/agetime/reference/cohort_df_diagnose_values.md) |

**Create mappings between labels**

| Age | Period | Cohort |
|----|----|----|
| [`age_mapping()`](https://bayesiandemography.github.io/agetime/reference/age_mapping.md) | [`period_mapping()`](https://bayesiandemography.github.io/agetime/reference/period_mapping.md) | [`cohort_mapping()`](https://bayesiandemography.github.io/agetime/reference/cohort_mapping.md) |

## More information

- [`?agetime`](https://bayesiandemography.github.io/agetime/reference/agetime-package.md):
  List of functions, with links to help
- [`?reporting_trees`](https://bayesiandemography.github.io/agetime/reference/reporting_trees.md):
  Mixing labels with different levels of detail
- [`?life_table_ages`](https://bayesiandemography.github.io/agetime/reference/life_table_ages.md):
  Age groups for abridged life tables
- [Cookbook](https://bayesiandemography.github.io/agetime/articles/cookbook.md):
  Suggestions for common label-related tasks
- [Troubleshooting](https://bayesiandemography.github.io/agetime/articles/troubleshooting.md):
  Solutions to common problems
- Package website: <https://bayesiandemography.github.io/agetime/>
