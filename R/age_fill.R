#' Fill in Gaps in Age Group Levels
#'
#' @description
#' Add intermediate age groups. The return value is a factor,
#' and the intermediate age groups are added as factor levels.
#'
#' - `age_fill()` adds age groups specified by `breaks`.
#' - `age_fill_one()` adds age groups with width 1.
#' - `age_fill_five()` adds age groups with width 5.
#' - `age_fill_ten()` adds age groups with width 10.
#' - `age_fill_life()` adds age groups used by an
#'   [abridged life table][life_table_ages].
#'
#' @inheritParams age_lower
#' @param breaks Boundaries of newly-created age groups.
#' Boundaries for existing age groups can be omitted.
#' @return Factor with the same length as `labels`.
#'
#' @seealso
#' Related age functions
#' - [age_extend()]: Add age groups at the end of an existing set, rather
#'   than inside it.
#' - [age_coarsen()]: Merge existing age groups at break points, rather
#'   than adding new ones.
#' - [age_coarsen_five()], [age_coarsen_ten()], [age_coarsen_life()]:
#'   Merge existing age groups into standard age groups, rather than
#'   adding new ones.
#'
#' Period and cohort versions
#' - [period_fill()], [period_fill_one()], [period_fill_five()], [period_fill_ten()]
#' - [cohort_fill()], [cohort_fill_one()], [cohort_fill_five()], [cohort_fill_ten()]
#'
#' @examples
#' labels <- factor(c("0-4", "20-24"))
#' labels
#' age_fill(labels) ## uses existing boundaries
#' age_fill(labels, breaks = c(8, 12))
#' age_fill_one(labels)
#' age_fill_five(labels)
#'
#' labels <- c("25-29", "0-4")
#' age_fill_ten(labels)
#'
#' labels <- c("60+", "0")
#' age_fill_life(labels)
#'
#' ## levels are used by functions
#' ## such as 'table()'
#' labels <- c("30-39", "0-9")
#' labels |>
#'   table()
#' labels |>
#'   age_fill() |>
#'   table()
#'
#' ## set level order after filling
#' labels |>
#'   age_fill() |>
#'   age_set_order() |>
#'   table()
#' @export

# When length(labels) == 0 and there are no levels to fill,
# returns an empty factor.
# If breaks is supplied, levels are built from breaks. When
# length(labels) == 0 but labels
# is a factor with levels, levels() are still filled in. The ordered attribute
# is preserved when labels is an ordered factor.
age_fill <- function(labels,
                            breaks = NULL,
                            interpret_fail = c("error", "warn", "silent"),
                     x_arg = rlang::caller_arg(labels),
                     call = rlang::current_env()) {
  local_caller(args = list(labels = x_arg), call = call)
  interpret_fail <- match.arg(interpret_fail)
  inner_levels_fill(
    labels = labels,
    breaks = breaks,
    width = NULL,
    label_type = "age",
    interpret_single = "lower",
    interpret_multi = "below_upper",
    interpret_fail = interpret_fail
  )
}

#' @rdname age_fill
#' @export
age_fill_one <- function(labels,
                                interpret_fail = c("error", "warn", "silent"),
                         x_arg = rlang::caller_arg(labels),
                         call = rlang::current_env()) {
  local_caller(args = list(labels = x_arg), call = call)
  interpret_fail <- match.arg(interpret_fail)
  inner_levels_fill(
    labels = labels,
    breaks = NULL,
    width = 1L,
    label_type = "age",
    interpret_single = "lower",
    interpret_multi = "below_upper",
    interpret_fail = interpret_fail
  )
}

#' @rdname age_fill
#' @export
age_fill_five <- function(labels,
                                 interpret_fail = c(
                                   "error", "warn", "silent"
                                 ),
                          x_arg = rlang::caller_arg(labels),
                          call = rlang::current_env()) {
  local_caller(args = list(labels = x_arg), call = call)
  interpret_fail <- match.arg(interpret_fail)
  inner_levels_fill(
    labels = labels,
    breaks = NULL,
    width = 5L,
    label_type = "age",
    interpret_single = "lower",
    interpret_multi = "below_upper",
    interpret_fail = interpret_fail
  )
}

#' @rdname age_fill
#' @export
age_fill_ten <- function(labels,
                                interpret_fail = c("error", "warn", "silent"),
                         x_arg = rlang::caller_arg(labels),
                         call = rlang::current_env()) {
  local_caller(args = list(labels = x_arg), call = call)
  interpret_fail <- match.arg(interpret_fail)
  inner_levels_fill(
    labels = labels,
    breaks = NULL,
    width = 10L,
    label_type = "age",
    interpret_single = "lower",
    interpret_multi = "below_upper",
    interpret_fail = interpret_fail
  )
}


#' @rdname age_fill
#' @export
age_fill_life <- function(labels,
                                 interpret_fail = c(
                                   "error", "warn", "silent"
                                 ),
                          x_arg = rlang::caller_arg(labels),
                          call = rlang::current_env()) {
  local_caller(args = list(labels = x_arg), call = call)
  interpret_fail <- match.arg(interpret_fail)
  inner_levels_fill_life(
    labels = labels,
    interpret_fail = interpret_fail
  )
}
