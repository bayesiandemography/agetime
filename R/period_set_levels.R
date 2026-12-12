#' Use an Existing Set of Labels as Period Levels
#'
#' Make the labels in `to` the levels of `labels`, without
#' changing the periods in `labels`.
#'
#' Use `period_set_levels()` to make tables show every period,
#' including periods with no observations.
#'
#' Each label in `labels` must describe the same period as a
#' label in `to`, and takes the spelling used in `to`.
#' To merge periods, use [period_coarsen_to()].
#'
#' If `to` is a factor, the levels are the levels of `to`, in the
#' same order, including levels that do not appear in `to`.
#' Otherwise, the levels are the unique values of `to`, in the
#' order in which they first appear.
#'
#' @inheritSection period_lower Rules for interpreting inputs
#'
#' @inheritParams period_coarsen_to
#' @return Factor with the same length as `labels`.
#'
#' @seealso
#' Related period functions
#' - [period_coarsen_to()]: Coarsen to an existing set of labels.
#' - [period_set_order()]: Order periods by lower limit.
#'
#' Age and cohort versions
#' - [age_set_levels()]
#' - [cohort_set_levels()]
#'
#' @examples
#' ## levels include periods with no observations
#' labels <- c("2020", "2022", "2020")
#' to <- period_labels_one(lower_first = 2020, lower_last = 2023)
#' period_set_levels(labels = labels, to = to)
#'
#' ## so tables show them
#' labels |>
#'   period_set_levels(to = to) |>
#'   table()
#'
#' ## periods are not merged
#' to <- c("2020-2025", "2025-2030")
#' try(period_set_levels(labels = labels, to = to))
#' @export
period_set_levels <- function(labels,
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
    label_type = "period",
    interpret_single = interpret_single
  )
  interpret_fail <- match.arg(interpret_fail)
  inner_set_levels(
    labels = labels,
    to = to,
    label_type = "period",
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail
  )
}
