# Help conventions for agetime

Package-specific conventions for help pages. General principles are in
the global CLAUDE.md ("See also sections").

## See also sections

### Groups

Up to two groups, always in this order, each introduced by a label in
plain text, on its own line, with no colon:

1. "Related age functions" on age pages; "Related period functions" on
   period pages; "Related cohort functions" on cohort pages.
2. "Period and cohort versions" on age pages; "Age and cohort versions"
   on period pages; "Age and period versions" on cohort pages.

Naming the domain in the first label separates it clearly from the
versions group.

Labels are plain text because bold labels dominate the rendered page;
position and indentation are enough. Every group has its label, even
when it has a single entry. Groups with no entries are left out.

See also does not link concept pages (`reporting_trees`,
`life_table_ages`). They are linked from the text where the idea comes
up (e.g. the `valid_tree` argument, the `*_life()` descriptions). With
only two narrow concept pages, a See also group would mostly repeat
those links.

There is no group for "what to do next". Users do not work through the
package in a fixed order (e.g. someone may use `age_lower()` only to
sort labels), so See also does not try to anticipate the next task.

### Entries

Related-function entries are bullets: a link, a colon, then the
target's standard description (see "Standard descriptions" below).

Version entries are bare links, one bullet per page:

```r
#' Period and cohort versions
#' - [period_diagnose_levels()], [period_assert_levels()]
#' - [cohort_diagnose_levels()], [cohort_assert_levels()]
```

An entry stands for a page, not a function. When the target page
documents several functions, the entry links them all, in the order the
page lists them, with one description covering them all:

```r
#' - [age_df_diagnose_values()], [age_df_assert_values()]: Check age
#'   labels in a data frame column, rather than the levels of a factor.
```

Never link functions on the current page.

### Related functions

Related functions are functions a reader might have wanted instead of,
or might confuse with, the current one. They are not functions for the
next step of a task. Always include the pages that differ from the current page in one part
of the name:

| Axis | Example |
|---|---|
| levels / values | `age_diagnose_levels()` / `age_df_diagnose_values()` |
| vector / data frame | `age_coarsen_to()` / `age_df_coarsen_to()` |
| general / variant | `age_coarsen()` / `age_coarsen_five()`; `age_labels()` / `age_labels_tree()`; `age_set_order()` / `age_set_order_tree()` |
| is / set | `age_is_open_right()` / `age_set_open_right()` |

Add near neighbours in purpose whose names differ more, where a reader
could plausibly have wanted them instead (e.g. `age_coarsen_to()` /
`age_mapping()`; `age_diagnose_levels()` / `age_is_total()`).

### Standard descriptions

Each page is described the same way wherever it is linked, so readers
learn to recognise it. Descriptions say what the target does, in words
that bring out how it differs from its neighbours. They have no "rather
than" clauses, which make readers work out the comparison.

| Page | Description |
|---|---|
| `age_coarsen()` | Coarsen to age groups defined by break points. |
| `age_coarsen_five()` | Coarsen to standard age groups. |
| `age_coarsen_to()` | Coarsen to an existing set of labels. |
| `age_df_coarsen_to()` | Coarsen an age column in a data frame, using target labels that can differ between groups. |
| `age_diagnose_levels()` | Check the levels of a factor, including unused levels. |
| `age_df_diagnose_values()` | Check age labels in a data frame column, optionally within groups. |
| `age_extend()` | Add age groups to the end of a set. |
| `age_fill()` | Add missing age groups inside a set. |
| `age_is_missing()` | Find labels for missing values. |
| `age_is_open_right()` | Find age groups with no upper limit. |
| `age_is_subtotal()` | Find labels for subtotals. |
| `age_is_total()` | Find labels for totals. |
| `age_labels()` | Create age group labels. |
| `age_labels_tree()` | Create labels for a reporting tree. |
| `age_lower()` | Extract limits, midpoints, widths, and intervals. |
| `age_mapping()` | Show how two sets of labels relate. |
| `age_set_open_right()` | Create an open age group, merging age groups where needed. |
| `age_set_levels()` | Use an existing set of labels as levels, without changing age groups. |
| `age_set_order()` | Order age groups by lower limit. |
| `age_set_order_tree()` | Order labels as a reporting tree. |
| `age_standard()` | Convert labels to the standard format. |

Period and cohort pages use the same descriptions, with "age group"
replaced by "period" or "cohort", except:

| Page | Period and cohort description |
|---|---|
| `*_coarsen_five()` | Coarsen to five- or ten-year periods (cohorts). |
| `*_is_open_left()` | Find periods (cohorts) that are open on the left or right. |

A page added to the package needs a row here before it is linked.

### Functions that do not exist

Some functions suggested by the naming pattern are intentionally
missing:

- `age_coarsen_one()`: coarsening cannot split age groups.
- `period_*_life()`, `cohort_*_life()`: life tables apply to ages only.
- `age_is_open_left()`, `age_set_open_left()`: age groups cannot be open
  on the left.

See also sections do not mention them. The table of functions on
`?agetime` shows them as blank cells, which is the one place the gaps
are visible. Do not write these names in help pages.

### Not included

- Vignettes and cookbook recipes are not linked from See also.

### Checking

`dev/seealso/check-seealso.R` checks See also sections against these
conventions (run after `devtools::document()`):
group labels and order, version entries present and correct, no links
to functions documented on the same page, each page described the same
way everywhere it is linked, and period and cohort pages mirroring age
pages. It does not check descriptions against the table above.
