# Specification: replace `fill` with `set_levels`

Status: approved. Implemented: `NA` and two-label rules for `to`, `set_levels` functions. Not yet done: removing `fill`, cookbook recipes.
Date: 12 December 2026.

## Purpose

The main reason to add levels to a factor is to make a table show every
category, including ones with no observations. The `fill` functions do
this badly:

- They take the range from the data. If the highest or lowest category
  has no observations, `fill` cannot add it, and the table looks
  complete when it is not.
- When building a table, users nearly always know the range they want
  (e.g. 0 to 85+), so inferring it saves little.
- Neither John nor Claude could think of a real use of `fill`.

The `set_levels` functions replace them. The user supplies the full set
of labels, usually built with a `labels` function, and `set_levels`
makes that set the levels of `labels`:

```r
observed |>
  mutate(age = age_set_levels(age, age_labels_five(0, 85))) |>
  complete(age, fill = list(n = 0))
```

## Division of labour

Functions that act on factors split by whether they change values or
only levels (the same split as `_levels`/`_values` in validation):

| Changes values | Changes levels only |
|---|---|
| `coarsen`, `coarsen_five`, `coarsen_ten`, `coarsen_life`, `coarsen_to`, `set_open_*`, `standard` | `set_order`, `set_levels` |

`set_levels` and `coarsen_to` both take a target set `to`, and both give
a factor whose levels are `to`. They differ in what they do with a label
that lies inside a group in `to` without being one:

- `age_coarsen_to(c("0", "1-4"), age_labels_five(0, 20))` merges both
  into `"0-4"`.
- `age_set_levels(c("0", "1-4"), age_labels_five(0, 20))` is an error.

The strictness matters for aggregated data. There, silent merging gives
two `"0-4"` rows that are not summed, and `tidyr::complete()` does not
notice.

