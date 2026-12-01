#' Reporting Trees
#'
#' A reporting tree is a way of representing age, period,
#' or cohort intervals when the same age, period, or cohort
#' can be reported at different levels of detail within
#' the same dataset.
#'
#' In some datasets, the amount of detail on ages, periods,
#' or cohorts varies from observation to observation. In
#' a census file, for instance, some records might use
#' 5-year age groups to describe respondents' ages,
#' while others use 15-year age groups, and others
#' provide no age detail at all.
#'
#' \pkg{agetime} represents hierarchical reporting
#' structures using a 'reporting tree'.
#' A small example for age is:
#'
#' ```
#'                       Missing
#'                          |
#'            +-------------+-------------+
#'            |                           |
#'          0-14                         15+
#'            |                           |
#'    +-------+-------+           +-------+-------+
#'    |       |       |           |               |
#'   0-4     5-9    10-14       15-64            65+
#'                                |
#'                           +----+----+
#'                           |         |
#'                         15-39     40-64
#' ```
#'
#' The root, `"Missing"`, holds records with no detail. The leaves,
#' `"0-4"`, `"5-9"`, `"10-14"`, `"15-39"`, `"40-64"`,
#' and `"65+"`, are the most detailed intervals.
#'
#' @section Rules for reporting trees:
#'
#' - Intervals nest. If we take any pair of intervals, one
#'   member must lie entirely in the other, or the members
#'   must not overlap at all.
#' - Leaves cover the full span. Each broad interval must
#'   divide exactly into narrower intervals, with no gaps.
#' - Tree depth can vary. Some leaves can lie further
#'   away from the root than others.
#'
#' @section Totals:
#'
#' In published tabulations, labels such as `"Total"` or `"All ages"`
#' are sometimes used as synonyms for `"Missing"` or `"No age detail
#' available"`. Usage is not, however, consistent, and
#' `"Total"` and `"All ages"` are also sometimes used to denote
#' the sum of the other categories in the table.
#'
#' Because of this ambiguity, \pkg{agetime} does not include
#' `"Total"` labels in reporting trees. If a dataset
#' uses `"Total"` labels to mean missing, these labels
#' can be converted to missing using, for instance,
#'
#' `x[age_is_total(x)] <- "Missing"`
#'
#' @section Functions that work with reporting trees:
#'
#' |                            |                               |                               |
#' |----------------------------|-------------------------------|-------------------------------|
#' | [age_labels_tree()]        | [period_labels_tree()]        | [cohort_labels_tree()]        |
#' | [age_set_order_tree()]     | [period_set_order_tree()]     | [cohort_set_order_tree()]     |
#' | [age_diagnose_levels()]    | [period_diagnose_levels()]    | [cohort_diagnose_levels()]    |
#' | [age_assert_levels()]      | [period_assert_levels()]      | [cohort_assert_levels()]      |
#' | [age_df_diagnose_values()] | [period_df_diagnose_values()] | [cohort_df_diagnose_values()] |
#' | [age_df_assert_values()]   | [period_df_assert_values()]   | [cohort_df_assert_values()]   |
#' | [age_is_subtotal()]        | [period_is_subtotal()]        | [cohort_is_subtotal()]        |
#'
#' Checking functions such as `age_assert_levels()` and
#' `period_df_diagnose_values()` have a `valid_tree` argument.
#' With `valid_tree = TRUE`, the checking functions test whether
#' labels nest and whether leaves cover the span of the labels.
#' The `valid_tree` check ignores totals and does not require
#' any particular span. To rule out totals, use `no_total`,
#' and to check the span, use arguments such as `has_zero`
#' and `has_open_right`.
#'
#' @examples
#' labels <- age_labels_tree(
#'   breaks = c(0, 5, 10, 15, 40, 65),
#'   nodes = c("0-14", "15+", "15-64")
#' )
#' labels
#'
#' ## broad groups are subtotals
#' age_is_subtotal(labels)
#'
#' ## put levels of existing labels in tree order
#' x <- c("15+", "0-4", "Missing", "65+", "0-14", "5-9")
#' levels(age_set_order_tree(x))
#'
#' ## check that labels form a complete tree
#' age_assert_levels(
#'   factor(labels),
#'   valid_tree = TRUE,
#'   has_zero = TRUE,
#'   has_open_right = TRUE,
#'   no_total = TRUE
#' )
#' @name reporting_trees
NULL
