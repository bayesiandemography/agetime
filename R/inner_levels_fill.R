#' Inner Levels Fill Prep
#'
#' @param labels Vector of labels.
#' @param breaks Increasing vector of break points.
#' @param nm_labels Argument name used in error messages.
#' @returns List with prepared labels and factor metadata.
#'
#' @noRd
inner_levels_fill_prep <- function(labels,
                                   breaks,
                                   nm_labels) {
  is_factor <- is.factor(labels)
  is_ordered <- is_factor && is.ordered(labels)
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
    is_factor = is_factor,
    is_ordered = is_ordered,
    levels = levels
  )
}
#' Inner Levels Fill Empty
#'
#' @param levels Existing label levels.
#' @param breaks Increasing vector of break points.
#' @param is_ordered Whether output factor should be ordered.
#' @param format_single Rule for one-year labels: `"lower"` or `"upper"`.
#' @param format_multi Rule for multi-year labels: `"at_upper"` or `"below_upper"`.
#' @returns Empty factor when `levels` is empty, else `NULL`.
#'
#' @noRd
inner_levels_fill_empty <- function(levels,
                                    breaks,
                                    is_ordered,
                                    format_single,
                                    format_multi) {
  if (length(levels) > 0L) {
    return(NULL)
  }
  if (length(breaks) > 0L) {
    check_incr_nonneg_integers(
      x = breaks,
      nm_x = "breaks",
      min_length = 1L
    )
    labels_new <- inner_labels(
      breaks = breaks,
      format_single = format_single,
      format_multi = format_multi,
      is_open_left = FALSE,
      is_open_right = FALSE,
      include_total = FALSE,
      include_missing = FALSE
    )
    return(factor(
      x = character(0),
      levels = labels_new,
      ordered = is_ordered,
      exclude = NULL
    ))
  }
  if (is_ordered) {
    return(factor(levels = character(), ordered = TRUE))
  }
  factor()
}
#' Inner Levels Fill Factor
#'
#' @param labels Vector of labels.
#' @param levels Existing label levels.
#' @param is_ordered Whether output factor should be ordered.
#' @returns Factor with updated levels.
#'
#' @noRd

inner_levels_fill_factor <- function(labels,
                                     levels,
                                     is_ordered) {
  vals <- if (is.factor(labels)) as.character(labels) else labels
  factor(
    x = vals,
    levels = levels,
    ordered = is_ordered,
    exclude = NULL
  )
}
#' Inner Levels Fill
#'
#' @param labels Vector of labels.
#' @param breaks Increasing vector of break points.
#' @param width Interval width.
#' @param label_type Label domain: `"age"`, `"cohort"`, or `"period"`.
#' @param interpret_single Rule for one-year labels: `"lower"` or `"upper"`.
#' @param interpret_multi Rule for multi-year labels: `"at_upper"`
#' or `"below_upper"`.
#' @param interpret_fail How to handle unparsable labels.
#' @returns Factor with gap levels filled.
#'
#' Cannot supply both `breaks` and `width`; provide at most one.
#'
#' @noRd


inner_levels_fill <- function(labels,
                              breaks,
                              width,
                              label_type,
                              interpret_single,
                              interpret_multi,
                              interpret_fail) {
  prep <- inner_levels_fill_prep(
    labels = labels,
    breaks = breaks,
    nm_labels = "labels"
  )
  empty <- inner_levels_fill_empty(
    levels = prep$levels,
    breaks = breaks,
    is_ordered = prep$is_ordered,
    format_single = interpret_single,
    format_multi = interpret_multi
  )
  if (!is.null(empty)) {
    return(empty)
  }
  labels_input <- prep$labels
  levels <- prep$levels
  intervals <- intervals(
    labels = levels,
    label_type = label_type,
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail
  )
  has_breaks <- length(breaks) > 0L
  has_width <- length(width) > 0L
  if (has_breaks && has_width) {
    abort_msg("{.arg breaks} and {.arg width} both supplied.", .internal = TRUE)
  }
  if (has_breaks) {
    check_incr_nonneg_integers(
      x = breaks,
      nm_x = "breaks",
      min_length = 1L
    )
    check_not_in_intervals(
      x = breaks,
      nm_x = "breaks",
      intervals = intervals,
      nm_intervals = "labels",
      label_type = label_type
    )
    check_in_limits_intervals(
      x = breaks,
      nm_x = "breaks",
      intervals = intervals,
      nm_intervals = "labels",
      label_type = label_type
    )
  }
  m <- get_m(intervals)
  n <- nrow(m)
  can_have_gaps <- n >= 2L
  if (!can_have_gaps) {
    if (!is.factor(labels_input)) {
      labels_input <- factor(labels_input)
    }
    return(labels_input)
  }
  labels_norm <- get_labels_unique_norm_unique(intervals)
  labels_unique <- get_labels_unique(intervals)
  i_xun_to_xunu <- get_i_xun_to_xunu(intervals)
  labels_display <- labels_unique[match(seq_along(labels_norm), i_xun_to_xunu)]
  ord <- order(m[, 1L], m[, 2L])
  m <- m[ord, , drop = FALSE]
  lower <- m[, 1L]
  uppermax <- cummax(m[, 2L])
  labels_norm <- labels_norm[ord]
  labels_display <- labels_display[ord]
  levels_extra <- vector(mode = "list", length = n)
  for (i in seq.int(from = 2L, to = n)) {
    l_curr <- lower[[i]]
    u_prev <- uppermax[[i - 1L]]
    diff <- l_curr - u_prev
    is_gap <- is.finite(diff) && (diff > 0L)
    if (is_gap) {
      if (has_breaks) {
        breaks_internal <- breaks[(u_prev < breaks) & (breaks < l_curr)]
        breaks_gap <- c(u_prev, breaks_internal, l_curr)
      } else if (has_width) {
        if (diff %% width != 0L) {
          label_curr <- labels_display[[i]]
          label_prev <- labels_display[[i - 1L]]
          msg_envir <- list2env(
            list(
              label_prev = label_prev,
              label_curr = label_curr,
              width = width
            ),
            parent = environment()
          )
          msg <- cli::format_inline(
            paste0(
              "Gap between {.val {label_prev}} and {.val {label_curr}} ",
              "is not divisible by {.val {width}}."
            ),
            .envir = msg_envir
          )
          abort_msg(msg, call = user_frame())
        }
        breaks_gap <- seq.int(
          from = u_prev,
          to = l_curr,
          by = width
        )
      } else {
        breaks_gap <- c(u_prev, l_curr)
      }
      labels_gap <- inner_labels(
        breaks = breaks_gap,
        format_single = interpret_single,
        format_multi = interpret_multi,
        is_open_left = FALSE,
        is_open_right = FALSE,
        include_total = FALSE,
        include_missing = FALSE
      )
      levels_extra[[i - 1L]] <- labels_gap
    }
  }
  levels_old <- as.list(labels_display)
  levels <- rbind(levels_old, levels_extra)
  levels <- unlist(levels)
  levels <- unique(c(levels, labels_unique))
  inner_levels_fill_factor(
    labels = labels_input,
    levels = levels,
    is_ordered = prep$is_ordered
  )
}
#' Inner Levels Fill Life
#'
#' @param labels Vector of labels.
#' @param interpret_fail How to handle unparsable labels.
#' @returns Factor with life-table gap levels filled.
#'
#' @noRd

