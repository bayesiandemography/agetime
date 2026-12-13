#' Inner Assert
#'
#' @param labels Vector of labels.
#' @param label_type Label domain: `"age"`, `"cohort"`, or `"period"`.
#' @param interpret_single Rule for one-year labels: `"lower"` or `"upper"`.
#' @param interpret_multi Rule for multi-year labels: `"at_upper"`
#' or `"below_upper"`.
#' @param interpret_fail How to handle unparsable labels.
#' @param on Universe to check: `"levels"` or `"values"`.
#' @param no_overlap Run the no-overlap check?
#' @param no_gap Run the no-gap check?
#' @param no_total Run the no-total check?
#' @param no_subtotal Run the no-subtotal check?
#' @param no_missing Run the no-missing check?
#' @param no_open_left Run the no-open-left check?
#' @param no_open_right Run the no-open-right check?
#' @param has_total Run the has-total check?
#' @param has_subtotal Run the has-subtotal check?
#' @param has_missing Run the has-missing check?
#' @param has_zero Run the has-zero check?
#' @param has_open_left Run the has-open-left check?
#' @param has_open_right Run the has-open-right check?
#' @param valid_life Run the valid-life check?
#' @param call Environment of the user-facing function,
#' used to report where an error occurred.
#' @returns `labels`, invisibly, or an error if checks fail.
#'
#' @noRd

inner_assert <- function(labels,
                         label_type,
                         interpret_single,
                         interpret_multi,
                         interpret_fail,
                         on,
                         no_overlap,
                         no_gap,
                         no_total,
                         no_subtotal,
                         no_missing,
                         no_open_left,
                         no_open_right,
                         has_total,
                         has_subtotal,
                         has_missing,
                         has_zero,
                         has_open_left,
                         has_open_right,
                         valid_life,
                         valid_tree,
                         x_arg,
                         call) {
  val <- withCallingHandlers(
    inner_diagnose(
      labels = labels,
      label_type = label_type,
      interpret_single = interpret_single,
      interpret_multi = interpret_multi,
      interpret_fail = interpret_fail,
      on = on,
      no_overlap = no_overlap,
      no_gap = no_gap,
      no_total = no_total,
      no_subtotal = no_subtotal,
      no_missing = no_missing,
      no_open_left = no_open_left,
      no_open_right = no_open_right,
      has_total = has_total,
      has_subtotal = has_subtotal,
      has_missing = has_missing,
      has_zero = has_zero,
      has_open_left = has_open_left,
      has_open_right = has_open_right,
      valid_life = valid_life,
      valid_tree = valid_tree,
      x_arg = x_arg
    ),
    error = function(cnd) {
      ## report errors raised while parsing or checking
      ## inputs as coming from 'call', eg the function
      ## that called the assert function
      cnd$call <- rlang::frame_call(call)
      stop(cnd)
    }
  )
  throw_assert_error(val = val, label_type = label_type, x_arg = x_arg, call = call)
  invisible(labels)
}
#' Inner Diagnose
#'
#' @param labels Vector of labels.
#' @param label_type Label domain: `"age"`, `"cohort"`, or `"period"`.
#' @param interpret_single Rule for one-year labels: `"lower"` or `"upper"`.
#' @param interpret_multi Rule for multi-year labels: `"at_upper"`
#' or `"below_upper"`.
#' @param interpret_fail How to handle unparsable labels.
#' @param on Universe to check: `"levels"` or `"values"`.
#' @param no_overlap Run the no-overlap check?
#' @param no_gap Run the no-gap check?
#' @param no_total Run the no-total check?
#' @param no_subtotal Run the no-subtotal check?
#' @param no_missing Run the no-missing check?
#' @param no_open_left Run the no-open-left check?
#' @param no_open_right Run the no-open-right check?
#' @param has_total Run the has-total check?
#' @param has_subtotal Run the has-subtotal check?
#' @param has_missing Run the has-missing check?
#' @param has_zero Run the has-zero check?
#' @param has_open_left Run the has-open-left check?
#' @param has_open_right Run the has-open-right check?
#' @param valid_life Run the valid-life check?
#' @returns List with `ok` and condition `details`.
#'
#' @noRd


