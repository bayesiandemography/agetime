#' Identify Cohort Labels for Subtotals
#'
#' Find categories representing subtotals in cohort labels.
#'
#' A subtotal is a label whose interval can be divided into the
#' intervals of two or more other labels in the same set. For example, in
#' `c("2020-2025", "2025-2030", "2030-2035", "2020-2030", "Total")`,
#' `"2020-2030"` is a subtotal because it represents the same interval as `"2020-2025"` and `"2025-2030"`.
#'
#' Subtotals are distinct from grand total labels such as `"Total"` or `"All"`,
#' which are identified by [cohort_is_total()].
#'
#' In a [reporting tree][reporting_trees], subtotals are the labels
#' between the root and the leaves.
#'
#' If `labels` is a factor, unused levels are ignored.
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
#' - [cohort_is_missing()]: Find labels for missing values.
#' - [cohort_is_open_left()], [cohort_is_open_right()]: Find cohorts
#'   that are open on the left or right.
#' - [cohort_diagnose_levels()], [cohort_assert_levels()]: Check the
#'   levels of a factor, including unused levels.
#' - [cohort_df_diagnose_values()], [cohort_df_assert_values()]: Check
#'   cohort labels in a data frame column, optionally within groups.
#'
#' Age and period versions
#' - [age_is_subtotal()]
#' - [period_is_subtotal()]
#'
#' @examples
#' labels <- c(
#'   cohort_labels_five(lower_first = 2000, lower_last = 2035),
#'   "2000-2015",
#'   "2015-2040",
#'   "Total"
#' )
#' cohort_is_subtotal(labels)
#' cohort_is_total(labels)
#'
#' ## subtotals must fully cover range
#' labels_no_2020_2025 <- setdiff(labels, "2020-2025")
#' cohort_is_subtotal(labels_no_2020_2025) ## "2015-2040" not subtotal
#'
#' ## subtotals can overlap
#' labels_2000_2040 <- c(labels, "2000-2040")
#' cohort_is_subtotal(labels_2000_2040)
#'
#' ## use to filter data
#' library(dplyr, warn.conflicts = FALSE)
#' df <- data.frame(
#'   cohort = c("2020-2025", "2025-2030", "2030-2035", "2020-2035"),
#'   value = c(100, 200, 300, 400)
#' )
#' df |>
#'   filter(!cohort_is_subtotal(cohort))
#' @export

# When length(labels) == 0, returns logical(0).
cohort_is_subtotal <- function(labels,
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
  inner_is_subtotal(
    labels = labels,
    label_type = "cohort",
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail
  )
}
