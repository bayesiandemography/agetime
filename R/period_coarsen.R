#' Coarsen Periods
#'
#' Define new periods that contain existing periods.
#'
#' The new periods cannot split existing periods,
#' and are typically wider than the existing periods.
#' 
#' If `labels` is a factor, its levels are modified
#' along with its elements.
#' 
#' @inheritSection period_lower Rules for interpreting inputs
#'
#' @inheritParams period_lower
#' @param breaks Boundaries between periods.
#' A numeric vector.
#' @param open_left Whether to include a period that is open on the left.
#' Optional. See below for details.
#' @param open_right Whether to include a period that is open on the right.
#' Optional. See below for details.
#' @return Factor with the same length as `labels`.
#'
#' @section The `open_left` argument:
#'
#' A period is open on the left if it has no lower limit,
#' e.g. `"<2000"`.
#'
#' By default, the return value has a period
#' that is open on the left if and only if `labels` does.
#' The full range of options is:
#'
#' | `open_left` | `labels` has open on left | Return value has open on left |
#' |-------------|---------------------------|-------------------------------|
#' | `NULL` (default) | Yes | Yes |
#' | `NULL` (default) | No | No |
#' | `TRUE` | Yes | Yes |
#' | `TRUE` | No | Yes |
#' | `FALSE` | Yes | *Error* |
#' | `FALSE` | No | No |
#'
#' @section The `open_right` argument:
#'
#' A period is open on the right if it has no upper limit,
#' e.g. `"2000+"`.
#'
#' By default, the return value has a period
#' that is open on the right if and only if `labels` does.
#' The full range of options is:
#'
#' | `open_right` | `labels` has open on right | Return value has open on right |
#' |--------------|----------------------------|--------------------------------|
#' | `NULL` (default) | Yes | Yes |
#' | `NULL` (default) | No | No |
#' | `TRUE` | Yes | Yes |
#' | `TRUE` | No | Yes |
#' | `FALSE` | Yes | *Error* |
#' | `FALSE` | No | No |
#'
#' @examples
#' labels <- c("2001-2004", "1987-1989", "2000", "2005-2010")
#' period_coarsen(labels, breaks = c(1970, 2000, 2005, 2015))
#'
#' ## let inclusion of open period depend on labels
#' labels_closed <- c("2001-2004", "2005-2010")
#' period_coarsen(labels_closed, breaks = c(2000, 2010, 2020))
#' labels_open <- c("<1970", "2001-2004", "2020+")
#' period_coarsen(labels_open, breaks = c(1970, 2000, 2010, 2020))
#'
#' ## insist on an open period
#' period_coarsen(
#'   labels_closed,
#'   breaks = c(2000, 2010, 2020),
#'   open_right = TRUE
#' )
#'
#' @seealso
#' Related period functions
#' - [period_coarsen_five()], [period_coarsen_ten()]: Coarsen to five-
#'   or ten-year periods, rather than to break points.
#' - [period_coarsen_to()]: Coarsen to an existing set of labels, rather
#'   than to break points.
#' - [period_df_coarsen_to()]: Coarsen a period column in a data frame,
#'   using target labels that can differ between groups.
#' - [period_set_open_left()], [period_set_open_right()]: Merge only the
#'   earliest or latest periods, into an open period.
#'
#' Age and cohort versions
#' - [age_coarsen()]
#' - [cohort_coarsen()]
#' @export

period_coarsen <- function(labels,
                          breaks,
                          open_left = NULL,
                          open_right = NULL,
                          interpret_single = c("lower", "upper"),
                          interpret_multi = NULL,
                          interpret_fail = c("error", "warn", "silent"),
                           x_arg = rlang::caller_arg(labels),
                           call = rlang::current_env()) {
  local_caller(args = list(labels = x_arg), call = call)
  check_open_flag(x = open_left, nm_x = "open_left")
  check_open_flag(x = open_right, nm_x = "open_right")
  interpret_single <- match.arg(interpret_single)
  interpret_multi <- resolve_interpret_multi(
    interpret_multi = interpret_multi,
    labels = labels,
    labels_other = NULL,
    label_type = "period",
    interpret_single = interpret_single
  )
  interpret_fail <- match.arg(interpret_fail)
  inner_coarsen(
    labels = labels,
    breaks = breaks,
    is_open_left = open_left,
    is_open_right = open_right,
    label_type = "period",
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail,
    minimal_levels = FALSE
  )
}