inner_diagnose <- function(labels,
                        label_type,
                        interpret_single,
                        interpret_multi,
                        interpret_fail,
                        on,
                        no_overlap,
                        no_gap,
                        no_total,
                        no_subtotal,
                        no_missing,
                        no_open_left,
                        no_open_right,
                        has_total,
                        has_subtotal,
                        has_missing,
                        has_zero,
                        has_open_left,
                        has_open_right,
                        valid_life,
                        valid_tree,
                        x_arg = arg_nm("labels")) {
  on <- match.arg(on, choices = c("levels", "values"))
  if (identical(on, "levels") && !is.factor(labels)) {
    abort_msg(c("{.arg {x_arg}} is not a factor.",
      i = paste(
        "Use {.fn {label_type}_df_diagnose_values} or",
        "{.fn {label_type}_df_assert_values} to check observed labels",
        "in a data frame?"
      ),
      i = "Use {.fn factor} to treat the distinct values of {.arg {x_arg}} as levels?"
    ), call = user_frame())
  }
  labels <- to_character_or_factor(
    labels = labels,
    nm_labels = "labels",
    length_zero_ok = TRUE
  )
  labels_for_intervals <- labels
  if (identical(on, "values") && is.factor(labels)) {
    labels_for_intervals <- droplevels(labels)
    ## Retain missing values, which need not be listed as factor levels.
    if (anyNA(labels)) {
      labels_for_intervals <- addNA(labels_for_intervals)
    }
  }
  intervals <- intervals(
    labels = labels_for_intervals,
    label_type = label_type,
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail
  )
  subtotal_labels <- if (isTRUE(no_subtotal) || isTRUE(has_subtotal)) {
    find_subtotal_labels(
      intervals = intervals,
      label_type = label_type,
      interpret_single = interpret_single,
      interpret_multi = interpret_multi
    )
  } else {
    character(0)
  }
  details_list <- list()
  if (isTRUE(no_overlap)) {
    details_list <- c(
      details_list,
      list(inner_diagnose_no_overlap(intervals = intervals, on = on))
    )
  }
  if (isTRUE(no_gap)) {
    details_list <- c(
      details_list,
      list(inner_diagnose_no_gap(intervals = intervals, on = on))
    )
  }
  if (isTRUE(no_total)) {
    details_list <- c(
      details_list,
      list(inner_diagnose_no_total(intervals = intervals, on = on))
    )
  }
  if (isTRUE(no_subtotal)) {
    details_list <- c(
      details_list,
      list(inner_diagnose_no_subtotal(subtotal_labels = subtotal_labels, on = on))
    )
  }
  if (isTRUE(no_missing)) {
    details_list <- c(
      details_list,
      list(inner_diagnose_no_missing(intervals = intervals, on = on))
    )
  }
  if (isTRUE(no_open_left)) {
    details_list <- c(
      details_list,
      list(inner_diagnose_no_open_left(intervals = intervals, on = on))
    )
  }
  if (isTRUE(no_open_right)) {
    details_list <- c(
      details_list,
      list(inner_diagnose_no_open_right(intervals = intervals, on = on))
    )
  }
  if (isTRUE(has_total)) {
    details_list <- c(
      details_list,
      list(inner_diagnose_has_total(intervals = intervals, on = on))
    )
  }
  if (isTRUE(has_subtotal)) {
    details_list <- c(
      details_list,
      list(inner_diagnose_has_subtotal(subtotal_labels = subtotal_labels, on = on))
    )
  }
  if (isTRUE(has_missing)) {
    details_list <- c(
      details_list,
      list(inner_diagnose_has_missing(intervals = intervals, on = on))
    )
  }
  if (isTRUE(has_open_left)) {
    details_list <- c(
      details_list,
      list(inner_diagnose_has_open_left(intervals = intervals, on = on))
    )
  }
  if (isTRUE(has_open_right)) {
    details_list <- c(
      details_list,
      list(inner_diagnose_has_open_right(intervals = intervals, on = on))
    )
  }
  if (isTRUE(has_zero)) {
    details_list <- c(
      details_list,
      list(inner_diagnose_has_zero(intervals = intervals, on = on))
    )
  }
  if (isTRUE(valid_life)) {
    details_list <- c(
      details_list,
      list(inner_diagnose_valid_life(intervals = intervals, on = on))
    )
  }
  if (isTRUE(valid_tree)) {
    details_list <- c(
      details_list,
      list(inner_diagnose_valid_tree(
        intervals = intervals,
        on = on,
        label_type = label_type
      ))
    )
  }
  details <- if (length(details_list) == 0L) {
    tibble::tibble(
      condition = character(),
      passed = logical(),
      comment = character()
    )
  } else {
    vctrs::vec_rbind(!!!details_list)
  }
  ok <- if (nrow(details) == 0L) {
    TRUE
  } else {
    all(details$passed)
  }
  list(
    ok = ok,
    details = details
  )
}
#' Inner Diagnose No Overlap
#'
#' @param intervals An `agetime_intervals` object.
#' @param on Universe checked: `"levels"` or `"values"`.
#' @returns One-row tibble with condition result details.
#'
#' @noRd


