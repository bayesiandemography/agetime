#' Inner Levels Set Order
#'
#' @param labels Vector of labels.
#' @param decreasing Whether to order in decreasing order.
#' @param label_type Label domain: `"age"`, `"cohort"`, or `"period"`.
#' @param interpret_single Rule for one-year labels: `"lower"` or `"upper"`.
#' @param interpret_multi Rule for multi-year labels: `"at_upper"`
#' or `"below_upper"`.
#' @param interpret_fail How to handle unparsable labels.
#' @returns Factor with ordered levels.
#'
#' @noRd

inner_levels_set_order <- function(labels,
                              decreasing,
                              label_type,
                              interpret_single,
                              interpret_multi,
                              interpret_fail) {
  prep <- inner_levels_prep(
    labels = labels,
    nm_labels = "labels"
  )
  is_ordered <- prep[["is_ordered"]]
  if (length(prep[["levels"]]) == 0L) {
    return(inner_levels_empty(is_ordered = is_ordered))
  }
  labels <- prep[["labels"]]
  check_flag(x = decreasing, nm_x = "decreasing")
  intervals <- intervals(
    labels = labels,
    label_type = label_type,
    interpret_single = interpret_single,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail
  )
  lower <- get_lower(intervals)
  upper <- get_upper(intervals)
  is_total <- get_is_total(intervals)
  labels_unique <- get_labels_unique(intervals)
  i_xun_to_xunu <- get_i_xun_to_xunu(intervals)
  i_xun <- seq_along(i_xun_to_xunu)
  ord_norm <- order(
    lower,
    upper,
    is_total
  )
  rank_norm <- match(seq_along(ord_norm), ord_norm)
  i_rank <- rank_norm[i_xun_to_xunu]
  ord_unique <- order(i_rank,
    i_xun,
    decreasing = decreasing
  )
  levels_new <- labels_unique[ord_unique]
  inner_levels_factor(
    labels = labels,
    levels = levels_new,
    is_ordered = is_ordered
  )
}
