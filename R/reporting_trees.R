#' Reporting Trees
#'
#' In a reporting tree, records are tabulated at different levels of
#' detail. A census table, for instance, might classify most people
#' by detailed age group, some only as under or over 15, and some
#' not at all (`"Missing"`).
#'
#' @details
#' The picture shows the reporting tree created by
#'
#' ```
#' age_labels_tree(
#'   breaks = c(0, 5, 10, 15, 40, 65),
#'   nodes = c("0-14", "15+", "15-64")
#' )
#' ```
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
#' The root of the tree, `"Missing"`, holds records with no
#' information. Below it are broad groups, and at the bottom are
#' leaves: the most detailed groups, which contain no other group.
#'
#' In a reporting tree,
#'
#' - groups nest: any two either do not overlap, or one contains
#'   the other;
#' - the leaves cover the full span with no gaps, so that every
#'   broad group divides exactly into narrower ones; and
#' - leaves do not need to be the same distance from the root.
#'   In the picture, `"65+"` is two steps below the root, and
#'   `"15-39"` is three.
#'
#' Periods and cohorts can form reporting trees in the same way.
#' A census table of year of arrival, for instance, might have
#' detailed periods for recent arrivals, a broad period such as
#' `"<2010"` for earlier arrivals, and `"Missing"` for year not stated.
#'
#' @section Totals:
#' A total, such as `"Total"` or `"All ages"`, is not part of a
#' reporting tree. Some tables use `"Total"` to mean that age is
#' not stated. Recode such labels to `"Missing"`, for instance using
#' `x[age_is_total(x)] <- "Missing"`.
#'
#' @section Functions for reporting trees:
#'
#' - Create labels: [age_labels_tree()]
#' - Order levels: [age_set_order_tree()]
#' - Check factor levels: [age_diagnose_levels()], [age_assert_levels()]
#' - Check observed values: [age_df_diagnose_values()],
#'   [age_df_assert_values()]
#' - Find broad groups: [age_is_subtotal()]
#'
#' Each has a period and a cohort equivalent, such as
#' [period_labels_tree()] and [cohort_labels_tree()].
#'
#' The checking functions test for a tree when `valid_tree` is `TRUE`.
#' To check a complete age reporting tree, also use `has_zero = TRUE`,
#' `has_open_right = TRUE`, and `no_total = TRUE`.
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
