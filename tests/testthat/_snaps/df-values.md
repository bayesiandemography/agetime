# repeated labels are reported as a fact, without advice

    Code
      age_df_assert_values(dat, age, no_overlap = TRUE)
    Condition
      Error in `age_df_assert_values()`:
      ! Age group labels in `dat$age` fail check `no_overlap`.
      x `no_overlap`: Example of overlap among values: "0-4" appears 2 times.
      i Use `age_df_diagnose_values()` to report checks for every group?

---

    Code
      wrapper(dat)
    Condition
      Error in `wrapper()`:
      ! Age group labels in `data$age` fail check `no_overlap`.
      x `no_overlap`: Example of overlap among values: "0-4" appears 2 times.

