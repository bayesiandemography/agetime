## Check See also sections against spec/help-conventions.md.
##
## Run from the package root, after devtools::document():
##   Rscript dev/seealso/check-seealso.R
##
## Reads the Rd files in man/ and prints any breaches.
## tests/testthat/test-seealso.R runs the same checks.
##
## Checks, for each age, period and cohort page:
## - missing:     the page has no See also section
## - stray:       content outside a labelled group
## - label:       a group label that is not allowed on the page
## - bold:        a group label in bold (labels are plain text)
## - order:       groups out of order, or repeated
## - empty:       a group with no entries
## - link_first:  an entry that does not start with a link
## - desc:        related-functions entry without ": description", or a
##                versions entry with one
## - concept:     a link to a concept page (these are linked from the
##                text instead)
## - domain:      a related-functions entry linking another domain
## - unresolved:  a link to a topic that does not exist
## - all_functions: an entry that does not link every function on its
##                target page, in the page's order, or that links
##                functions from more than one page
## - self:        a link to a function on the same page
## - duplicate:   the same page linked twice
## - versions:    versions group missing, or not linking exactly the
##                parallel pages in the other domains
## - consistent:  a page described differently by different pages
## - mirror:      period or cohort page whose related functions differ from
##                the age page's (pages with no parallel aside)
## - vignette:    a link to a vignette


## Settings ------------------------------------------------------------------

PATH_MAN <- "man"
DOMAINS <- c("age", "period", "cohort")
CONCEPTS <- c("reporting_trees", "life_table_ages")


## Reading Rd files ----------------------------------------------------------

rd_tag <- function(x) {
  tag <- attr(x, "Rd_tag")
  if (is.null(tag)) "" else tag
}

## All text in an Rd fragment, flattened.
rd_text <- function(x) {
  if (is.character(x))
    return(paste(x, collapse = ""))
  paste(vapply(x, rd_text, ""), collapse = "")
}

## All \link nodes in an Rd fragment.
rd_links <- function(x) {
  if (is.character(x))
    return(list())
  if (rd_tag(x) == "\\link")
    return(list(x))
  do.call(c, c(list(list()), lapply(x, rd_links)))
}

## Topic a \link points to: NA for links to other packages.
link_topic <- function(link) {
  opt <- attr(link, "Rd_option")
  if (is.null(opt))
    return(rd_text(link))
  opt <- rd_text(opt)
  if (startsWith(opt, "="))
    return(substring(opt, 2L))
  NA_character_
}

is_blank <- function(x) {
  is.character(x) && !nzchar(trimws(paste(x, collapse = "")))
}

## Split the contents of \itemize into items.
split_items <- function(itemize) {
  items <- list()
  current <- NULL
  for (el in itemize) {
    if (rd_tag(el) == "\\item") {
      if (!is.null(current))
        items <- c(items, list(current))
      current <- list()
    } else if (!is.null(current)) {
      current <- c(current, list(el))
    }
  }
  if (!is.null(current))
    items <- c(items, list(current))
  items
}

## One row per label, entry, or stray piece of content in a See also
## section. A label is text (plain or bold) directly followed by a list.
parse_seealso <- function(seealso) {
  rows <- list()
  label <- NA_character_
  add <- function(...) rows[[length(rows) + 1L]] <<- data.frame(...)
  els <- Filter(Negate(is_blank), seealso)
  for (i in seq_along(els)) {
    el <- els[[i]]
    tag <- rd_tag(el)
    next_tag <- if (i < length(els)) rd_tag(els[[i + 1L]]) else ""
    if (tag %in% c("TEXT", "\\strong") && next_tag == "\\itemize") {
      label <- trimws(rd_text(el))
      add(kind = if (tag == "TEXT") "label" else "label_bold", group = label,
          target = NA_character_, all_targets = "",
          link_first = NA, desc = NA_character_, n_links = 0L, text = label)
    } else if (tag == "\\itemize" && !is.na(label)) {
      for (item in split_items(el)) {
        item <- Filter(Negate(is_blank), item)
        links <- rd_links(item)
        has_link <- vapply(item, function(x) length(rd_links(x)) > 0L, TRUE)
        link_first <- length(item) > 0L && has_link[[1L]]
        ## description: everything after the last link
        last <- if (any(has_link)) max(which(has_link)) else 0L
        rest <- if (last < length(item)) item[seq.int(last + 1L, length(item))] else list()
        desc <- trimws(rd_text(rest))
        topics <- vapply(links, link_topic, "")
        add(kind = "entry", group = label,
            target = if (length(links)) topics[[1L]] else NA,
            all_targets = paste(topics, collapse = "|"),
            link_first = link_first,
            desc = desc,
            n_links = length(links),
            text = trimws(rd_text(item)))
      }
    } else if (!is_blank(el)) {
      add(kind = "stray", group = NA_character_, target = NA_character_,
          all_targets = "",
          link_first = NA,
          desc = NA_character_, n_links = 0L, text = trimws(rd_text(el)))
    }
  }
  if (length(rows))
    do.call(rbind, rows)
  else
    data.frame(kind = character(), group = character(), target = character(),
               all_targets = character(),
               link_first = logical(), desc = character(),
               n_links = integer(), text = character())
}

