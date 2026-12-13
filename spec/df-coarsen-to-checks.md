# Specification: share checks between `coarsen_to` and `df_coarsen_to`

Status: approved and implemented.
Date: 13 December 2026.

## Purpose

`age_df_coarsen_to()`, `period_df_coarsen_to()` and
`cohort_df_coarsen_to()` check each group with their own code
(`df_coarsen_classification()` in `R/inner_df_coarsen_to.R`), not with
the code that `age_coarsen_to()` and `age_set_levels()` share
(`match_labels_to()` in `R/inner_coarsen.R`). As a result:

- The same problem gets different messages. For `"5-14"` against
  `c("0-9", "10-19")`:
  - `age_coarsen_to()`: `Age group "5-14" would be split by the labels
    in ...` / `"5-14" overlaps "0-9" and "10-19".`
  - `age_df_coarsen_to()`: `Source "5-14" does not fit inside a single
    interval in ...` / `"5-14" crosses a boundary or lies outside the
    target classification.`
- The data-frame messages use "source" and "target", which users meet
  only in the help's section on source-to-target mappings, and hedge
  ("crosses a boundary *or* lies outside", "overlap *or* describe the
  same interval").
- The data-frame versions reject totals and missing values, which the
  vector versions accept (entry in `spec/future-work.md`).

## Design

### Shared checks

`df_coarsen_classification()` calls `match_labels_to()` for each
classification, with `source = "to"`, so that each group gets the same
interpretation, checks, mapping and messages as `age_coarsen_to()`:

- labels that can't be interpreted;
- overlaps in the target labels, and two labels for totals or for
  missing values in the target;
- source labels that would be split by the target labels, or that the
  target labels do not cover;
- source totals and missing values with no matching target category.

Totals and missing values are therefore accepted, following the rules in
`spec/set-levels.md`: `NA` in the target column is read as `"Missing"`,
and the target can have at most one label for totals and one for missing
values. This settles the `spec/future-work.md` entry, which is deleted.

### Check only for data frames

The division of labour: checks on one column belong to the diagnose and
assert functions; checks on how the source and target classifications
fit together belong to `df_coarsen_to`.

**Overlapping source labels are allowed**, as in `age_coarsen_to()`.
`df_coarsen_classification()` no longer rejects distinct source labels
that overlap within a group (such as `"0-4"` and `"0-9"`, both mapped to
`"0-9"`). Overlap is a property of one column, and
`age_df_diagnose_values(no_overlap = TRUE, by = ...)` already checks it
within groups. Users may also have reasons for overlaps that we can't
anticipate.

**Coverage stays**, since it is a relation between the two columns that
no diagnose function can see. Every interval in the target that receives
at least one source label must be fully covered by the union of the
source labels assigned to it. Target intervals that receive no source
labels are ignored, as in `age_coarsen_to()`, so that data with
zero-count rows left out can still be coarsened. (This is a change: the
old code required every target interval in a group to be covered.)
Totals and missing values are skipped.
`age_coarsen_to()` has no equivalent check: this is the one remaining
difference between the vector and data-frame versions. Without it,
aggregating would silently give a count for `"10-19"` that covers only
ages 10-14; separate `no_gap` checks on each dataset can't detect this.

The check runs after `match_labels_to()`, with the shared vocabulary:

```
Age group "10-19" in `p$age` is not fully covered by `d$age`.
x "15-19" is missing from `d$age`.
* Are rows missing from `d`?
```

(With `label_name(label_type)` for "age group", "period" or "cohort",
and the existing logic in `check_df_coarsen_coverage()` for the label
describing the gap.) Since source labels can now overlap, the check
must work on the union of the source intervals (e.g. via a running
maximum of upper limits), not on neighbouring pairs after sorting: at
present, `"0-9"` sorted before `"0-4"` would report a false gap.

### Argument names in messages

`match_labels_to()` and the checks it calls name arguments through
`arg_nm("labels")` and `arg_nm("to")`. In the data-frame versions, the
registered arguments are `data` and `to`, so messages would say
`` `labels` `` and `` `p` `` where they should say `` `d$age` `` and
`` `p$age` ``.

`match_labels_to()` gains arguments `labels_arg` and `to_arg`, with
defaults `arg_nm("labels")` and `arg_nm("to")`, and passes them to
`intervals()` (`nm_labels`), `check_coarsen_to_no_overlap()` and
`check_m_contains()`, which use them in place of their own `arg_nm()`
calls. `df_coarsen_classification()` passes `source_arg` and
`target_arg`. The vector functions' messages do not change.

`R/import-standalone-messages.R` is not edited.

### Group context

Unchanged: the group's error is the parent of a "Can't coarsen `d$age`
to `p$age`." error with an "In group" bullet, as in
`age_df_diagnose_values()`. Whether to flatten this structure in both
functions is a separate question.

The hint "Use `by` to coarsen each group with its own classification?"
(given when `by` is `NULL`) is kept only for errors about how the two
classifications fit together (split, not covered, coverage), not for
labels that can't be interpreted or overlaps within the target, where
`by` would not help.

### Unchanged behaviour

- Output: the original data frame, with the label column recoded to a
  factor; target factor order kept; unused target levels and
  target-only groups dropped; ordered factors stay ordered.
- Groups with no target classification give the existing error.
- Reuse of mappings across groups with identical classifications, and
  `interpret_multi` resolution per group for periods and cohorts.

## Implementation

1. `match_labels_to()`: add `labels_arg` and `to_arg`; thread them
   through `intervals()`, `check_coarsen_to_no_overlap()` and
   `check_m_contains()`.
2. `df_coarsen_classification()`: replace parsing, the label checks and
   the containment check with a call to `match_labels_to()`; build
   `values` and `levels` from its result.
3. Delete `check_df_coarsen_overlap()`. Rewrite
   `check_df_coarsen_coverage()` with the message above, working on the
   union of source intervals and skipping totals and missing values.
4. Restrict the `by` hint in `inner_df_coarsen_to()` to
   classification-fit errors (e.g. by condition class).
5. Help: the details section of `?age_df_coarsen_to` (inherited by
   period and cohort) says labels are matched as in `*_coarsen_to()`,
   describes the coverage check, and says levels are the target labels
   for the groups in `data`.
6. Tests: for each label type, the same split, not-covered and
   special-value cases give the same inner message from
   `*_coarsen_to()` and `*_df_coarsen_to()`; totals and missing values
   in source and target; `NA` in the target column; overlapping source
   labels accepted, including in an order that would fool a
   neighbouring-pairs coverage check; coverage message; `by` hint
   present and absent.
7. Message inventory, NEWS (totals, missing values, and overlapping
   labels now accepted), and
   delete the `spec/future-work.md` entry.
