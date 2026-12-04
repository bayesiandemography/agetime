#' Identify Age Group Labels for Totals
#'
#' Find categories representing totals in age group labels.
#'
#' @inheritParams age_lower
#'
#' @return Logical vector with the same length as `labels`.
#' If `labels` has names, the result has the same names.
#'
#' @seealso
#' Related age functions
#' - [age_is_subtotal()]: Find labels for subtotals.
#' - [age_is_missing()]: Find labels for missing values.
#' - [age_is_open_right()]: Find age groups with no upper limit.
#' - [age_diagnose_levels()], [age_assert_levels()]: Check the levels of
#'   a factor, including unused levels.
#' - [age_df_diagnose_values()], [age_df_assert_values()]: Check age
#'   labels in a data frame column, optionally within groups.
#'
#' Period and cohort versions
#' - [period_is_total()]
#' - [cohort_is_total()]
#'
#' @examples
#' labels <- c("0-4", "5-9", "0-64", "Total")
#' age_is_total(labels)
#' age_is_subtotal(labels)
#'
#' labels <- c("overall", "20-24", "Total", "100+", "ALL")
#' age_is_total(labels)
#' 
#' ## use to filter data
#' library(dplyr, warn.conflicts = FALSE)
#' df <- data.frame(
#'   age = c("0-4", "5-9", "0-64", "Total"),
#'   value = c(100, 200, 300, 400)
#' )
#' df |>
#'   filter(!age_is_total(age))
#' @export

# When length(labels) == 0, returns logical(0).
age_is_total <- function(labels,
                         interpret_fail = c("error", "warn", "silent"),
                         x_arg = rlang::caller_arg(labels),
                         call = rlang::current_env()) {
  local_caller(args = list(labels = x_arg), call = call)
  interpret_fail <- match.arg(interpret_fail)
  inner_is_total(
    labels = labels,
    label_type = "age",
    interpret_single = "lower",
    interpret_multi = "below_upper",
    interpret_fail = interpret_fail
  )
}


#' Identify Missing Age Group Labels
#'
#' Find categories representing missing, not stated, or `NA` values
#' in age group labels.
#'
#' @inheritParams age_lower
#'
#' @return Logical vector with the same length as `labels`.
#' If `labels` has names, the result has the same names.
#'
#' @seealso
#' Related age functions
#' - [age_is_total()]: Find labels for totals.
#' - [age_is_subtotal()]: Find labels for subtotals.
#' - [age_is_open_right()]: Find age groups with no upper limit.
#' - [age_diagnose_levels()], [age_assert_levels()]: Check the levels of
#'   a factor, including unused levels.
#' - [age_df_diagnose_values()], [age_df_assert_values()]: Check age
#'   labels in a data frame column, optionally within groups.
#'
#' Period and cohort versions
#' - [period_is_missing()]
#' - [cohort_is_missing()]
#'
#' @examples
#' labels <- c("0-4", NA, "not stated", "Total", "missing")
#' age_is_missing(labels)
#' @export

# When length(labels) == 0, returns logical(0).
age_is_missing <- function(labels,
                           interpret_fail = c("error", "warn", "silent"),
                           x_arg = rlang::caller_arg(labels),
                           call = rlang::current_env()) {
  local_caller(args = list(labels = x_arg), call = call)
  interpret_fail <- match.arg(interpret_fail)
  inner_is_missing(
    labels = labels,
    label_type = "age",
    interpret_single = "lower",
    interpret_multi = "below_upper",
    interpret_fail = interpret_fail
  )
}


#' Identify Age Groups With No Upper Limit
#'
#' Find age groups that are open on the right, i.e., that have no upper limit.
#'
#' @inheritParams age_lower
#'
#' @return Logical vector with the same length as `labels`.
#' If `labels` has names, the result has the same names.
#'
#' @seealso
#' Related age functions
#' - [age_is_total()]: Find labels for totals.
#' - [age_is_subtotal()]: Find labels for subtotals.
#' - [age_is_missing()]: Find labels for missing values.
#' - [age_set_open_right()]: Create an open age group, merging age
#'   groups where needed.
#' - [age_diagnose_levels()], [age_assert_levels()]: Check the levels of
#'   a factor, including unused levels.
#' - [age_df_diagnose_values()], [age_df_assert_values()]: Check age
#'   labels in a data frame column, optionally within groups.
#'
#' Period and cohort versions
#' - [period_is_open_left()], [period_is_open_right()]
#' - [cohort_is_open_left()], [cohort_is_open_right()]
#'
#' @examples
#' labels <- c("20+", "infant", "100+", "60to79", "80 years or more")
#' age_is_open_right(labels)
#' @export

# When length(labels) == 0, returns logical(0).
age_is_open_right <- function(labels,
                              interpret_fail = c("error", "warn", "silent"),
                              x_arg = rlang::caller_arg(labels),
                              call = rlang::current_env()) {
  local_caller(args = list(labels = x_arg), call = call)
  interpret_fail <- match.arg(interpret_fail)
  inner_is_open(
    labels = labels,
    label_type = "age",
    interpret_single = "lower",
    interpret_multi = "below_upper",
    interpret_fail = interpret_fail,
    check_open_left = FALSE,
    check_open_right = TRUE
  )
}
