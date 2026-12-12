#' Identify Age Group Labels for Subtotals
#'
#' Find categories representing subtotals in age group labels.
#'
#' A subtotal is a label whose interval can be divided into the
#' intervals of two or more other labels in the same set. For example, in
#' `c("0-4", "5-9", "10-14", "0-9", "Total")`,
#' `"0-9"` is a subtotal because it represents the same interval as `"0-4"` and `"5-9"`.
#'
#' Subtotals are distinct from grand total labels such as `"Total"` or `"All"`,
#' which are identified by [age_is_total()].
#'
#' In a [reporting tree][reporting_trees], subtotals are the labels
#' between the root and the leaves.
#'
#' If `labels` is a factor, unused levels are ignored.
#'
#' @inheritParams age_lower
#'
#' @return Logical vector with the same length as `labels`.
#' If `labels` has names, the result has the same names.
#'
#' @seealso
#' Related age functions
#' - [age_is_total()]: Find labels for totals.
#' - [age_is_missing()]: Find labels for missing values.
#' - [age_is_open_right()]: Find age groups with no upper limit.
#' - [age_diagnose_levels()], [age_assert_levels()]: Check the levels of
#'   a factor, including unused levels.
#' - [age_df_diagnose_values()], [age_df_assert_values()]: Check age
#'   labels in a data frame column, optionally within groups.
#'
#' Period and cohort versions
#' - [period_is_subtotal()]
#' - [cohort_is_subtotal()]
#'
#' @examples
#' labels <- c(
#'   age_labels_five(),
#'   "0-14",
#'   "15-64",
#'   "65+",
#'   "Total"
#' )
#' age_is_subtotal(labels)
#' age_is_total(labels)
#'
#' ## overlapping alternative groupings still count
#' age_is_subtotal(c("90+", "90", "91+", "95+", "90-94"))
#'
#' ## subtotals must fully cover range
#' labels_no_20_24 <- setdiff(labels, "20-24")
#' age_is_subtotal(labels_no_20_24) ## "15-64" not subtotal
#'
#' ## subtotals can overlap
#' labels_064 <- c(labels, "0-64")
#' age_is_subtotal(labels_064)
#'
#' ## use to filter data
#' library(dplyr, warn.conflicts = FALSE)
#' df <- data.frame(
#'   age = c("0-4", "5-9", "10-14", "0-14"),
#'   value = c(100, 200, 300, 400)
#' )
#' df |>
#'   filter(!age_is_subtotal(age))
#' @export

# When length(labels) == 0, returns logical(0).
age_is_subtotal <- function(labels,
                            interpret_fail = c("error", "warn", "silent"),
                            x_arg = rlang::caller_arg(labels),
                            call = rlang::current_env()) {
  local_caller(args = list(labels = x_arg), call = call)
  interpret_fail <- match.arg(interpret_fail)
  inner_is_subtotal(
    labels = labels,
    label_type = "age",
    interpret_single = "lower",
    interpret_multi = "below_upper",
    interpret_fail = interpret_fail
  )
}
