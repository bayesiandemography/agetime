#' Work with Age, Period, and Cohort Labels
#'
#' Functions for working with labels for age groups, periods,
#' and cohorts.
#'
#' For an introduction to reporting trees, see [reporting_trees].
#' For age groups in life tables, see [life_table_ages].
#'
#' @section Functions:
#'
#' **Extract lower limits, upper limits, widths, midpoints, intervals**
#'
#' |              |                     |                     |
#' |------------------|---------------------|---------------------|
#' | [age_lower()]    | [period_lower()]    | [cohort_lower()]    |
#' | [age_upper()]    | [period_upper()]    | [cohort_upper()]    |
#' | [age_width()]    | [period_width()]    | [cohort_width()]    |
#' | [age_mid()]      | [period_mid()]      | [cohort_mid()]      |
#' | [age_interval()] | [period_interval()] | [cohort_interval()] |
#'
#' **Identify open intervals, totals, and missing values**
#'
#' |                  |                   |                   |
#' |------------------|-------------------|-------------------|
#' |  | [period_is_open_left()] | [cohort_is_open_left()] |
#' | [age_is_open_right()] | [period_is_open_right()] | [cohort_is_open_right()] |
#' | [age_is_total()] | [period_is_total()] | [cohort_is_total()] |
#' | [age_is_missing()] | [period_is_missing()] | [cohort_is_missing()] |
#' | [age_is_subtotal()] | [period_is_subtotal()] | [cohort_is_subtotal()] |
#'
#' **Use \pkg{agetime} default format**
#'
#' |                  |                     |                     |
#' |------------------|---------------------|---------------------|
#' | [age_standard()] | [period_standard()] | [cohort_standard()] |
#'
#' **Coarsen intervals**
#'
#' |                     |                      |                      |
#' |---------------------|----------------------|----------------------|
#' | [age_coarsen()]      | [period_coarsen()]    | [cohort_coarsen()]    |
#' | [age_coarsen_to()]   | [period_coarsen_to()] | [cohort_coarsen_to()] |
#' | [age_coarsen_five()] | [period_coarsen_five()] | [cohort_coarsen_five()] |
#' | [age_coarsen_ten()]  | [period_coarsen_ten()] | [cohort_coarsen_ten()] |
#' | [age_coarsen_life()] |                      |                      |
#'
#' **Coarsen a column in a data frame**
#'
#' |                     |                      |                      |
#' |---------------------|----------------------|----------------------|
#' | [age_df_coarsen_to()] | [period_df_coarsen_to()] | [cohort_df_coarsen_to()] |
#'
#' **Continue series**
#'
#' |                 |                   |                   |
#' |-----------------|-------------------|-------------------|
#' | [age_extend()]  | [period_extend()] | [cohort_extend()] |
#'
#' **Fill in gaps in levels**
#'
#' |                          |                           |                           |
#' |--------------------------|---------------------------|---------------------------|
#' | [age_fill()]      | [period_fill()]    | [cohort_fill()]    |
#' | [age_fill_one()]  | [period_fill_one()] | [cohort_fill_one()] |
#' | [age_fill_five()] | [period_fill_five()] | [cohort_fill_five()] |
#' | [age_fill_ten()]  | [period_fill_ten()] | [cohort_fill_ten()] |
#' | [age_fill_life()] |                           |                           |
#'
#' **Define open intervals**
#'
#' |                     |                       |                       |
#' |---------------------|-----------------------|-----------------------|
#' |  | [period_set_open_left()] | [cohort_set_open_left()] |
#' | [age_set_open_right()] | [period_set_open_right()] | [cohort_set_open_right()] |
#'
#' **Use an existing set of labels as levels**
#'
#' |                     |                         |                         |
#' |---------------------|-------------------------|-------------------------|
#' | [age_set_levels()] | [period_set_levels()] | [cohort_set_levels()] |
#'
#' **Put levels in order**
#'
#' |                     |                         |                         |
#' |---------------------|-------------------------|-------------------------|
#' | [age_set_order()] | [period_set_order()] | [cohort_set_order()] |
#' | [age_set_order_tree()] | [period_set_order_tree()] | [cohort_set_order_tree()] |
#'
#' **Create new labels**
#'
#' |                     |                         |                         |
#' |---------------------|-------------------------|-------------------------|
#' | [age_labels()]      | [period_labels()]       | [cohort_labels()]       |
#' | [age_labels_one()]  | [period_labels_one()]   | [cohort_labels_one()]   |
#' | [age_labels_five()] | [period_labels_five()]  | [cohort_labels_five()]  |
#' | [age_labels_ten()]  | [period_labels_ten()]   | [cohort_labels_ten()]   |
#' | [age_labels_life()] |                         |                         |
#' | [age_labels_tree()] | [period_labels_tree()] | [cohort_labels_tree()] |
#'
#' **Check factor levels**
#'
#' |                |                   |                   |
#' |----------------|-------------------|-------------------|
#' | [age_diagnose_levels()]  | [period_diagnose_levels()]  | [cohort_diagnose_levels()]  |
#' | [age_assert_levels()] | [period_assert_levels()] | [cohort_assert_levels()] |
#'
#' **Check observed values in a data frame**
#'
#' |                |                   |                   |
#' |----------------|-------------------|-------------------|
#' | [age_df_diagnose_values()]  | [period_df_diagnose_values()]  | [cohort_df_diagnose_values()]  |
#' | [age_df_assert_values()] | [period_df_assert_values()] | [cohort_df_assert_values()] |
#'
#' **Create mappings between labels**
#'
#' |                 |                    |                    |
#' |-----------------|--------------------|--------------------|
#' | [age_mapping()] | [period_mapping()] | [cohort_mapping()] |
#'
#' @docType package
#' @name agetime-package
#' @aliases agetime
"_PACKAGE"
