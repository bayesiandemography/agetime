## HAS_TESTS
#' Standardize Age Group Labels
#'
#' Convert age group labels to the default \pkg{agetime} format for age.
#'
#' @section Rules for formatting output:
#' 
#' | *Interval type* | *Rule*        | *Example*     |
#' |---------------|-------------|-------------|
#' | single | `[a,a+1) -> "a"` | `[10,11) -> "10"` |
#' | multi | `[a,a+n) -> "a-<a+n-1>"` | `[10,15) -> "10-14"` |
#' | open on right | `[a,Inf) -> "a+"` | `[85,Inf) -> "85+"` |
#'
#' @inheritParams age_lower
#' @return Character vector or factor with the same length as `labels`.
#'
#' @seealso
#' Related age functions
#' - [age_labels()], [age_labels_one()], [age_labels_five()],
#'   [age_labels_ten()], [age_labels_life()]: Create new labels, rather
#'   than converting existing ones.
#' - [age_coarsen_to()]: Convert labels to match an existing set,
#'   merging age groups where needed.
#'
#' Period and cohort versions
#' - [period_standard()]
#' - [cohort_standard()]
#'
#' @examples
#' labels <- c("Under 5", "5to9", "10--14", "100plus", "all")
#' age_standard(labels)
#' @export

# Character input returns character; factor input returns factor with the same
# length and ordered attribute. Element values and levels(labels)
# are standardized.
# When length(labels) == 0, returns character(0); for factors, standardized
# levels are still applied. Missing values become "Missing". With
# interpret_fail = "silent", unparseable labels
# become NA.
age_standard <- function(labels,
                         interpret_fail = c("error", "warn", "silent"),
                         x_arg = rlang::caller_arg(labels),
                         call = rlang::current_env()) {
  local_caller(args = list(labels = x_arg), call = call)
  interpret_fail <- match.arg(interpret_fail)
  inner_standard(
    labels = labels,
    label_type = "age",
    interpret_single = "lower",
    interpret_multi = "below_upper",
    interpret_fail = interpret_fail
  )
}