read_pages <- function(path = PATH_MAN) {
  files <- list.files(path, pattern = "\\.Rd$", full.names = TRUE)
  lapply(files, function(file) {
    rd <- tools::parse_Rd(file)
    tags <- vapply(rd, rd_tag, "")
    name <- trimws(rd_text(rd[[which(tags == "\\name")]]))
    aliases <- vapply(rd[tags == "\\alias"], function(x) trimws(rd_text(x)), "")
    i_see <- which(tags == "\\seealso")
    domain <- sub("_.*", "", name)
    list(file = basename(file),
         name = name,
         aliases = aliases,
         domain = if (domain %in% DOMAINS) domain else NA_character_,
         has_seealso = length(i_see) > 0L,
         seealso = if (length(i_see)) parse_seealso(rd[[i_see]]) else parse_seealso(list()),
         raw = if (length(i_see)) rd_text(rd[[i_see]]) else "")
  })
}


## Conventions ---------------------------------------------------------------

versions_label <- function(domain) {
  others <- setdiff(DOMAINS, domain)
  others <- paste0(toupper(substring(others, 1L, 1L)), substring(others, 2L))
  sprintf("%s and %s versions", others[[1L]], tolower(others[[2L]]))
}

related_label <- function(domain) {
  sprintf("Related %s functions", domain)
}

group_order <- function(domain) {
  c(related_label(domain), versions_label(domain))
}

swap_domain <- function(x, to) {
  sub(paste0("^(", paste(DOMAINS, collapse = "|"), ")_"), paste0(to, "_"), x)
}

## Name of the page in domain 'to' parallel to 'page', or NA.
parallel_page <- function(page, to, alias_to_name) {
  swapped <- swap_domain(page$aliases, to)
  found <- unique(stats::na.omit(alias_to_name[swapped]))
  if (length(found)) found[[1L]] else NA_character_
}


## Checks --------------------------------------------------------------------

