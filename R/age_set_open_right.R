#' Specify Open Age Group
#'
#' Define a factor level representing an age group with no upper limit.
#' Replace existing age groups where necessary.
#'
#' @inheritParams age_lower
#' @param at Point at which intervals become open,
#' e.g. `80` in `80+`.
#' @return Factor with the same length as `labels`.
#'
#' @seealso
#' Related age functions
#' - [age_is_open_right()]: Find age groups with no upper limit, rather
#'   than creating one.
#' - [age_coarsen()]: Merge age groups at any break points, not just at
#'   the top.
#'
#' Period and cohort versions
#' - [period_set_open_left()], [period_set_open_right()]
#' - [cohort_set_open_left()], [cohort_set_open_right()]
#'
#' @examples
#' labels <- c("20-24", "80-84", "100+")
#' age_set_open_right(labels, at = 80)
#' age_set_open_right(labels, at = 50)
#' age_set_open_right(c("0-4", "60-64"), at = 70)
#' @export

age_set_open_right <- function(labels,
                                  at,
                                  interpret_fail = c("error", "warn", "silent"),
                               x_arg = rlang::caller_arg(labels),
                               call = rlang::current_env()) {
  local_caller(args = list(labels = x_arg), call = call)
  interpret_fail <- match.arg(interpret_fail)
  inner_levels_set_open(
    labels = labels,
    open_boundary = at,
    nm_open_boundary = "at",
    make_open_left = FALSE,
    make_open_right = TRUE,
    label_type = "age",
    interpret_single = "lower",
    interpret_multi = "below_upper",
    interpret_fail = interpret_fail
  )
}
