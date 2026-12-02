#' Set Order of Age Group Levels for a Reporting Tree
#'
#' Modify the `levels` attribute of `labels` so that age groups
#' are ordered as a reporting tree: the most detailed age groups
#' first, then broader age groups, then age not stated.
#'
#' See [reporting_trees] for an introduction to reporting trees.
#'
#' Levels are ordered as follows:
#'
#' 1. Leaves, that is, age groups that contain no other age group,
#'    ordered by lower limit.
#' 2. Broader age groups, ordered so that each age group comes
#'    after all age groups inside it, and before any age group
#'    entirely above it. For instance, `"15-64"`, `"65+"`, and
#'    `"15+"` are ordered `"15-64"`, `"65+"`, `"15+"`.
#' 3. Labels that could not be interpreted, if `interpret_fail`
#'    is `"warn"` or `"silent"`.
#' 4. Labels for missing values, as defined by [age_is_missing()].
#'
#' Different labels that describe the same age group, such as
#' `"0-4"` and `"Under 5"`, are placed next to each other,
#' in the order in which they first appear.
#'
#' `age_set_order_tree()` checks only that the age groups nest.
#' It does not check, for instance, that the leaves cover all ages.
#' Labels for totals, as defined by [age_is_total()], are
#' not part of a reporting tree, and cause an error.
#'
#' If `labels` is not a factor, and so
#' does not have levels, it is converted to a factor
#' before the ordering is performed.
#' `age_set_order_tree()` has no effect on the
#' values of `labels`. Only the levels are changed.
#'
#' @inheritParams age_lower
#' @return Factor with the same length as `labels`.
#'
#' @seealso
#' Related age functions
#' - [age_set_order()]: Order age groups by lower limit, for labels that
#'   do not form a reporting tree.
#' - [age_labels_tree()]: Create new labels for a reporting tree, rather
#'   than ordering existing ones.
#'
#' Period and cohort versions
#' - [period_set_order_tree()]
#' - [cohort_set_order_tree()]
#'
#' @examples
#' labels <- c("Missing", "15+", "0-14", "70+", "60-69", "50-59",
#'             "40-49", "30-39", "20-29", "15-19", "10-14", "5-9", "0-4")
#' age_set_order_tree(labels)
#'
#' ## three levels, with leaves at different depths
#' labels <- c(age_labels_five(lower_last = 85),
#'             "0-14", "15+", "15-64", "65+", "Missing")
#' levels(age_set_order_tree(labels))
#' @export
age_set_order_tree <- function(labels,
                               interpret_fail = c("error", "warn", "silent"),
                               x_arg = rlang::caller_arg(labels),
                               call = rlang::current_env()) {
  local_caller(args = list(labels = x_arg), call = call)
  interpret_fail <- match.arg(interpret_fail)
  inner_levels_set_order_tree(
    labels = labels,
    label_type = "age",
    interpret_single = "lower",
    interpret_multi = "below_upper",
    interpret_fail = interpret_fail
  )
}
