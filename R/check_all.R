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
#' @return A data frame with one row per check and the columns `Ok`,
#'   `Not_Ok`, `Check`, and `Action`.
#'
#' @examples
#' file <- system.file("extdata", "import_beispiel_doppelte_spalte.xlsx",
#'                     package = "prepexcelb4R")
#' check_all(file, "Tabelle1")
#' @importFrom rlang .data
#' @export
check_all <- function(file, sheet = 1, variable_row = 1, data_start_row = 2) {
 rows <- list()

 # Check 1: Merged cells
 result <- check_merged_cells(file = file, sheet = sheet,
                              variable_row = variable_row)

 if (nrow(result) == 0) {
  rows[[1]] <- data.frame(
   Ok = "OK",
   Not_Ok = "",
   Check = "Merged cells",
   Action = "None",
   stringsAsFactors = FALSE
  )
 } else {
  rows[[1]] <- data.frame(
   Ok = "",
   Not_Ok = "Not OK",
   Check = "Merged cells",
   Action = "Unmerge cells before continuing the checks.",
   stringsAsFactors = FALSE
  )
 }

 # Check 2: Variable names
 result <- check_variable_names(file = file, sheet = sheet,
                                variable_row = variable_row)

 if (nrow(dplyr::filter(result, .data$Invalid | .data$Duplicate)) == 0) {
  rows[[2]] <- data.frame(
   Ok = "OK",
   Not_Ok = "",
   Check = "Variable names",
   Action = "None",
   stringsAsFactors = FALSE
  )
 } else {
  rows[[2]] <- data.frame(
   Ok = "",
   Not_Ok = "Not OK",
   Check = "Variable names",
   Action = "Repair variable names.",
   stringsAsFactors = FALSE
  )
 }

 # Check 3: Multiple types per column
 result <- check_data_types(file = file, sheet = sheet,
                            variable_row = variable_row,
                            data_start_row = data_start_row)

 if (nrow(dplyr::filter(result, .data$Multiple_Types)) == 0) {
  rows[[3]] <- data.frame(
   Ok = "OK",
   Not_Ok = "",
   Check = "Multiple types",
   Action = "None",
   stringsAsFactors = FALSE
  )
 } else {
  rows[[3]] <- data.frame(
   Ok = "",
   Not_Ok = "Not OK",
   Check = "Multiple types",
   Action = "Edit the data to standardize the column types.",
   stringsAsFactors = FALSE
  )
 }

 result_frame <- do.call(rbind, rows)
 rownames(result_frame) <- NULL
 result_frame
}
