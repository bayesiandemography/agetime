#' Identify Period Labels for Totals
#'
#' Find categories representing totals in period labels.
#'
#' @inheritSection period_lower Rules for interpreting inputs
#'
#' @inheritParams period_lower
#'
#' @return Logical vector with the same length as `labels`.
#' If `labels` has names, the result has the same names.
#'
#' @seealso
#' Related period functions
#' - [period_is_subtotal()]: Find labels for subtotals.
#' - [period_is_missing()]: Find labels for missing values.
#' - [period_is_open_left()], [period_is_open_right()]: Find periods
#'   that are open on the left or right.
#' - [period_diagnose_levels()], [period_assert_levels()]: Check the
#'   levels of a factor, including unused levels.
#' - [period_df_diagnose_values()], [period_df_assert_values()]: Check
#'   period labels in a data frame column, optionally within groups.
#'
#' Age and cohort versions
#' - [age_is_total()]
#' - [cohort_is_total()]
#'
#' @examples
#' labels <- c("2020-2025", "2025-2030", "2020-2035", "Total")
#' period_is_total(labels)
#' period_is_subtotal(labels)
#'
#' labels <- c("2020-2025", "Total", "1999", "ALL")
#' period_is_total(labels)
#'
#' ## use to filter data
#' library(dplyr, warn.conflicts = FALSE)
#' df <- data.frame(
#'   period = c("2020-2025", "2025-2030", "2020-2035", "Total"),
#'   value = c(100, 200, 300, 400)
#' )
#' df |>
#'   filter(!period_is_total(period))
#' @export

# When length(labels) == 0, returns logical(0).
period_is_total <- function(labels,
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
  inner_is_total(
    labels = labels,
    label_type = "period",
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail
  )
}


#' Identify Missing Period Labels
#'
#' Find categories representing missing, not stated, or `NA` values
#' in period labels.
#'
#' @inheritSection period_lower Rules for interpreting inputs
#'
#' @inheritParams period_lower
#'
#' @return Logical vector with the same length as `labels`.
#' If `labels` has names, the result has the same names.
#'
#' @seealso
#' Related period functions
#' - [period_is_total()]: Find labels for totals.
#' - [period_is_subtotal()]: Find labels for subtotals.
#' - [period_is_open_left()], [period_is_open_right()]: Find periods
#'   that are open on the left or right.
#' - [period_diagnose_levels()], [period_assert_levels()]: Check the
#'   levels of a factor, including unused levels.
#' - [period_df_diagnose_values()], [period_df_assert_values()]: Check
#'   period labels in a data frame column, optionally within groups.
#'
#' Age and cohort versions
#' - [age_is_missing()]
#' - [cohort_is_missing()]
#'
#' @examples
#' labels <- c("2020-2025", NA, "not stated", "Total", "missing")
#' period_is_missing(labels)
#' @export

# When length(labels) == 0, returns logical(0).
period_is_missing <- function(labels,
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
  inner_is_missing(
    labels = labels,
    label_type = "period",
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail
  )
}


#' Identify Periods With No Lower Limit or No Upper Limit
#'
#' Find periods that are open on the left or right.
#'
#' - `period_is_open_left()` finds periods open on the left
#'   (has no lower limit).
#' - `period_is_open_right()` finds periods open on the right
#'   (has no upper limit).
#'
#' @inheritSection period_lower Rules for interpreting inputs
#'
#' @inheritParams period_lower
#'
#' @return Logical vector with the same length as `labels`.
#' If `labels` has names, the result has the same names.
#'
#' @seealso
#' Related period functions
#' - [period_is_total()]: Find labels for totals.
#' - [period_is_subtotal()]: Find labels for subtotals.
#' - [period_is_missing()]: Find labels for missing values.
#' - [period_set_open_left()], [period_set_open_right()]: Create an open
#'   period, merging periods where needed.
#' - [period_diagnose_levels()], [period_assert_levels()]: Check the
#'   levels of a factor, including unused levels.
#' - [period_df_diagnose_values()], [period_df_assert_values()]: Check
#'   period labels in a data frame column, optionally within groups.
#'
#' Age and cohort versions
#' - [age_is_open_right()]
#' - [cohort_is_open_left()], [cohort_is_open_right()]
#'
#' @examples
#' labels <- c("2020", "<1900", "2020-2030", "2000 or more", "2030+")
#' period_is_open_left(labels)
#' period_is_open_right(labels)
#' @export

# When length(labels) == 0, returns logical(0).
period_is_open_left <- function(labels,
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
  inner_is_open(
    labels = labels,
    label_type = "period",
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail,
    check_open_left = TRUE,
    check_open_right = FALSE
  )
}


#' @rdname period_is_open_left
#' @export

# When length(labels) == 0, returns logical(0).
period_is_open_right <- function(labels,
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
  inner_is_open(
    labels = labels,
    label_type = "period",
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail,
    check_open_left = FALSE,
    check_open_right = TRUE
  )
}
