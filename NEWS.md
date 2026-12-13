# agetime 1.0.0

- Initial CRAN release.

- Errors from the assert functions, such as `age_df_assert_values()`,
  now describe what is wrong ("Age group labels in `x` are not valid
  for a life table.") instead of naming the check (`valid_life`), so
  that they make sense to users of functions that call them.
- `age_df_coarsen_to()`, `period_df_coarsen_to()`, and
  `cohort_df_coarsen_to()` now match labels within each group exactly as
  `age_coarsen_to()`, `period_coarsen_to()`, and `cohort_coarsen_to()`
  do, with the same error messages. Totals, missing values (including
  `NA` in the target column), and overlapping labels in `data` are now
  accepted, and target labels that receive no labels from `data` no
  longer need to be covered.
- All functions that read labels now accept interval notation, such
  as `"[0, 5)"`, `"[85, Inf)"`, or `"(-Inf, 2000)"`, including the
  output of `age_interval()`, `period_interval()`, and
  `cohort_interval()`. Brackets are ignored, so `"(0,5]"` is read as
  `[0, 5)`; when brackets differ from `[a, b)`, a message points out
  that labels for whole numbers, such as those from `cut()`, may mean
  something different.
- New functions `age_set_levels()`, `period_set_levels()`, and
  `cohort_set_levels()` make an existing set of labels the levels of a
  factor, without changing the age groups, periods, or cohorts, so
  that tables show categories with no observations.
- The `fill` functions (`age_fill()`, `age_fill_one()`, `age_fill_five()`,
  `age_fill_ten()`, `age_fill_life()`, and their period and cohort
  versions) have been removed. They took the range of levels from the
  data, so they could not add categories beyond the highest or lowest
  observed one. Use the `set_levels` functions with a `labels`
  function, as in `age_set_levels(age, age_labels_five(0, 85))`.
- `age_coarsen_to()`, `period_coarsen_to()`, and `cohort_coarsen_to()`
  read `NA` in `to` as a missing value, and give it the level
  `"Missing"` (previously the level was `NA`). `to` can no longer
  contain two labels for totals (such as `"Total"` and `"All ages"`)
  or two for missing values (such as `"Missing"` and `"Not stated"`).
- New functions `age_set_order_tree()`, `period_set_order_tree()`,
  and `cohort_set_order_tree()` order the levels of labels that form
  a reporting tree, such as census tables with
  detailed ages, broad ages, and age not stated. Levels are ordered
  as leaves (by lower limit), then broader groups (each after the
  groups inside it), then missing values, then totals. Leaves can lie
  at different depths. Overlapping labels that do not nest are errors.
- The diagnose and assert functions for ages, periods, and cohorts
  (for instance `age_diagnose_values()` and `age_assert_levels()`)
  have a new condition, `valid_tree`, which checks that labels form a
  reporting tree: labels nest, and the most detailed labels cover the
  full span with no gaps, so that every broader label is divided
  exactly into narrower ones.
- The assert functions (for instance `age_assert_values()` and
  `cohort_assert_levels()`) have new arguments `x_arg` and `call`,
  for use inside other functions. Error messages now name the labels
  being checked, as in "Age group labels in `age` fail check
  `no_gap`". By default, errors name the assert function; a calling
  function can supply `call = rlang::current_env()` so that errors,
  including errors from parsing labels, name that function instead.
  agetime now imports rlang (previously an indirect dependency).
- All functions that take labels (for instance `age_lower()`,
  `age_coarsen_to()`, `age_set_order()`, and `period_set_open_left()`)
  now have arguments `x_arg` and `call`, like the assert functions,
  so that they can be used inside other functions. `x_arg` names the
  labels in error and warning messages, and defaults to the
  expression supplied for `labels`. `call` gives the function to name
  in messages: by default the agetime function itself, but a calling
  function can supply `call = rlang::current_env()`. Functions with a
  second set of labels have a second name argument: `to_arg` for the
  `coarsen_to()` functions, and `y_arg` for the `mapping()`
  functions. The diagnose functions have `x_arg` only. Functions that
  create labels (for instance `age_labels()`) are unchanged.
- Messages about labels that cannot be interpreted now name the
  labels, as in "Can't interpret labels in `age`", followed by the
  details. Messages from the coarsen functions name the labels being
  coarsened, as in "Can't coarsen age groups in `age`".
- New functions `age_labels_tree()`, `period_labels_tree()`, and
  `cohort_labels_tree()` create labels for a reporting tree: detailed
  labels from `breaks`, broader labels given through `nodes` (nesting
  to any depth), and `"Missing"` for not stated (included by
  default). Labels are returned in the same order as
  `*_set_order_tree()`.
