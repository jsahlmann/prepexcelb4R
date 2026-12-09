#' Perform all checks and return a checklist with the results
#'
#' Performs all available checks and returns one row per check:
#'
#' - Merged cells
#' - Variable names
#' - Empty rows
#' - Empty columns
#' - Multiple data types per column
#' - Excel error values
#' - Numbers or dates as text
#' - Leading zeros
#' - Missing value codes
#' - Whitespace
#' - Line breaks
#' - Comments
#' - Background colors
#' - Font colors
#'
#' Checks whose findings break the import or corrupt the data are
#' marked `Not OK`. Checks whose findings may be intentional, such as
#' leading zeros in identifiers, missing value codes, or explanatory
#' comments, are marked `Review`. The checklist gives a global signal
#' per check without the details; run the individual check functions
#' to see the details.
#'
#' @param file Path to the Excel file.
#' @param sheet Sheet name or sheet number.
#' @param variable_row Excel row containing the column names.
#' @param data_start_row First data row.
#'
#' @return A data frame with one row per check and the columns `Ok`,
#'   `Not_Ok`, `Review`, `Check`, and `Action`. Exactly one of `Ok`,
#'   `Not_Ok`, and `Review` is filled per row.
#'
#' @examples
#' file <- system.file("extdata", "import_beispiel_doppelte_spalte.xlsx",
#'                     package = "prepexcelb4R")
#' check_all(file, "Tabelle1")
#' @importFrom rlang .data
#' @export
check_all <- function(file, sheet = 1, variable_row = 1, data_start_row = 2) {
 rows <- list()

 # Helper that fills the status columns according to the state.
 row <- function(status, check, action) {
  data.frame(
   Ok = if (status == "ok") "OK" else "",
   Not_Ok = if (status == "not_ok") "Not OK" else "",
   Review = if (status == "review") "Review" else "",
   Check = check,
   Action = action,
   stringsAsFactors = FALSE
  )
 }

 # Check 1: Merged cells
 result <- suppressMessages(
  check_merged_cells(file = file, sheet = sheet,
                     variable_row = variable_row)
 )
 not_ok <- nrow(result) > 0
 rows[[1]] <- row(
  if (not_ok) "not_ok" else "ok",
  "Merged cells",
  if (not_ok) "Unmerge cells before continuing the checks." else "None"
 )

 # Check 2: Variable names
 result <- suppressMessages(
  check_variable_names(file = file, sheet = sheet,
                       variable_row = variable_row)
 )
 not_ok <- nrow(dplyr::filter(result, .data$Invalid | .data$Duplicate)) > 0
 rows[[2]] <- row(
  if (not_ok) "not_ok" else "ok",
  "Variable names",
  if (not_ok) "Repair variable names." else "None"
 )

 # Check 3: Empty rows
 result <- suppressMessages(
  check_empty_rows(file = file, sheet = sheet,
                   variable_row = variable_row,
                   data_start_row = data_start_row)
 )
 not_ok <- nrow(result) > 0
 rows[[3]] <- row(
  if (not_ok) "not_ok" else "ok",
  "Empty rows",
  if (not_ok) "Remove the empty rows in the data area." else "None"
 )

 # Check 4: Empty columns
 result <- suppressMessages(
  check_empty_columns(file = file, sheet = sheet,
                      variable_row = variable_row,
                      data_start_row = data_start_row)
 )
 not_ok <- nrow(result) > 0
 rows[[4]] <- row(
  if (not_ok) "not_ok" else "ok",
  "Empty columns",
  if (not_ok) "Remove the empty columns in the data area." else "None"
 )

 # Check 5: Multiple types per column
 result <- suppressMessages(
  check_data_types(file = file, sheet = sheet,
                   variable_row = variable_row,
                   data_start_row = data_start_row)
 )
 not_ok <- nrow(dplyr::filter(result, .data$Multiple_Types)) > 0
 rows[[5]] <- row(
  if (not_ok) "not_ok" else "ok",
  "Multiple types",
  if (not_ok) "Edit the data to standardize the column types." else "None"
 )

 # Check 6: Excel error values
 result <- suppressMessages(
  check_excel_errors(file = file, sheet = sheet)
 )
 not_ok <- nrow(result) > 0
 rows[[6]] <- row(
  if (not_ok) "not_ok" else "ok",
  "Excel error values",
  if (not_ok) "Remove the error values." else "None"
 )

 # Check 7: Numbers or dates as text
 result <- suppressMessages(
  check_numbers_dates_as_text(file = file, sheet = sheet,
                              variable_row = variable_row,
                              data_start_row = data_start_row)
 )
 review <- nrow(dplyr::filter(result, .data$Suspicion)) > 0
 rows[[7]] <- row(
  if (review) "review" else "ok",
  "Numbers or dates as text",
  if (review)
   "Check whether the text values should be numbers or dates."
  else "None"
 )

 # Check 8: Leading zeros
 result <- suppressMessages(
  check_leading_zeros(file = file, sheet = sheet,
                      variable_row = variable_row,
                      data_start_row = data_start_row)
 )
 review <- nrow(dplyr::filter(result, .data$Suspicion)) > 0
 rows[[8]] <- row(
  if (review) "review" else "ok",
  "Leading zeros",
  if (review) "Check whether the leading zeros are intended." else "None"
 )

 # Check 9: Missing value codes
 result <- suppressMessages(
  check_missing_codes(file = file, sheet = sheet,
                      variable_row = variable_row,
                      data_start_row = data_start_row)
 )
 review <- nrow(result) > 0
 rows[[9]] <- row(
  if (review) "review" else "ok",
  "Missing value codes",
  if (review)
   "Check whether the values are codes for missing values."
  else "None"
 )

 # Check 10: Whitespace
 result <- suppressMessages(
  check_whitespace(file = file, sheet = sheet,
                   variable_row = variable_row,
                   data_start_row = data_start_row)
 )
 review <- nrow(result) > 0
 rows[[10]] <- row(
  if (review) "review" else "ok",
  "Whitespace",
  if (review) "Check whether the spaces are intended." else "None"
 )

 # Check 11: Line breaks
 result <- suppressMessages(
  check_line_breaks(file = file, sheet = sheet,
                    variable_row = variable_row,
                    data_start_row = data_start_row)
 )
 not_ok <- nrow(result) > 0
 rows[[11]] <- row(
  if (not_ok) "not_ok" else "ok",
  "Line breaks",
  if (not_ok) "Remove the line breaks within the cells." else "None"
 )

 # Check 12: Comments
 result <- suppressMessages(
  check_comments(file = file, sheet = sheet)
 )
 review <- nrow(result) > 0
 rows[[12]] <- row(
  if (review) "review" else "ok",
  "Comments",
  if (review)
   "Check whether the comments should be removed before the import."
  else "None"
 )

 # Check 13: Background colors
 result <- suppressMessages(
  check_background_colors(file = file, sheet = sheet)
 )
 review <- nrow(result) > 0
 rows[[13]] <- row(
  if (review) "review" else "ok",
  "Background colors",
  if (review) "Check whether the fills carry information." else "None"
 )

 # Check 14: Font colors (black is the default and does not count)
 result <- suppressMessages(
  check_font_colors(file = file, sheet = sheet)
 )
 review <- any(!grepl("FF000000", result$Font_Color, fixed = TRUE))
 rows[[14]] <- row(
  if (review) "review" else "ok",
  "Font colors",
  if (review) "Check whether the font colors carry information."
  else "None"
 )

 result_frame <- do.call(rbind, rows)
 rownames(result_frame) <- NULL
 result_frame
}