#' Coarsen Periods to a Target Classification
#'
#' Recode period labels so they match a second set of labels.
#'
#' Every interval in `labels` must lie in exactly one interval in `to`.
#' Intervals in `to` must not overlap. Gaps in `to` are allowed,
#' provided that no intervals in `labels` fall within them.
#'
#' If `labels` is a factor, its levels are modified
#' along with its elements.
#'
#' Levels of the return value come from `to`. If `to` is a factor,
#' the levels are the levels of `to`, in the same order, including
#' levels that do not appear in `to`. Otherwise, the levels are the
#' unique values of `to`, in the order in which they first appear.
#'
#' @inheritSection period_lower Rules for interpreting inputs
#'
#' @inheritParams period_lower
#' @param to Vector of period labels giving the target classification.
#' @param interpret_fail Action if an element of `labels` or `to`
#' cannot be interpreted. Choices are `"error"` (the default),
#' `"warn"`, and `"silent"`.
#' @return Factor with the same length as `labels`.
#'
#' @examples
#' labels <- c("2020", "2021", "2025")
#' to <- c("2020-2025", "2025-2030")
#' period_coarsen_to(labels, to)
#'
#' ## unused labels in `to` are kept as levels
#' period_coarsen_to(c("2020", "2021"), to)
#' @seealso
#' Related period functions
#' - [period_coarsen()]: Coarsen to break points, rather than to an
#'   existing set of labels.
#' - [period_df_coarsen_to()]: Coarsen a period column in a data frame,
#'   using target labels that can differ between groups.
#' - [period_mapping()]: Show how two sets of labels relate, rather than
#'   recoding.
#' - [period_standard()]: Convert labels to the standard format, without
#'   merging periods.
#'
#' Age and cohort versions
#' - [age_coarsen_to()]
#' - [cohort_coarsen_to()]
#' @inheritParams age_coarsen_to
#' @export

period_coarsen_to <- function(labels,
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
  inner_coarsen_to(
    labels = labels,
    to = to,
    label_type = "period",
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail
  )
}


#' Coarsen to Periods with Equal Widths
#'
#' @description
#'
#' Coarsen the periods defined by `labels`.
#' The new periods must contain
#' the old periods, and (except for open periods)
#' all have the same width.
#'
#' - `period_coarsen_five()` Five-year periods
#' - `period_coarsen_ten()` Ten-year periods
#'
#' @details
#'
#' The new periods cannot split existing
#' periods, and are typically wider than the existing periods.
#' 
#' If `labels` is a factor, its levels are modified
#' along with its elements.
#'
#' @inheritSection period_lower Rules for interpreting inputs
#'
#' @inheritParams period_lower
#' @param offset Parameter controlling
#' alignment of periods. Default is `0`.
#' @return Factor with the same length as `labels`.
#' @inheritParams period_coarsen
#'
#' @seealso
#' Related period functions
#' - [period_coarsen()]: Coarsen to break points, rather than to five-
#'   or ten-year periods.
#' - [period_coarsen_to()]: Coarsen to an existing set of labels, rather
#'   than to five- or ten-year periods.
#' - [period_fill()], [period_fill_one()], [period_fill_five()],
#'   [period_fill_ten()]: Add periods that are missing, rather than
#'   merging existing ones.
#'
#' Age and cohort versions
#' - [age_coarsen_five()], [age_coarsen_ten()], [age_coarsen_life()]
#' - [cohort_coarsen_five()], [cohort_coarsen_ten()]
#'
#' @examples
#' labels <- c("2002-2004", "1987-1989", "2000", "Total")
#' period_coarsen_five(labels)
#' period_coarsen_ten(labels)
#'
#' ## align to different boundaries
#' period_coarsen_five(labels, offset = 2)
#'
#' ## let inclusion of open period depend on labels
#' period_coarsen_five(c("<2020", "2020-2025"))
#'
#' ## insist on an open period
#' period_coarsen_five(c("2010", "2020-2025"), open_right = TRUE)
#' @inheritSection period_coarsen The `open_left` argument
#' @inheritSection period_coarsen The `open_right` argument
#' @export

period_coarsen_five <- function(labels,
                               offset = 0,
                               open_left = NULL,
                               open_right = NULL,
                               interpret_single = c("lower", "upper"),
                               interpret_multi = NULL,
                               interpret_fail = c("error", "warn", "silent"),
                                x_arg = rlang::caller_arg(labels),
                                call = rlang::current_env()) {
  local_caller(args = list(labels = x_arg), call = call)
  check_open_flag(x = open_left, nm_x = "open_left")
  check_open_flag(x = open_right, nm_x = "open_right")
  interpret_single <- match.arg(interpret_single)
  interpret_multi <- resolve_interpret_multi(
    interpret_multi = interpret_multi,
    labels = labels,
    labels_other = NULL,
    label_type = "period",
    interpret_single = interpret_single
  )
  interpret_fail <- match.arg(interpret_fail)
  inner_coarsen_width(
    labels = labels,
    width = 5L,
    offset = offset,
    is_open_left = open_left,
    is_open_right = open_right,
    label_type = "period",
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail
  )
}

#' @rdname period_coarsen_five
#' @inheritParams period_coarsen
#' @export
period_coarsen_ten <- function(labels,
                              offset = 0,
                              open_left = NULL,
                              open_right = NULL,
                              interpret_single = c("lower", "upper"),
                              interpret_multi = NULL,
                              interpret_fail = c("error", "warn", "silent"),
                               x_arg = rlang::caller_arg(labels),
                               call = rlang::current_env()) {
  local_caller(args = list(labels = x_arg), call = call)
  check_open_flag(x = open_left, nm_x = "open_left")
  check_open_flag(x = open_right, nm_x = "open_right")
  interpret_single <- match.arg(interpret_single)
  interpret_multi <- resolve_interpret_multi(
    interpret_multi = interpret_multi,
    labels = labels,
    labels_other = NULL,
    label_type = "period",
    interpret_single = interpret_single
  )
  interpret_fail <- match.arg(interpret_fail)
  inner_coarsen_width(
    labels = labels,
    width = 10L,
    offset = offset,
    is_open_left = open_left,
    is_open_right = open_right,
    label_type = "period",
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail
  )
}
