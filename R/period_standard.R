## HAS_TESTS
#' Standardize Period Labels
#'
#' Convert period labels to the default \pkg{agetime} format for periods.
#'
#' @section Rules for formatting output:
#' 
#' | *Interval type* | *Rule*       | *Example* |
#' |---------------|-------------|-------------|
#' | single | `[a,a+1) -> "a"` | `[2020,2021) -> "2020"` |
#' | multi | `[a,a+n) -> "a-<a+n>"` | `[2020,2025) -> "2020-2025"` |
#' | open on left | `(-Inf,a) -> "<a"` | `(-Inf,2020) -> "<2020"` |
#' | open on right | `[a,Inf) -> "a+"` | `[2020,Inf) -> "2020+"` |
#' 
#' @inheritSection period_lower Rules for interpreting inputs
#'
#' @inheritParams period_lower
#' @inherit age_standard return
#'
#' @seealso
#' Related period functions
#' - [period_labels()], [period_labels_one()], [period_labels_five()],
#'   [period_labels_ten()]: Create new labels, rather than converting
#'   existing ones.
#' - [period_coarsen_to()]: Convert labels to match an existing set,
#'   merging periods where needed.
#'
#' Age and cohort versions
#' - [age_standard()]
#' - [cohort_standard()]
#'
#' @examples
#' labels <- c("2025to2030", "1910--1915", " 2022 ", "all")
#' period_standard(labels)
#' @export
period_standard <- function(labels,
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
  inner_standard(
    labels = labels,
    label_type = "period",
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail
  )
}
