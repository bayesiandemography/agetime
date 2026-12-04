# age_set_order_tree() throws error when labels overlap without nesting

    Code
      age_set_order_tree(c("0-4", "10-19", "15-24", "0-9"))
    Condition
      Error in `age_set_order_tree()`:
      ! Age groups do not form a tree.
      x "10-19" and "15-24" overlap, but neither contains the other.

# age_set_order_tree() error lists at most three pairs

    Code
      age_set_order_tree(c("0-4", "10-19", "15-24", "0-9", "5-14", "3-7", "2-6"))
    Condition
      Error in `age_set_order_tree()`:
      ! Age groups do not form a tree.
      x "0-4" and "3-7" overlap, but neither contains the other.
      x "0-4" and "2-6" overlap, but neither contains the other.
      x "10-19" and "15-24" overlap, but neither contains the other.
      x ...and 5 more pairs.

# age_set_order_tree() ignores totals in check for nesting

    Code
      age_set_order_tree(c("0-9", "5-14", "Total"))
    Condition
      Error in `age_set_order_tree()`:
      ! Age groups do not form a tree.
      x "0-9" and "5-14" overlap, but neither contains the other.

# period_set_order_tree() and cohort_set_order_tree() throw errors

    Code
      period_set_order_tree(c("2000-2010", "2005-2015"), interpret_multi = "at_upper")
    Condition
      Error in `period_set_order_tree()`:
      ! Periods do not form a tree.
      x "2000-2010" and "2005-2015" overlap, but neither contains the other.

