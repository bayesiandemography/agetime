# Future work

Work planned but not started. One entry per item: what is needed, and
why. At the first CRAN release, move open entries to GitHub issues and
delete this file.

## `df_coarsen_to`: totals and missing values

**Need:** decide whether `age_df_coarsen_to()`, `period_df_coarsen_to()`
and `cohort_df_coarsen_to()` should accept totals and missing values, as
`age_coarsen_to()` does, and if so, follow the same rules for `to` (see
`spec/set-levels.md`): `NA` read as `"Missing"`, at most one label for
totals and one for missing values.

**Why:** at present the vector and data-frame versions disagree.
`age_coarsen_to(c("0-4", "Missing"), c("0-4", "Missing"))` maps
`"Missing"` to itself, but `age_df_coarsen_to()` with the same labels
fails with "Label "Missing" ... does not describe an interval. Totals and
missing categories can't be coarsened." Users moving from one to the
other will be surprised. Noted 12 December 2026, while implementing step
1 of `spec/set-levels.md`.
