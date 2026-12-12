# Age Groups for Life Tables

[Life tables](https://en.wikipedia.org/wiki/Life_table) summarise
mortality by age. Demographers refer to *complete* and *abridged* life
tables. Age groups for abridged life tables need special treatment.

## Complete and abridged life tables

Complete life tables use single-year age groups, followed by an open age
group. A complete life table with open age group 100+, for instance,
uses age groups

`"0"`, `"1"`, `"2"`, ..., `"99"`, `"100+"`.

Abridged life tables use 5-year age groups except for children under 5
where infants are separated from children aged 1-4. An abridged life
table with open age group 100+, for instance, uses age groups

`"0"`, `"1-4"`, `"5-9"`, `"10-14"`, ..., `"95-99"`, `"100+"`.

Life tables using other age groups, such as ones that start with
`"0-4"`, are sometimes encountered, but are much less common.

## Functions for life-table age groups

Age group labels for complete life tables can be handled using ordinary
one-year functions. Age group labels for abridged life tables have a few
special functions that know how abridged life tables handle age groups
`"0"` and `"1-4"`.

|  |  |
|----|----|
| Complete life table | Abridged life table |
| [`age_labels_one()`](https://bayesiandemography.github.io/agetime/reference/age_labels.md) | [`age_labels_life()`](https://bayesiandemography.github.io/agetime/reference/age_labels.md) |
| (Not needed) | [`age_coarsen_life()`](https://bayesiandemography.github.io/agetime/reference/age_coarsen_five.md) |

Checking functions
[`age_diagnose_levels()`](https://bayesiandemography.github.io/agetime/reference/age_diagnose_levels.md),
[`age_assert_levels()`](https://bayesiandemography.github.io/agetime/reference/age_diagnose_levels.md),
[`age_df_diagnose_values()`](https://bayesiandemography.github.io/agetime/reference/age_df_diagnose_values.md),
and
[`age_df_assert_values()`](https://bayesiandemography.github.io/agetime/reference/age_df_diagnose_values.md)
all have `valid_life` arguments. When `valid_life` is `TRUE`, these
functions check that age groups are valid for complete or abridged life
tables. They reject other age groups such as `"0-4"`.

## Examples

``` r
## create labels
age_labels_life(lower_last = 20)
#> [1] "0"     "1-4"   "5-9"   "10-14" "15-19" "20+"  

## merge into life-table age groups
age_coarsen_life(c("0", "2", "7", "13", "17", "22+"))
#> [1] 0     1-4   5-9   10-14 15-19 20+  
#> Levels: 0 1-4 5-9 10-14 15-19 20+

## check age groups: abridged
labels <- factor(
  age_labels_life(lower_last = 20)
)
age_assert_levels(
  labels,
  valid_life = TRUE
)

## check age groups: complete
labels <- factor(
  age_labels_one(lower_last = 20)
)
age_assert_levels(
  labels,
  valid_life = TRUE
)

## check age groups: other
try(
  age_assert_levels(
    factor(c("0-4", "5-9", "10+")),
    valid_life = TRUE
  )
)
#> Error in age_assert_levels(factor(c("0-4", "5-9", "10+")), valid_life = TRUE) : 
#>   Age group labels in `factor(c("0-4", "5-9", "10+"))` fail check
#> `valid_life`.
#> ✖ `valid_life`: Not valid for a complete or abridged life table among levels:
#>   "0-4".
```
