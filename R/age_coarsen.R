#' Coarsen Age Groups
#'
#' Define new age groups that contain existing age groups.
#'
#' The new age groups cannot split existing
#' age groups, and are typically wider than the existing age groups.
#' 
#' If `labels` is a factor, its levels are modified
#' along with its elements.
#'
#' @inheritParams age_lower
#' @param breaks Boundaries between age groups.
#' A numeric vector.
#' @param open_right Whether to include an age group that is
#' open on the right. Optional. See below for details.
#' @return Factor with the same length as `labels`.
#'
#' @section The `open_right` argument:
#'
#' An age group is open on the right if it has no upper limit,
#' e.g. `"100+"`.
#'
#' By default, the return value has an open age group
#' if and only if `labels` does. The full range of options is:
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
#' labels <- c("10-14", "16", "22-23")
#' age_coarsen(labels, breaks = c(10, 15, 25))
#'
#' ## let inclusion of open age group depend on labels
#' labels_no_open <- c("1-4", "87-89", "0", "50-54")
#' age_coarsen(labels_no_open, breaks = c(0, 10, 40, 90))
#' labels_has_open <- c("1-4", "87+", "0", "50-54")
#' age_coarsen(labels_has_open, breaks = c(0, 10, 40, 87))
#'
#' ## insist on an open age group
#' age_coarsen(
#'   labels_no_open,
#'   breaks = c(0, 10, 40, 90),
#'   open_right = TRUE
#' )
#' @seealso
#' Related age functions
#' - [age_coarsen_five()], [age_coarsen_ten()], [age_coarsen_life()]:
#'   Coarsen to standard age groups, rather than to break points.
#' - [age_coarsen_to()]: Coarsen to an existing set of labels, rather
#'   than to break points.
#' - [age_df_coarsen_to()]: Coarsen an age column in a data frame, using
#'   target labels that can differ between groups.
#' - [age_set_open_right()]: Merge only the oldest age groups, into an
#'   open age group.
#'
#' Period and cohort versions
#' - [period_coarsen()]
#' - [cohort_coarsen()]
#' @export

age_coarsen <- function(labels,
                       breaks,
                       open_right = NULL,
                       interpret_fail = c("error", "warn", "silent"),
                        x_arg = rlang::caller_arg(labels),
                        call = rlang::current_env()) {
  local_caller(args = list(labels = x_arg), call = call)
  check_open_flag(x = open_right, nm_x = "open_right")
  interpret_fail <- match.arg(interpret_fail)
  inner_coarsen(
    labels = labels,
    breaks = breaks,
    is_open_left = NULL,
    is_open_right = open_right,
    label_type = "age",
    interpret_single = "lower",
    interpret_multi = "below_upper",
    interpret_fail = interpret_fail,
    minimal_levels = FALSE
  )
}


#' Coarsen Age Groups to a Target Classification
#'
#' Recode age group labels so they match a second set of labels.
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
#' @inheritParams age_lower
#' @param to Vector of age group labels giving the target classification.
#' @param interpret_fail Action if an element of `labels` or `to`
#' cannot be interpreted. Choices are `"error"` (the default),
#' `"warn"`, and `"silent"`.
#' @return Factor with the same length as `labels`.
#'
#' @examples
#' labels <- c("0", "1", "5", "10", "11")
#' to <- c("0-4", "5-9", "10-14")
#' age_coarsen_to(labels, to)
#'
#' ## unused labels in `to` are kept as levels
#' age_coarsen_to(c("0", "1"), to)
#' @seealso
#' Related age functions
#' - [age_coarsen()]: Coarsen to break points, rather than to an
#'   existing set of labels.
#' - [age_df_coarsen_to()]: Coarsen an age column in a data frame, using
#'   target labels that can differ between groups.
#' - [age_mapping()]: Show how two sets of labels relate, rather than
#'   recoding.
#' - [age_standard()]: Convert labels to the standard format, without
#'   merging age groups.
#'
#' Period and cohort versions
#' - [period_coarsen_to()]
#' - [cohort_coarsen_to()]
#' @export
#' @param to_arg For developers. Name of `to` to use in error and warning
#' messages. Defaults to the expression supplied for `to`.

age_coarsen_to <- function(labels,
                           to,
                           interpret_fail = c("error", "warn", "silent"),
                           x_arg = rlang::caller_arg(labels),
                           to_arg = rlang::caller_arg(to),
                           call = rlang::current_env()) {
  local_caller(args = list(labels = x_arg, to = to_arg), call = call)
  interpret_fail <- match.arg(interpret_fail)
  inner_coarsen_to(
    labels = labels,
    to = to,
    label_type = "age",
    interpret_single = "lower",
    interpret_multi = "below_upper",
    interpret_fail = interpret_fail
  )
}


