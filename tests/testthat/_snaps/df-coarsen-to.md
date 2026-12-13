# ungrouped coarsening errors suggest `by` only in direct calls

    Code
      age_df_coarsen_to(x, to, age = "age", by = NULL)
    Condition
      Error in `age_df_coarsen_to()`:
      ! Can't coarsen `x$age` to `to$age`.
      i Use `by` to coarsen each group with its own classification?
      Caused by error in `age_df_coarsen_to()`:
      ! Can't coarsen age groups in `x$age`.
      x Age group "0-4" would be split by the labels in `to$age`.
      x "0-4" overlaps "0-2" and "3-9".

---

    Code
      f(x)
    Condition
      Error in `f()`:
      ! Can't coarsen `x$age` to `to$age`.
      Caused by error in `f()`:
      ! Can't coarsen age groups in `x$age`.
      x Age group "0-4" would be split by the labels in `to$age`.
      x "0-4" overlaps "0-2" and "3-9".

