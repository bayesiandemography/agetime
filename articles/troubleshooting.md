# Troubleshooting

This vignette describes errors and difficulties you might encounter when
using `agetime`, and suggests solutions.

``` r

library(agetime)
library(dplyr, warn.conflicts = FALSE)
```

## Reading labels

### “Can’t interpret labels”

#### Problem

A label is in a format that `agetime` does not recognize.

``` r

x <- c("0-4", "5-9", "Everything", "85+ (a)")
age_standard(x)
#> Error in `age_standard()`:
#> ! Can't interpret labels in `x`.
#> ✖ Can't interpret 2 labels: "Everything" and "85+ (a)".
```

#### Solution

The error message lists the labels that cannot be interpreted. Clean
these labels before passing them to
[`age_standard()`](https://bayesiandemography.github.io/agetime/reference/age_standard.md).

``` r

x_clean <- x
x_clean[x_clean == "Everything"] <- "Total"
x_clean[x_clean == "85+ (a)"] <- "85+"
age_standard(x_clean)
#> [1] "0-4"   "5-9"   "Total" "85+"
```

#### Discussion

`agetime` recognizes many common formats, including:

- ranges such as `"5-9"`, `"5 to 9"`, `"5--9"`, and `"5-9 years"`;
- open age groups such as `"85+"`, `"85 and over"`, `"85 or more"`,
  `"85 years and older"`, and `"85 & over"`;
- age groups starting at 0, such as `"Under 5"`, `"less than 5"`,
  `"<5"`, and `"Infant"`;
- ages from 0 up to and including a stated age, such as `"5 or younger"`
  and `"5 and younger"`, which become `"0-5"`;
- interval notation such as `"[0,5)"` and `"[85,Inf)"`;
- totals such as `"Total"` and `"All ages"`; and
- missing values such as `"Not stated"`, `"Unknown"`, and
  `"Age not stated"`.

Case, spaces, and leading zeros are ignored.

### Labels that can’t be interpreted end up as “Missing”

#### Problem

You set `interpret_fail` to `"silent"` to get past labels that `agetime`
can’t interpret. Later, counts for those labels turn up in the
`"Missing"` category.

``` r

df <- tribble(
          ~age, ~count,
         "0-4",     10,
         "5-9",     20,
     "10+ (a)",     15,
  "Not stated",      5
)

df_std <- df |>
  mutate(
    age = age_standard(
      labels = age,
      interpret_fail = "silent"
    )
  )
df_std
#> # A tibble: 4 × 2
#>   age     count
#>   <chr>   <dbl>
#> 1 0-4        10
#> 2 5-9        20
#> 3 NA         15
#> 4 Missing     5

## the 15 people aged "10+ (a)" are counted as missing
df_std |>
  mutate(
    age = age_coarsen(
      labels = age,
      breaks = c(0, 10)
    )
  ) |>
  count(age, wt = count)
#> # A tibble: 2 × 2
#>   age         n
#>   <fct>   <dbl>
#> 1 0-9        30
#> 2 Missing    20
```

#### Solution

Keep the default, `interpret_fail = "error"`, and clean the labels
before passing them to `agetime`, as described in [“Can’t interpret
labels”](#cant-interpret-labels).

``` r

df_clean <- df
df_clean$age[df_clean$age == "10+ (a)"] <- "10+"

df_clean |>
  mutate(
    age = age_coarsen(
      labels = age,
      breaks = c(0, 10)
    )
  ) |>
  count(age, wt = count)
#> # A tibble: 3 × 2
#>   age         n
#>   <fct>   <dbl>
#> 1 0-9        30
#> 2 10+        15
#> 3 Missing     5
```

#### Discussion

When `interpret_fail` is `"warn"` or `"silent"`, labels that can’t be
interpreted become `NA`. However, a label can also be `NA` because the
original data never supplied one. After the call, the two can’t be told
apart. In production code, keep the default, `interpret_fail = "error"`,
and clean any labels that can’t be interpreted.

### Labels created by `cut()`

#### Problem

Your labels were created by [`cut()`](https://rdrr.io/r/base/cut.html),
and `agetime` gives a message about reading them.

``` r

df <- tribble(
  ~age_years, ~count,
           3,     10,
           5,     20,
           7,     15
) |>
  mutate(
    age = cut(
      x = age_years,
      breaks = c(0, 5, 10)
    )
  )

df |>
  mutate(age = age_standard(age))
#> Reading "(0,5]" as [0, 5).
#> • For whole numbers, "(0,5]" covers 1 to 5.
#> ℹ Use `age_standard()` to convert the labels once, so the message is not
#>   repeated?
#> # A tibble: 3 × 3
#>   age_years count age  
#>       <dbl> <dbl> <fct>
#> 1         3    10 0-4  
#> 2         5    20 0-4  
#> 3         7    15 5-9
```

[`cut()`](https://rdrr.io/r/base/cut.html) labels its groups using
interval notation. By default, the groups include their upper limit, so
that `"(0,5]"` contains 3 and 5. `agetime` reads `"(0,5]"` as `[0, 5)`,
and so puts someone aged 5 in `"0-4"`.

#### Solution

If you must use [`cut()`](https://rdrr.io/r/base/cut.html), set
`right = FALSE`, so that groups include their lower limits.

``` r

df |>
  mutate(
    age = cut(
      x = age_years,
      breaks = c(0, 5, 10),
      right = FALSE
    )
  ) |>
  mutate(age = age_standard(age))
#> # A tibble: 3 × 3
#>   age_years count age  
#>       <dbl> <dbl> <fct>
#> 1         3    10 0-4  
#> 2         5    20 5-9  
#> 3         7    15 5-9
```

Alternatively, use an `agetime` function such as
[`age_coarsen_five()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen_five.md).

``` r

df |>
  mutate(
    age = age_coarsen_five(
      labels = age_years
    )
  )
#> # A tibble: 3 × 3
#>   age_years count age  
#>       <dbl> <dbl> <fct>
#> 1         3    10 0-4  
#> 2         5    20 5-9  
#> 3         7    15 5-9
```

#### Discussion

`agetime` treats ages, periods, and cohorts as continuous. In continuous
time, `"(0,5]"` and `"[0,5)"` differ only at their limits, so `agetime`
reads all bracket forms as `[a, b)`. With whole numbers, however, the
bracket forms describe different groups. `agetime` functions give a
message when they read interval labels whose brackets differ from
`[a,b)`.

#### See Also

- Cookbook: [Convert lower limits to age group
  labels](https://bayesiandemography.github.io/agetime/articles/cookbook.html#lower-limits)

### One-year periods written as ranges

#### Problem

A period label such as `"2020-2021"` gives an error.

``` r

period_standard("2020-2021")
#> Error in `period_standard()`:
#> ! Can't interpret labels in `"2020-2021"`.
#> ✖ Label "2020-2021" describes a one-year period.
#> • With `interpret_multi` = "at_upper", "2020-2021" is the interval [2020,
#>   2021).
#> • Write one-year periods as a single year, e.g. "2020"?
#> ℹ Or set `interpret_multi` to "below_upper" if "2020-2021" is meant to be two
#>   years?
```

#### Solution

By default, period and cohort functions read `"2020-2021"` as the
interval from the start of 2020 to the start of 2021, which is a single
year. `agetime` expects single years to be written as one number, such
as `"2020"`. If `"2020-2021"` denotes the two-year period consisting of
the years 2020 and 2021, then set `interpret_multi` to `"below_upper"`.

``` r

period_standard("2020-2021", interpret_multi = "below_upper")
#> [1] "2020-2022"
```

#### See Also

- The section on rules for interpreting inputs in
  [`?period_lower`](https://bayesiandemography.github.io/agetime/reference/period_lower.md)

### Financial and academic years: “Lower limit greater than upper limit”

#### Problem

Financial and academic years that start part way through the calendar
year are sometimes described using labels such as `"2019/20"` or
`"2019-20"`. `agetime` does not currently know how to interpret these
labels. For instance, it interprets `"2019/20"` as describing a period
that starts in the year 2019 and ends in the year 20.

``` r

period_standard("2019/20")
#> Error in `period_standard()`:
#> ! Can't interpret labels in `"2019/20"`.
#> ✖ Label "2019/20" is invalid.
#> ✖ Lower limit greater than upper limit.
#> • With `interpret_multi` = "at_upper", "2019/20" is the interval [2019, 20).
```

#### Solution

Calculate the end year and pass it to `agetime` with `interpret_single`
set to `"upper"`.

``` r

fy <- c("2019/20", "2020-21", "1999/00")
fy_end <- as.integer(substr(fy, 1L, 4L)) + 1
fy_end
#> [1] 2020 2021 2000
period_interval(fy_end, interpret_single = "upper")
#> [1] "[2019, 2020)" "[2020, 2021)" "[1999, 2000)"
period_mid(fy_end, interpret_single = "upper")
#> [1] 2019.5 2020.5 1999.5
```

The same approach works for cohorts.

#### See Also

- The section on rules for interpreting inputs in
  [`?period_lower`](https://bayesiandemography.github.io/agetime/reference/period_lower.md)
  and
  [`?cohort_lower`](https://bayesiandemography.github.io/agetime/reference/cohort_lower.md)

### Single-year periods that appear to overlap with open intervals

#### Problem

When the labels for single-year periods are based on the upper limits of
the periods, the labels can appear to overlap with open intervals. In
the series `"2019", "2020", "2020+"`, for instance, the label `"2020"`
appears to overlap with the label `"2020+"`.

#### Solution

Although they look strange, series such as `"2019", "2020", "2020+"` are
in fact valid, provided they are using the upper-limit convention. To
see what is going on, use
[`period_interval()`](https://bayesiandemography.github.io/agetime/reference/period_lower.md).

``` r

period_interval(c("2019", "2020", "2020+"), interpret_single = "upper")
#> [1] "[2018, 2019)" "[2019, 2020)" "[2020, Inf)"
```

The `"2020"` label might refer, for instance, to the period that starts
at midnight on 1 July 2019 and ends at midnight on 1 July 2020, while
the `"2020+"` label refers to the period that starts at midnight on 1
July 2020.

#### Discussion

The problem of single-year periods that appear to overlap with open
intervals is rare in practice, since most data that use the upper-limit
labelling convention do not have open intervals.

#### See Also

- [Financial and academic
  years](#financial-and-academic-years-lower-limit-greater-than-upper-limit)
- [`period_interval()`](https://bayesiandemography.github.io/agetime/reference/period_lower.md)
  and
  [`cohort_interval()`](https://bayesiandemography.github.io/agetime/reference/cohort_lower.md)
- The section on rules for interpreting inputs in
  [`?period_lower`](https://bayesiandemography.github.io/agetime/reference/period_lower.md)
  and
  [`?cohort_lower`](https://bayesiandemography.github.io/agetime/reference/cohort_lower.md)

## Checking labels

### Different labels for the same age group

#### Problem

[`age_df_assert_values()`](https://bayesiandemography.github.io/agetime/reference/age_df_diagnose_values.md)
or
[`age_df_diagnose_values()`](https://bayesiandemography.github.io/agetime/reference/age_df_diagnose_values.md)
reports an overlap, even though the labels are different.

``` r

df <- tribble(
      ~age, ~count,
       "0",      5,
  "infant",      3,
     "1-4",      2,
      "5+",      6
)
age_df_assert_values(
  df,
  age = age,
  no_overlap = TRUE
)
#> Error in `age_df_assert_values()`:
#> ! Age group labels in `df$age` overlap.
#> ✖ Example of overlap among values: "0" and "infant" describe the same interval.
#> ℹ Use `age_df_diagnose_values()` to report checks for every group?
```

#### Solution

Two different labels, `"0"` and `"infant"`, describe the same age group.
Standardizing the labels makes this visible.

``` r

df |>
  mutate(age = age_standard(age))
#> # A tibble: 4 × 2
#>   age   count
#>   <chr> <dbl>
#> 1 0         5
#> 2 0         3
#> 3 1-4       2
#> 4 5+        6
```

To satisfy the `no_overlap` check, combine the rows that now share a
label.

``` r

df <- df |>
  mutate(age = age_standard(age)) |>
  count(
    age,
    wt = count,
    name = "count"
  )

age_df_diagnose_values(
  df,
  age = age,
  no_overlap = TRUE
)
#> # A tibble: 1 × 3
#>   condition  passed comment
#>   <chr>      <lgl>  <chr>  
#> 1 no_overlap TRUE   NA
```

### Overlaps in a data frame with repeated age groups

#### Problem

[`age_df_assert_values()`](https://bayesiandemography.github.io/agetime/reference/age_df_diagnose_values.md)
reports an overlap in a column of a data frame where each age group
appears once for each value of another variable, such as sex or region.

``` r

df <- tribble(
   ~age, ~sex,
  "0-4",  "F",
  "5-9",  "F",
  "0-4",  "M",
  "5-9",  "M"
)
df |>
  age_df_assert_values(
    age = age,
    no_overlap = TRUE
  )
#> Error in `age_df_assert_values()`:
#> ! Age group labels in `df$age` overlap.
#> ✖ Example of overlap among values: "0-4" appears 2 times.
#> ℹ Use `age_df_diagnose_values()` to report checks for every group?
```

#### Solution

Check within groups, using
[`group_by()`](https://dplyr.tidyverse.org/reference/group_by.html).

``` r

df |>
  group_by(sex) |>
  age_df_diagnose_values(
    age = age,
    no_overlap = TRUE
  )
#> # A tibble: 2 × 4
#>   sex   condition  passed comment
#>   <chr> <chr>      <lgl>  <chr>  
#> 1 F     no_overlap TRUE   NA     
#> 2 M     no_overlap TRUE   NA
```

Alternatively, use the `by` argument.

``` r

df |>
  age_df_diagnose_values(
    age = age,
    by = sex,
    no_overlap = TRUE
  )
#> # A tibble: 2 × 4
#>   sex   condition  passed comment
#>   <chr> <chr>      <lgl>  <chr>  
#> 1 F     no_overlap TRUE   NA     
#> 2 M     no_overlap TRUE   NA
```

#### See Also

- [Overlaps in data that mix levels of detail](#overlap-tree)
- Cookbook: [Check labels within groups of a data
  frame](https://bayesiandemography.github.io/agetime/articles/cookbook.html#validate-labels-groups)

### Overlaps in data that mix levels of detail

#### Problem

[`age_df_assert_values()`](https://bayesiandemography.github.io/agetime/reference/age_df_diagnose_values.md)
reports an overlap in data where some records use narrow age groups and
others use broad ones.

``` r

df <- tribble(
     ~age,
    "0-4",
    "5-9",
  "10-14",
   "0-14",
    "15+"
)
df |>
  age_df_assert_values(
    age = age,
    no_overlap = TRUE
  )
#> Error in `age_df_assert_values()`:
#> ! Age group labels in `df$age` overlap.
#> ✖ Example of overlap among values: "0-4" and "0-14".
#> ℹ Use `age_df_diagnose_values()` to report checks for every group?
```

#### Solution

The labels might form a *reporting tree* in which broad age groups such
as `"0-14"` exist alongside narrower ones such as `"0-4"`, `"5-9"`, and
`"10-14"`. To check labels that form a reporting tree, use the
`valid_tree` argument.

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

#### See Also

- [Overlaps in a data frame with repeated age groups](#overlap-df)
- Cookbook: [Check labels that mix levels of
  detail](https://bayesiandemography.github.io/agetime/articles/cookbook.html#validate-labels-tree)
- [`?reporting_trees`](https://bayesiandemography.github.io/agetime/reference/reporting_trees.md)
  for how reporting trees work

### Totals and missing values

#### Problem

A check fails, or a function such as
[`age_extend()`](https://bayesiandemography.github.io/agetime/reference/age_extend.md)
or
[`age_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen_to.md)
gives an error, because the labels include a total or a missing value.

``` r

df <- tribble(
          ~age, ~count,
         "0-4",     10,
         "5-9",     20,
       "Total",     35,
  "Not stated",      5
)

age_df_assert_values(
  df,
  age = age,
  no_total = TRUE,
  no_missing = TRUE
)
#> Error in `age_df_assert_values()`:
#> ! Age group labels in `df$age` fail 2 checks.
#> ✖ Labels include a total. Example among values: "Total".
#> ✖ Labels include a missing value. Values include missing value: "Not stated".
#> ℹ Use `age_df_diagnose_values()` to report checks for every group?
```

#### Solution

Use
[`age_is_total()`](https://bayesiandemography.github.io/agetime/reference/age_is_total.md)
and
[`age_is_missing()`](https://bayesiandemography.github.io/agetime/reference/age_is_missing.md)
to find the labels for totals or missing values. If appropriate, remove
the associated rows.

``` r

df |>
  filter(
    !age_is_total(age),
    !age_is_missing(age)
  )
#> # A tibble: 2 × 2
#>   age   count
#>   <chr> <dbl>
#> 1 0-4      10
#> 2 5-9      20
```

#### Discussion

Most `agetime` functions accept totals and missing values. For instance,
in the case of age:

- [`age_standard()`](https://bayesiandemography.github.io/agetime/reference/age_standard.md)
  and the coarsening functions
  [`age_coarsen()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen.md),
  [`age_coarsen_five()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen_five.md),
  [`age_coarsen_ten()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen_five.md),
  and
  [`age_coarsen_life()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen_five.md)
  keep them as categories of their own;
- [`age_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen_to.md)
  and
  [`age_set_levels()`](https://bayesiandemography.github.io/agetime/reference/age_set_levels.md)
  accept them if `to` has a category for them, such as `"Total"`, or
  `NA` for missing values; and
- [`age_lower()`](https://bayesiandemography.github.io/agetime/reference/age_lower.md),
  [`age_upper()`](https://bayesiandemography.github.io/agetime/reference/age_lower.md),
  [`age_mid()`](https://bayesiandemography.github.io/agetime/reference/age_lower.md),
  and
  [`age_width()`](https://bayesiandemography.github.io/agetime/reference/age_lower.md)
  return `NA` for them.

The exception is
[`age_extend()`](https://bayesiandemography.github.io/agetime/reference/age_extend.md),
which can’t add age groups to labels that include a total or a missing
value.

#### See Also

- Cookbook: [Drop totals from a
  dataset](https://bayesiandemography.github.io/agetime/articles/cookbook.html#drop-totals)
  and [Drop “Not stated” categories from a
  dataset](https://bayesiandemography.github.io/agetime/articles/cookbook.html#drop-missing)

## Transforming labels

### Coarsening fails

#### Problem

[`age_coarsen()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen.md),
[`age_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen_to.md),
or one of their variants gives an error.

``` r

x <- c("0-4", "5-9", "12")
age_coarsen(
  labels = x,
  breaks = c(0, 7, 10)
)
#> Error in `age_coarsen()`:
#> ! Can't coarsen age groups in `x`.
#> ✖ Age group "5-9" would be split by the new age groups.
#> ✖ "5-9" overlaps "0-6" and "7-9".
#> ✖ Age group "12" is not fully covered by the new age groups.
#> • New age groups cover [0, 10).
#> ℹ Set `open_right = TRUE` to include age groups above 10?
```

#### Solution

The error message distinguishes two problems:

- A label *would be split* when it overlaps two or more new age groups.
  In the case above, `"5-9"` overlaps `"0-6"` and `"7-9"`. When a label
  would be split, move the breaks so that they fall between the old age
  groups.
- A label is *not fully covered* when it lies partly or wholly outside
  the new age groups. In the case above, `"12"` lies above 10. When a
  label is not fully covered, add breaks, or, for
  [`age_coarsen()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen.md),
  set `open_right = TRUE`.

``` r

age_coarsen(
  labels = x,
  breaks = c(0, 10),
  open_right = TRUE
)
#> [1] 0-9 0-9 10+
#> Levels: 0-9 10+
```

With
[`age_coarsen_to()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen_to.md),
every label must lie inside one of the labels in `to`. Add labels to
`to`, or remove labels that should not be included.

### Unused levels disappear from tables

#### Problem

You used
[`age_set_levels()`](https://bayesiandemography.github.io/agetime/reference/age_set_levels.md),
[`period_set_levels()`](https://bayesiandemography.github.io/agetime/reference/period_set_levels.md),
or
[`cohort_set_levels()`](https://bayesiandemography.github.io/agetime/reference/cohort_set_levels.md)
to add levels, but tidyverse functions
[`count()`](https://dplyr.tidyverse.org/reference/count.html) or
[`summarise()`](https://dplyr.tidyverse.org/reference/summarise.html)
drop these levels if they have no observations.

``` r

df <- tribble(
     ~age, ~respondents,
    "0-4",           10,
  "10-14",           20,
    "0-4",            5
) |>
  mutate(age = age_set_levels(age, to = c("0-4", "5-9", "10-14")))

levels(df$age)
#> [1] "0-4"   "5-9"   "10-14"

df |>
  count(age)
#> # A tibble: 2 × 2
#>   age       n
#>   <fct> <int>
#> 1 0-4       2
#> 2 10-14     1
```

#### Solution

Tidyverse functions drop unused factor levels by default. Use
`.drop = FALSE` to retain the unused levels.

``` r

df |>
  count(age, .drop = FALSE)
#> # A tibble: 3 × 2
#>   age       n
#>   <fct> <int>
#> 1 0-4       2
#> 2 5-9       0
#> 3 10-14     1

df |>
  group_by(age, .drop = FALSE) |>
  summarise(respondents = sum(respondents))
#> # A tibble: 3 × 2
#>   age   respondents
#>   <fct>       <dbl>
#> 1 0-4            15
#> 2 5-9             0
#> 3 10-14          20
```

#### See Also

- Cookbook: [Ensure that all age groups appear in a
  table](https://bayesiandemography.github.io/agetime/articles/cookbook.html#all-levels)

### Results are factors, not character vectors

#### Problem

[`age_coarsen()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen.md),
[`age_set_levels()`](https://bayesiandemography.github.io/agetime/reference/age_set_levels.md),
[`age_set_open_right()`](https://bayesiandemography.github.io/agetime/reference/age_set_open_right.md),
and
[`age_set_order()`](https://bayesiandemography.github.io/agetime/reference/age_set_order.md)
return factors. They do this because factor levels can contain useful
information, such as labels that do not appear in the data. But
sometimes the task calls for a character vector, not a factor.

``` r

x <- c("0", "1-4", "5-9")
x |>
  age_coarsen_five()
#> [1] 0-4 0-4 5-9
#> Levels: 0-4 5-9
```

#### Solution

Call [`as.character()`](https://rdrr.io/r/base/character.html) on the
result.

``` r

x |>
  age_coarsen_five() |>
  as.character()
#> [1] "0-4" "0-4" "5-9"
```

### Midpoints of open age groups

#### Problem

[`age_mid()`](https://bayesiandemography.github.io/agetime/reference/age_lower.md)
gives an error for an open age group within a grouped calculation.

``` r

df <- tribble(
  ~sex,    ~age,
   "F", "80-84",
   "F",   "85+",
   "M",   "85+"
)

df |>
  group_by(sex) |>
  mutate(mid = age_mid(age))
#> Error in `mutate()`:
#> ℹ In argument: `mid = age_mid(age)`.
#> ℹ In group 2: `sex = "M"`.
#> Caused by error in `age_mid()`:
#> ! Can't calculate midpoint of open age group "85+".
#> • No closed age groups to take a width from.
```

#### Solution

[`age_mid()`](https://bayesiandemography.github.io/agetime/reference/age_lower.md)
gives an open age group a midpoint based on the width of the nearest
closed age group. In the group `sex = "M"`, there is no closed age
group. Calculate midpoints before grouping.

``` r

df |>
  mutate(mid = age_mid(age)) |>
  group_by(sex)
#> # A tibble: 3 × 3
#> # Groups:   sex [2]
#>   sex   age     mid
#>   <chr> <chr> <dbl>
#> 1 F     80-84  82.5
#> 2 F     85+    87.5
#> 3 M     85+    87.5
```

#### Discussion

When midpoints are calculated before grouping, the midpoint for `"85+"`
among males is based on the width of `"80-84"` among females, the
nearest closed age group in the whole column. This is usually what you
want, since age groups are normally the same for males and females.
