# Install once if not already installed:
# install.packages("openxlsx")

#' Find merged cells
#'
#' Lists the merged cell ranges in a sheet and marks whether a range
#' touches the variable row. Merged cells in the variable row lead to
#' problems when the data are imported.
#'
#' @param file Path to the Excel file.
#' @param sheet Sheet name or sheet number.
#' @param variable_row Excel row containing the column names.
#'
#' @return A data frame with one row per merged range and the columns
#'   `Cell_Range`, `Row_From`, `Row_To`, and `Variable_Row_Affected`.
#'
#' @examples
#' file <- system.file("extdata", "import_beispiel_zellen_verbunden.xlsx",
#'                     package = "prepexcelb4R")
#' check_merged_cells(file, "Tabelle1")
#' @export
check_merged_cells <- function(file, sheet = 1, variable_row = 1) {
 if (!requireNamespace("openxlsx", quietly = TRUE)) {
   stop("Please install the package 'openxlsx' first.")
 }

 if (length(variable_row) != 1 ||
     is.na(variable_row) ||
     variable_row < 1 ||
     variable_row != as.integer(variable_row)) {
   stop("'variable_row' must be a positive integer.")
 }

 wb <- openxlsx::loadWorkbook(file)
 sheet_namen <- names(wb)

 if (is.numeric(sheet)) {
  if (length(sheet) != 1 || is.na(sheet) ||
      sheet < 1 || sheet > length(sheet_namen) ||
      sheet != as.integer(sheet)) {
    stop("'sheet' must be a valid sheet name or a valid sheet number.")
  }
  sheet_index <- as.integer(sheet)
 } else {
  sheet_index <- match(sheet, sheet_namen)
  if (is.na(sheet_index)) {
    stop("The specified sheet was not found in the Excel file.")
  }
 }

 bereiche <- wb$worksheets[[sheet_index]]$mergeCells

 if (is.null(bereiche) || length(bereiche) == 0) {
  ergebnis <- data.frame(
   Cell_Range = character(),
   Row_From = integer(),
   Row_To = integer(),
   Variable_Row_Affected = logical()
  )
 } else {
  bereiche <- as.character(unlist(bereiche, use.names = FALSE))

  # Extract the row numbers from each range such as A1:B3.
  zeilen <- lapply(bereiche, function(bereich) {
   zelladressen <- regmatches(
    toupper(bereich),
    gregexpr("[A-Z]+[0-9]+", toupper(bereich))
   )[[1]]

   if (length(zelladressen) == 0) {
     stop(
      "The merged cell range could not be read: ",
     bereich
    )
   }

   as.integer(sub("^[A-Z]+", "", zelladressen))
  })

  ergebnis <- data.frame(
   Cell_Range = bereiche,
   Row_From = vapply(zeilen, min, integer(1)),
   Row_To = vapply(zeilen, max, integer(1)),
   Variable_Row_Affected = vapply(
    zeilen,
    function(z) {
     variable_row >= min(z) && variable_row <= max(z)
    },
    logical(1)
   )
  )
 }
  message("Merged cell ranges: ", nrow(ergebnis))
  message(
   "Merges in the variable row: ",
  sum(ergebnis$Variable_Row_Affected)
 )

 ergebnis
}
