#' Use an Existing Set of Labels as Age Group Levels
#'
#' Make the labels in `to` the levels of `labels`, without
#' changing the age groups in `labels`.
#'
#' Use `age_set_levels()` to make tables show every age group,
#' including age groups with no observations.
#'
#' Each label in `labels` must describe the same age group as a
#' label in `to`, and takes the spelling used in `to`.
#' To merge age groups, use [age_coarsen_to()].
#'
#' If `to` is a factor, the levels are the levels of `to`, in the
#' same order, including levels that do not appear in `to`.
#' Otherwise, the levels are the unique values of `to`, in the
#' order in which they first appear.
#'
#' @inheritParams age_coarsen_to
#' @return Factor with the same length as `labels`.
#'
#' @seealso
#' Related age functions
#' - [age_coarsen_to()]: Coarsen to an existing set of labels.
#' - [age_set_order()]: Order age groups by lower limit.
#'
#' Period and cohort versions
#' - [period_set_levels()]
#' - [cohort_set_levels()]
#'
#' @examples
#' ## levels include age groups with no observations
#' labels <- c("0-4", "10-14", "0-4")
#' to <- age_labels_five(lower_first = 0, lower_last = 20, open_right = FALSE)
#' age_set_levels(labels = labels, to = to)
#'
#' ## so tables show them
#' labels |>
#'   age_set_levels(to = to) |>
#'   table()
#'
#' ## labels take the spelling used in 'to'
#' age_set_levels(labels = "5 to 9", to = c("0-4", "5-9"))
#'
#' ## age groups are not merged
#' try(age_set_levels(labels = c("0", "1-4"), to = to))
#' @export
age_set_levels <- function(labels,
                           to,
                           interpret_fail = c("error", "warn", "silent"),
                           x_arg = rlang::caller_arg(labels),
                           to_arg = rlang::caller_arg(to),
                           call = rlang::current_env()) {
  local_caller(args = list(labels = x_arg, to = to_arg), call = call)
  interpret_fail <- match.arg(interpret_fail)
  inner_set_levels(
    labels = labels,
    to = to,
    label_type = "age",
    interpret_single = "lower",
    interpret_multi = "below_upper",
    interpret_fail = interpret_fail
  )
}
