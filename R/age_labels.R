#' Create New Age Group Labels
#'
#' Create a new set of age group labels.
#' `age_labels_life()` creates the age groups used in an
#' [abridged life table][life_table_ages].
#'
#' @inheritSection age_standard Rules for formatting output
#'
#' @param breaks Boundaries between age groups.
#' A numeric vector.
#' @param open_right Whether the oldest age group
#' is open on the right, i.e. has no upper limit.
#' Default is `TRUE`.
#' @param lower_first Lower limit of
#' first age group.
#' @param lower_last Lower limit of
#' last age group.
#' @param include_total Whether to include a
#' `"Total"` category.
#' @param include_missing Whether to include
#' a `"Missing"` category.
#' @return Character vector.
#'
#' @seealso
#' Related age functions
#' - [age_labels_tree()]: Create labels that mix detailed and broad age
#'   groups.
#' - [age_extend()]: Add labels to the end of an existing set, rather
#'   than creating a new set.
#' - [age_standard()]: Convert existing labels to the standard format,
#'   rather than creating new ones.
#'
#' Period and cohort versions
#' - [period_labels()], [period_labels_one()], [period_labels_five()], [period_labels_ten()]
#' - [cohort_labels()], [cohort_labels_one()], [cohort_labels_five()], [cohort_labels_ten()]
#'
#' @examples
#' ## single-year age groups, with an open age group of 90+
#' age_labels_one(lower_last = 90)
#'
#' ## default 5-year age groups
#' age_labels_five()
#'
#' ## open age group is 80+
#' age_labels_five(lower_last = 80)
#'
#' ## reproductive ages: 5-year
#' age_labels_five(
#'   lower_first = 15,
#'   lower_last = 45,
#'   open_right = FALSE
#' )
#'
#' ## reproductive ages: 1-year
#' age_labels_one(
#'   lower_first = 15,
#'   lower_last = 49,
#'   open_right = FALSE
#' )
#'
#' ## include total and missing
#' age_labels_five(
#'   lower_last = 20,
#'   include_total = TRUE,
#'   include_missing = TRUE
#' )
#'
#' ## arbitrary age groups
#' age_labels(
#'   breaks = c(0, 5, 10, 14, 18),
#'   open_right = FALSE
#' )
#'
#' ## life table age groups with
#' ## open age group of 75+
#' age_labels_life(lower_last = 75)
#' @export
age_labels <- function(breaks,
                       open_right = TRUE,
                       include_total = FALSE,
                       include_missing = FALSE) {
  check_flag(x = open_right, nm_x = "open_right")
  inner_labels(
    breaks = breaks,
    format_single = "lower",
    format_multi = "below_upper",
    is_open_left = FALSE,
    is_open_right = open_right,
    include_total = include_total,
    include_missing = include_missing
  )
}

#' @rdname age_labels
#' @export
age_labels_one <- function(lower_first = 0,
                           lower_last = 100,
                           open_right = TRUE,
                           include_total = FALSE,
                           include_missing = FALSE) {
  check_flag(x = open_right, nm_x = "open_right")
  inner_labels_one(
    lower_first = lower_first,
    lower_last = lower_last,
    format_single = "lower",
    format_multi = "below_upper",
    is_open_left = FALSE,
    is_open_right = open_right,
    include_total = include_total,
    include_missing = include_missing
  )
}


#' @rdname age_labels
#' @export
age_labels_five <- function(lower_first = 0,
                            lower_last = 100,
                            open_right = TRUE,
                            include_total = FALSE,
                            include_missing = FALSE) {
  check_flag(x = open_right, nm_x = "open_right")
  inner_labels_five(
    lower_first = lower_first,
    lower_last = lower_last,
    format_single = "lower",
    format_multi = "below_upper",
    is_open_left = FALSE,
    is_open_right = open_right,
    include_total = include_total,
    include_missing = include_missing,
    require_divisible_bounds = TRUE
  )
}

#' @rdname age_labels
#' @export
age_labels_ten <- function(lower_first = 0,
                           lower_last = 100,
                           open_right = TRUE,
                           include_total = FALSE,
                           include_missing = FALSE) {
  check_flag(x = open_right, nm_x = "open_right")
  inner_labels_ten(
    lower_first = lower_first,
    lower_last = lower_last,
    format_single = "lower",
    format_multi = "below_upper",
    is_open_left = FALSE,
    is_open_right = open_right,
    include_total = include_total,
    include_missing = include_missing,
    require_divisible_bounds = TRUE
  )
}


#' @rdname age_labels
#' @export
age_labels_life <- function(lower_last = 100,
                            open_right = TRUE,
                            include_total = FALSE,
                            include_missing = FALSE) {
  check_n(
    n = lower_last,
    nm_n = "lower_last",
    min = 5L,
    max = NULL,
    divisible_by = 5L
  )
  check_flag(x = open_right, nm_x = "open_right")
  check_flag(x = include_total, nm_x = "include_total")
  check_flag(x = include_missing, nm_x = "include_missing")
  s <- seq(
    from = 5L,
    to = lower_last,
    by = 5L
  )
  breaks <- c(0L, 1L, s)
  age_labels(
    breaks = breaks,
    open_right = open_right,
    include_total = include_total,
    include_missing = include_missing
  )
}