inner_diagnose_no_overlap <- function(intervals, on) {
  int_is_empty <- int_is_empty(intervals)
  synonyms <- NULL
  repeated <- NULL
  if (!int_is_empty && identical(on, "values")) {
    repeated <- find_repeated(intervals)
  }
  if (int_is_empty) {
    passed <- TRUE
  } else if (!is.null(repeated)) {
    passed <- FALSE
  } else {
    m <- get_m(intervals)
    is_total <- get_is_total(intervals)
    m_overlap <- does_m1_overlap_m2(m1 = m, m2 = m)
    ## totals are not intervals; no_total reports them
    m_overlap[is_total, ] <- FALSE
    m_overlap[, is_total] <- FALSE
    m_overlap[row(m_overlap) >= col(m_overlap)] <- FALSE
    synonyms <- find_synonyms(intervals)
    passed <- !any(m_overlap, na.rm = TRUE) && is.null(synonyms)
  }
  if (identical(passed, TRUE)) {
    comment <- NA_character_
  } else if (!is.null(repeated)) {
    comment <- sprintf(
      "Example of overlap among values: \"%s\" appears %d times.",
      repeated[["label"]], repeated[["n"]]
    )
  } else if (!is.null(synonyms)) {
    comment <- sprintf(
      "Example of overlap among %s: \"%s\" and \"%s\" describe the same interval",
      on, synonyms[[1L]], synonyms[[2L]]
    )
  } else {
    i_overlap <- match(TRUE, m_overlap)
    i1 <- row(m_overlap)[[i_overlap]]
    i2 <- col(m_overlap)[[i_overlap]]
    lab1 <- label_for_m_row(intervals, i1)
    lab2 <- label_for_m_row(intervals, i2)
    comment <- sprintf(
      "Example of overlap among %s: \"%s\" and \"%s\"",
      on, lab1, lab2
    )
  }
  tibble::tibble_row(
    condition = "no_overlap",
    passed = passed,
    comment = comment
  )
}
#' Find Repeated Labels
#'
#' Used when checking values, where each element of `labels`
#' is treated as a separate group, so that repeated copies
#' of the same label overlap. Totals, missing values, and
#' unparsed labels are ignored, since these do not describe
#' intervals.
#'
#' @param intervals An `agetime_intervals` object.
#' @returns `NULL` if there are no repeats, or a list with
#' the first repeated label and the number of times it appears.
#'
#' @noRd
find_repeated <- function(intervals) {
  labels_unique <- get_labels_unique(intervals)
  i_x_to_xu <- get_i_x_to_xu(intervals)
  i_xun_to_xunu <- get_i_xun_to_xunu(intervals)
  m <- get_m(intervals)
  is_missing <- get_is_missing(intervals)
  is_total <- get_is_total(intervals)
  is_unparsed <- is.na(m[, 1L]) & is.na(m[, 2L])
  is_ignore <- (is_missing | is_total | is_unparsed)[i_xun_to_xunu][i_x_to_xu]
  i_x_to_xu <- i_x_to_xu[!is_ignore]
  is_dup <- duplicated(i_x_to_xu)
  if (!any(is_dup)) {
    return(NULL)
  }
  i_xu <- i_x_to_xu[[match(TRUE, is_dup)]]
  list(
    label = labels_unique[[i_xu]],
    n = sum(i_x_to_xu == i_xu)
  )
}