check_seealso <- function(pages = read_pages()) {
  names <- vapply(pages, `[[`, "", "name")
  alias_to_name <- unlist(lapply(pages, function(p)
    stats::setNames(rep(p$name, length(p$aliases)), p$aliases)))
  by_name <- stats::setNames(pages, names)
  fails <- list()
  descs <- list()
  fail <- function(page, check, detail)
    fails[[length(fails) + 1L]] <<- data.frame(
      page = page$name, check = check,
      detail = gsub("\\s+", " ", detail))

  for (page in pages) {
    if (is.na(page$domain))
      next
    if (!page$has_seealso) {
      fail(page, "missing", "no See also section")
      next
    }
    s <- page$seealso
    allowed <- group_order(page$domain)
    if (grepl("vignette", page$raw, fixed = TRUE))
      fail(page, "vignette", "See also mentions a vignette")

    ## structure
    for (txt in s$text[s$kind == "stray"])
      fail(page, "stray", txt)
    for (lab in s$group[s$kind == "label_bold"])
      fail(page, "bold", lab)
    s$kind[s$kind == "label_bold"] <- "label"
    labels <- unique(s$group[s$kind == "label"])
    for (lab in setdiff(labels, allowed))
      fail(page, "label", lab)
    labels_seen <- s$group[s$kind == "label"]
    pos <- match(labels_seen, allowed)
    if (anyDuplicated(labels_seen) || is.unsorted(pos, na.rm = TRUE))
      fail(page, "order", paste(labels_seen, collapse = " "))
    entries <- s[s$kind == "entry", ]
    for (lab in setdiff(labels, entries$group))
      fail(page, "empty", lab)

    ## entries
    targets <- character()
    for (i in seq_len(nrow(entries))) {
      e <- entries[i, ]
      if (!isTRUE(e$link_first)) {
        fail(page, "link_first", e$text)
        next
      }
      is_versions <- e$group == versions_label(page$domain)
      if (is_versions && nzchar(e$desc))
        fail(page, "desc", paste("versions entry has description:", e$text))
      if (!is_versions && !grepl("^:\\s*\\S", e$desc))
        fail(page, "desc", paste("no ': description':", e$text))
      if (is.na(e$target))
        next
      topics <- strsplit(e$all_targets, "|", fixed = TRUE)[[1L]]
      topic_names <- unname(alias_to_name[topics])
      if (anyNA(topic_names)) {
        fail(page, "unresolved", paste(topics[is.na(topic_names)], collapse = ", "))
        next
      }
      target_name <- topic_names[[1L]]
      if (any(topic_names %in% CONCEPTS)) {
        fail(page, "concept", paste(topics[topic_names %in% CONCEPTS], collapse = ", "))
        next
      }
      if (any(topic_names == page$name)) {
        fail(page, "self", paste(topics[topic_names == page$name], collapse = ", "))
        next
      }
      if (length(unique(topic_names)) > 1L)
        fail(page, "all_functions",
             paste("entry links more than one page:", e$text))
      else if (!identical(topics, by_name[[target_name]]$aliases))
        fail(page, "all_functions",
             sprintf("%s (want %s)", paste(topics, collapse = ", "),
                     paste(by_name[[target_name]]$aliases, collapse = ", ")))
      target_domain <- by_name[[target_name]]$domain
      if (e$group == related_label(page$domain) && !identical(target_domain, page$domain))
        fail(page, "domain", e$target)
      targets <- c(targets, target_name)
      if (e$group == related_label(page$domain))
        descs[[length(descs) + 1L]] <- data.frame(
          page = page$name, target = target_name,
          desc = sub("^:\\s*", "", gsub("\\s+", " ", e$desc)))
    }
    for (dup in unique(targets[duplicated(targets)]))
      fail(page, "duplicate", dup)

    ## versions
    others <- setdiff(DOMAINS, page$domain)
    expected <- stats::na.omit(vapply(others, function(d)
      parallel_page(page, d, alias_to_name), ""))
    is_v <- entries$group == versions_label(page$domain)
    got <- unname(alias_to_name[entries$target[is_v]])
    if (!setequal(got, expected))
      fail(page, "versions",
           sprintf("expected [%s], got [%s]",
                   paste(expected, collapse = ", "),
                   paste(got, collapse = ", ")))
  }

  ## each target page is described the same way everywhere
  if (length(descs)) {
    descs <- do.call(rbind, descs)
    for (tgt in unique(descs$target)) {
      d <- descs[descs$target == tgt, ]
      if (length(unique(d$desc)) > 1L) {
        first <- by_name[[d$page[[1L]]]]
        fail(first, "consistent",
             sprintf("%s described differently: %s", tgt,
                     paste(sprintf("'%s' (%s)", d$desc, d$page), collapse = "; ")))
      }
    }
  }

  ## mirroring of period and cohort pages to age pages
  for (page in pages) {
    if (is.na(page$domain) || page$domain == "age" || !page$has_seealso)
      next
    age_name <- parallel_page(page, "age", alias_to_name)
    if (is.na(age_name) || !by_name[[age_name]]$has_seealso)
      next
    key <- function(p) {
      e <- p$seealso
      e <- e[e$kind == "entry" & e$group == related_label(p$domain) &
               !is.na(e$target), ]
      tgt <- unname(alias_to_name[e$target])
      tgt <- tgt[!is.na(tgt) & !(tgt %in% CONCEPTS)]
      ## keep targets that have a parallel in both domains
      has_parallel <- vapply(tgt, function(t) {
        tp <- by_name[[t]]
        !is.na(parallel_page(tp, page$domain, alias_to_name)) &&
          !is.na(parallel_page(tp, "age", alias_to_name))
      }, TRUE)
      tgt <- tgt[has_parallel]
      ## compare pages, via their age parallels (e.g. period_is_open_left
      ## pairs with age_is_open_right)
      vapply(tgt, function(t)
        parallel_page(by_name[[t]], "age", alias_to_name), "", USE.NAMES = FALSE)
    }
    k_page <- key(page)
    k_age <- key(by_name[[age_name]])
    if (!identical(k_page, k_age))
      fail(page, "mirror",
           sprintf("differs from %s: only here [%s]; only on age page [%s]",
                   age_name,
                   paste(setdiff(k_page, k_age), collapse = ", "),
                   paste(setdiff(k_age, k_page), collapse = ", ")))
  }

  if (length(fails))
    do.call(rbind, fails)
  else
    data.frame(page = character(), check = character(), detail = character())
}


## Run -----------------------------------------------------------------------

if (sys.nframe() == 0L) {
  fails <- check_seealso()
  if (nrow(fails)) {
    fails <- fails[order(fails$page, fails$check), ]
    cat(sprintf("[%s] %s: %s", fails$check, fails$page, fails$detail),
        sep = "\n")
    cat(sprintf("\n%d breaches on %d pages\n", nrow(fails),
                length(unique(fails$page))))
  } else {
    cat("See also sections follow the conventions.\n")
  }
}
