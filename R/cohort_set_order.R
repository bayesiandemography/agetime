#' Set Order of Cohort Levels
#'
#' Modify the `levels` attribute of `labels` so that cohorts
#' are ordered by their lower limits.
#'
#' If `labels` is not a factor, and so
#' does not have levels, it is converted to a factor
#' before the ordering is performed.
#'
#' `cohort_set_order()` has no effect on the
#' values of `labels`. Only the levels are changed.
#'
#' When two cohorts have the same lower limit,
#' the cohort with the smallest upper limit comes first.
#' Labels for missing values come second-to-last in the ordering,
#' and totals come last.
#'
#' @inheritSection cohort_lower Rules for interpreting inputs
#'
#' @inheritParams cohort_lower
#' @param decreasing Whether order is
#' increasing or decreasing. Default
#' is `FALSE`.
#' @return Factor with the same length as `labels`.
#'
#' @seealso
#' Related cohort functions
#' - [cohort_set_levels()]: Use an existing set of labels as levels, without
#'   changing cohorts.
#' - [cohort_set_order_tree()]: Order labels as a reporting tree.
#' - [cohort_lower()], [cohort_mid()], [cohort_upper()],
#'   [cohort_width()], [cohort_interval()]: Extract limits, midpoints,
#'   widths, and intervals.
#'
#' Age and period versions
#' - [age_set_order()]
#' - [period_set_order()]
#'
#' @examples
#' labels <- c("2020-2025", "<1990", "Total", NA, "2025-2050")
#' cohort_set_order(labels)
#' @export

# When length(labels) == 0 and there are no levels to order,
# returns an empty factor.
# When length(labels) == 0 but labels is a factor with levels,
# levels() are still ordered.
# The ordered attribute is preserved when labels is an ordered factor.
cohort_set_order <- function(labels,
                             decreasing = FALSE,
                             interpret_single = c("lower", "upper"),
                             interpret_multi = NULL,
                             interpret_fail = c("error", "warn", "silent"),
                             x_arg = rlang::caller_arg(labels),
                             call = rlang::current_env()) {
  local_caller(args = list(labels = x_arg), call = call)
  interpret_single <- match.arg(interpret_single)
  interpret_multi <- resolve_interpret_multi(
    interpret_multi = interpret_multi,
    labels = labels,
    labels_other = NULL,
    label_type = "cohort",
    interpret_single = interpret_single
  )
  interpret_fail <- match.arg(interpret_fail)
  inner_levels_set_order(
    labels = labels,
    decreasing = decreasing,
    label_type = "cohort",
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail
  )
}
