#' Resolve Open Left
#'
#' @param is_open_left Whether to include an open-left interval, or `NULL`
#' to infer from `intervals`.
#' @param intervals An `agetime_intervals` object.
#' @returns Single logical flag.
#'
#' @noRd
resolve_open_left <- function(is_open_left, intervals) {
  if (is.null(is_open_left)) {
    return(int_is_open_left(intervals))
  }
  isTRUE(is_open_left)
}

#' Resolve Open Right
#'
#' @param is_open_right Whether to include an open-right interval, or `NULL`
#' to infer from `intervals`.
#' @param intervals An `agetime_intervals` object.
#' @returns Single logical flag.
#'
#' @noRd
resolve_open_right <- function(is_open_right, intervals) {
  if (is.null(is_open_right)) {
    return(int_is_open_right(intervals))
  }
  isTRUE(is_open_right)
}

#' Coarsen Minimal Levels
#'
#' @param levels_breaks Labels constructed from new breaks.
#' @param breaks Increasing vector of break points.
#' @param i_new Index of new label for each unique input label.
#' @param is_open_left Whether to include an open-left interval.
#' @param is_open_right Whether to include an open-right interval.
#' @param is_ordered Whether output factor should be ordered.
#' @returns Character vector of output factor levels.
#'
#' @noRd
coarsen_minimal_levels <- function(levels_breaks,
                                  breaks,
                                  i_new,
                                  is_open_left,
                                  is_open_right,
                                  is_ordered) {
  levels_recoded <- levels_breaks[i_new]
  n_core <- length(breaks) - 1L +
    as.integer(is_open_left) +
    as.integer(is_open_right)
  core_labels <- levels_breaks[seq_len(n_core)]
  extra <- character(0)
  if (is_open_left) {
    extra <- c(extra, core_labels[[1L]])
  }
  if (is_open_right) {
    extra <- c(extra, core_labels[[length(core_labels)]])
  }
  levels_all <- unique(c(levels_recoded, extra))
  if (is_ordered) {
    levels_output <- levels_recoded[!duplicated(levels_recoded)]
    for (label in extra) {
      if (!label %in% levels_output) {
        levels_output <- c(levels_output, label)
      }
    }
    return(levels_output)
  }
  levels_breaks[levels_breaks %in% levels_all]
}

#' Inner Coarsen
#'
#' @param labels Vector of labels.
#' @param breaks Increasing vector of break points.
#' @param is_open_left Whether to include an open-left interval, or `NULL`
#' to infer from `labels`.
#' @param is_open_right Whether to include an open-right interval, or `NULL`
#' to infer from `labels`.
#' @param label_type Label domain: `"age"`, `"cohort"`, or `"period"`.
#' @param interpret_single Rule for one-year labels: `"lower"` or `"upper"`.
#' @param interpret_multi Rule for multi-year labels: `"at_upper"`
#' or `"below_upper"`.
#' @param interpret_fail How to handle unparsable labels.
#' @param minimal_levels Whether to omit break levels with no mapped input.
#' @returns Coarsened labels as a factor.
#'
#' @noRd
inner_coarsen <- function(labels,
                         breaks,
                         is_open_left,
                         is_open_right,
                         label_type,
                         interpret_single,
                         interpret_multi,
                         interpret_fail,
                         minimal_levels) {
  is_ordered <- is.factor(labels) && is.ordered(labels)
  labels <- to_character_or_factor(
    labels = labels,
    nm_labels = "labels",
    length_zero_ok = TRUE
  )
  intervals <- intervals(
    labels = labels,
    label_type = label_type,
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail
  )
  check_coarsen_open_flags(
    is_open_left = is_open_left,
    is_open_right = is_open_right,
    intervals = intervals,
    label_type = label_type
  )
  is_open_left <- resolve_open_left(
    is_open_left = is_open_left,
    intervals = intervals
  )
  is_open_right <- resolve_open_right(
    is_open_right = is_open_right,
    intervals = intervals
  )
  int_has_total <- int_has_total(intervals)
  int_has_missing <- int_has_missing(intervals)
  levels_breaks <- construct_labels_breaks(
    breaks = breaks,
    is_open_left = is_open_left,
    is_open_right = is_open_right,
    format_single = interpret_single,
    format_multi = interpret_multi,
    include_total = int_has_total,
    include_missing = int_has_missing
  )
  i_new <- integer(0)
  if (length(get_labels_unique(intervals)) > 0L) {
    m_contains <- construct_coarsen_mapping(
      breaks = breaks,
      levels_breaks = levels_breaks,
      is_open_left = is_open_left,
      is_open_right = is_open_right,
      include_total = int_has_total,
      include_missing = int_has_missing,
      intervals = intervals
    )
    m_new <- construct_m_breaks(
      breaks = breaks,
      is_open_left = is_open_left,
      is_open_right = is_open_right,
      include_total = int_has_total,
      include_missing = int_has_missing
    )
    rownames(m_new) <- levels_breaks
    m_old <- get_m(intervals)[get_i_xun_to_xunu(intervals), , drop = FALSE]
    check_m_contains(
      m_contains = m_contains,
      m_new = m_new,
      m_old = m_old,
      label_type = label_type,
      source = "breaks"
    )
    i_new <- apply(m_contains, 2L, which)
  }
  if (length(labels) > 0L) {
    i_x_to_xu <- get_i_x_to_xu(intervals)
    ans <- levels_breaks[i_new][i_x_to_xu]
  } else {
    ans <- character(0)
  }
  if (minimal_levels) {
    levels_output <- coarsen_minimal_levels(
      levels_breaks = levels_breaks,
      breaks = breaks,
      i_new = i_new,
      is_open_left = is_open_left,
      is_open_right = is_open_right,
      is_ordered = is_ordered
    )
  } else {
    levels_output <- levels_breaks
  }
  factor(
    x = ans,
    levels = levels_output,
    ordered = is_ordered,
    exclude = NULL
  )
}