#' Find Labels That Describe the Same Interval
#'
#' Two different labels, such as `"0"` and `"infant"`, are
#' synonyms if they describe the same interval. Repeated copies
#' of the same label are not synonyms. Labels for totals and
#' missing values are ignored, since these are handled by other
#' conditions.
#'
#' @param intervals An `agetime_intervals` object.
#' @returns `NULL` if there are no synonyms, or a length-2
#' character vector with an example pair of synonyms.
#'
#' @noRd
find_synonyms <- function(intervals) {
  labels_unique <- get_labels_unique(intervals)
  i_xun_to_xunu <- get_i_xun_to_xunu(intervals)
  m <- get_m(intervals)
  is_missing <- get_is_missing(intervals)
  is_total <- get_is_total(intervals)
  is_unparsed <- is.na(m[, 1L]) & is.na(m[, 2L])
  is_ignore <- (is_missing | is_total | is_unparsed)[i_xun_to_xunu]
  ## different labels with the same normalized label, or
  ## different normalized labels with the same interval
  key <- vctrs::vec_group_id(vctrs::data_frame(lower = m[, 1L], upper = m[, 2L]))
  key_xu <- key[i_xun_to_xunu]
  key_xu[is_ignore] <- NA
  is_dup <- !is.na(key_xu) & duplicated(key_xu)
  if (!any(is_dup)) {
    return(NULL)
  }
  i_second <- match(TRUE, is_dup)
  i_first <- match(key_xu[[i_second]], key_xu)
  c(labels_unique[[i_first]], labels_unique[[i_second]])
}


#' Inner Diagnose No Gap
#'
#' @param intervals An `agetime_intervals` object.
#' @param on Universe checked: `"levels"` or `"values"`.
#' @returns One-row tibble with condition result details.
#'
#' @noRd

inner_diagnose_no_gap <- function(intervals, on) {
  int_is_empty <- int_is_empty(intervals)
  if (int_is_empty) {
    passed <- TRUE
  } else {
    m <- get_m(intervals)
    ord <- order(m[, 1L], m[, 2L])
    m <- m[ord, , drop = FALSE]
    lower <- m[, 1L]
    upper <- m[, 2L]
    uppermax <- cummax(upper)
    n <- length(upper)
    is_gap <- !is.na(lower[-1L]) & (lower[-1L] > uppermax[-n])
    passed <- !any(is_gap)
  }
  if (identical(passed, TRUE)) {
    comment <- NA_character_
  } else {
    i_gap <- match(TRUE, is_gap)
    i_xunu <- ord[[i_gap + 1L]]
    lab <- label_for_m_row(intervals, i_xunu)
    comment <- sprintf("Example: gap among %s below \"%s\"", on, lab)
  }
  tibble::tibble_row(
    condition = "no_gap",
    passed = passed,
    comment = comment
  )
}
#' Inner Diagnose No Total
#'
#' @param intervals An `agetime_intervals` object.
#' @param on Universe checked: `"levels"` or `"values"`.
#' @returns One-row tibble with condition result details.
#'
#' @noRd


inner_diagnose_no_total <- function(intervals, on) {
  int_is_empty <- int_is_empty(intervals)
  if (int_is_empty) {
    passed <- TRUE
  } else {
    is_total <- get_is_total(intervals)
    passed <- !any(is_total)
  }
  if (identical(passed, TRUE)) {
    comment <- NA_character_
  } else {
    i_total <- match(TRUE, is_total)
    lab <- label_for_m_row(intervals, i_total)
    comment <- sprintf("Example among %s: \"%s\"", on, lab)
  }
  tibble::tibble_row(
    condition = "no_total",
    passed = passed,
    comment = comment
  )
}

#' Inner Diagnose No Subtotal
#'
#' @param subtotal_labels Character vector of subtotal labels.
#' @param on Universe checked: `"levels"` or `"values"`.
#' @returns One-row tibble with condition result details.
#'
#' @noRd
inner_diagnose_no_subtotal <- function(subtotal_labels, on) {
  passed <- length(subtotal_labels) == 0L
  comment <- if (passed) {
    NA_character_
  } else {
    sprintf("Example of subtotal among %s: \"%s\"", on, subtotal_labels[[1L]])
  }
  tibble::tibble_row(
    condition = "no_subtotal",
    passed = passed,
    comment = comment
  )
}

