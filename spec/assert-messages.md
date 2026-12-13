# Specification: assertion errors that describe the problem

Status: approved and implemented (life-expectancy recipe to follow).
Date: 13 December 2026.

## Purpose

Assertion errors name the check that failed by its argument name:

```
Error in life_expectancy(rates[-2, ], age, mx) :
  Age group labels in `rates[-2, ]$age` fail check `valid_life`.
✖ `valid_life`: Example: gap among values below "5-9".
```

When a developer calls `age_df_assert_values()` from inside their own
function (as in the cookbook recipes "Check labels inside your own
function" and the planned life-expectancy recipe), the end user sees
`valid_life`, an argument of a function they never called. The rule for
foundation packages is that messages must make sense to the end user of
the calling package.

This revisits answer A3 of `spec/messages-review.md` (25 November 2026):
"Keep check names in assertion errors, in all calls", on the grounds that
"the developer chose the check, and the name is a fair summary even for a
user who never saw the argument". The cookbook now shows developers how to
build such functions, and the example above shows that the name is not a
fair summary for an end user: `valid_life` reads as jargon, and the first
line of the error says nothing about what is wrong.

## Design

Assertion errors describe each failed check in words, and never name the
check argument, in direct and indirect calls alike (one form, no branch
on `direct`).

**One failed check:** the description goes in the header, and the
comment (unchanged) in an `x` bullet.

```
Age group labels in `rates[-2, ]$age` are not valid for a life table.
✖ Example: gap among values below "5-9".
```

**Several failed checks:** the header counts them, and each gets an `x`
bullet with the description as a sentence, followed by its comment.

```
Age group labels in `deaths$age` fail 2 checks.
✖ Labels overlap. Example of overlap among values: "0-4" and "1-4".
✖ Labels include a total. Example among values: "Total".
```

The data-frame versions keep their group bullet and their `i` hint
("Use `age_df_diagnose_values()` to report checks for every group?"),
which is dropped in indirect calls as now.

### Descriptions

`{noun}` is `label_name(label_type)`: "age group", "period", or
"cohort". The header form follows "... labels in `x`"; the bullet form
starts "Labels".

| Check            | Header form                              |
|------------------|------------------------------------------|
| `no_overlap`     | overlap                                  |
| `no_gap`         | have a gap                               |
| `no_total`       | include a total                          |
| `no_subtotal`    | include a subtotal                       |
| `no_missing`     | include a missing value                  |
| `no_open_left`   | include a {noun} open on the left        |
| `no_open_right`  | include a {noun} open on the right       |
| `has_total`      | have no total                            |
| `has_subtotal`   | have no subtotal                         |
| `has_missing`    | have no missing value                    |
| `has_zero`       | do not start at 0                        |
| `has_open_left`  | have no {noun} open on the left          |
| `has_open_right` | have no {noun} open on the right         |
| `valid_life`     | are not valid for a life table           |
| `valid_tree`     | do not form a reporting tree             |

(`no_open_left` and `has_open_left` exist only for periods and cohorts.
With "an" before "age group": "include an age group open on the right".)

### Unchanged

- `*_diagnose_*()` output: the `condition` column keeps the check names,
  since there the developer or user asked for the report, and the
  `comment` column keeps its wording.
- Comments in assertion errors keep their current wording. Some read
  awkwardly after a description ("Example: gap among values below
  "5-9""), but they are shared with the diagnose output; rewording them
  is a separate task, recorded in `spec/future-work.md`.

## Implementation

1. A helper, `describe_check(condition, label_type, form = c("header",
   "sentence"))`, holding the table above. An internal error for an
   unknown condition.
2. `throw_assert_error()` (`R/inner_diagnose.R`) and the assertion
   branch of `inner_df_diagnose_values()` (`R/inner_df_diagnose_values.R`)
   build their messages from it, in the two forms above. Better: one
   shared helper that returns the header and bullets, used by both.
3. Tests: one failed check and several, for each label type, for vector
   (levels) and data-frame (values) assertions; no check name in any
   assertion error; group bullet and hint kept in the data-frame
   version. Update snapshots (`check.md`, `df-values.md`,
   `diagnose-valid-tree.md`) and `fail check` expectations in
   `test-check.R`, `test-check-factor.R`, `test-diagnose-valid-tree.R`.
4. Mark A3 in `spec/messages-review.md` as superseded by this spec.
5. Message inventory; NEWS.
6. Afterwards: the life-expectancy recipe in the cookbook.