#' Inner Coarsen Width
#'
#' @param labels Vector of labels.
#' @param width Interval width.
#' @param offset Alignment offset for width-based breaks.
#' @param is_open_left Whether to include an open-left interval, or `NULL`
#' to infer from `labels`.
#' @param is_open_right Whether to include an open-right interval, or `NULL`
#' to infer from `labels`.
#' @param label_type Label domain: `"age"`, `"cohort"`, or `"period"`.
#' @param interpret_single Rule for one-year labels: `"lower"` or `"upper"`.
#' @param interpret_multi Rule for multi-year labels: `"at_upper"`
#' or `"below_upper"`.
#' @param interpret_fail How to handle unparsable labels.
#' @returns Coarsened labels as a factor.
#'
#' Computes aligned breaks from `width` and `offset` using existing interval
#' bounds before calling `inner_coarsen()`.
#'
#' @noRd
inner_coarsen_width <- function(labels,
                               width,
                               offset,
                               is_open_left,
                               is_open_right,
                               label_type,
                               interpret_single,
                               interpret_multi,
                               interpret_fail) {
  is_ordered <- is.factor(labels) && is.ordered(labels)
  labels <- to_character_or_factor(
    labels = labels,
    nm_labels = "labels",
    length_zero_ok = TRUE
  )
  if (identical(length(labels), 0L) && nlevels(labels) == 0L) {
    return(factor(levels = character(), ordered = is_ordered))
  }
  check_n(
    n = offset,
    nm_n = "offset",
    min = 0L,
    max = width - 1L,
    divisible_by = 1L
  )
  intervals <- intervals(
    labels = labels,
    label_type = label_type,
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail
  )
  check_coarsen_open_flags(
    is_open_left = is_open_left,
    is_open_right = is_open_right,
    intervals = intervals,
    label_type = label_type
  )
  is_open_left_resolved <- resolve_open_left(
    is_open_left = is_open_left,
    intervals = intervals
  )
  is_open_right_resolved <- resolve_open_right(
    is_open_right = is_open_right,
    intervals = intervals
  )
  if (is_open_left_resolved) {
    u <- get_upper(intervals)
    start <- min(u, na.rm = TRUE)
  } else {
    l <- get_lower(intervals)
    start <- min(l[is.finite(l)], na.rm = TRUE)
  }
  remainder_start <- (start - offset) %% width
  if (remainder_start > 0L) {
    if (is_open_left_resolved) {
      start <- start + width - remainder_start
    } else {
      start <- start - remainder_start
    }
  }
  if (is_open_right_resolved) {
    l <- get_lower(intervals)
    end <- max(l[is.finite(l)], na.rm = TRUE)
  } else {
    u <- get_upper(intervals)
    end <- max(u[is.finite(u)], na.rm = TRUE)
  }
  remainder_end <- (end - offset) %% width
  if (remainder_end > 0L) {
    if (is_open_right_resolved) {
      end <- end - remainder_end
    } else {
      end <- end + width - remainder_end
    }
  }
  breaks <- seq.int(from = start, to = end, by = width)
  inner_coarsen(
    labels = labels,
    breaks = breaks,
    is_open_left = is_open_left,
    is_open_right = is_open_right,
    label_type = label_type,
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail,
    minimal_levels = TRUE
  )
}

