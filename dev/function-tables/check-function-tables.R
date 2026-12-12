## Check that the two tables of functions agree with each other and
## with NAMESPACE.
##
## Run from the package root:
##   Rscript dev/function-tables/check-function-tables.R
##
## The tables are in the Functions section of the package help
## (R/agetime-package.R) and the section "Complete list of functions in
## agetime" of the Get started vignette (vignettes/agetime.Rmd). Each is a
## series of groups: a bold heading, then a table with one row per
## function and one column each for age, period and cohort (blank where
## a function does not exist).
## tests/testthat/test-function-tables.R runs the same checks.
##
## Checks:
## - headings: the two tables have different group headings, or
##             headings in a different order
## - rows:     a group has different rows in the two tables
## - missing:  an exported function appears in neither table
## - unknown:  a table lists a function that is not exported


## Read ----------------------------------------------------------------------

## Turn lines holding bold headings and table rows into a data frame
## with columns 'group', 'age', 'period', 'cohort'. Function names lose
## their markup ([f()] or `f()`) and parentheses; headings lose \pkg{}
## and backticks. Header and separator rows are skipped.
parse_tables <- function(lines) {
  lines <- trimws(lines)
  group <- NA_character_
  rows <- list()
  for (line in lines) {
    if (grepl("^\\*\\*.*\\*\\*$", line)) {
      group <- gsub("^\\*\\*|\\*\\*$", "", line)
      group <- gsub("\\\\pkg\\{([^}]*)\\}", "\\1", group)
      group <- gsub("`", "", group)
      next
    }
    if (!startsWith(line, "|"))
      next
    cells <- strsplit(gsub("^\\||\\|$", "", line), "|", fixed = TRUE)[[1L]]
    cells <- trimws(cells)
    if (all(grepl("^-*$", cells)) || identical(cells, c("Age", "Period", "Cohort")))
      next
    if (all(cells == ""))
      next
    if (length(cells) != 3L)
      stop(sprintf("row does not have three cells: %s", line))
    cells <- gsub("^\\[|\\]$|^`|`$", "", cells)
    cells <- sub("\\(\\)$", "", cells)
    rows[[length(rows) + 1L]] <- data.frame(group = group,
                                            age = cells[[1L]],
                                            period = cells[[2L]],
                                            cohort = cells[[3L]])
  }
  do.call(rbind, rows)
}

## Tables in the Functions section of the package help.
read_help_tables <- function(path = "R/agetime-package.R") {
  lines <- readLines(path)
  lines <- sub("^#' ?", "", lines[startsWith(lines, "#'")])
  start <- match("@section Functions:", lines)
  if (is.na(start))
    stop(sprintf("no '@section Functions:' in %s", path))
  lines <- lines[-seq_len(start)]
  end <- match(TRUE, startsWith(lines, "@"))
  if (!is.na(end))
    lines <- lines[seq_len(end - 1L)]
  parse_tables(lines)
}

## Tables in the section "Complete list of functions in agetime" of
## the vignette.
read_vignette_tables <- function(path = "vignettes/agetime.Rmd") {
  lines <- readLines(path)
  heading <- "## Complete list of functions in agetime"
  start <- match(heading, lines)
  if (is.na(start))
    stop(sprintf("no '%s' section in %s", heading, path))
  lines <- lines[-seq_len(start)]
  end <- match(TRUE, startsWith(lines, "## "))
  if (!is.na(end))
    lines <- lines[seq_len(end - 1L)]
  parse_tables(lines)
}

## Exported functions.
read_exports <- function(path = "NAMESPACE") {
  lines <- readLines(path)
  lines <- lines[startsWith(lines, "export(")]
  gsub("^export\\(|\\)$", "", lines)
}


## Check ---------------------------------------------------------------------

check_function_tables <- function(help = read_help_tables(),
                                  vignette = read_vignette_tables(),
                                  exports = read_exports()) {
  fails <- list()
  fail <- function(check, detail)
    fails[[length(fails) + 1L]] <<- data.frame(check = check, detail = detail)
  show_rows <- function(df)
    do.call(paste, c(df[c("age", "period", "cohort")], sep = "/"))

  groups_help <- unique(help[["group"]])
  groups_vignette <- unique(vignette[["group"]])
  if (!identical(groups_help, groups_vignette)) {
    fail("headings",
         sprintf("only in help: [%s]; only in vignette: [%s]; or order differs",
                 paste(setdiff(groups_help, groups_vignette), collapse = "; "),
                 paste(setdiff(groups_vignette, groups_help), collapse = "; ")))
  }
  for (group in intersect(groups_help, groups_vignette)) {
    rows_help <- help[help[["group"]] == group, , drop = FALSE]
    rows_vignette <- vignette[vignette[["group"]] == group, , drop = FALSE]
    rownames(rows_help) <- NULL
    rownames(rows_vignette) <- NULL
    if (!identical(rows_help, rows_vignette)) {
      key_help <- show_rows(rows_help)
      key_vignette <- show_rows(rows_vignette)
      only_help <- setdiff(key_help, key_vignette)
      only_vignette <- setdiff(key_vignette, key_help)
      if (length(only_help) || length(only_vignette))
        fail("rows",
             sprintf("'%s': only in help [%s]; only in vignette [%s]",
                     group, paste(only_help, collapse = ", "),
                     paste(only_vignette, collapse = ", ")))
      else
        fail("rows", sprintf("'%s': rows in a different order", group))
    }
  }

  listed <- unlist(rbind(help, vignette)[c("age", "period", "cohort")],
                   use.names = FALSE)
  listed <- unique(listed[listed != ""])
  for (fun in setdiff(exports, listed))
    fail("missing", sprintf("%s is exported but not in the tables", fun))
  for (fun in setdiff(listed, exports))
    fail("unknown", sprintf("%s is in the tables but not exported", fun))

  if (length(fails))
    do.call(rbind, fails)
  else
    data.frame(check = character(), detail = character())
}


## Run -----------------------------------------------------------------------

if (sys.nframe() == 0L) {
  fails <- check_function_tables()
  if (nrow(fails)) {
    cat(sprintf("[%s] %s", fails$check, fails$detail), sep = "\n")
    cat(sprintf("\n%d problems\n", nrow(fails)))
    quit(status = 1L)
  } else {
    cat("Function tables agree with each other and with NAMESPACE.\n")
  }
}
