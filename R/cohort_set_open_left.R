#' Specify Open Cohort
#'
#' @description
#' Define a factor level representing an open cohort.
#' Replace existing cohorts where necessary.
#'
#' - `cohort_set_open_left()` defines a cohort with no lower limit.
#' - `cohort_set_open_right()` defines a cohort with no upper limit.
#'
#' @inheritSection cohort_lower Rules for interpreting inputs
#'
#' @inheritParams cohort_lower
#' @param at Point at which intervals become open,
#' e.g. `2020` in `<2020` or `2030` in `2030+`.
#' @return Factor with the same length as `labels`.
#'
#' @seealso
#' Related cohort functions
#' - [cohort_is_open_left()], [cohort_is_open_right()]: Find cohorts
#'   that are open on the left or right, rather than creating one.
#' - [cohort_coarsen()]: Merge cohorts at any break points, not just at
#'   the ends.
#'
#' Age and period versions
#' - [age_set_open_right()]
#' - [period_set_open_left()], [period_set_open_right()]
#'
#' @examples
#' labels <- c("2020-2025", "<2000", "2015")
#' cohort_set_open_left(labels, at = 2020)
#' cohort_set_open_left(labels, at = 2005)
#' cohort_set_open_left(c("2000-2005", "2010-2015"), at = 1990)
#'
#' labels <- c("2020-2025", "2025-2030", "2030")
#' cohort_set_open_right(labels, at = 2030)
#' @export

cohort_set_open_left <- function(labels,
                                    at,
                                    interpret_single = c("lower", "upper"),
                                    interpret_multi = NULL,
                                    interpret_fail = c(
                                      "error", "warn", "silent"
                                    ),
                                 x_arg = rlang::caller_arg(labels),
                                 call = rlang::current_env()) {
  local_caller(args = list(labels = x_arg), call = call)
  interpret_fail <- match.arg(interpret_fail)
  interpret_single <- match.arg(interpret_single)
  interpret_multi <- resolve_interpret_multi(
    interpret_multi = interpret_multi,
    labels = labels,
    labels_other = NULL,
    label_type = "cohort",
    interpret_single = interpret_single
  )
  inner_levels_set_open(
    labels = labels,
    open_boundary = at,
    nm_open_boundary = "at",
    make_open_left = TRUE,
    make_open_right = FALSE,
    label_type = "cohort",
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail
  )
}
