
#' Create New Cohort Labels
#'
#' Create a new set of cohort labels.
#'
#' @section Rules for formatting output:
#'
#' **Single-year cohorts**
#'
#' | `format_single` | *Rule*       | *Example* |
#' |---------------|-------------|-------------|
#' | `"lower"` | `[a,a+1) -> "a"` | `[2020,2021) -> "2020"` |
#' | `"upper"` | `[a,a+1) -> "<a+1>"` | `[2020,2021) -> "2021"` |
#'
#' **Multi-year cohorts**
#'
#' | `format_multi` | *Rule*       | *Example* |
#' |---------------|-------------|-------------|
#' | `"at_upper"` | `[a,b) -> "a-b"` | `[2020,2025) -> "2020-2025"` |
#' | `"below_upper"` | `[a,b) -> "a-<b-1>"` | `[2020,2025) -> "2020-2024"` |
#'
#' **Open cohorts**
#'
#' | *Interval type* | *Rule*       | *Example* |
#' |---------------|-------------|-------------|
#' | open on left | `(-Inf,a) -> "<a"` | `(-Inf,2020) -> "<2020"` |
#' | open on right | `[a,Inf) -> "a+"` | `[2020,Inf) -> "2020+"` |
#'
#' @param breaks Boundaries between cohorts.
#' A numeric vector.
#' @param lower_first Lower limit of
#' first cohort. Non-negative number.
#' @param lower_last Lower limit of
#' last cohort. Non-negative number.
#' @param open_left Whether first cohort
#' is open on the left, i.e. has no lower limit.
#' Default is `FALSE`.
#' @param open_right Whether last cohort
#' is open on the right, i.e. has no upper limit.
#' Default is `FALSE`.
#' @param include_total Whether to include a
#' `"Total"` category. Default is `FALSE`.
#' @param include_missing Whether to include
#' a `"Missing"` category. Default is `FALSE`.
#' @param format_single How to format label for
#' single-year cohort. Choices are `"lower"`
#' (the default) and `"upper"`. See below for
#' details.
#' @param format_multi How to format the second number
#' in a label for a multi-year cohort. With `"at_upper"`
#' (the default), the second number is the upper limit of
#' the cohort. With `"below_upper"`, the second number is
#' one year below the upper limit. See below for details.
#'
#' @return Character vector.
#'
#' @seealso
#' Related cohort functions
#' - [cohort_labels_tree()]: Create labels that mix detailed and broad
#'   cohorts.
#' - [cohort_extend()]: Add labels to the end of an existing set, rather
#'   than creating a new set.
#' - [cohort_standard()]: Convert existing labels to the standard
#'   format, rather than creating new ones.
#'
#' Age and period versions
#' - [age_labels()], [age_labels_one()], [age_labels_five()],
#'   [age_labels_ten()], [age_labels_life()]
#' - [period_labels()], [period_labels_one()], [period_labels_five()],
#'   [period_labels_ten()]
#'
#' @examples
#' ## 5-year cohorts
#' cohort_labels_five(
#'   lower_first = 2000,
#'   lower_last = 2010
#' )
#'
#' ## 5-year cohorts, first cohort is open
#' cohort_labels_five(
#'   lower_first = 1960,
#'   lower_last = 2020,
#'   open_left = TRUE
#' )
#'
#' ## single-year cohorts
#' cohort_labels_one(
#'   lower_first = 2000,
#'   lower_last = 2010
#' )
#'
#' ## single-year cohorts, 'format_single' is "upper"
#' cohort_labels_one(
#'   lower_first = 2000,
#'   lower_last = 2010,
#'   format_single = "upper"
#' )
#'
#' ## ten-year cohorts
#' cohort_labels_ten(
#'   lower_first = 2000,
#'   lower_last = 2010
#' )
#'
#' ## ten-year cohorts, 'format_multi' is "below_upper",
#' cohort_labels_ten(
#'   lower_first = 2000,
#'   lower_last = 2010,
#'   format_multi = "below_upper"
#' )
#'
#' ## include total and missing
#' cohort_labels_ten(
#'   lower_first = 2000,
#'   lower_last = 2010,
#'   include_total = TRUE,
#'   include_missing = TRUE
#' )
#' @export
cohort_labels <- function(breaks,
                          open_left = FALSE,
                          open_right = FALSE,
                          format_single = c("lower", "upper"),
                          format_multi = c("at_upper", "below_upper"),
                          include_total = FALSE,
                          include_missing = FALSE) {
  check_flag(x = open_left, nm_x = "open_left")
  check_flag(x = open_right, nm_x = "open_right")
  format_single <- match.arg(format_single)
  format_multi <- match.arg(format_multi)
  inner_labels(
    breaks = breaks,
    format_single = format_single,
    format_multi = format_multi,
    is_open_left = open_left,
    is_open_right = open_right,
    include_total = include_total,
    include_missing = include_missing
  )
}

#' @rdname cohort_labels
#' @export
cohort_labels_one <- function(lower_first,
                              lower_last,
                              open_left = FALSE,
                              open_right = FALSE,
                              format_single = c("lower", "upper"),
                              format_multi = c("at_upper", "below_upper"),
                              include_total = FALSE,
                              include_missing = FALSE) {
  check_flag(x = open_left, nm_x = "open_left")
  check_flag(x = open_right, nm_x = "open_right")
  format_single <- match.arg(format_single)
  format_multi <- match.arg(format_multi)
  inner_labels_one(
    lower_first = lower_first,
    lower_last = lower_last,
    format_single = format_single,
    format_multi = format_multi,
    is_open_left = open_left,
    is_open_right = open_right,
    include_total = include_total,
    include_missing = include_missing
  )
}


#' @rdname cohort_labels
#' @export
cohort_labels_five <- function(lower_first,
                               lower_last,
                               open_left = FALSE,
                               open_right = FALSE,
                               format_single = c("lower", "upper"),
                               format_multi = c("at_upper", "below_upper"),
                               include_total = FALSE,
                               include_missing = FALSE) {
  check_flag(x = open_left, nm_x = "open_left")
  check_flag(x = open_right, nm_x = "open_right")
  format_single <- match.arg(format_single)
  format_multi <- match.arg(format_multi)
  inner_labels_five(
    lower_first = lower_first,
    lower_last = lower_last,
    format_single = format_single,
    format_multi = format_multi,
    is_open_left = open_left,
    is_open_right = open_right,
    include_total = include_total,
    include_missing = include_missing,
    require_divisible_bounds = FALSE
  )
}

#' @rdname cohort_labels
#' @export
cohort_labels_ten <- function(lower_first,
                              lower_last,
                              open_left = FALSE,
                              open_right = FALSE,
                              format_single = c("lower", "upper"),
                              format_multi = c("at_upper", "below_upper"),
                              include_total = FALSE,
                              include_missing = FALSE) {
  check_flag(x = open_left, nm_x = "open_left")
  check_flag(x = open_right, nm_x = "open_right")
  format_single <- match.arg(format_single)
  format_multi <- match.arg(format_multi)
  inner_labels_ten(
    lower_first = lower_first,
    lower_last = lower_last,
    format_single = format_single,
    format_multi = format_multi,
    is_open_left = open_left,
    is_open_right = open_right,
    include_total = include_total,
    include_missing = include_missing,
    require_divisible_bounds = FALSE
  )
}
