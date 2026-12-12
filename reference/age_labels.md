# Create New Age Group Labels

Create a new set of age group labels. `age_labels_life()` creates the
age groups used in an [abridged life
table](https://bayesiandemography.github.io/agetime/reference/life_table_ages.md).

## Usage

``` r
age_labels(
  breaks,
  open_right = TRUE,
  include_total = FALSE,
  include_missing = FALSE
)

age_labels_one(
  lower_first = 0,
  lower_last = 100,
  open_right = TRUE,
  include_total = FALSE,
  include_missing = FALSE
)

age_labels_five(
  lower_first = 0,
  lower_last = 100,
  open_right = TRUE,
  include_total = FALSE,
  include_missing = FALSE
)

age_labels_ten(
  lower_first = 0,
  lower_last = 100,
  open_right = TRUE,
  include_total = FALSE,
  include_missing = FALSE
)

age_labels_life(
  lower_last = 100,
  open_right = TRUE,
  include_total = FALSE,
  include_missing = FALSE
)
```

## Arguments

- breaks:

  Boundaries between age groups. A numeric vector.

- open_right:

  Whether the oldest age group is open on the right, i.e. has no upper
  limit. Default is `TRUE`.

- include_total:

  Whether to include a `"Total"` category.

- include_missing:

  Whether to include a `"Missing"` category.

- lower_first:

  Lower limit of first age group.

- lower_last:

  Lower limit of last age group.

## Value

Character vector.

## Rules for formatting output

|                 |                          |                      |
|-----------------|--------------------------|----------------------|
| *Interval type* | *Rule*                   | *Example*            |
| single          | `[a,a+1) -> "a"`         | `[10,11) -> "10"`    |
| multi           | `[a,a+n) -> "a-<a+n-1>"` | `[10,15) -> "10-14"` |
| open on right   | `[a,Inf) -> "a+"`        | `[85,Inf) -> "85+"`  |

## See also

Related age functions

- [`age_labels_tree()`](https://bayesiandemography.github.io/agetime/reference/age_labels_tree.md):
  Create labels for a reporting tree.

- [`age_extend()`](https://bayesiandemography.github.io/agetime/reference/age_extend.md):
  Add age groups to the end of a set.

- [`age_standard()`](https://bayesiandemography.github.io/agetime/reference/age_standard.md):
  Convert labels to the standard format.

Period and cohort versions

- [`period_labels()`](https://bayesiandemography.github.io/agetime/reference/period_labels.md),
  [`period_labels_one()`](https://bayesiandemography.github.io/agetime/reference/period_labels.md),
  [`period_labels_five()`](https://bayesiandemography.github.io/agetime/reference/period_labels.md),
  [`period_labels_ten()`](https://bayesiandemography.github.io/agetime/reference/period_labels.md)

- [`cohort_labels()`](https://bayesiandemography.github.io/agetime/reference/cohort_labels.md),
  [`cohort_labels_one()`](https://bayesiandemography.github.io/agetime/reference/cohort_labels.md),
  [`cohort_labels_five()`](https://bayesiandemography.github.io/agetime/reference/cohort_labels.md),
  [`cohort_labels_ten()`](https://bayesiandemography.github.io/agetime/reference/cohort_labels.md)

## Examples

``` r
## single-year age groups, with an open age group of 90+
age_labels_one(lower_last = 90)
#>  [1] "0"   "1"   "2"   "3"   "4"   "5"   "6"   "7"   "8"   "9"   "10"  "11" 
#> [13] "12"  "13"  "14"  "15"  "16"  "17"  "18"  "19"  "20"  "21"  "22"  "23" 
#> [25] "24"  "25"  "26"  "27"  "28"  "29"  "30"  "31"  "32"  "33"  "34"  "35" 
#> [37] "36"  "37"  "38"  "39"  "40"  "41"  "42"  "43"  "44"  "45"  "46"  "47" 
#> [49] "48"  "49"  "50"  "51"  "52"  "53"  "54"  "55"  "56"  "57"  "58"  "59" 
#> [61] "60"  "61"  "62"  "63"  "64"  "65"  "66"  "67"  "68"  "69"  "70"  "71" 
#> [73] "72"  "73"  "74"  "75"  "76"  "77"  "78"  "79"  "80"  "81"  "82"  "83" 
#> [85] "84"  "85"  "86"  "87"  "88"  "89"  "90+"

## default 5-year age groups
age_labels_five()
#>  [1] "0-4"   "5-9"   "10-14" "15-19" "20-24" "25-29" "30-34" "35-39" "40-44"
#> [10] "45-49" "50-54" "55-59" "60-64" "65-69" "70-74" "75-79" "80-84" "85-89"
#> [19] "90-94" "95-99" "100+" 

## open age group is 80+
age_labels_five(lower_last = 80)
#>  [1] "0-4"   "5-9"   "10-14" "15-19" "20-24" "25-29" "30-34" "35-39" "40-44"
#> [10] "45-49" "50-54" "55-59" "60-64" "65-69" "70-74" "75-79" "80+"  

## reproductive ages: 5-year
age_labels_five(
  lower_first = 15,
  lower_last = 45,
  open_right = FALSE
)
#> [1] "15-19" "20-24" "25-29" "30-34" "35-39" "40-44" "45-49"

## reproductive ages: 1-year
age_labels_one(
  lower_first = 15,
  lower_last = 49,
  open_right = FALSE
)
#>  [1] "15" "16" "17" "18" "19" "20" "21" "22" "23" "24" "25" "26" "27" "28" "29"
#> [16] "30" "31" "32" "33" "34" "35" "36" "37" "38" "39" "40" "41" "42" "43" "44"
#> [31] "45" "46" "47" "48" "49"

## include total and missing
age_labels_five(
  lower_last = 20,
  include_total = TRUE,
  include_missing = TRUE
)
#> [1] "0-4"     "5-9"     "10-14"   "15-19"   "20+"     "Missing" "Total"  

## arbitrary age groups
age_labels(
  breaks = c(0, 5, 10, 14, 18),
  open_right = FALSE
)
#> [1] "0-4"   "5-9"   "10-13" "14-17"

## life table age groups with
## open age group of 75+
age_labels_life(lower_last = 75)
#>  [1] "0"     "1-4"   "5-9"   "10-14" "15-19" "20-24" "25-29" "30-34" "35-39"
#> [10] "40-44" "45-49" "50-54" "55-59" "60-64" "65-69" "70-74" "75+"  
```