inner_levels_fill_life <- function(labels,
                                   interpret_fail) {
  prep <- inner_levels_fill_prep(
    labels = labels,
    breaks = NULL,
    nm_labels = "labels"
  )
  empty <- inner_levels_fill_empty(
    levels = prep$levels,
    breaks = NULL,
    is_ordered = prep$is_ordered,
    format_single = "lower",
    format_multi = "below_upper"
  )
  if (!is.null(empty)) {
    return(empty)
  }
  labels_input <- prep$labels
  levels <- prep$levels
  intervals <- intervals(
    labels = levels,
    label_type = "age",
    interpret_single = "lower",
    interpret_multi = "below_upper",
    interpret_fail = interpret_fail
  )
  val <- label_non_abridged(intervals)
  if (!is.null(val)) {
    abort_msg("Label {.val {val}} is not valid for an abridged life table.", call = user_frame())
  }
  m <- get_m(intervals)
  n <- nrow(m)
  can_have_gaps <- n >= 2L
  if (!can_have_gaps) {
    if (!is.factor(labels_input)) {
      labels_input <- factor(labels_input)
    }
    return(labels_input)
  }
  labels_norm <- get_labels_unique_norm_unique(intervals)
  labels_unique <- get_labels_unique(intervals)
  i_xun_to_xunu <- get_i_xun_to_xunu(intervals)
  labels_display <- labels_unique[match(seq_along(labels_norm), i_xun_to_xunu)]
  ord <- order(m[, 1L], m[, 2L])
  m <- m[ord, , drop = FALSE]
  lower <- m[, 1L]
  uppermax <- cummax(m[, 2L])
  labels_norm <- labels_norm[ord]
  labels_display <- labels_display[ord]
  levels_extra <- vector(mode = "list", length = n)
  for (i in seq.int(from = 2L, to = n)) {
    l_curr <- lower[[i]]
    u_prev <- uppermax[[i - 1L]]
    diff <- l_curr - u_prev
    is_gap <- is.finite(diff) && (diff > 0L)
    if (is_gap) {
      if ((u_prev == 1L) && (l_curr == 5L)) {
        breaks_gap <- c(u_prev, l_curr)
      } else if ((u_prev == 1L) && (l_curr > 5L)) {
        breaks_gap <- c(1L, seq.int(from = 5L, to = l_curr, by = 5L))
      } else {
        breaks_gap <- seq.int(from = u_prev, to = l_curr, by = 5L)
      }
      labels_gap <- inner_labels(
        breaks = breaks_gap,
        format_single = "lower",
        format_multi = "below_upper",
        is_open_left = FALSE,
        is_open_right = FALSE,
        include_total = FALSE,
        include_missing = FALSE
      )
      levels_extra[[i - 1L]] <- labels_gap
    }
  }
  levels_old <- as.list(labels_display)
  levels <- rbind(levels_old, levels_extra)
  levels <- unlist(levels)
  levels <- unique(c(levels, labels_unique))
  inner_levels_fill_factor(
    labels = labels_input,
    levels = levels,
    is_ordered = prep$is_ordered
  )
}
