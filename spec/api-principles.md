# API principles for agetime

Notes for developers. This file describes the conventions that the
`agetime` interface follows, so that new functions and changes stay
consistent with existing ones. It is not part of the installed package.
User-facing explanations belong in help pages and vignettes.

## Domains and operations

Function names combine a domain prefix (`age`, `period`, `cohort`) with an
operation (`lower`, `standard`, `coarsen`, ...). The three domains share
operation names wherever possible.

Some operations exist only in some domains:

- Open-left intervals (`is_open_left`, `set_open_left`, `open_left`) exist
  for periods and cohorts only.
- Life-table helpers (`labels_life`, `coarsen_life`, `fill_life`,
  `valid_life`) exist for ages only.

## Return types

| Operation | Return type |
|---|---|
| `lower`, `upper`, `width`, `mid` | Numeric, same length as `labels` |
| `is_*` | Logical, same length as `labels` |
| `standard`, `extend` | Same type as `labels` (character or factor) |
| `labels` | Character |
| `coarsen`, `coarsen_to`, `fill`, `set_open_*`, `set_order` | Factor |
| `diagnose_levels` | List with `ok` and a `details` tibble |
| `df_diagnose_values` | Ungrouped tibble with group keys and condition results |
| `assert_levels` | `labels`, invisibly, or an error |
| `df_assert_values` | Original `data`, invisibly, or an error |
| `df_coarsen_to` | Original data-frame structure with one column recoded |
| `mapping` | Tibble or matrix |

- Functions that set or recode levels always return factors, so that
  levels, including unused ones, are kept in order.
- Element-wise results (`lower`, `is_*`, and so on) keep the names of
  `labels`, if any, as base R functions such as `nchar()` do. They do not
  add names.

## Labels and levels

`diagnose_levels` and `assert_levels` accept factors and check their declared
levels, including unused levels. `df_diagnose_values` and `df_assert_values`
accept data frames and check observations within groups, ignoring unused
label levels. Repeated observations remain significant for `no_overlap`.

For data-frame validation, omitted `by` uses existing groups (or checks the
whole dataset if ungrouped). Explicit `by` overrides them; explicit `NULL`
checks the whole dataset. Column arguments use tidyselect semantics, without
renaming: the label selector must choose exactly one column and `by` may
choose several or none. Capture selectors with `rlang::enquo()` and evaluate
them once per call. Use `all_of()` for programmatic character vectors.
Assertions preserve input grouping even when checks use different groups.
Diagnostics include passes and failures and return an ungrouped report.
Reuse results for identical ordered observations within a call; preserve
multiplicities, spellings, missing values, and message context. Never cache
across calls.

Data-frame coarsening still requires explicit `by`, since it matches two
frames using potentially different column names. Its character selectors
and source-to-target mappings do not use tidyselect.

## Arguments

- Vector functions take `labels`; data-frame functions take `data` and a
  domain-named column selector (`age`, `period`, or `cohort`).
- `interpret_*` arguments describe how input labels are parsed.
  `format_*` arguments describe how new labels are written. Age labels
  follow a fixed convention, so age functions have neither.
- `interpret_fail` (`"error"`, `"warn"`, `"silent"`) controls unparsable
  labels in every function that reads labels.
- Boundary arguments are named after the boundary: `breaks`,
  `lower_first`, `lower_last`, and `at` (where intervals become open).
- `open_left` and `open_right` default to explicit values in `labels`
  functions, and to `NULL` in `coarsen` functions, where `NULL` keeps the
  open ends that `labels` already has.
- `interpret_multi` defaults to `NULL`, which behaves like `"at_upper"`
  but gives a message for multi-year labels with widths of 4, 9, 14, ...
  years. Exported functions resolve it with `resolve_interpret_multi()`,
  passing every set of labels the call reads, so the message appears
  at most once per call. Internal functions always receive
  `"at_upper"` or `"below_upper"`.

## Parsing labels

Parsing has two stages: a chain of normalizers rewrites the text, and a
small set of parsers converts the result to intervals. Each domain turns
normalizers on or off with flags in `make_labels_normalizers_*()`. New
formats should normally be supported by adding a normalizer or widening a
pattern, not by changing the parsers.

Rules that new formats must follow:

- Words for open intervals refer to the one-year label next to them;
  symbols refer to boundaries. So `"before 2000"` ends at the lower limit
  of `"2000"`, `"2000 or earlier"` and `"up to 2000"` end at its upper
  limit, and `"2000 or more"` starts at its lower limit, while `"<2000"`
  and `"2000+"` are always the boundary 2000. For periods and cohorts, the
  limits of `"2000"` depend on `interpret_single`.
- For ages, `"Under N"`, `"less than N"`, and `"<N"` are the closed
  interval `[0, N)`, since ages cannot be negative.
- `"older"` and `"younger"` are recognized for ages only. For cohorts, an
  older cohort is an earlier one.
- Different labels for the same interval, such as `"0"` and `"infant"`, are
  synonyms. They are merged when parsing, and count as overlapping in
  `no_overlap`.
- Labels with decimals are not recognized.

## Open intervals

- The width of an open interval is `Inf`.
- The midpoint of an open interval uses half the width of the nearest
  closed interval. If there are no closed intervals, `mid` functions throw
  an error.

## Errors, warnings and messages

Conventions for wording and bullet types, and the inventory script that
checks them: spec/messages.md.

- Errors report the function the user called. Internal helpers pass
  `call = user_frame()`.
- All signals go through `abort_msg()`, `warn_msg()` and `inform_msg()`
  (R/import-standalone-messages.R, from bdtools), not `cli::cli_abort()` etc. directly.
- Messages name the problem and suggest a fix, using cli bullets. For
  instance, coarsening errors say whether a label would be split or is not
  fully covered, and assertion errors list each failed condition.
- **Hints only for direct calls.** A hint is advice about agetime's own
  interface: it names an agetime function or an agetime argument by its
  literal name, or gives code using them. Hints are `i` bullets, and only
  hints are `i` bullets. A function is called directly when `call` is left
  at its default; `local_caller()` records this, and the wrappers drop `i`
  bullets when the call is not direct, since the end user of a calling
  package may have no such function or argument. A message without its
  hints must still make sense. Facts, context, group lines and advice
  about the data use other bullet types and are kept. Arguments named
  through `x_arg`, `to_arg`, `data_arg` or `arg_nm()` are the caller's
  names, so bullets that use them are not hints. Background:
  spec/developer-functions.md.
- **Callers pass `by` explicitly.** Functions called from other packages
  should always receive `by`, even when it is `NULL`: an omitted `by`
  picks up the grouping of a grouped data frame, which the calling
  package did not choose.
- Parse messages quote labels as the user supplied them, not their
  normalized forms. `intervals_inner()` passes the original label to
  `x_label()` as `label_orig`.

## Implementation conventions

- Use vctrs functions, such as `vctrs::vec_rbind()`, rather than base
  equivalents, so that code works with rvecs.
- Pass information between functions as arguments, not as attributes.
- Imports are kept to cli, rlang, tibble, tidyselect, and vctrs. Use dplyr from
  Suggests only when handling its grouped or rowwise data frames.
- Examples, vignettes, and tests use packages in Suggests unconditionally.