#' Inner Coarsen To
#'
#' @param labels Vector of labels to recode.
#' @param to Vector of labels giving the target classification.
#' @param label_type Label domain: `"age"`, `"cohort"`, or `"period"`.
#' @param interpret_single Rule for one-year labels: `"lower"` or `"upper"`.
#' @param interpret_multi Rule for multi-year labels: `"at_upper"`
#' or `"below_upper"`.
#' @param interpret_fail How to handle unparsable labels.
#' @returns Recoded labels as a factor.
#'
#' @noRd
inner_coarsen_to <- function(labels,
                             to,
                             label_type,
                             interpret_single,
                             interpret_multi,
                             interpret_fail) {
  matched <- match_labels_to(
    labels = labels,
    to = to,
    label_type = label_type,
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail,
    source = "to"
  )
  factor_matched(matched)
}


#' Match Labels to the Labels in a Target Set
#'
#' Shared by `inner_coarsen_to()` and `inner_set_levels()`.
#' Checks `to`, then finds, for each unique label in `labels`,
#' the label in `to` that contains it.
#'
#' @inheritParams inner_coarsen_to
#' @param source `"to"` for `*_coarsen_to()` or `"set_levels"`
#' for `*_set_levels()`. Used in error messages.
#' @param nm_labels,nm_to Names of `labels` and `to` used in messages.
#' Passed to `arg_nm()`, so the defaults give the names registered by the
#' user-facing function. `*_df_coarsen_to()` passes column names
#' such as `"data$age"`.
#' @returns A list with `levels` (levels of the result),
#' `i_new` (for each unique label, its position in `levels`),
#' `i_x_to_xu` (for each label, its position among unique labels),
#' `labels_unique` (unique labels), `m_old` and `m_new`
#' (interval matrices for unique labels and for `levels`),
#' and `is_ordered`.
#'
#' @noRd
match_labels_to <- function(labels,
                            to,
                            label_type,
                            interpret_single,
                            interpret_multi,
                            interpret_fail,
                            source,
                            nm_labels = "labels",
                            nm_to = "to") {
  is_factor <- is.factor(labels)
  is_ordered <- is_factor && is.ordered(labels)
  labels <- to_character_or_factor(
    labels = labels,
    nm_labels = nm_labels,
    length_zero_ok = TRUE
  )
  to <- to_character_or_factor(
    labels = to,
    nm_labels = nm_to,
    length_zero_ok = TRUE
  )
  to <- na_to_missing(to)
  empty <- list(
    levels = character(),
    i_new = integer(),
    i_x_to_xu = integer(),
    labels_unique = character(),
    m_old = matrix(numeric(), ncol = 2L),
    m_new = matrix(numeric(), ncol = 2L),
    is_ordered = is_ordered
  )
  if (mapping_has_no_labels(to)) {
    if (mapping_has_no_labels(labels)) {
      return(empty)
    }
    msg <- c("{.arg {arg_nm(nm_to)}} has no labels.")
    if (source == "to") {
      msg <- c(msg, "*" = "Supply at least one label to coarsen to?")
    } else {
      msg <- c(msg, "*" = "Supply at least one label?")
    }
    abort_msg(msg, call = user_frame())
  }
  intervals_to <- intervals(
    labels = to,
    label_type = label_type,
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail,
    nm_labels = nm_to
  )
  check_coarsen_to_no_overlap(
    intervals_to = intervals_to,
    label_type = label_type,
    nm_to = nm_to
  )
  empty$levels <- get_labels_unique(intervals_to)
  if (mapping_has_no_labels(labels)) {
    return(empty)
  }
  intervals_labels <- intervals(
    labels = labels,
    label_type = label_type,
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail,
    nm_labels = nm_labels
  )
  m_contains <- construct_coarsen_to_mapping(
    intervals_labels = intervals_labels,
    intervals_to = intervals_to
  )
  m_new <- get_m(intervals_to)[get_i_xun_to_xunu(intervals_to), , drop = FALSE]
  m_old <- get_m(intervals_labels)[get_i_xun_to_xunu(intervals_labels), , drop = FALSE]
  check_m_contains(
    m_contains = m_contains,
    m_new = m_new,
    m_old = m_old,
    label_type = label_type,
    source = source,
    nm_labels = nm_labels,
    nm_to = nm_to
  )
  list(
    levels = get_labels_unique(intervals_to),
    i_new = as.integer(apply(m_contains, 2L, which)),
    i_x_to_xu = get_i_x_to_xu(intervals_labels),
    labels_unique = get_labels_unique(intervals_labels),
    m_old = m_old,
    m_new = m_new,
    is_ordered = is_ordered
  )
}


#' Build the Factor from Matched Labels
#'
#' @param matched Return value of `match_labels_to()`.
#' @returns A factor with levels `matched$levels`.
#'
#' @noRd
factor_matched <- function(matched) {
  levels <- matched[["levels"]]
  ans <- levels[matched[["i_new"]]][matched[["i_x_to_xu"]]]
  factor(
    x = ans,
    levels = levels,
    ordered = matched[["is_ordered"]],
    exclude = NULL
  )
}
