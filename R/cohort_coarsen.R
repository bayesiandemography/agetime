#' Coarsen Cohorts
#'
#' Define new cohorts that contain existing cohorts.
#'
#' The new cohorts cannot split existing cohorts,
#' and are typically wider than the existing cohorts.
#' 
#' If `labels` is a factor, its levels are modified
#' along with its elements.
#'
#' @inheritSection cohort_lower Rules for interpreting inputs
#'
#' @inheritParams cohort_lower
#' @param breaks Boundaries between cohorts.
#' A numeric vector.
#' @param open_left Whether to include a cohort that is open on the left.
#' Optional. See below for details.
#' @param open_right Whether to include a cohort that is open on the right.
#' Optional. See below for details.
#' @return Factor with the same length as `labels`.
#'
#' @section The `open_left` argument:
#'
#' A cohort is open on the left if it has no lower limit,
#' e.g. `"<2000"`.
#'
#' By default, the return value has a cohort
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
#' A cohort is open on the right if it has no upper limit,
#' e.g. `"2000+"`.
#'
#' By default, the return value has a cohort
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
#' cohort_coarsen(labels, breaks = c(1970, 2000, 2005, 2015))
#'
#' ## let inclusion of open cohort depend on labels
#' labels_closed <- c("2001-2004", "2005-2010")
#' cohort_coarsen(labels_closed, breaks = c(2000, 2010, 2020))
#' labels_open <- c("<1970", "2001-2004", "2020+")
#' cohort_coarsen(labels_open, breaks = c(1970, 2000, 2010, 2020))
#'
#' ## insist on an open cohort
#' cohort_coarsen(
#'   labels_closed,
#'   breaks = c(2000, 2010, 2020),
#'   open_right = TRUE
#' )
#'
#' @seealso
#' Related cohort functions
#' - [cohort_coarsen_five()], [cohort_coarsen_ten()]: Coarsen to five-
#'   or ten-year cohorts, rather than to break points.
#' - [cohort_coarsen_to()]: Coarsen to an existing set of labels, rather
#'   than to break points.
#' - [cohort_df_coarsen_to()]: Coarsen a cohort column in a data frame,
#'   using target labels that can differ between groups.
#' - [cohort_set_open_left()], [cohort_set_open_right()]: Merge only the
#'   earliest or latest cohorts, into an open cohort.
#'
#' Age and period versions
#' - [age_coarsen()]
#' - [period_coarsen()]
#' @export

cohort_coarsen <- function(labels,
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
    label_type = "cohort",
    interpret_single = interpret_single
  )
  interpret_fail <- match.arg(interpret_fail)
  inner_coarsen(
    labels = labels,
    breaks = breaks,
    is_open_left = open_left,
    is_open_right = open_right,
    label_type = "cohort",
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail,
    minimal_levels = FALSE
  )
}


#' Coarsen Cohorts to a Target Classification
#'
#' Recode cohort labels so they match a second set of labels.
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
#' @inheritSection cohort_lower Rules for interpreting inputs
#'
#' @inheritParams cohort_lower
#' @param to Vector of cohort labels giving the target classification.
#' @param interpret_fail Action if an element of `labels` or `to`
#' cannot be interpreted. Choices are `"error"` (the default),
#' `"warn"`, and `"silent"`.
#' @return Factor with the same length as `labels`.
#'
#' @examples
#' labels <- c("2020", "2021", "2025")
#' to <- c("2020-2025", "2025-2030")
#' cohort_coarsen_to(labels, to)
#'
#' ## unused labels in `to` are kept as levels
#' cohort_coarsen_to(c("2020", "2021"), to)
#' @seealso
#' Related cohort functions
#' - [cohort_coarsen()]: Coarsen to break points, rather than to an
#'   existing set of labels.
#' - [cohort_df_coarsen_to()]: Coarsen a cohort column in a data frame,
#'   using target labels that can differ between groups.
#' - [cohort_mapping()]: Show how two sets of labels relate, rather than
#'   recoding.
#' - [cohort_standard()]: Convert labels to the standard format, without
#'   merging cohorts.
#'
#' Age and period versions
#' - [age_coarsen_to()]
#' - [period_coarsen_to()]
#' @inheritParams age_coarsen_to
#' @export

cohort_coarsen_to <- function(labels,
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
  inner_coarsen_to(
    labels = labels,
    to = to,
    label_type = "cohort",
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail
  )
}


#' Coarsen to Cohorts with Equal Widths
#'
#' @description
#'
#' Coarsen the cohorts defined by `labels`.
#' The new cohorts must contain
#' the old cohorts, and (except for open cohorts)
#' all have the same width.
#'
#' - `cohort_coarsen_five()` Five-year cohorts
#' - `cohort_coarsen_ten()` Ten-year cohorts
#'
#' @details
#'
#' The new cohorts cannot split existing
#' cohorts, and are typically wider than the existing cohorts.
#' 
#' If `labels` is a factor, its levels are modified
#' along with its elements.
#'
#' @inheritSection cohort_lower Rules for interpreting inputs
#'
#' @inheritParams cohort_lower
#' @param offset Parameter controlling
#' alignment of cohorts. Default is `0`.
#' @return Factor with the same length as `labels`.
#'
#' @seealso
#' Related cohort functions
#' - [cohort_coarsen()]: Coarsen to break points, rather than to five-
#'   or ten-year cohorts.
#' - [cohort_coarsen_to()]: Coarsen to an existing set of labels, rather
#'   than to five- or ten-year cohorts.
#' - [cohort_fill()], [cohort_fill_one()], [cohort_fill_five()],
#'   [cohort_fill_ten()]: Add cohorts that are missing, rather than
#'   merging existing ones.
#'
#' Age and period versions
#' - [age_coarsen_five()], [age_coarsen_ten()], [age_coarsen_life()]
#' - [period_coarsen_five()], [period_coarsen_ten()]
#'
#' @examples
#' labels <- c("2002-2004", "1987-1989", "2000", "Total")
#' cohort_coarsen_five(labels)
#' cohort_coarsen_ten(labels)
#'
#' ## align to different boundaries
#' cohort_coarsen_five(labels, offset = 2)
#'
#' ## let inclusion of open cohort depend on labels
#' cohort_coarsen_five(c("2010", "2020-2025"))
#'
#' ## insist on an open cohort
#' cohort_coarsen_five(c("2010", "2020-2025"), open_left = TRUE)
#' @inheritParams cohort_coarsen
#' @inheritSection cohort_coarsen The `open_left` argument
#' @inheritSection cohort_coarsen The `open_right` argument
#' @export

cohort_coarsen_five <- function(labels,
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
    label_type = "cohort",
    interpret_single = interpret_single
  )
  interpret_fail <- match.arg(interpret_fail)
  inner_coarsen_width(
    labels = labels,
    width = 5L,
    offset = offset,
    is_open_left = open_left,
    is_open_right = open_right,
    label_type = "cohort",
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail
  )
}

#' @rdname cohort_coarsen_five
#' @export
cohort_coarsen_ten <- function(labels,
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
    label_type = "cohort",
    interpret_single = interpret_single
  )
  interpret_fail <- match.arg(interpret_fail)
  inner_coarsen_width(
    labels = labels,
    width = 10L,
    offset = offset,
    is_open_left = open_left,
    is_open_right = open_right,
    label_type = "cohort",
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail
  )
}
