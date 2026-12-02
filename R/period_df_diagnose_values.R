#' Check Observed Period Labels in a Data Frame
#'
#' @description
#' Check period labels in the column of a data frame. Checking can occur
#' one group at a time.
#'
#' - `period_df_diagnose_values()` returns a tibble.
#' - `period_df_assert_values()` returns the original data frame, or an error
#' if a check fails.
#'
#' @section Grouping:
#'
#' If `by` is supplied, then `by` defines the groups. If `by` is
#' omitted and `data` has been grouped with [dplyr::group_by()],
#' those groups are used. To turn off grouping, set `by = NULL`.
#' Rowwise tibbles are checked one row at a time.
#'
#' @section Values versus levels:
#'
#' Only observed values are checked. Factor levels, if present,
#' are ignored. To check factor levels,
#' use [period_diagnose_levels()] or [period_assert_levels()].
#'
#' @param data A data frame or tibble with unique, nonempty column names.
#' @param period The name of the column of `data` holding period labels,
#' e.g. `period`. Uses [tidy-select][tidyselect::language].
#' @param by The names of the columns defining groups, e.g.
#' `c(country, year, sex)`. Uses [tidy-select][tidyselect::language].
#' See section *Grouping* for details.
#' @inheritParams period_diagnose_levels
#' @param data_arg For developers. Name of `data` used in messages. Defaults to the supplied
#' expression. Selected-column messages append the column name.
#' @returns
#' - `period_df_diagnose_values()` returns an ungrouped tibble containing
#'   grouping columns followed by `condition` (character), `passed`
#'   (logical), and `comment` (character, `NA` on success).
#' - `period_df_assert_values()` returns `data` identically and invisibly
#'   if all checks pass, or raises an error.
#'
#' @seealso
#' Related period functions
#' - [period_diagnose_levels()], [period_assert_levels()]: Check the
#'   levels of a factor, including unused levels, rather than the values
#'   in a data frame column.
#' - [period_is_total()]: Find which labels are totals, rather than
#'   checking the whole set.
#' - [period_is_subtotal()]: Find which labels are subtotals, rather
#'   than checking the whole set.
#' - [period_is_missing()]: Find which labels are missing values, rather
#'   than checking the whole set.
#' - [period_is_open_left()], [period_is_open_right()]: Find which
#'   periods are open on the left or right, rather than checking the
#'   whole set.
#'
#' Age and cohort versions
#' - [age_df_diagnose_values()], [age_df_assert_values()]
#' - [cohort_df_diagnose_values()], [cohort_df_assert_values()]
#'
#' @inheritSection period_lower Rules for interpreting inputs
#'
#' @section Interpretation messages:
#' Default multi-year interpretation advice is emitted at most once per
#' call, considering observed labels rather than unused factor levels.
#'
#' @examples
#' dat <- data.frame(
#'   country = c("A", "A", "B", "B"),
#'   period = c("2020-2025", "2030-2035", "2020-2025", "2025-2030")
#' )
#' report <- period_df_diagnose_values(
#'   dat,
#'   period = period,
#'   by = country,
#'   no_gap = TRUE,
#'   no_overlap = TRUE
#' )
#' report[!report$passed, ]
#'
#' dat$period <- c("2020-2025", "2025-2030", "2020-2025", "2025-2030")
#' dat |>
#'   period_df_assert_values(
#'     period = period,
#'     by = country,
#'     no_gap = TRUE
#'   )
#'
#' ## use 'group_by' to define groups
#' library(dplyr, warn.conflicts = FALSE)
#' dat |>
#'   group_by(country) |>
#'   period_df_diagnose_values(
#'     period = period,
#'     no_overlap = TRUE
#'   )
#' @export
period_df_diagnose_values <- function(
  data,
  period,
  by = NULL,
  no_overlap = FALSE,
  no_gap = FALSE,
  no_total = FALSE,
  no_subtotal = FALSE,
  no_missing = FALSE,
  no_open_left = FALSE,
  no_open_right = FALSE,
  has_total = FALSE,
  has_subtotal = FALSE,
  has_missing = FALSE,
  has_open_left = FALSE,
  has_open_right = FALSE,
  valid_tree = FALSE,
  interpret_single = c("lower", "upper"),
  interpret_multi = NULL,
  interpret_fail = c("error", "warn", "silent"),
  data_arg = rlang::caller_arg(data),
  call = rlang::current_env()
) {
  local_caller(args = list(data = data_arg), call = call)
  interpret_fail <- match.arg(interpret_fail)
  interpret_single <- match.arg(interpret_single)
  checks <- list(
      no_overlap = no_overlap,
      no_gap = no_gap,
      no_total = no_total,
      no_subtotal = no_subtotal,
      no_missing = no_missing,
      no_open_left = no_open_left,
      no_open_right = no_open_right,
      has_total = has_total,
      has_subtotal = has_subtotal,
      has_missing = has_missing,
      has_zero = FALSE,
      has_open_left = has_open_left,
      has_open_right = has_open_right,
      valid_life = FALSE,
      valid_tree = valid_tree
  )
  withCallingHandlers(
    inner_df_diagnose_values(
      data, rlang::enquo(period), rlang::enquo(by), missing(by), "period", checks,
      interpret_single, interpret_multi,
      interpret_fail, data_arg, assert = FALSE
    ),
    error = function(cnd) {
      cnd$call <- rlang::frame_call(call)
      stop(cnd)
    }
  )
}

#' @rdname period_df_diagnose_values
#' @export
period_df_assert_values <- function(
  data,
  period,
  by = NULL,
  no_overlap = FALSE,
  no_gap = FALSE,
  no_total = FALSE,
  no_subtotal = FALSE,
  no_missing = FALSE,
  no_open_left = FALSE,
  no_open_right = FALSE,
  has_total = FALSE,
  has_subtotal = FALSE,
  has_missing = FALSE,
  has_open_left = FALSE,
  has_open_right = FALSE,
  valid_tree = FALSE,
  interpret_single = c("lower", "upper"),
  interpret_multi = NULL,
  interpret_fail = c("error", "warn", "silent"),
  data_arg = rlang::caller_arg(data),
  call = rlang::current_env()
) {
  local_caller(args = list(data = data_arg), call = call)
  interpret_fail <- match.arg(interpret_fail)
  interpret_single <- match.arg(interpret_single)
  checks <- list(
      no_overlap = no_overlap,
      no_gap = no_gap,
      no_total = no_total,
      no_subtotal = no_subtotal,
      no_missing = no_missing,
      no_open_left = no_open_left,
      no_open_right = no_open_right,
      has_total = has_total,
      has_subtotal = has_subtotal,
      has_missing = has_missing,
      has_zero = FALSE,
      has_open_left = has_open_left,
      has_open_right = has_open_right,
      valid_life = FALSE,
      valid_tree = valid_tree
  )
  withCallingHandlers(
    inner_df_diagnose_values(
      data, rlang::enquo(period), rlang::enquo(by), missing(by), "period", checks,
      interpret_single, interpret_multi,
      interpret_fail, data_arg, assert = TRUE
    ),
    error = function(cnd) {
      cnd$call <- rlang::frame_call(call)
      stop(cnd)
    }
  )
}
