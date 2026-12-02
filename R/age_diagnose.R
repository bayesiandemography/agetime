#' Diagnostics and Assertions for Age Groups
#'
#' @description
#' Check whether age group labels meet conditions.
#' The `diagnose` functions report on each condition, and the
#' `assert` functions throw an error if a condition is not met.
#'
#' `age_diagnose_levels()` and `age_assert_levels()` check
#' the levels of `labels`, including any unused levels.
#' Both functions require `labels` to be a factor.
#'
#' Conditions include:
#'
#' - Not overlapping
#' - Not having gaps
#' - Having, or not having, totals, subtotals, or missing values
#' - Having, or not having, open age groups
#' - Having an age group that starts at zero
#' - Forming a full age classification for a
#'   complete or abridged [life table][life_table_ages]
#'
#' @inheritParams age_lower
#' @param no_overlap Check that no age groups overlap.
#' Different labels that describe the same interval,
#' such as `"0"` and `"infant"`, count as overlapping.
#' Totals and missing values, as defined by [age_is_total()]
#' and [age_is_missing()], are removed before checks
#' for overlaps are performed.
#' Default is `FALSE` (don't check).
#' @param no_gap Check that all ages between the
#' youngest and oldest age groups are included.
#' Default is `FALSE` (don't check).
#' @param no_total Check that there is no "total" category,
#' as defined by [age_is_total()].
#' Default is `FALSE` (don't check).
#' @param no_subtotal Check that there are no subtotals,
#' as defined by [age_is_subtotal()].
#' Subtotals are distinct from grand totals checked by `no_total`.
#' Default is `FALSE` (don't check).
#' @param no_missing Check that there is no "missing" category,
#' as defined by [age_is_missing()].
#' Default is `FALSE` (don't check).
#' @param no_open_right Check that no age group
#' is open on the right (has no upper limit),
#' as defined by [age_is_open_right()].
#' Default is `FALSE` (don't check).
#' @param has_total Check that there is at least one "total" category,
#' as defined by [age_is_total()].
#' Default is `FALSE` (don't check).
#' @param has_subtotal Check that there is at least one subtotal,
#' as defined by [age_is_subtotal()].
#' Default is `FALSE` (don't check).
#' @param has_missing Check that there is at least one "missing" category,
#' as defined by [age_is_missing()], including `NA` values.
#' Default is `FALSE` (don't check).
#' @param has_open_right Check that at least one age
#' group is open on the right (has no upper limit),
#' as defined by [age_is_open_right()].
#' Default is `FALSE` (don't check).
#' @param has_zero Check that at least one
#' age group has a lower limit of zero.
#' Default is `FALSE` (don't check).
#' @param valid_life Check that the age groups form a full
#' classification for a complete or abridged
#' [life table][life_table_ages].
#' Default is `FALSE` (don't check).
#' @param valid_tree Check that age groups form a
#' [reporting tree][reporting_trees].
#' Default is `FALSE` (don't check).
#'
#' @return
#' - `age_diagnose_levels()` returns a list with a logical `ok` flag
#'   and a `details` tibble containing `condition`, `passed`, and `comment`.
#' - `age_assert_levels()` returns `labels` invisibly, or raises an error.
#'
#' @seealso
#' Related age functions
#' - [age_df_diagnose_values()], [age_df_assert_values()]: Check age
#'   labels in a data frame column, rather than the levels of a factor.
#'   Can check within groups.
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
#' - [period_diagnose_levels()], [period_assert_levels()]
#' - [cohort_diagnose_levels()], [cohort_assert_levels()]
#'
#' @examples
#' fac <- factor(c("0-4", "5-9", "0-4", "5-9"))
#' age_diagnose_levels(fac, no_gap = TRUE, no_overlap = TRUE)
#' age_assert_levels(fac, no_gap = TRUE)
#'
#' ## unused levels are checked too
#' fac <- factor("0-4",
#'               levels = c("0-4", "5-9", "10-14"))
#' age_diagnose_levels(fac, no_gap = TRUE)
#'
#' ## full abridged life-table classification
#' fac <- factor(c("0", "1-4", "5-9", "10+"))
#' age_assert_levels(fac, valid_life = TRUE)
#' @export

# Empty classifications pass no_* and valid_tree checks, but fail
# checks that require presence (has_* and valid_life).
age_diagnose_levels <- function(labels,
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
                                x_arg = rlang::caller_arg(labels)) {
  local_caller(args = list(labels = x_arg), call = rlang::current_env())
  interpret_fail <- match.arg(interpret_fail)
  inner_diagnose(
    labels = labels,
    label_type = "age",
    interpret_single = "lower",
    interpret_multi = "below_upper",
    interpret_fail = interpret_fail,
    on = "levels",
    no_overlap = no_overlap,
    no_gap = no_gap,
    no_total = no_total,
    no_subtotal = no_subtotal,
    no_missing = no_missing,
    no_open_left = FALSE,
    no_open_right = no_open_right,
    has_zero = has_zero,
    has_open_left = FALSE,
    has_total = has_total,
    has_subtotal = has_subtotal,
    has_missing = has_missing,
    has_open_right = has_open_right,
    valid_life = valid_life,
    valid_tree = valid_tree
  )
}

#' @rdname age_diagnose_levels
#' @export
age_assert_levels <- function(labels,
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
                       x_arg = rlang::caller_arg(labels),
                       call = rlang::current_env()) {
  local_caller(args = list(labels = x_arg), call = call)
  interpret_fail <- match.arg(interpret_fail)
  inner_assert(
    labels = labels,
    label_type = "age",
    interpret_single = "lower",
    interpret_multi = "below_upper",
    interpret_fail = interpret_fail,
    on = "levels",
    no_overlap = no_overlap,
    no_gap = no_gap,
    no_total = no_total,
    no_subtotal = no_subtotal,
    no_missing = no_missing,
    no_open_left = FALSE,
    no_open_right = no_open_right,
    has_zero = has_zero,
    has_open_left = FALSE,
    has_total = has_total,
    has_subtotal = has_subtotal,
    has_missing = has_missing,
    has_open_right = has_open_right,
    valid_life = valid_life,
    valid_tree = valid_tree,
    x_arg = x_arg,
    call = call
  )
}
