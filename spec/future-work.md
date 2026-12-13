# Future work

Work planned but not started. One entry per item: what is needed, and
why. At the first CRAN release, move open entries to GitHub issues and
delete this file.

## Comments in diagnose output and assertion errors

**Need:** reword the comments that the diagnose functions put in their
`comment` column, and that assertion errors show after describing a
failed check (`spec/assert-messages.md`). Some read awkwardly, such as
"Example: gap among values below "5-9"", "Example among values:
"Total"", and "Lowest interval among values: "2000-2004"" (for
`has_open_left`, where the point is that no cohort is open on the left).

**Why:** after the assertion header ("... are not valid for a life
table."), the comment is the only detail the user sees, so it should
read as a plain statement of what was found. Noted 13 December 2026,
while implementing `spec/assert-messages.md`.