#' Inner Diagnose Has Total
#'
#' @param intervals An `agetime_intervals` object.
#' @param on Universe checked: `"levels"` or `"values"`.
#' @returns One-row tibble with condition result details.
#'
#' @noRd
inner_diagnose_has_total <- function(intervals, on) {
  passed <- any(get_is_total(intervals))
  tibble::tibble_row(
    condition = "has_total",
    passed = passed,
    comment = if (passed) NA_character_ else sprintf("No total among %s", on)
  )
}

#' Inner Diagnose Has Subtotal
#'
#' @param subtotal_labels Character vector of subtotal labels.
#' @param on Universe checked: `"levels"` or `"values"`.
#' @returns One-row tibble with condition result details.
#'
#' @noRd
inner_diagnose_has_subtotal <- function(subtotal_labels, on) {
  passed <- length(subtotal_labels) > 0L
  tibble::tibble_row(
    condition = "has_subtotal",
    passed = passed,
    comment = if (passed) NA_character_ else sprintf("No subtotal among %s", on)
  )
}

#' Inner Diagnose Has Missing
#'
#' @param intervals An `agetime_intervals` object.
#' @param on Universe checked: `"levels"` or `"values"`.
#' @returns One-row tibble with condition result details.
#'
#' @noRd
inner_diagnose_has_missing <- function(intervals, on) {
  passed <- any(get_is_missing(intervals))
  tibble::tibble_row(
    condition = "has_missing",
    passed = passed,
    comment = if (passed) {
      NA_character_
    } else {
      sprintf("No missing category or NA among %s", on)
    }
  )
}

#' Inner Diagnose No Na
#'
#' @param intervals An `agetime_intervals` object.
#' @param on Universe checked: `"levels"` or `"values"`.
#' @returns One-row tibble with condition result details.
#'
#' @noRd


inner_diagnose_no_missing <- function(intervals, on) {
  int_is_empty <- int_is_empty(intervals)
  if (int_is_empty) {
    passed <- TRUE
  } else {
    is_missing <- get_is_missing(intervals)
    passed <- !any(is_missing)
  }
  if (identical(passed, TRUE)) {
    comment <- NA_character_
  } else {
    lab <- label_for_m_row(intervals, which(is_missing)[[1L]])
    lab <- if (is.na(lab)) "NA" else sprintf("\"%s\"", lab)
    comment <- sprintf(
      "%s include missing value: %s",
      on_sentence_start(on), lab
    )
  }
  tibble::tibble_row(
    condition = "no_missing",
    passed = passed,
    comment = comment
  )
}
#' Inner Diagnose No Open Left
#'
#' @param intervals An `agetime_intervals` object.
#' @param on Universe checked: `"levels"` or `"values"`.
#' @returns One-row tibble with condition result details.
#'
#' @noRd

inner_diagnose_no_open_left <- function(intervals, on) {
  int_is_empty <- int_is_empty(intervals)
  if (int_is_empty) {
    passed <- TRUE
  } else {
    m <- get_m(intervals)
    is_open_left <- is.infinite(m[, 1L]) & is.finite(m[, 2L])
    passed <- !any(is_open_left)
  }
  if (identical(passed, TRUE)) {
    comment <- NA_character_
  } else {
    i_open <- match(TRUE, is_open_left)
    lab <- label_for_m_row(intervals, i_open)
    comment <- sprintf("Example among %s: \"%s\"", on, lab)
  }
  tibble::tibble_row(
    condition = "no_open_left",
    passed = passed,
    comment = comment
  )
}
#' Inner Diagnose No Open Right
#'
#' @param intervals An `agetime_intervals` object.
#' @param on Universe checked: `"levels"` or `"values"`.
#' @returns One-row tibble with condition result details.
#'
#' @noRd

