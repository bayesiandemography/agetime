## HAS_TESTS
#' Limits, Widths, Midpoints, and Intervals from Age Group Labels
#'
#' Derive lower limits, upper limits,
#' widths, midpoints, and intervals from age group labels.
#'
#' Lower and upper limits can be used
#' to filter on age. See below for examples.
#'
#' `age_mid()` assigns open age groups (e.g., `"100+"`)
#' honorary midpoints.
#' An open age group is treated as having the same width as the
#' closed age group with the highest lower limit, so that,
#' for instance, the midpoint of `"100+"` is `102.5` when
#' the other age groups are five-year groups.
#' If `labels` has no closed age groups, `age_mid()`
#' throws an error.
#' Honorary midpoints are useful for plotting.
#'
#' `age_interval()` describes each age group using
#' interval notation. For instance, `"[5, 10)"`
#' includes age 5 but not age 10, and `"[100, Inf)"` has
#' no upper limit. `age_interval()` is useful for checking
#' how labels are being interpreted.
#'
#' Age group labels can also be written in interval
#' notation, as in `"[5, 10)"` or `"[100, Inf)"`. Brackets are
#' ignored. For instance, `"(5, 10)"` is read as `[5, 10)`, and so
#' are versions closed on the right, since, in continuous time, the
#' intervals differ only at their limits. When brackets differ from
#' `[a, b)`, \pkg{agetime} emits a message, since labels for whole
#' numbers, such as those created by `cut()`, can mean something
#' different.
#'
#' @param labels Vector of age group labels.
#' @param interpret_fail Action if element of `labels`
#' cannot be interpreted. Choices are `"error"` (the default),
#' `"warn"`, and `"silent"`.
#' Labels that can't be interpreted become `NA`, which other
#' \pkg{agetime} functions read as missing.
#' @return `age_interval()` returns a character vector,
#' and the other functions return a numeric vector.
#' The result has the same length as `labels`.
#' If `labels` has names, the result has the same names.
#'
#' @seealso
#' Related age functions
#' - [age_set_order()]: Order age groups by lower limit.
#'
#' Period and cohort versions
#' - [period_lower()], [period_mid()], [period_upper()],
#'   [period_width()], [period_interval()]
#' - [cohort_lower()], [cohort_mid()], [cohort_upper()],
#'   [cohort_width()], [cohort_interval()]
#'
#' @examples
#' labels <- c("5-9", "10-14", "100+")
#' age_lower(labels)
#' age_upper(labels)
#' age_width(labels)
#' age_mid(labels)
#' age_interval(labels)
#'
#' ## use 'age_lower()' to filter on age
#' library(dplyr, warn.conflicts = FALSE)
#' df <- tribble(
#'   ~age, ~count,
#'   "5-9", 11,
#'   "10-14", 20,
#'   "100+", 7
#' )
#' df
#' df |> filter(age_lower(age) >= 10)
#'
#' ## midpoint of open intervals
#' age_mid(c("80-89", "90-99", "100+")) # 105
#' age_mid(c("90-94", "95-99", "100+")) # 102.5
#'
#' ## no action when 'interpret_fail' is "silent"
#' age_lower(
#'   labels = c("0-4", "young people", "50plus"),
#'   interpret_fail = "silent"
#' )
#'
#' ## names of 'labels' are kept
#' pop <- c(young = "0-14", working = "15-64", old = "65+")
#' age_lower(pop)
#' @export
#' @param x_arg For developers. Name of `labels` to use in error and warning
#' messages. Defaults to the expression supplied for `labels`.
#' @param call For developers. Environment of the function to name
#' in error and warning messages.

# When length(labels) == 0, returns numeric(0).
age_lower <- function(labels,
                      interpret_fail = c("error", "warn", "silent"),
                      x_arg = rlang::caller_arg(labels),
                      call = rlang::current_env()) {
  local_caller(args = list(labels = x_arg), call = call)
  interpret_fail <- match.arg(interpret_fail)
  inner_lower(
    labels = labels,
    label_type = "age",
    interpret_single = "lower",
    interpret_multi = "below_upper",
    interpret_fail = interpret_fail
  )
}

#' @export
#' @rdname age_lower
age_mid <- function(labels,
                    interpret_fail = c("error", "warn", "silent"),
                    x_arg = rlang::caller_arg(labels),
                    call = rlang::current_env()) {
  local_caller(args = list(labels = x_arg), call = call)
  interpret_fail <- match.arg(interpret_fail)
  inner_mid(
    labels = labels,
    label_type = "age",
    interpret_single = "lower",
    interpret_multi = "below_upper",
    interpret_fail = interpret_fail
  )
}

#' @export
#' @rdname age_lower
age_upper <- function(labels,
                      interpret_fail = c("error", "warn", "silent"),
                      x_arg = rlang::caller_arg(labels),
                      call = rlang::current_env()) {
  local_caller(args = list(labels = x_arg), call = call)
  interpret_fail <- match.arg(interpret_fail)
  inner_upper(
    labels = labels,
    label_type = "age",
    interpret_single = "lower",
    interpret_multi = "below_upper",
    interpret_fail = interpret_fail
  )
}

#' @export
#' @rdname age_lower
age_width <- function(labels,
                      interpret_fail = c("error", "warn", "silent"),
                      x_arg = rlang::caller_arg(labels),
                      call = rlang::current_env()) {
  local_caller(args = list(labels = x_arg), call = call)
  interpret_fail <- match.arg(interpret_fail)
  inner_width(
    labels = labels,
    label_type = "age",
    interpret_single = "lower",
    interpret_multi = "below_upper",
    interpret_fail = interpret_fail
  )
}

#' @export
#' @rdname age_lower
age_interval <- function(labels,
                         interpret_fail = c("error", "warn", "silent"),
                         x_arg = rlang::caller_arg(labels),
                         call = rlang::current_env()) {
  local_caller(args = list(labels = x_arg), call = call)
  interpret_fail <- match.arg(interpret_fail)
  inner_interval(
    labels = labels,
    label_type = "age",
    interpret_single = "lower",
    interpret_multi = "below_upper",
    interpret_fail = interpret_fail
  )
}
