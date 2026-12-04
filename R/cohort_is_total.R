#' Identify Cohort Labels for Totals
#'
#' Find categories representing totals in cohort labels.
#'
#' @inheritSection cohort_lower Rules for interpreting inputs
#'
#' @inheritParams cohort_lower
#'
#' @return Logical vector with the same length as `labels`.
#' If `labels` has names, the result has the same names.
#'
#' @seealso
#' Related cohort functions
#' - [cohort_is_subtotal()]: Find labels for subtotals.
#' - [cohort_is_missing()]: Find labels for missing values.
#' - [cohort_is_open_left()], [cohort_is_open_right()]: Find cohorts
#'   that are open on the left or right.
#' - [cohort_diagnose_levels()], [cohort_assert_levels()]: Check the
#'   levels of a factor, including unused levels.
#' - [cohort_df_diagnose_values()], [cohort_df_assert_values()]: Check
#'   cohort labels in a data frame column, optionally within groups.
#'
#' Age and period versions
#' - [age_is_total()]
#' - [period_is_total()]
#'
#' @examples
#' labels <- c("2020-2025", "2025-2030", "2020-2035", "Total")
#' cohort_is_total(labels)
#' cohort_is_subtotal(labels)
#'
#' labels <- c("2020-2025", "Total", "1999", "ALL")
#' cohort_is_total(labels)
#'
#' ## use to filter data
#' library(dplyr, warn.conflicts = FALSE)
#' df <- data.frame(
#'   cohort = c("2020-2025", "2025-2030", "2020-2035", "Total"),
#'   value = c(100, 200, 300, 400)
#' )
#' df |>
#'   filter(!cohort_is_total(cohort))
#' @export

# When length(labels) == 0, returns logical(0).
cohort_is_total <- function(labels,
                            interpret_single = c("lower", "upper"),
                            interpret_multi = NULL,
                            interpret_fail = c("error", "warn", "silent"),
                            x_arg = rlang::caller_arg(labels),
                            call = rlang::current_env()) {
  local_caller(args = list(labels = x_arg), call = call)
  interpret_fail <- match.arg(interpret_fail)
  inner_is_total(
    labels = labels,
    label_type = "cohort",
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail
  )
}


#' Identify Missing Cohort Labels
#'
#' Find categories representing missing, not stated, or `NA` values
#' in cohort labels.
#'
#' @inheritSection cohort_lower Rules for interpreting inputs
#'
#' @inheritParams cohort_lower
#'
#' @return Logical vector with the same length as `labels`.
#' If `labels` has names, the result has the same names.
#'
#' @seealso
#' Related cohort functions
#' - [cohort_is_total()]: Find labels for totals.
#' - [cohort_is_subtotal()]: Find labels for subtotals.
#' - [cohort_is_open_left()], [cohort_is_open_right()]: Find cohorts
#'   that are open on the left or right.
#' - [cohort_diagnose_levels()], [cohort_assert_levels()]: Check the
#'   levels of a factor, including unused levels.
#' - [cohort_df_diagnose_values()], [cohort_df_assert_values()]: Check
#'   cohort labels in a data frame column, optionally within groups.
#'
#' Age and period versions
#' - [age_is_missing()]
#' - [period_is_missing()]
#'
#' @examples
#' labels <- c("2020-2025", NA, "not stated", "Total", "missing")
#' cohort_is_missing(labels)
#' @export

# When length(labels) == 0, returns logical(0).
cohort_is_missing <- function(labels,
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
    label_type = "cohort",
    interpret_single = interpret_single
  )
  interpret_fail <- match.arg(interpret_fail)
  inner_is_missing(
    labels = labels,
    label_type = "cohort",
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail
  )
}


#' Identify Cohorts With No Lower Limit or No Upper Limit
#'
#' Find cohorts that are open on the left or right.
#'
#' - `cohort_is_open_left()` finds cohorts open on the left
#'   (has no lower limit).
#' - `cohort_is_open_right()` finds cohorts open on the right
#'   (has no upper limit).
#'
#' @inheritSection cohort_lower Rules for interpreting inputs
#'
#' @inheritParams cohort_lower
#'
#' @return Logical vector with the same length as `labels`.
#' If `labels` has names, the result has the same names.
#'
#' @seealso
#' Related cohort functions
#' - [cohort_is_total()]: Find labels for totals.
#' - [cohort_is_subtotal()]: Find labels for subtotals.
#' - [cohort_is_missing()]: Find labels for missing values.
#' - [cohort_set_open_left()], [cohort_set_open_right()]: Create an open
#'   cohort, merging cohorts where needed.
#' - [cohort_diagnose_levels()], [cohort_assert_levels()]: Check the
#'   levels of a factor, including unused levels.
#' - [cohort_df_diagnose_values()], [cohort_df_assert_values()]: Check
#'   cohort labels in a data frame column, optionally within groups.
#'
#' Age and period versions
#' - [age_is_open_right()]
#' - [period_is_open_left()], [period_is_open_right()]
#'
#' @examples
#' labels <- c("2020", "<1900", "2040-2050", "1900 or less", "2030+")
#' cohort_is_open_left(labels)
#' cohort_is_open_right(labels)
#' @export

# When length(labels) == 0, returns logical(0).
cohort_is_open_left <- function(labels,
                                interpret_single = c("lower", "upper"),
                                interpret_multi = NULL,
                                interpret_fail = c("error", "warn", "silent"),
                                x_arg = rlang::caller_arg(labels),
                                call = rlang::current_env()) {
  local_caller(args = list(labels = x_arg), call = call)
  interpret_fail <- match.arg(interpret_fail)
  inner_is_open(
    labels = labels,
    label_type = "cohort",
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail,
    check_open_left = TRUE,
    check_open_right = FALSE
  )
}


#' @rdname cohort_is_open_left
#' @export

# When length(labels) == 0, returns logical(0).
cohort_is_open_right <- function(labels,
                                 interpret_single = c("lower", "upper"),
                                 interpret_multi = NULL,
                                 interpret_fail = c("error", "warn", "silent"),
                                 x_arg = rlang::caller_arg(labels),
                                 call = rlang::current_env()) {
  local_caller(args = list(labels = x_arg), call = call)
  interpret_fail <- match.arg(interpret_fail)
  inner_is_open(
    labels = labels,
    label_type = "cohort",
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail,
    check_open_left = FALSE,
    check_open_right = TRUE
  )
}
