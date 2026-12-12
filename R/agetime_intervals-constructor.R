#' Intervals
#'
#' @param labels Vector of labels.
#' @param label_type Label domain: `"age"`, `"cohort"`, or `"period"`.
#' @param interpret_single Rule for one-year labels: `"lower"` or `"upper"`.
#' @param interpret_multi Rule for multi-year labels: `"at_upper"`
#' or `"below_upper"`.
#' @param interpret_fail How to handle unparsable labels.
#' @returns An `agetime_intervals` object.
#'
#' @noRd
intervals <- function(labels,
                      label_type,
                      interpret_single,
                      interpret_multi,
                      interpret_fail,
                      nm_labels = "labels") {
  label_type <- match.arg(label_type, choices = c("age", "cohort", "period"))
  if (label_type == "age") {
    labels_normalizers <- make_labels_normalizers_age()
    label_parsers <- make_label_parsers_age()
  } else if (label_type == "cohort") {
    labels_normalizers <- make_labels_normalizers_cohort()
    label_parsers <- make_label_parsers_cohort(
      interpret_single = interpret_single,
      interpret_multi = interpret_multi
    )
  } else {
    labels_normalizers <- make_labels_normalizers_period()
    label_parsers <- make_label_parsers_period(
      interpret_single = interpret_single,
      interpret_multi = interpret_multi
    )
  }
  ans <- intervals_inner(
    labels = labels,
    labels_normalizers = labels_normalizers,
    label_parsers = label_parsers,
    label_type = label_type,
    interpret_multi = interpret_multi,
    interpret_fail = interpret_fail,
    nm_labels = nm_labels
  )
  ans
}

#' Intervals Inner
#'
#' @param labels Vector of labels.
#' @param labels_normalizers List of label normalizer functions.
#' @param label_parsers List of label parser functions.
#' @param label_type Label domain: `"age"`, `"cohort"`, or `"period"`.
#' @param interpret_multi Rule for multi-year labels: `"at_upper"`
#' or `"below_upper"`.
#' @param interpret_fail How to handle unparsable labels.
#' @returns An `agetime_intervals` object.
#'
#' @noRd
intervals_inner <- function(labels,
                            labels_normalizers,
                            label_parsers,
                            label_type,
                            interpret_multi,
                            interpret_fail,
                            nm_labels = "labels") {
  if (is.factor(labels)) {
    labels_unique <- levels(labels)
  } else {
    labels_unique <- unique(labels)
  }
  labels_unique_norm <- normalize_labels(
    labels = labels_unique,
    labels_normalizers = labels_normalizers
  )
  labels_unique_norm_unique <- unique(labels_unique_norm)
  i_x_to_xu <- match(labels, labels_unique)
  i_xun_to_xunu <- match(labels_unique_norm, labels_unique_norm_unique)
  i <- i_xun_to_xunu[i_x_to_xu]
  labels_orig <- labels_unique[match(labels_unique_norm_unique, labels_unique_norm)]
  m <- mapply(x_label,
    label = labels_unique_norm_unique,
    label_orig = labels_orig,
    MoreArgs = list(
      label_parsers = label_parsers,
      interpret_multi = interpret_multi,
      label_type = label_type
    ),
    SIMPLIFY = FALSE
  )
  fails <- lapply(m, attr, which = "fail", exact = TRUE)
  fails <- fails[!vapply(fails, is.null, TRUE)]
  signal_label_fails(fails = fails, interpret_fail = interpret_fail, nm_labels = nm_labels)
  m <- matrix(as.numeric(unlist(m, use.names = FALSE)),
    ncol = 2L,
    byrow = TRUE,
    dimnames = list(labels_unique_norm_unique, NULL)
  )
  inform_interval_brackets(
    labels_norm = labels_unique_norm_unique,
    labels_orig = labels_orig,
    label_type = label_type
  )
  ans <- list(
    labels_unique = labels_unique,
    labels_unique_norm_unique = labels_unique_norm_unique,
    m = m,
    i = i,
    i_x_to_xu = i_x_to_xu,
    i_xun_to_xunu = i_xun_to_xunu
  )
  class <- "agetime_intervals"
  class <- c(paste(class, label_type, sep = "_"), class)
  class(ans) <- class
  ans
}