inner_diagnose_no_open_right <- function(intervals, on) {
  int_is_empty <- int_is_empty(intervals)
  if (int_is_empty) {
    passed <- TRUE
  } else {
    m <- get_m(intervals)
    is_open_right <- is.finite(m[, 1L]) & is.infinite(m[, 2L])
    passed <- !any(is_open_right)
  }
  if (identical(passed, TRUE)) {
    comment <- NA_character_
  } else {
    i_open <- match(TRUE, is_open_right)
    lab <- label_for_m_row(intervals, i_open)
    comment <- sprintf("Example among %s: \"%s\"", on, lab)
  }
  tibble::tibble_row(
    condition = "no_open_right",
    passed = passed,
    comment = comment
  )
}
#' Inner Diagnose Has Zero
#'
#' @param intervals An `agetime_intervals` object.
#' @param on Universe checked: `"levels"` or `"values"`.
#' @returns One-row tibble with condition result details.
#'
#' @noRd


inner_diagnose_has_zero <- function(intervals, on) {
  int_is_empty <- int_is_empty(intervals)
  m <- get_m(intervals)
  lower <- m[, 1L]
  ## totals, missing values, and unparsed labels are not intervals
  has_interval <- any(!is.na(m[, 1L]) | !is.na(m[, 2L]))
  if (int_is_empty) {
    passed <- FALSE
  } else {
    passed <- any(lower == 0, na.rm = TRUE)
  }
  if (identical(passed, TRUE)) {
    comment <- NA_character_
  } else if (int_is_empty) {
    comment <- sprintf("No %s.", on)
  } else if (!has_interval) {
    comment <- sprintf("No intervals among %s.", on)
  } else {
    i_min <- which.min(lower)
    lab <- label_for_m_row(intervals, i_min)
    comment <- sprintf("Lowest interval among %s: \"%s\"", on, lab)
  }
  tibble::tibble_row(
    condition = "has_zero",
    passed = passed,
    comment = comment
  )
}
#' Inner Diagnose Has Open Left
#'
#' @param intervals An `agetime_intervals` object.
#' @param on Universe checked: `"levels"` or `"values"`.
#' @returns One-row tibble with condition result details.
#'
#' @noRd

inner_diagnose_has_open_left <- function(intervals, on) {
  int_is_empty <- int_is_empty(intervals)
  m <- get_m(intervals)
  lower <- m[, 1L]
  is_open_left <- is.infinite(lower) & is.finite(m[, 2L])
  ## totals, missing values, and unparsed labels are not intervals
  has_interval <- any(!is.na(m[, 1L]) | !is.na(m[, 2L]))
  if (int_is_empty) {
    passed <- FALSE
  } else {
    passed <- any(is_open_left)
  }
  if (identical(passed, TRUE)) {
    comment <- NA_character_
  } else if (int_is_empty) {
    comment <- sprintf("No %s.", on)
  } else if (!has_interval) {
    comment <- sprintf("No intervals among %s.", on)
  } else {
    i_min <- which.min(ifelse(is.finite(lower), lower, Inf))
    lab <- label_for_m_row(intervals, i_min)
    comment <- sprintf("Lowest interval among %s: \"%s\"", on, lab)
  }
  tibble::tibble_row(
    condition = "has_open_left",
    passed = passed,
    comment = comment
  )
}
#' Inner Diagnose Has Open Right
#'
#' @param intervals An `agetime_intervals` object.
#' @param on Universe checked: `"levels"` or `"values"`.
#' @returns One-row tibble with condition result details.
#'
#' @noRd

inner_diagnose_has_open_right <- function(intervals, on) {
  int_is_empty <- int_is_empty(intervals)
  m <- get_m(intervals)
  lower <- m[, 1L]
  upper <- m[, 2L]
  is_open_right <- is.finite(lower) & is.infinite(upper)
  ## totals, missing values, and unparsed labels are not intervals
  has_interval <- any(!is.na(m[, 1L]) | !is.na(m[, 2L]))
  if (int_is_empty) {
    passed <- FALSE
  } else {
    passed <- any(is_open_right)
  }
  if (identical(passed, TRUE)) {
    comment <- NA_character_
  } else if (int_is_empty) {
    comment <- sprintf("No %s.", on)
  } else if (!has_interval) {
    comment <- sprintf("No intervals among %s.", on)
  } else {
    i_max <- which.max(upper)
    lab <- label_for_m_row(intervals, i_max)
    comment <- sprintf("Highest interval among %s: \"%s\"", on, lab)
  }
  tibble::tibble_row(
    condition = "has_open_right",
    passed = passed,
    comment = comment
  )
}
#' Inner Diagnose Valid Life
#'
#' Checks that the intervals form a full classification for
#' a complete or an abridged life table.
#'
#' @param intervals An `agetime_intervals` object.
#' @param on Universe checked: `"levels"` or `"values"`.
#' @returns One-row tibble with condition result details.
#'
#' @noRd