#' Coarsen to Specialised Age Groups
#'
#' @description
#'
#' Define new age groups that contain existing
#' age groups and that follow a regular
#' pattern:
#'
#' - `age_coarsen_five()` Five-year age groups
#' - `age_coarsen_ten()` Ten-year age groups
#' - `age_coarsen_life()` Age groups used in
#'   [abridged life tables][life_table_ages]
#'
#' @details
#'
#' The new age groups cannot split existing
#' age groups.
#' 
#' If `labels` is a factor, its levels are modified
#' along with its elements.
#'
#' @inheritParams age_lower
#' @inheritParams age_coarsen
#' @return Factor with the same length as `labels`.
#'
#' @inheritSection age_coarsen The `open_right` argument
#'
#' @seealso
#' Related age functions
#' - [age_coarsen()]: Coarsen to break points, rather than to standard
#'   age groups.
#' - [age_coarsen_to()]: Coarsen to an existing set of labels, rather
#'   than to standard age groups.
#' - [age_fill()], [age_fill_one()], [age_fill_five()], [age_fill_ten()],
#'   [age_fill_life()]: Add age groups that are missing, rather than
#'   merging existing ones.
#'
#' Period and cohort versions
#' - [period_coarsen_five()], [period_coarsen_ten()]
#' - [cohort_coarsen_five()], [cohort_coarsen_ten()]
#'
#' @examples
#' labels <- c("1-3", "16-19", "0", "31+", "total", "22")
#' age_coarsen_five(labels)
#' age_coarsen_ten(labels)
#' age_coarsen_life(labels)
#'
#' labels_no_open <- c("1-3", "16-19", "0", "total", "22")
#' age_coarsen_five(labels_no_open)
#' age_coarsen_five(labels_no_open, open_right = TRUE)
#' @export

age_coarsen_five <- function(labels,
                            open_right = NULL,
                            interpret_fail = c("error", "warn", "silent"),
                             x_arg = rlang::caller_arg(labels),
                             call = rlang::current_env()) {
  local_caller(args = list(labels = x_arg), call = call)
  check_open_flag(x = open_right, nm_x = "open_right")
  interpret_fail <- match.arg(interpret_fail)
  inner_coarsen_width(
    labels = labels,
    width = 5L,
    offset = 0L,
    is_open_left = NULL,
    is_open_right = open_right,
    label_type = "age",
    interpret_single = "lower",
    interpret_multi = "below_upper",
    interpret_fail = interpret_fail
  )
}

#' @rdname age_coarsen_five
#' @export
age_coarsen_ten <- function(labels,
                           open_right = NULL,
                           interpret_fail = c("error", "warn", "silent"),
                            x_arg = rlang::caller_arg(labels),
                            call = rlang::current_env()) {
  local_caller(args = list(labels = x_arg), call = call)
  check_open_flag(x = open_right, nm_x = "open_right")
  interpret_fail <- match.arg(interpret_fail)
  inner_coarsen_width(
    labels = labels,
    width = 10L,
    offset = 0L,
    is_open_left = NULL,
    is_open_right = open_right,
    label_type = "age",
    interpret_single = "lower",
    interpret_multi = "below_upper",
    interpret_fail = interpret_fail
  )
}

#' @rdname age_coarsen_five
#' @export
age_coarsen_life <- function(labels,
                            open_right = NULL,
                            interpret_fail = c("error", "warn", "silent"),
                             x_arg = rlang::caller_arg(labels),
                             call = rlang::current_env()) {
  local_caller(args = list(labels = x_arg), call = call)
  check_open_flag(x = open_right, nm_x = "open_right")
  is_ordered <- is.factor(labels) && is.ordered(labels)
  labels <- to_character_or_factor(
    labels = labels,
    nm_labels = "labels",
    length_zero_ok = TRUE
  )
  interpret_fail <- match.arg(interpret_fail)
  if (identical(length(labels), 0L) && nlevels(labels) == 0L) {
    return(factor(levels = character(), ordered = is_ordered))
  }
  intervals <- intervals(
    labels = labels,
    label_type = "age",
    interpret_single = "lower",
    interpret_multi = "below_upper",
    interpret_fail = interpret_fail
  )
  l <- get_lower(intervals)
  u <- get_upper(intervals)
  if (int_is_open_right(intervals)) {
    top_lower <- min(l[is.infinite(u)], na.rm = TRUE)
  } else {
    u_max <- max(u[is.finite(u)], na.rm = TRUE)
    if (u_max <= 5L) {
      top_lower <- 5L
    } else {
      top_lower <- u_max
      if (top_lower %% 5L != 0L) {
        top_lower <- top_lower + (5L - top_lower %% 5L)
      }
    }
  }
  if (top_lower <= 5L) {
    breaks <- c(0L, 1L, 5L)
  } else {
    breaks <- c(0L, 1L, seq.int(from = 5L, to = top_lower, by = 5L))
  }
  inner_coarsen(
    labels = labels,
    breaks = breaks,
    is_open_left = NULL,
    is_open_right = open_right,
    label_type = "age",
    interpret_single = "lower",
    interpret_multi = "below_upper",
    interpret_fail = interpret_fail,
    minimal_levels = TRUE
  )
}
