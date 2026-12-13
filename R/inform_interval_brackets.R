## Registry for the bracket message, so that it is given at most once
## per call of a user-facing function. Holds a weak reference to the
## registered calling frame, so that the frame (and any data in it)
## can be garbage-collected once the call ends.
bracket_registry <- new.env(parent = emptyenv())


#' Message About Brackets in Interval Notation
#'
#' Labels in interval notation are read as `[a, b)` whatever their
#' brackets. When a label has a round bracket on a finite lower limit,
#' or a square bracket on a finite upper limit, the reading could be
#' wrong: `cut()` applied to whole numbers gives `"(0,5]"` for
#' 1 to 5. Say so, naming the first such label, at most once per call
#' of a user-facing function.
#'
#' @param labels_norm Unique normalized labels.
#' @param labels_orig The same labels, as supplied by the user.
#' @param label_type Label domain: `"age"`, `"cohort"`, or `"period"`.
#' @returns `NULL`, invisibly.
#'
#' @noRd
inform_interval_brackets <- function(labels_norm, labels_orig, label_type) {
  for (i in seq_along(labels_norm)) {
    parts <- interval_label_parts(labels_norm[[i]])
    if (is.null(parts)) {
      next
    }
    l <- parts[["lower"]]
    u <- parts[["upper"]]
    is_shifted_lower <- parts[["open_lower"]] && is.finite(l)
    is_shifted_upper <- parts[["closed_upper"]] && is.finite(u)
    if (!(is_shifted_lower || is_shifted_upper)) {
      next
    }
    if (!is_first_bracket_message()) {
      return(invisible(NULL))
    }
    label <- labels_orig[[i]]
    lo <- if (parts[["open_lower"]]) l + 1 else l
    hi <- if (parts[["closed_upper"]]) u else u - 1
    covers <- if (is.infinite(lo)) {
      paste("up to", hi)
    } else if (is.infinite(hi)) {
      paste(lo, "and above")
    } else {
      paste(lo, "to", hi)
    }
    fn_standard <- paste0(label_type, "_standard")
    inform_msg(c(
      "Reading {.val {label}} as [{l}, {u}).",
      "*" = "For whole numbers, {.val {label}} covers {covers}.",
      i = "Use {.fn {fn_standard}} to convert the labels once, so the message is not repeated?"
    ))
    return(invisible(NULL))
  }
  invisible(NULL)
}


#' Is This the First Bracket Message in the Current Call?
#'
#' @returns `TRUE` if no bracket message has been given during the
#' current call of a user-facing function (or if no call is
#' registered), in which case the call is recorded; otherwise `FALSE`.
#'
#' @noRd
is_first_bracket_message <- function() {
  if (!isTRUE(msg_registry[["active"]])) {
    return(TRUE) # nocov
  }
  call <- msg_registry[["call"]]
  ref <- bracket_registry[["ref"]]
  if (!is.null(ref) && identical(rlang::wref_key(ref), call)) {
    return(FALSE)
  }
  bracket_registry[["ref"]] <- rlang::new_weakref(call)
  TRUE
}
