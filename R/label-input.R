# label-input.R
# Coerce user label vectors and supply domain-specific label helpers.
# Used at the start of inner_* functions and in life-table checks.
#' Which Intervals Can Be Used in Abridged Life Tables
#'
#' Abridged life tables use `"0"`, `"1-4"`, 5-year age groups
#' starting at multiples of five, and an open age group
#' starting at a multiple of five.
#'
#' @param intervals An `agetime_intervals` object.
#' @returns Logical vector, one element per row of `get_m(intervals)`.
#' Rows without limits (totals, missing values, unparsed labels)
#' are `TRUE`.
#'
#' @noRd
is_life_abridged <- function(intervals) {
  m <- get_m(intervals)
  l <- m[, 1L]
  u <- m[, 2L]
  ans <- (l == 0 & u == 1) |
    (l == 1 & u == 5) |
    (is.finite(l) & l >= 5 & l %% 5 == 0 & (u == Inf | u - l == 5))
  ans[is.na(l)] <- TRUE
  unname(ans)
}


#' Which Intervals Can Be Used in Complete Life Tables
#'
#' Complete life tables use single-year age groups starting
#' at zero, and an open age group starting at one or older.
#'
#' @inheritParams is_life_abridged
#' @returns Logical vector, one element per row of `get_m(intervals)`.
#' Rows without limits (totals, missing values, unparsed labels)
#' are `TRUE`.
#'
#' @noRd
is_life_complete <- function(intervals) {
  m <- get_m(intervals)
  l <- m[, 1L]
  u <- m[, 2L]
  is_whole <- is.finite(l) & l == round(l)
  ans <- is_whole & l >= 0 & (u - l == 1 | (u == Inf & l >= 1))
  ans[is.na(l)] <- TRUE
  unname(ans)
}


#' Find First Label Not Usable in an Abridged Life Table
#'
#' @inheritParams is_life_abridged
#' @returns First such label, or `NULL` if all can be used.
#'
#' @noRd
label_non_abridged <- function(intervals) {
  i <- match(FALSE, is_life_abridged(intervals))
  if (is.na(i)) NULL else label_for_m_row(intervals, i)
}


#' Name for a Label Type
#'
#' @param label_type `"age"`, `"period"`, or `"cohort"`.
#' @returns Character scalar.
#'
#' @noRd
label_name <- function(label_type) {
  ans <- switch(label_type,
    age = "age group",
    period = "period",
    cohort = "cohort",
    NULL
  )
  if (is.null(ans)) {
    abort_msg(
      "{.val {label_type}} is not a valid value for {.arg label_type}.",
      .internal = TRUE
    )
  }
  ans
}
#' To Character Or Factor
#'
#' @param labels Vector of labels.
#' @param nm_labels Argument name used in error messages.
#' @param length_zero_ok Argument `length_zero_ok`.
#' @returns Character vector or factor.
#'
#' @noRd

to_character_or_factor <- function(labels, nm_labels, length_zero_ok) {
  nm_labels <- arg_nm(nm_labels)
  if (is.data.frame(labels)) {
    abort_msg("{.arg {nm_labels}} is a data frame.", call = user_frame())
  }
  if (is.list(labels)) {
    abort_msg("{.arg {nm_labels}} is a list.", call = user_frame())
  }
  if (!is.null(dim(labels))) {
    abort_msg("{.arg {nm_labels}} is not a vector.", call = user_frame())
  }
  if (identical(length(labels), 0L) && !length_zero_ok) {
    abort_msg("{.arg {nm_labels}} has length 0.", call = user_frame())
  }
  if (is.factor(labels)) {
    return(labels)
  }
  labels_char <- tryCatch(as.character(labels), error = function(e) NULL)
  if (is.null(labels_char)) {
    abort_msg(c("{.arg {nm_labels}} is not a vector of labels.",
      x = "{.arg {nm_labels}} has class {.cls {class(labels)}}."
    ), call = user_frame())
  }
  labels_char
}

#' Read NA in a Target Set of Labels as "Missing"
#'
#' `NA` in input labels means a missing value. In a target set of
#' labels, such as `to` in `age_coarsen_to()`, the label also becomes
#' a level of the result, and `NA` makes a poor level, so it is
#' spelt `"Missing"`. In a factor, `NA` values and an `NA` level
#' both become level `"Missing"`, merged with any existing
#' `"Missing"` level.
#'
#' @param labels Character vector or factor.
#' @returns `labels`, with `NA` replaced by `"Missing"`.
#'
#' @noRd
na_to_missing <- function(labels) {
  if (is.factor(labels)) {
    if (anyNA(labels) || anyNA(levels(labels))) {
      labels <- addNA(labels, ifany = TRUE)
      levels_new <- levels(labels)
      levels_new[is.na(levels_new)] <- "Missing"
      levels(labels) <- levels_new
    }
  } else {
    labels[is.na(labels)] <- "Missing"
  }
  labels
}

#' Copy Names of Input Labels to Result
#'
#' Results of element-wise functions, such as `age_lower()`,
#' keep the names of `labels`, if any, following the
#' convention of base R functions such as `nchar()`.
#' Unnamed labels give unnamed results.
#'
#' @param x Vector with one value per element of `labels`.
#' @param labels Vector of labels, as supplied by the user.
#' @returns `x` with the names of `labels`.
#'
#' @noRd
copy_labels_names <- function(x, labels) {
  names(x) <- names(labels)
  x
}