inner_diagnose_valid_life <- function(intervals, on) {
  is_abridged <- is_life_abridged(intervals)
  is_complete <- is_life_complete(intervals)
  i_neither <- match(FALSE, is_abridged | is_complete)
  comment <- NA_character_
  if (!is.na(i_neither)) {
    comment <- sprintf(
      "Not valid for a complete or abridged life table among %s: \"%s\"",
      on, label_for_m_row(intervals, i_neither)
    )
  } else if (!all(is_abridged) && !all(is_complete)) {
    ## each label fits one type, but not all fit the same type
    comment <- sprintf(
      "Not valid for a complete or abridged life table among %s: \"%s\" and \"%s\"",
      on,
      label_for_m_row(intervals, match(FALSE, is_abridged)),
      label_for_m_row(intervals, match(FALSE, is_complete))
    )
  } else {
    ## Reuse the individual checks, retaining their explanatory comments.
    ## Checking for zero before gaps also handles empty/non-interval input.
    for (check in list(inner_diagnose_no_overlap,
                       inner_diagnose_has_zero,
                       inner_diagnose_no_gap,
                       inner_diagnose_has_open_right)) {
      result <- check(intervals = intervals, on = on)
      if (!result$passed) {
        comment <- result$comment
        break
      }
    }
  }
  tibble::tibble_row(
    condition = "valid_life",
    passed = is.na(comment),
    comment = comment
  )
}
#' Sentence-Start Form of `on`
#'
#' @param on `"levels"` or `"values"`.
#' @returns Capitalized noun for the start of a sentence.
#'
#' @noRd
on_sentence_start <- function(on) {
  if (identical(on, "levels")) {
    "Levels"
  } else {
    "Values"
  }
}
#' Throw Assert Error
#'
#' The message names each failed condition, followed by
#' the comment from `inner_diagnose()`.
#'
#' @param val Result object from `inner_diagnose()`.
#' @param label_type Label domain: `"age"`, `"cohort"`, or `"period"`.
#' @param x_arg Name of the labels, used in the message.
#' @param call Environment of the function to name in the
#' error, usually the caller of the assert function.
#' @returns `NULL`, invisibly, or aborts when checks fail.
#'
#' @noRd
throw_assert_error <- function(val, label_type, x_arg, call) {
  if (!val$ok) {
    details <- val$details[!val$details$passed, , drop = FALSE]
    env <- new.env(parent = environment())
    msg <- assert_message(
      conditions = details$condition,
      comments = details$comment,
      label_type = label_type,
      x_arg = x_arg,
      env = env
    )
    abort_msg(msg, .envir = env, call = call)
  }
  invisible(NULL)
}


#' Header and Bullets for an Assertion Error
#'
#' Describes each failed check in words, without naming the check
#' argument, so that the message makes sense to the end user of a
#' function that calls an assert function. See spec/assert-messages.md.
#'
#' @param conditions Names of the failed checks, eg `"no_gap"`.
#' @param comments Comments from the diagnose functions, one per check.
#' @param label_type Label domain: `"age"`, `"cohort"`, or `"period"`.
#' @param x_arg Name of the labels, used in the header.
#' @param env Environment in which the message is evaluated.
#' Values are assigned to it.
#' @returns Character vector: header, then one `x` bullet per check.
#'
#' @noRd
assert_message <- function(conditions, comments, label_type, x_arg, env) {
  n <- length(conditions)
  needs_stop <- !is.na(comments) & !grepl("\\.$", comments)
  comments[needs_stop] <- paste0(comments[needs_stop], ".")
  comments[is.na(comments)] <- ""
  nm <- label_name(label_type)
  nm_cap <- paste0(toupper(substr(nm, 1L, 1L)), substring(nm, 2L))
  env$x_arg <- x_arg
  env$comments <- comments
  i <- seq_len(n)
  if (n == 1L) {
    env$description <- describe_check(conditions, label_type)
    header <- paste0(nm_cap, " labels in {.arg {x_arg}} {description}.")
    bullets <- if (nzchar(comments)) c(x = "{comments[[1L]]}") else character()
  } else {
    env$n_failed <- n
    env$sentences <- vapply(conditions, describe_check, "",
                            label_type = label_type, form = "sentence",
                            USE.NAMES = FALSE)
    header <- paste0(nm_cap, " labels in {.arg {x_arg}} fail {n_failed} checks.")
    bullets <- paste0("{sentences[[", i, "L]]} {comments[[", i, "L]]}")
    bullets <- sub(" $", "", bullets)
    names(bullets) <- rep("x", n)
  }
  c(header, bullets)
}


