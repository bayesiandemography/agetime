## HAS_TESTS
#' Limits, Widths, Midpoints, and Intervals from Period Labels
#'
#' Derive lower limits, upper limits,
#' widths, midpoints, and intervals from period labels.
#'
#' Lower and upper limits can be used
#' to filter on periods.
#' See below for examples.
#'
#' `period_mid()` assigns open periods (e.g., `"2025+"`)
#' honorary midpoints.
#' An interval that is open on the right is treated as having
#' the same width as the closed period with the highest lower limit,
#' and an interval that is open on the left is treated as having
#' the same width as the closed period with the lowest upper limit.
#' Honorary midpoints are useful for plotting.
#'
#' `period_interval()` describes each period using
#' interval notation. For instance, `"[2020, 2025)"`
#' includes 2020 but not 2025, and `"(-Inf, 2000)"` has
#' no lower limit. `period_interval()` is useful for checking
#' how labels are being interpreted.
#'
#' @section Rules for interpreting inputs:
#'
#' **Single-year**
#'
#' Labels for single-year periods sometimes refer to
#' the lower limits of periods, and sometimes
#' refer to upper limits. For instance, the label `"2020"`
#' is sometimes used to refer to the period that
#' starts at midnight on 1 January 2020
#' and ends at midnight on 1 January 2021,
#' and is sometimes used to refer to the
#' period that starts at midnight on 1 July 2019
#' and ends at midnight on 1 July 2020.
#'
#' The `interpret_single` argument can be used to distinguish
#' between the two conventions:
#'
#' | `interpret_single`| *Rule*       | *Example* |
#' |---------------|-------------|-------------|
#' | `"lower"` | `"a" -> [a,a+1)` | `"2020" -> [2020,2021)` |
#' | `"upper"` | `"a" -> [a-1,a)` | `"2020" -> [2019,2020)` |
#'
#' **Multi-year**
#'
#' In labels for multi-year periods, the second number is
#' sometimes the upper limit of the period, and sometimes
#' the upper limit minus 1. For instance, the period
#' that starts at midnight on 1 January 2020 and ends
#' at midnight on 1 January 2025 is sometimes labelled
#' `"2020-2025"` and is sometimes labelled `"2020-2024"`.
#'
#' The `interpret_multi` argument can be used to distinguish
#' between the two conventions:
#'
#' | `interpret_multi`| *Rule*       | *Example* |
#' |---------------|-------------|-------------|
#' | `"at_upper"` | `"a-b" -> [a,b)` | `"2020-2025" -> [2020,2025)` |
#' | `"below_upper"` | `"a-b" -> [a,b+1)` | `"2020-2024" -> [2020,2025)` |
#'
#' If `interpret_multi` is `NULL` (the default), then multi-year
#' labels are interpreted using the `"at_upper"` convention.
#' If, however, the `"at_upper"` convention
#' leads to intervals with
#' widths 4, 9, 14, \dots, then \pkg{agetime} emits a message.
#' Supplying an explicit value for `interpret_multi`
#' silences this message.
#'
#' **Open**
#'
#' A period that is open on the left has no lower limit,
#' and a period that is open on the right has no upper limit.
#' Labels for open periods are not affected by `interpret_single`
#' or `interpret_multi`.
#'
#' Some examples of open periods:
#'
#' | *Label* | *Interval* |
#' |---------------|-------------|
#' | `"<2000"`, `"before 2000"`, `"under 2000"` | `(-Inf,2000)` |
#' | `"2000 or earlier"`, `"up to 2000"` | `(-Inf,2001)` |
#' | `"2000+"`, `"2000 or more"`, `"2000 or later"` | `[2000,Inf)` |
#'
#' Labels starting with `"-"`, such as `"-2000"`, are not accepted.
#'
#' **Interval notation**
#'
#' Labels can also be written in interval notation, as in
#' `"[2020, 2025)"` or `"(-Inf, 2000)"`, including the output of
#' `period_interval()`. Labels in interval notation are not
#' affected by `interpret_single` or `interpret_multi`.
#'
#' Brackets are ignored. For instance, `"(2020, 2025)"` is read as
#' `[2020, 2025)`, and so are versions closed on the right, since, in
#' continuous time, the intervals differ only at their limits.
#' When brackets differ from `[a, b)`, \pkg{agetime} emits a
#' message, since labels for whole numbers, such as those created
#' by `cut()`, can mean something different.
#'
#' @param labels Vector of period labels.
#' @param interpret_single How to interpret a label for a single year,
#' such as `"2020"`. Choices are `"lower"` (the default) and `"upper"`.
#' See below for details.
#' @param interpret_multi How to interpret a label
#' that refers to multiple years, such as `"2020-2025"`.
#' Choices are `NULL` (the default), `"at_upper"`,
#' and `"below_upper"`. See below for details.
#' @param interpret_fail Action if element of `labels`
#' cannot be interpreted. Choices are `"error"` (the default),
#' `"warn"`, and `"silent"`.
#' Labels that can't be interpreted become `NA`, which other
#' \pkg{agetime} functions read as missing.
#' @return `period_interval()` returns a character vector,
#' and the other functions return a numeric vector.
#' The result has the same length as `labels`.
#' If `labels` has names, the result has the same names.
#'
#' @seealso
#' Related period functions
#' - [period_set_order()]: Order periods by lower limit.
#'
#' Age and cohort versions
#' - [age_lower()], [age_mid()], [age_upper()], [age_width()],
#'   [age_interval()]
#' - [cohort_lower()], [cohort_mid()], [cohort_upper()],
#'   [cohort_width()], [cohort_interval()]
#'
#' @examples
#' labels <- c("2025-2030", "2020-2025", "2030-2035")
#' period_lower(labels)
#' period_upper(labels)
#' period_width(labels)
#' period_mid(labels)
#' period_interval(labels)
#'
#' ## use 'period_lower()' to filter on period
#' library(dplyr, warn.conflicts = FALSE)
#' df <- tribble(
#'   ~period, ~count,
#'   "2020-2025", 20,
#'   "2025-2030", 5,
#'   "2030-2035", 11
#' )
#' df
#' df |> filter(period_lower(period) >= 2025)
#'
#' ## midpoint of open periods
#' period_mid(c("2020-2030", "2030-2040", "2040+")) # 2045
#' period_mid(c("2020-2025", "2025-2030", "2030+")) # 2032.5
#'
#' ## 'interpret_single' is "lower" (the default)
#' period_lower("2025")
#' period_upper("2025")
#' period_width("2025")
#' period_interval("2025")
#'
#' ## 'interpret_single' is "upper"
#' period_lower("2025", interpret_single = "upper")
#' period_upper("2025", interpret_single = "upper")
#' period_width("2025", interpret_single = "upper")
#' period_interval("2025", interpret_single = "upper")
#'
#' ## 'interpret_multi' is "at_upper"
#' ## (the default, NULL, behaves like "at_upper")
#' period_upper("2025-2030")
#' period_width("2025-2030")
#' period_interval("2025-2030")
#'
#' ## 'interpret_multi' is "below_upper"
#' period_upper("2025-2030", interpret_multi = "below_upper")
#' period_width("2025-2030", interpret_multi = "below_upper")
#' period_interval("2025-2030", interpret_multi = "below_upper")
#'
#' ## no action when 'interpret_fail' is "silent"
#' period_lower(
#'   labels = c("2000-2005", "long time ago"),
#'   interpret_fail = "silent"
#' )
#'
#' ## names of 'labels' are kept
#' periods <- c(base = "2020", forecast = "2025-2030")
#' period_lower(periods)
#' @inheritParams age_lower
#' @export

# When length(labels) == 0, returns numeric(0).
period_lower <- function(labels,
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
  inner_lower(
    labels = labels,
    label_type = "period",
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail
  )
}


#' @export
#' @rdname period_lower
period_mid <- function(labels,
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
  inner_mid(
    labels = labels,
    label_type = "period",
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail
  )
}


#' @export
#' @rdname period_lower
period_upper <- function(labels,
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
  inner_upper(
    labels = labels,
    label_type = "period",
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail
  )
}


#' @export
#' @rdname period_lower
period_width <- function(labels,
                         ## redundant, but keep so interface constant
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
  inner_width(
    labels = labels,
    label_type = "period",
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail
  )
}


#' @export
#' @rdname period_lower
period_interval <- function(labels,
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
  inner_interval(
    labels = labels,
    label_type = "period",
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail
  )
}
