# Reporting Trees

A reporting tree is a way of representing age, period, or cohort
intervals when the same age, period, or cohort can be reported at
different levels of detail within the same dataset.

## Details

In some datasets, the amount of detail on ages, periods, or cohorts
varies from observation to observation. In a census file, for instance,
some records might use 5-year age groups to describe respondents' ages,
while others use 15-year age groups, and others provide no age detail at
all.

agetime represents hierarchical reporting structures using a *reporting
tree*. A small example for age is:

                          Missing
                             |
               +-------------+-------------+
               |                           |
             0-14                         15+
               |                           |
       +-------+-------+           +-------+-------+
       |       |       |           |               |
      0-4     5-9    10-14       15-64            65+
                                   |
                              +----+----+
                              |         |
                            15-39     40-64

The root, `"Missing"`, holds records with no detail. The leaves,
`"0-4"`, `"5-9"`, `"10-14"`, `"15-39"`, `"40-64"`, and `"65+"`, are the
most detailed intervals.

## Rules for reporting trees

- Intervals nest. If we take any pair of intervals, one member must lie
  entirely in the other, or the members must not overlap at all.

- Leaves cover the full span. Each broad interval must divide exactly
  into narrower intervals, with no gaps.

- Tree depth can vary. Some leaves can lie further away from the root
  than others.

## Totals

In published tabulations, labels such as `"Total"` or `"All ages"` are
sometimes used as synonyms for `"Missing"` or
`"No age detail available"`. Usage is not, however, consistent, and
`"Total"` and `"All ages"` are also sometimes used to denote the sum of
the other categories in the table.

Because of this ambiguity, agetime does not include `"Total"` labels in
reporting trees. If a dataset uses `"Total"` labels to mean missing,
these labels can be converted to missing using, for instance,

`x[age_is_total(x)] <- "Missing"`

## Functions that work with reporting trees

|  |  |  |
|----|----|----|
|  |  |  |
| [`age_labels_tree()`](https://bayesiandemography.github.io/agetime/reference/age_labels_tree.md) | [`period_labels_tree()`](https://bayesiandemography.github.io/agetime/reference/period_labels_tree.md) | [`cohort_labels_tree()`](https://bayesiandemography.github.io/agetime/reference/cohort_labels_tree.md) |
| [`age_set_order_tree()`](https://bayesiandemography.github.io/agetime/reference/age_set_order_tree.md) | [`period_set_order_tree()`](https://bayesiandemography.github.io/agetime/reference/period_set_order_tree.md) | [`cohort_set_order_tree()`](https://bayesiandemography.github.io/agetime/reference/cohort_set_order_tree.md) |
| [`age_diagnose_levels()`](https://bayesiandemography.github.io/agetime/reference/age_diagnose_levels.md) | [`period_diagnose_levels()`](https://bayesiandemography.github.io/agetime/reference/period_diagnose_levels.md) | [`cohort_diagnose_levels()`](https://bayesiandemography.github.io/agetime/reference/cohort_diagnose_levels.md) |
| [`age_assert_levels()`](https://bayesiandemography.github.io/agetime/reference/age_diagnose_levels.md) | [`period_assert_levels()`](https://bayesiandemography.github.io/agetime/reference/period_diagnose_levels.md) | [`cohort_assert_levels()`](https://bayesiandemography.github.io/agetime/reference/cohort_diagnose_levels.md) |
| [`age_df_diagnose_values()`](https://bayesiandemography.github.io/agetime/reference/age_df_diagnose_values.md) | [`period_df_diagnose_values()`](https://bayesiandemography.github.io/agetime/reference/period_df_diagnose_values.md) | [`cohort_df_diagnose_values()`](https://bayesiandemography.github.io/agetime/reference/cohort_df_diagnose_values.md) |
| [`age_df_assert_values()`](https://bayesiandemography.github.io/agetime/reference/age_df_diagnose_values.md) | [`period_df_assert_values()`](https://bayesiandemography.github.io/agetime/reference/period_df_diagnose_values.md) | [`cohort_df_assert_values()`](https://bayesiandemography.github.io/agetime/reference/cohort_df_diagnose_values.md) |
| [`age_is_subtotal()`](https://bayesiandemography.github.io/agetime/reference/age_is_subtotal.md) | [`period_is_subtotal()`](https://bayesiandemography.github.io/agetime/reference/period_is_subtotal.md) | [`cohort_is_subtotal()`](https://bayesiandemography.github.io/agetime/reference/cohort_is_subtotal.md) |

Checking functions such as
[`age_assert_levels()`](https://bayesiandemography.github.io/agetime/reference/age_diagnose_levels.md)
and
[`period_df_diagnose_values()`](https://bayesiandemography.github.io/agetime/reference/period_df_diagnose_values.md)
have a `valid_tree` argument. With `valid_tree = TRUE`, the checking
functions test whether labels nest and whether leaves cover the span of
the labels. The `valid_tree` check ignores totals and does not require
any particular span. To rule out totals, use `no_total`, and to check
the span, use arguments such as `has_zero` and `has_open_right`.

## Examples

``` r
labels <- age_labels_tree(
  breaks = c(0, 5, 10, 15, 40, 65),
  nodes = c("0-14", "15+", "15-64")
)
labels
#>  [1] "0-4"     "5-9"     "10-14"   "15-39"   "40-64"   "65+"     "0-14"   
#>  [8] "15-64"   "15+"     "Missing"

## broad groups are subtotals
age_is_subtotal(labels)
#>  [1] FALSE FALSE FALSE FALSE FALSE FALSE  TRUE  TRUE  TRUE FALSE

## put levels of existing labels in tree order
x <- c("15+", "0-4", "Missing", "65+", "0-14", "5-9")
levels(age_set_order_tree(x))
#> [1] "0-4"     "5-9"     "65+"     "0-14"    "15+"     "Missing"

## check that labels form a complete tree
age_assert_levels(
  factor(labels),
  valid_tree = TRUE,
  has_zero = TRUE,
  has_open_right = TRUE,
  no_total = TRUE
)
```
