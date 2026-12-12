#' Inner Set Levels
#'
#' Like `inner_coarsen_to()`, but every label must have the same
#' interval as a label in `to`: labels are never merged.
#'
#' @inheritParams inner_coarsen_to
#' @returns A factor with levels from `to`.
#'
#' @noRd
inner_set_levels <- function(labels,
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
    source = "set_levels"
  )
  check_set_levels_same_interval(
    matched = matched,
    label_type = label_type
  )
  factor_matched(matched)
}


#' Check That Each Label Has the Same Interval as Its Target
#'
#' Totals and missing values have `NA` limits, and match
#' only each other, so `NA` limits on both sides count as equal.
#'
#' @param matched Return value of `match_labels_to()`.
#' @param label_type Label domain: `"age"`, `"cohort"`, or `"period"`.
#' @returns `TRUE`, invisibly, or an error.
#'
#' @noRd
check_set_levels_same_interval <- function(matched, label_type) {
  i_new <- matched[["i_new"]]
  if (length(i_new) == 0L) {
    return(invisible(TRUE))
  }
  m_old <- matched[["m_old"]]
  m_target <- matched[["m_new"]][i_new, , drop = FALSE]
  is_same <- (is.na(m_old) & is.na(m_target)) |
    (!is.na(m_old) & !is.na(m_target) & m_old == m_target)
  is_inside <- !(is_same[, 1L] & is_same[, 2L])
  if (!any(is_inside)) {
    return(invisible(TRUE))
  }
  labels_inside <- matched[["labels_unique"]][is_inside]
  targets_inside <- matched[["levels"]][i_new[is_inside]]
  nm <- label_name(label_type)
  nm_cap <- paste0(toupper(substr(nm, 1L, 1L)), substring(nm, 2L))
  env <- new.env(parent = environment())
  env$inside_labels <- describe_labels_shown(labels_inside)
  env$inside_n <- length(labels_inside)
  env$inside_more <- describe_labels_more(labels_inside)
  env$first_label <- labels_inside[[1L]]
  env$first_target <- targets_inside[[1L]]
  env$fn_coarsen_to <- paste0(label_type, "_coarsen_to")
  abort_msg(c(
    paste0("Can't set levels of ", nm, "s in {.arg {arg_nm('labels')}}."),
    x = paste0(
      "{cli::qty(inside_n)}", nm_cap, "{?s} {.val {inside_labels}}{inside_more} ",
      "{cli::qty(inside_n)}{?is/are} not in {.arg {arg_nm('to')}}."
    ),
    "*" = "{.val {first_label}} lies inside {.val {first_target}}.",
    i = paste0("Use {.fn {fn_coarsen_to}} to merge ", nm, "s?")
  ), .envir = env, call = user_frame())
}
