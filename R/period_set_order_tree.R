#' Set Order of Period Levels for a Reporting Tree
#'
#' Modify the `levels` attribute of `labels` so that periods
#' are ordered as a reporting tree: the most detailed periods
#' first, then broader periods, then period not stated.
#'
#' See [reporting_trees] for an introduction to reporting trees.
#'
#' Levels are ordered as follows:
#'
#' 1. Leaves, that is, periods that contain no other period,
#'    ordered by lower limit.
#' 2. Broader periods, ordered so that each period comes
#'    after all periods inside it, and before any period
#'    entirely above it.
#' 3. Labels that could not be interpreted, if `interpret_fail`
#'    is `"warn"` or `"silent"`.
#' 4. Labels for missing values, as defined by [period_is_missing()].
#'
#' Different labels that describe the same period are placed
#' next to each other, in the order in which they first appear.
#'
#' `period_set_order_tree()` checks only that the periods nest.
#' It does not check, for instance, that the leaves cover the
#' full span. Labels for totals, as defined by [period_is_total()], are
#' not part of a reporting tree, and cause an error.
#'
#' `period_set_order_tree()` has no effect on the
#' values of `labels`. Only the levels are changed.
#'
#' @inheritSection period_lower Rules for interpreting inputs
#'
#' @inheritParams period_lower
#' @return Factor with the same length as `labels`.
#'
#' @seealso
#' Related period functions
#' - [period_set_order()]: Order periods by lower limit, for labels that
#'   do not form a reporting tree.
#' - [period_labels_tree()]: Create new labels for a reporting tree,
#'   rather than ordering existing ones.
#'
#' Age and cohort versions
#' - [age_set_order_tree()]
#' - [cohort_set_order_tree()]
#'
#' @examples
#' ## year of arrival: detailed periods, arrival
#' ## known only as before 2010, and not stated
#' labels <- c("2015-2020", "2010-2015", "<2000", "2000-2010",
#'             "<2010", "Missing")
#' period_set_order_tree(labels)
#' @export
period_set_order_tree <- function(labels,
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
    label_type = "period",
    interpret_single = interpret_single
  )
  interpret_fail <- match.arg(interpret_fail)
  inner_levels_set_order_tree(
    labels = labels,
    label_type = "period",
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail
  )
}