Precisely, `set_levels` keeps **intervals** unchanged, not strings.
Labels are matched to `to` by interval, and values take the spelling in
`to` (a factor's values must be among its levels):
`age_set_levels("5-9", c("0-4", "05-09"))` returns `"05-09"`.

Help one-liners (used in See also and overview tables):

- `age_set_levels()`: Use an existing set of labels as levels, without
  changing intervals.
- `age_coarsen_to()`: Coarsen to an existing set of labels.

## Public functions

Remove (13):

| Age | Period | Cohort |
|---|---|---|
| `age_fill()` | `period_fill()` | `cohort_fill()` |
| `age_fill_one()` | `period_fill_one()` | `cohort_fill_one()` |
| `age_fill_five()` | `period_fill_five()` | `cohort_fill_five()` |
| `age_fill_ten()` | `period_fill_ten()` | `cohort_fill_ten()` |
| `age_fill_life()` | | |

Add (3):

```r
age_set_levels(labels, to,
               interpret_fail = c("error", "warn", "silent"),
               x_arg = rlang::caller_arg(labels),
               to_arg = rlang::caller_arg(to),
               call = rlang::current_env())
```

and `period_set_levels()`, `cohort_set_levels()` with the same
arguments. The arguments match `*_coarsen_to()`.

`extend` stays: it builds labels (e.g. forecast periods in bage) and is
a different kind of function.

## Behaviour

### `to`

The same rules apply in `coarsen_to` and `set_levels`. Both share the
internal code that checks `to`.

| `to` contains | Result |
|---|---|
| Duplicates | Removed before any other check |
| Gaps | Allowed |
| Overlaps (after removing duplicates) | Error |
| One interval spelt two ways (`"5-9"`, `"05-09"`) | Error (an overlap) |
| Totals, `"Missing"` | Allowed |
| `NA` | Read as the missing category; the level is `"Missing"` (**new**, for both functions) |
| A label that can't be interpreted | Error |
| No labels | Error |

Removing duplicates lets `to` be a column from another dataset, e.g.
`age_set_levels(age, pop$age)`, where each age group appears once per
sex or region.

Level order follows the level-order principle: a character `to` gives
levels in order of first appearance; a factor `to` gives its levels,
including unused ones, in order.

`NA` in `to` is read as missing, as `NA` input is everywhere in
`agetime`, but the level is spelt `"Missing"`, not `NA`. This is the one
exception to "values take the spelling in `to`": `NA` is not a
spelling, and keeping it as a level would break the convention that
`NA` in output means "couldn't interpret" (and `is.na()` is `FALSE` for
values in an `NA` level). It matches `age_standard(NA)`, which returns
`"Missing"`. `coarsen_to` currently gives an `<NA>` level; change it to
match. Since `NA` and `"Missing"` then have the same spelling, both in
`to` count as duplicates; `NA` with another spelling of missing (e.g.
`"Not stated"`) is an error, like any category spelt two ways.

### `labels`

- Each value of `labels` must have the same interval as a label in
  `to`, or be a total or `"Missing"` that is in `to`. Otherwise, error.
- `NA` in `labels` is read as missing, as in `coarsen_to`: it needs a
  missing category in `to`, and otherwise is an error.
- Unused levels of a factor `labels` are checked like values, as in
  `coarsen_to` (where they are coarsened along with the values): an
  unused level that is not in `to` is an error.
- An ordered factor stays ordered, as in `coarsen_to`.
- Names are dropped (names rule: functions that return new labels drop
  names).
- Length-zero `labels` gives a length-zero factor with levels `to`.

### Return value

A factor the same length as `labels`, with levels `to` (after removing
duplicates).

## Messages

Use the `coarsen_to` messages where the problems are shared. New
messages:

Value lies inside a label in `to` without matching it:

```
Can't set levels of age groups in `x`.
✖ Age group "1-4" is not in `to`.
* "1-4" lies inside "0-4".
ℹ Use `age_coarsen_to()` to merge age groups?
```

The `i` hint is dropped when `call` is supplied. The message still makes
sense without it.

Value outside `to`, or overlapping several labels in `to`:

```
Can't set levels of age groups in `x`.
✖ Age groups "20-24" and "3-7" are not in `to`.
* "3-7" overlaps "0-4" and "5-9".
* Add them to `to`?
```

`coarsen_to` keeps its own wording ("would be split by", "is not fully
covered by"), which describes coarsening.

## Implementation

- Build `set_levels` on the internals of `coarsen_to`: map each value to
  its target, then check that the source and target intervals are equal
  (totals and `"Missing"` map only to themselves).
- In the shared code for `to`, read `NA` as missing and spell its level
  `"Missing"`, so `coarsen_to` gets the change too.
- Delete `inner_levels_fill()` and other fill-only internals.

## Documentation and other changes

- Help: add to the `interpret_fail` argument (inherited everywhere
  from `age_lower` and its period and cohort equivalents): "Labels that
  can't be interpreted become `NA`, which other \pkg{agetime} functions
  read as missing." The ambiguity is accepted: R has one `NA`; input
  `NA` must mean missing because that is how files arrive; and with the
  default `"error"`, no unparseable `NA` is created.
- Help: a `set_levels` page with See also groups per help conventions;
  remove `fill` from See also in `extend`, `coarsen`, `coarsen_to`,
  `life_table_ages`, and `agetime-package`. Add `set_levels` where `fill`
  was, with the one-liner above.
- `spec/api-principles.md`: replace `fill`/`fill_life` with
  `set_levels` (domains list and return-type table).
- `spec/help-conventions.md`: replace the `age_fill()` one-liner.
- Vignettes:
  - Get started (`agetime.Rmd`): function tables (the test that checks
    they match help must pass).
  - Cookbook: rewrite "Ensure that all age groups appear in a table"
    with `set_levels()` + `complete()`; merge or rewrite "Include levels
    that don't appear in the data" (`#fill-levels`) so the two recipes
    split cleanly: `complete()` for aggregated data,
    `count(.drop = FALSE)` for individual records.
  - Troubleshooting: replace uses of `fill`.
- Tests: new `test-age_set_levels.R` etc.; `NA` in `to` gives a
  `"Missing"` level in `coarsen_to`; update `test-names.R` and
  `test-length-zero-levels-set-order.R`; delete `fill` tests.
- Message inventory (`dev/messages/`): regenerate.
- NEWS: record the removal and the addition.
- Claude memory: update the notes on level order and names, which list
  `fill`.