#' Describe a Check in Words
#'
#' @param condition Name of the check, eg `"no_gap"`.
#' @param label_type Label domain: `"age"`, `"cohort"`, or `"period"`.
#' @param form `"header"`, to follow "... labels in `x`", or
#' `"sentence"`, a sentence starting "Labels".
#' @returns A string.
#'
#' @noRd
describe_check <- function(condition, label_type, form = c("header", "sentence")) {
  form <- match.arg(form)
  nm <- label_name(label_type)
  a_nm <- paste(if (grepl("^[aeiou]", nm)) "an" else "a", nm)
  ans <- switch(condition,
    no_overlap = "overlap",
    no_gap = "have a gap",
    no_total = "include a total",
    no_subtotal = "include a subtotal",
    no_missing = "include a missing value",
    no_open_left = paste("include", a_nm, "open on the left"),
    no_open_right = paste("include", a_nm, "open on the right"),
    has_total = "have no total",
    has_subtotal = "have no subtotal",
    has_missing = "have no missing value",
    has_zero = "do not start at 0",
    has_open_left = paste("have no", nm, "open on the left"),
    has_open_right = paste("have no", nm, "open on the right"),
    valid_life = "are not valid for a life table",
    valid_tree = "do not form a reporting tree",
    NULL
  )
  if (is.null(ans)) {
    abort_msg("{.val {condition}} is not a valid check.", .internal = TRUE)
  }
  if (form == "sentence") {
    ans <- paste0("Labels ", ans, ".")
  }
  ans
}


#' Inner Diagnose Valid Tree
#'
#' Check that labels form a reporting tree: any two intervals
#' either do not overlap or one contains the other, and the
#' leaves (intervals containing no other interval) cover the span
#' of all intervals without gaps. Together, these imply that each
#' internal node is exactly divided by its children. Missing,
#' total, and unparsed labels are set aside. Repeated labels and
#' synonyms describe the same node, so are allowed.
#'
#' @param intervals An `agetime_intervals` object.
#' @param on Universe checked: `"levels"` or `"values"`.
#' @param label_type Label domain: `"age"`, `"cohort"`, or `"period"`.
#' @returns One-row tibble with condition result details.
#'
#' @noRd
inner_diagnose_valid_tree <- function(intervals, on, label_type) {
  passed <- TRUE
  comment <- NA_character_
  if (!int_is_empty(intervals)) {
    m <- get_m(intervals)
    is_missing <- get_is_missing(intervals)
    is_total <- get_is_total(intervals)
    is_unparsed <- !is_missing & !is_total & (is.na(m[, 1L]) | is.na(m[, 2L]))
    i_keep <- which(!is_missing & !is_total & !is_unparsed)
    m_keep <- m[i_keep, , drop = FALSE]
    label_keep <- function(k) label_for_m_row(intervals, i_keep[[k]])
    noun <- paste0(label_name(label_type), "s")
    comment <- tree_diagnose_comment(
      m = m_keep,
      label_keep = label_keep,
      noun = noun
    )
    passed <- is.na(comment)
    if (!passed && any(is_total)) {
      comment <- sprintf(
        "%s. If a total means %s not stated, recode it to \"Missing\"",
        comment, label_type
      )
    }
  }
  tibble::tibble_row(
    condition = "valid_tree",
    passed = passed,
    comment = comment
  )
}
