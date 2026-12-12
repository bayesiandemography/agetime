#' Use an Existing Set of Labels as Cohort Levels
#'
#' Make the labels in `to` the levels of `labels`, without
#' changing the cohorts in `labels`.
#'
#' Use `cohort_set_levels()` to make tables show every cohort,
#' including cohorts with no observations.
#'
#' Each label in `labels` must describe the same cohort as a
#' label in `to`, and takes the spelling used in `to`.
#' To merge cohorts, use [cohort_coarsen_to()].
#'
#' If `to` is a factor, the levels are the levels of `to`, in the
#' same order, including levels that do not appear in `to`.
#' Otherwise, the levels are the unique values of `to`, in the
#' order in which they first appear.
#'
#' @inheritSection cohort_lower Rules for interpreting inputs
#'
#' @inheritParams cohort_coarsen_to
#' @return Factor with the same length as `labels`.
#'
#' @seealso
#' Related cohort functions
#' - [cohort_coarsen_to()]: Coarsen to an existing set of labels.
#' - [cohort_set_order()]: Order cohorts by lower limit.
#'
#' Age and period versions
#' - [age_set_levels()]
#' - [period_set_levels()]
#'
#' @examples
#' ## levels include cohorts with no observations
#' labels <- c("2000", "2002", "2000")
#' to <- cohort_labels_one(lower_first = 2000, lower_last = 2003)
#' cohort_set_levels(labels = labels, to = to)
#'
#' ## so tables show them
#' labels |>
#'   cohort_set_levels(to = to) |>
#'   table()
#'
#' ## cohorts are not merged
#' to <- c("2000-2005", "2005-2010")
#' try(cohort_set_levels(labels = labels, to = to))
#' @export
cohort_set_levels <- function(labels,
                                 to,
                                 interpret_single = c("lower", "upper"),
                                 interpret_multi = NULL,
                                 interpret_fail = c("error", "warn", "silent"),
                                 x_arg = rlang::caller_arg(labels),
                                 to_arg = rlang::caller_arg(to),
                                 call = rlang::current_env()) {
  local_caller(args = list(labels = x_arg, to = to_arg), call = call)
  interpret_single <- match.arg(interpret_single)
  interpret_multi <- resolve_interpret_multi(
    interpret_multi = interpret_multi,
    labels = labels,
    labels_other = to,
    label_type = "cohort",
    interpret_single = interpret_single
  )
  interpret_fail <- match.arg(interpret_fail)
  inner_set_levels(
    labels = labels,
    to = to,
    label_type = "cohort",
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail
  )
}
