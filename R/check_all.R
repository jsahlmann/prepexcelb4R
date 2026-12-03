#' Perform several checks and return a checklist with the results
#'
#' Performs:
#'
#' - Check for merged cells
#' - Check for valid variable names
#' - Check for multiple data types per column
#'
#' @param file Path to the Excel file.
#' @param sheet Sheet name or sheet number.
#' @param variable_row Excel row containing the column names.
#' @param data_start_row First data row.
#'
#' @returns A data frame with one row per check and the columns
#'   `ok`, `not_ok`, `check`, and `action`.
#' @examples
#' file <- system.file("extdata", "import_beispiel_doppelte_spalte.xlsx",
#'                     package = "prepexcelb4R")
#' check_all(file, "Tabelle1")
#'
#' @export
check_all <- function(file, sheet = 1, variable_row = 1, data_start_row = 2) {
 # Init result frame
 result_frame <- data.frame("ok" = NA, "not_ok" = NA, "check" = NA, "action" = NA)

 # Check 1: Merged cells
 result <- prepexcelb4R::check_merged_cells(file = file,
                                            sheet = sheet,
                                            variable_row = variable_row)

 if (nrow(result) == 0) {
  r1 <- data.frame("ok" = "OK",
                   "not_ok" = "",
                   "check" = "Merged cells",
                   "action" = "None")
  flag1 <- FALSE
 } else if (nrow(result) > 1) {
  r1 <- data.frame("ok" = "",
                   "not_ok" = "Not OK",
                   "check" = "Merged cells",
                   "action" = "Unmerge cells before continuing the checks.")
  flag1 <- TRUE
 }

 result_frame <- dplyr::bind_rows(result_frame, r1)

 # Check 2: Variable names
 result <- prepexcelb4R::check_variable_names(file = file,
                                            sheet = sheet,
                                            variable_row = variable_row)

 if (nrow(result |> dplyr::filter(.data$Invalid | .data$Duplicate)) == 0) {
  r1 <- data.frame("ok" = "OK",
                   "not_ok" = "",
                   "check" = "Variable names",
                   "action" = "None")
  flag2 <- FALSE
 } else if (nrow(result) > 1) {
  r1 <- data.frame("ok" = "",
                   "not_ok" = "Not OK",
                   "check" = "Variable names",
                   "action" = "Repair variable names.")
  flag2 <- TRUE
 }

 result_frame <- dplyr::bind_rows(result_frame, r1)

 # Check 3: Multiple types per column
 result <- prepexcelb4R::check_data_types(file = file,
                                          sheet = sheet,
                                          variable_row = variable_row,
                                          data_start_row = data_start_row)

 if (nrow(result |> dplyr::filter(.data$Multiple_Types)) == 0) {
  r1 <- data.frame("ok" = "OK",
                   "not_ok" = "",
                   "check" = "Multiple types",
                   "action" = "None")
  flag3 <- FALSE
 } else if (nrow(result) > 1) {
  r1 <- data.frame("ok" = "",
                   "not_ok" = "Not OK",
                   "check" = "Multiple types",
                   "action" = "Edit the data to standardize the column types.")
  flag3 <- TRUE
 }

 result_frame <- dplyr::bind_rows(result_frame, r1)
 result_frame |>
  stats::na.omit()
}

