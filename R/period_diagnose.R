#' Diagnostics and Assertions for Periods
#'
#' @description
#' Check whether period labels meet conditions.
#' The `diagnose` functions report on each condition, and the
#' `assert` functions throw an error if a condition is not met.
#'
#' `period_diagnose_levels()` and `period_assert_levels()` check
#' the levels of `labels`, including any unused levels.
#' Both functions require `labels` to be a factor.
#'
#' Conditions include:
#'
#' - Not overlapping
#' - Not having gaps
#' - Having, or not having, totals, subtotals, or missing values
#' - Having, or not having, open periods
#'
#' @inheritParams period_lower
#' @param no_overlap Check that no periods overlap.
#' Different labels that describe the same interval,
#' such as `"2020-2025"` and `"2020 to 2025"`, count as overlapping.
#' Totals and missing values, as defined by [period_is_total()]
#' and [period_is_missing()], are removed before checks
#' for overlaps are performed.
#' Default is `FALSE` (don't check).
#' @param no_gap Check that all periods between
#' the earliest and latest periods are included.
#' Default is `FALSE` (don't check).
#' @param no_total Check that there is no "total" category,
#' as defined by [period_is_total()].
#' Default is `FALSE` (don't check).
#' @param no_subtotal Check that there are no subtotals,
#' as defined by [period_is_subtotal()].
#' Subtotals are distinct from grand totals checked by `no_total`.
#' Default is `FALSE` (don't check).
#' @param no_missing Check that there is no "missing" category,
#' as defined by [period_is_missing()].
#' Default is `FALSE` (don't check).
#' @param no_open_left Check that no period
#' is open on the left (has no lower limit),
#' as defined by [period_is_open_left()].
#' Default is `FALSE` (don't check).
#' @param no_open_right Check that no period
#' is open on the right (has no upper limit),
#' as defined by [period_is_open_right()].
#' Default is `FALSE` (don't check).
#' @param has_total Check that there is at least one "total" category,
#' as defined by [period_is_total()].
#' Default is `FALSE` (don't check).
#' @param has_subtotal Check that there is at least one subtotal,
#' as defined by [period_is_subtotal()].
#' Default is `FALSE` (don't check).
#' @param has_missing Check that there is at least one "missing" category,
#' as defined by [period_is_missing()], including `NA` values.
#' Default is `FALSE` (don't check).
#' @param has_open_left Check that at least one period
#' is open on the left (has no lower limit),
#' as defined by [period_is_open_left()].
#' Default is `FALSE` (don't check).
#' @param has_open_right Check that at least one period
#' is open on the right (has no upper limit),
#' as defined by [period_is_open_right()].
#' Default is `FALSE` (don't check).
#' @param valid_tree Check that periods form a
#' [reporting tree][reporting_trees].
#' Default is `FALSE` (don't check).
#'
#' @return
#' - `period_diagnose_levels()` returns a list with a logical `ok` flag
#'   and a `details` tibble containing `condition`, `passed`, and `comment`.
#' - `period_assert_levels()` returns `labels` invisibly, or raises an error.
#'
#' @seealso
#' Related period functions
#' - [period_df_diagnose_values()], [period_df_assert_values()]: Check
#'   period labels in a data frame column, rather than the levels of a
#'   factor. Can check within groups.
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
#' - [age_diagnose_levels()], [age_assert_levels()]
#' - [cohort_diagnose_levels()], [cohort_assert_levels()]
#'
#' @examples
#' fac <- factor(c("2020-2025", "2025-2030", "2020-2025", "2025-2030"))
#' period_diagnose_levels(fac, no_gap = TRUE, no_overlap = TRUE)
#' period_assert_levels(fac, no_gap = TRUE)
#'
#' ## unused levels are checked too
#' fac <- factor("2020-2025",
#'               levels = c("2020-2025", "2025-2030", "2030-2035"))
#' period_diagnose_levels(fac, no_gap = TRUE)
#' @export

# When length(labels) == 0, checks on overlap, gaps, totals,
# and NA are vacuously satisfied.
period_diagnose_levels <- function(labels,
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
                                   x_arg = rlang::caller_arg(labels)) {
  local_caller(args = list(labels = x_arg), call = rlang::current_env())
  interpret_single <- match.arg(interpret_single)
  interpret_multi <- resolve_interpret_multi(
    interpret_multi = interpret_multi,
    labels = labels,
    labels_other = NULL,
    label_type = "period",
    interpret_single = interpret_single
  )
  interpret_fail <- match.arg(interpret_fail)
  inner_diagnose(
    labels = labels,
    label_type = "period",
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail,
    on = "levels",
    no_overlap = no_overlap,
    no_gap = no_gap,
    no_total = no_total,
    no_subtotal = no_subtotal,
    no_missing = no_missing,
    no_open_left = no_open_left,
    no_open_right = no_open_right,
    has_zero = FALSE,
    has_total = has_total,
    has_subtotal = has_subtotal,
    has_missing = has_missing,
    has_open_left = has_open_left,
    has_open_right = has_open_right,
    valid_life = FALSE,
    valid_tree = valid_tree
  )
}

#' @rdname period_diagnose_levels
#' @export
period_assert_levels <- function(labels,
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
  inner_assert(
    labels = labels,
    label_type = "period",
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail,
    on = "levels",
    no_overlap = no_overlap,
    no_gap = no_gap,
    no_total = no_total,
    no_subtotal = no_subtotal,
    no_missing = no_missing,
    no_open_left = no_open_left,
    no_open_right = no_open_right,
    has_zero = FALSE,
    has_total = has_total,
    has_subtotal = has_subtotal,
    has_missing = has_missing,
    has_open_left = has_open_left,
    has_open_right = has_open_right,
    valid_life = FALSE,
    valid_tree = valid_tree,
    x_arg = x_arg,
    call = call
  )
}
