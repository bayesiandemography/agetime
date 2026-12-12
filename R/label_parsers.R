#' Label Parser Total
#'
#' @param label Single label string.
#' @returns Length-2 numeric vector for total labels, or `NULL`.
#'
#' @noRd

label_parser_total <- function(label) {
  if (identical(label, "total")) {
    c(NA_real_, NA_real_)
  } else {
    NULL
  }
}
#' Label Parser Na
#'
#' @param label Single label string.
#' @returns Length-2 numeric vector for missing labels, or `NULL`.
#'
#' @noRd

label_parser_na <- function(label) {
  if (is.na(label)) {
    c(NA_real_, NA_real_)
  } else {
    NULL
  }
}
#' Label Parser Range
#'
#' @param label Single label string.
#' @param interpret_multi Rule for multi-year labels: `"at_upper"`
#' or `"below_upper"`.
#' @returns Length-2 numeric vector for range labels, or `NULL`.
#'
#' With `interpret_multi = "below_upper"`, the parsed upper bound is
#' incremented by 1.
#'
#' @noRd

label_parser_range <- function(label, interpret_multi) {
  interpret_multi <- match.arg(interpret_multi,
    choices = c("at_upper", "below_upper")
  )
  m <- regexec("^(\\d+)-(\\d+)$", label, perl = TRUE)
  mm <- regmatches(label, m)[[1L]]
  if (length(mm) == 0L) {
    return(NULL)
  }
  l <- as.double(mm[[2L]])
  u <- as.double(mm[[3L]])
  if (interpret_multi == "below_upper") {
    u <- u + 1
  }
  c(l, u)
}
#' Label Parser One
#'
#' @param label Single label string.
#' @param interpret_single Rule for one-year labels: `"lower"` or `"upper"`.
#' @returns Length-2 numeric vector for one-year labels, or `NULL`.
#'
#' @noRd

label_parser_one <- function(label, interpret_single) {
  interpret_single <- match.arg(interpret_single, choices = c("lower", "upper"))
  m <- regexec("^(\\d+)$", label, perl = TRUE)
  mm <- regmatches(label, m)[[1L]]
  if (length(mm) == 0L) {
    return(NULL)
  }
  if (interpret_single == "lower") {
    l <- as.double(mm[[2L]])
    u <- l + 1
  } else {
    u <- as.double(mm[[2L]])
    l <- u - 1
  }
  c(l, u)
}
#' Label Parser Openleft
#'
#' @param label Single label string.
#' @returns Length-2 numeric vector for open-left labels, or `NULL`.
#'
#' @noRd

label_parser_openleft <- function(label) {
  m <- regexec("^<(\\d+)$", label, perl = TRUE)
  mm <- regmatches(label, m)[[1L]]
  if (length(mm) == 0L) {
    return(NULL)
  }
  l <- -Inf
  u <- as.double(mm[[2L]])
  c(l, u)
}
#' Label Parser Openright
#'
#' @param label Single label string.
#' @returns Length-2 numeric vector for open-right labels, or `NULL`.
#'
#' @noRd

label_parser_openright <- function(label) {
  m <- regexec("^(\\d+)\\+$", label, perl = TRUE)
  mm <- regmatches(label, m)[[1L]]
  if (length(mm) == 0L) {
    return(NULL)
  }
  l <- as.double(mm[[2L]])
  u <- Inf
  c(l, u)
}
#' Label Parser Interval
#'
#' Reads labels written in interval notation, such as `"[0,5)"`,
#' `"[85,inf)"`, or `"(-inf,2000)"` (after normalization, which
#' removes spaces and lowercases `Inf`). Brackets are ignored: all
#' four bracket forms are read as `[a, b)`. See
#' `inform_interval_brackets()` for the message given when
#' brackets differ from `[a, b)`.
#'
#' @param label Single label string.
#' @param allow_openleft Whether the lower limit can be `-inf`.
#' @returns Length-2 numeric vector, or `NULL`.
#'
#' @noRd
label_parser_interval <- function(label, allow_openleft) {
  parts <- interval_label_parts(label)
  if (is.null(parts)) {
    return(NULL)
  }
  l <- parts[["lower"]]
  u <- parts[["upper"]]
  if (is.infinite(l) && !allow_openleft) {
    return(NULL)
  }
  if (is.infinite(l) && is.infinite(u)) {
    return(NULL)
  }
  c(l, u)
}


#' Parts of a Label Written in Interval Notation
#'
#' @param label Single normalized label string.
#' @returns `NULL` if `label` is not in interval notation, otherwise
#' a list with `lower` and `upper` (numeric, possibly infinite) and
#' `open_lower` and `closed_upper` (logical: does the label use a
#' round bracket on the left, or a square bracket on the right?).
#'
#' @noRd
interval_label_parts <- function(label) {
  m <- regexec("^([[(])(-inf|\\d+),(\\d+|inf)([])])$", label, perl = TRUE)
  mm <- regmatches(label, m)[[1L]]
  if (length(mm) == 0L) {
    return(NULL)
  }
  lower <- if (mm[[3L]] == "-inf") -Inf else as.double(mm[[3L]])
  upper <- if (mm[[4L]] == "inf") Inf else as.double(mm[[4L]])
  list(
    lower = lower,
    upper = upper,
    open_lower = mm[[2L]] == "(",
    closed_upper = mm[[5L]] == "]"
  )
}


#' Is a Label Written in Interval Notation?
#'
#' @param label Character vector of normalized labels.
#' @returns Logical vector.
#'
#' @noRd
is_interval_label <- function(label) {
  !is.na(label) &
    grepl("^[[(](-inf|\\d+),(\\d+|inf)[])]$", label, perl = TRUE)
}
