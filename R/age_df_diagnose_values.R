#' Check Observed Age Labels in a Data Frame
#'
#' @description
#' Check age labels in the column of a data frame. Checking can occur
#' one group at a time.
#'
#' - `age_df_diagnose_values()` returns a tibble.
#' - `age_df_assert_values()` returns the original data frame, or an error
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
#' use [age_diagnose_levels()] or [age_assert_levels()].
#'
#' @param data A data frame or tibble with unique, nonempty column names.
#' @param age The name of the column of `data` holding age labels,
#' e.g. `age`. Uses [tidy-select][tidyselect::language].
#' @param by The names of the columns defining groups, e.g.
#' `c(country, year, sex)`. Uses [tidy-select][tidyselect::language].
#' See section *Grouping* for details.
#' @inheritParams age_diagnose_levels
#' @param data_arg For developers. Name of `data` used in messages. Defaults to the supplied
#' expression. Selected-column messages append the column name.
#' @returns
#' - `age_df_diagnose_values()` returns an ungrouped tibble containing
#'   grouping columns followed by `condition` (character), `passed`
#'   (logical), and `comment` (character, `NA` on success).
#' - `age_df_assert_values()` returns `data` identically and invisibly
#'   if all checks pass, or raises an error.
#'
#' @seealso
#' Related age functions
#' - [age_diagnose_levels()], [age_assert_levels()]: Check the levels of
#'   a factor, including unused levels, rather than the values in a data
#'   frame column.
#' - [age_is_total()]: Find which labels are totals, rather than
#'   checking the whole set.
#' - [age_is_subtotal()]: Find which labels are subtotals, rather
#'   than checking the whole set.
#' - [age_is_missing()]: Find which labels are missing values, rather
#'   than checking the whole set.
#' - [age_is_open_right()]: Find which age groups have no upper limit,
#'   rather than checking the whole set.
#'
#' Period and cohort versions
#' - [period_df_diagnose_values()], [period_df_assert_values()]
#' - [cohort_df_diagnose_values()], [cohort_df_assert_values()]
#'
#' @examples
#' dat <- data.frame(
#'   country = c("A", "A", "B", "B"),
#'   age = c("0-4", "10-14", "0-4", "5-9")
#' )
#' report <- age_df_diagnose_values(
#'   dat,
#'   age = age,
#'   by = country,
#'   no_gap = TRUE,
#'   no_overlap = TRUE
#' )
#' report[!report$passed, ]
#'
#' dat$age <- c("0-4", "5-9", "0-4", "5-9")
#' dat |>
#'   age_df_assert_values(
#'     age = age,
#'     by = country,
#'     no_gap = TRUE
#'   )
#'
#' ## check a full life-table age classification within each country
#' dat <- data.frame(
#'   country = rep(c("A", "B"), each = 4),
#'   age = rep(c("0", "1-4", "5-9", "10+"), 2)
#' )
#' age_df_assert_values(
#'   dat,
#'   age = age,
#'   by = country,
#'   valid_life = TRUE
#' )
#'
#' ## use 'group_by' to define groups
#' library(dplyr, warn.conflicts = FALSE)
#' dat |>
#'   group_by(country) |>
#'   age_df_diagnose_values(
#'     age = age,
#'     no_overlap = TRUE
#'   )
#' @export
age_df_diagnose_values <- function(
  data,
  age,
  by = NULL,
  no_overlap = FALSE,
  no_gap = FALSE,
  no_total = FALSE,
  no_subtotal = FALSE,
  no_missing = FALSE,
  no_open_right = FALSE,
  has_total = FALSE,
  has_subtotal = FALSE,
  has_missing = FALSE,
  has_open_right = FALSE,
  has_zero = FALSE,
  valid_life = FALSE,
  valid_tree = FALSE,
  interpret_fail = c("error", "warn", "silent"),
  data_arg = rlang::caller_arg(data),
  call = rlang::current_env()
) {
  local_caller(args = list(data = data_arg), call = call)
  interpret_fail <- match.arg(interpret_fail)
  checks <- list(
      no_overlap = no_overlap,
      no_gap = no_gap,
      no_total = no_total,
      no_subtotal = no_subtotal,
      no_missing = no_missing,
      no_open_left = FALSE,
      no_open_right = no_open_right,
      has_total = has_total,
      has_subtotal = has_subtotal,
      has_missing = has_missing,
      has_zero = has_zero,
      has_open_left = FALSE,
      has_open_right = has_open_right,
      valid_life = valid_life,
      valid_tree = valid_tree
  )
  withCallingHandlers(
    inner_df_diagnose_values(
      data, rlang::enquo(age), rlang::enquo(by), missing(by), "age", checks,
      "lower", "below_upper",
      interpret_fail, data_arg, assert = FALSE
    ),
    error = function(cnd) {
      cnd$call <- rlang::frame_call(call)
      stop(cnd)
    }
  )
}

#' @rdname age_df_diagnose_values
#' @export
age_df_assert_values <- function(
  data,
  age,
  by = NULL,
  no_overlap = FALSE,
  no_gap = FALSE,
  no_total = FALSE,
  no_subtotal = FALSE,
  no_missing = FALSE,
  no_open_right = FALSE,
  has_total = FALSE,
  has_subtotal = FALSE,
  has_missing = FALSE,
  has_open_right = FALSE,
  has_zero = FALSE,
  valid_life = FALSE,
  valid_tree = FALSE,
  interpret_fail = c("error", "warn", "silent"),
  data_arg = rlang::caller_arg(data),
  call = rlang::current_env()
) {
  local_caller(args = list(data = data_arg), call = call)
  interpret_fail <- match.arg(interpret_fail)
  checks <- list(
      no_overlap = no_overlap,
      no_gap = no_gap,
      no_total = no_total,
      no_subtotal = no_subtotal,
      no_missing = no_missing,
      no_open_left = FALSE,
      no_open_right = no_open_right,
      has_total = has_total,
      has_subtotal = has_subtotal,
      has_missing = has_missing,
      has_zero = has_zero,
      has_open_left = FALSE,
      has_open_right = has_open_right,
      valid_life = valid_life,
      valid_tree = valid_tree
  )
  withCallingHandlers(
    inner_df_diagnose_values(
      data, rlang::enquo(age), rlang::enquo(by), missing(by), "age", checks,
      "lower", "below_upper",
      interpret_fail, data_arg, assert = TRUE
    ),
    error = function(cnd) {
      cnd$call <- rlang::frame_call(call)
      stop(cnd)
    }
  )
}
