#' Prepare Labels for a Function That Sets Levels
#'
#' Used by `inner_levels_set_order()` and
#' `inner_levels_set_order_tree()`.
#'
#' @param labels Vector of labels.
#' @param nm_labels Argument name used in error messages.
#' @returns List with `labels` (character or factor), `is_ordered`,
#' and `levels` (levels of a factor, or unique values otherwise).
#'
#' @noRd
inner_levels_prep <- function(labels, nm_labels) {
  is_ordered <- is.ordered(labels)
  labels <- to_character_or_factor(
    labels = labels,
    nm_labels = nm_labels,
    length_zero_ok = TRUE
  )
  if (is.factor(labels)) {
    levels <- levels(labels)
  } else {
    levels <- unique(labels)
  }
  list(
    labels = labels,
    is_ordered = is_ordered,
    levels = levels
  )
}


#' Empty Factor, Ordered If Required
#'
#' @param is_ordered Whether the factor should be ordered.
#' @returns A factor with no elements and no levels.
#'
#' @noRd
inner_levels_empty <- function(is_ordered) {
  factor(levels = character(), ordered = is_ordered)
}


#' Factor with New Levels
#'
#' @param labels Vector of labels.
#' @param levels Levels for the result.
#' @param is_ordered Whether the result should be ordered.
#' @returns Factor with the values of `labels` and levels `levels`.
#'
#' @noRd
inner_levels_factor <- function(labels, levels, is_ordered) {
  vals <- if (is.factor(labels)) as.character(labels) else labels
  factor(
    x = vals,
    levels = levels,
    ordered = is_ordered,
    exclude = NULL
  )
}
