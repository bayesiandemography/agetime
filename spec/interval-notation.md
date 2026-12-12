# Specification: read labels written in interval notation

Status: approved, not implemented.
Date: 12 December 2026.

## Purpose

agetime writes interval notation (`age_interval("1-4")` gives
`"[1, 5)"`) but cannot read it: `age_standard("[0, 5)")` fails with
"Can't interpret label". Interval notation should be readable because:

- **Round trips.** Output of the `interval` functions should be valid
  input.
- **Other software writes it.** `cut()` in base R labels bins as
  `"[0,5)"` or `"(0,5]"`; pandas does the same.
- **It is unambiguous about limits.** `"[2020, 2025)"` needs no
  `interpret_single` or `interpret_multi`.

## Brackets and slippage

agetime intervals include the lower limit and exclude the upper one:
`[a, b)`. Interval notation can also write `(a, b]`, `[a, b]` and
`(a, b)`.

In continuous time, the four forms describe the same interval: they
differ only at the two limits, which are instants with no exposure.
Demographic conventions cannot be consistent about brackets anyway. A
person aged `[0, 5)` at the start of 2000 was born during
`(1995, 2000]`, which demographers write as cohort `[1995, 2000)`. So
agetime allows *slippage*: all four bracket forms are read as
`[a, b)`.

The exception is labels for whole-number categories. `cut()` with its
default `right = TRUE`, applied to completed ages, gives `"(0,5]"` for
ages 1 to 5, i.e. `"1-5"`, not `"0-4"`. The label cannot tell the two
cases apart, and reading it as `[0, 5)` shifts every age group by one
year, silently.

### Signal when brackets are not `[a, b)`

- **A. Nothing.** Read all forms as `[a, b)`. Document the rule, and
  add a troubleshooting section on `cut()` recommending
  `right = FALSE`. Simplest. Off-by-one errors from `cut()` output go
  unnoticed.
- **B. A message (chosen).** Read all forms as `[a, b)`, and when
  any label has a closed upper limit or an open lower limit (other
  than `-Inf`), say so once per call, naming the first such label:

  ```
  Reading "(0,5]" as [0, 5).
  * If "(0,5]" comes from `cut()` applied to whole numbers, it describes 1 to 5.
  ℹ Use `age_standard()` to convert the labels once, so the message is not repeated?
  ```

  The way to silence the message is to standardize the labels once,
  which most workflows do anyway. No new argument.
- **C. An argument**, e.g. `interpret_brackets`, choosing between
  slippage and an error. Silences cleanly, but adds an argument to
  every function that reads labels.

Option B was chosen (12 December 2026). It follows the `interpret_multi` precedent (a sensible default reading,
plus a message when the reading could be wrong) without enlarging the
interface.

## Rules

Accepted forms, after normalization (which removes spaces, lowercases
`Inf`, and trims leading zeros):

| Form | Read as | Age | Period, cohort |
|---|---|---|---|
| `[a,b)` | `[a, b)` | yes | yes |
| `(a,b]`, `[a,b]`, `(a,b)` | `[a, b)`, with the message | yes | yes |
| `[a,inf)`, `(a,inf)`, `[a,inf]` | `[a, Inf)` | yes | yes |
| `(-inf,b)`, `[-inf,b)`, `(-inf,b]` | `(-Inf, b)` | no | yes |

- `a` and `b` are whole numbers, as in other labels. Non-integer
  limits (`"[0,2.5)"`) and scientific notation (`"[1e+06,2e+06)"`,
  which `cut()` writes for large numbers) cannot be interpreted.
- Ages cannot be open on the left, so `"(-inf,5)"` is an age label
  that cannot be interpreted, like other open-left age labels.
- `a < b` is required. `"[5,5)"` and `"[10,5)"` are invalid, with the
  existing "Lower limit greater than upper limit" message (the
  zero-width message, which suggests writing one year as `"2020"`,
  should not be used for interval notation).
- `"(-inf,inf)"` cannot be interpreted. Totals are written as words.
- Interval notation is read as written: `interpret_single` and
  `interpret_multi` do not apply to it.
- Labels in interval notation can be mixed with other formats.
- Output is unchanged: `*_standard()` writes standard labels
  (`"[0,5)"` becomes `"0-4"`; `period_standard("[2020,2021)")` gives
  `"2020"`, following `format_single`).

## Implementation

- New parser `label_parser_interval()` in `R/label_parsers.R`,
  matching `^([\[(])(-inf|\d+),(\d+|inf)([\])])$` on normalized labels,
  added to `make_label_parsers()` (with an `allow_openleft` check for
  ages).
- `resolve_interpret_multi()` must ignore labels in interval notation.
  Otherwise `"[2020,2024)"` (width 4) would trigger the
  `interpret_multi` message.
- The check for one-year ranges (`"2020-2021"`) and the zero-width
  message must not apply to interval notation.
- The bracket message belongs where labels are read, so that it
  is given once per call, like the `interpret_multi` message.

## Documentation and other changes

- Help: a short **Interval notation** paragraph in the "Rules for
  interpreting inputs" sections (`?period_lower`, `?cohort_lower`) and
  the matching age documentation, giving the slippage rule.
- Cookbook, "See the intervals implied by a set of labels": replace
  "The `interval` functions return descriptions of labels, not labels,
  and other `agetime` functions cannot read them." Add one sentence on
  slippage to the paragraph on brackets.
- Troubleshooting: a section on labels from `cut()`, recommending
  `right = FALSE`, and showing the off-by-one problem.
- Tests: each accepted form for each label type; rejected forms;
  mixed formats; `interpret_*` ignored; no `interpret_multi` message
  for interval notation; round trip `x == age_standard(age_interval(x))`
  for standard labels; the bracket message, once per call.
- Message inventory; NEWS.
