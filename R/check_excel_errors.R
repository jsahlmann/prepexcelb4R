# Install once if not already installed:
# install.packages("tidyxl")

#' Find Excel error values
#'
#' Shows the cell addresses and the stored Excel error values such as
#' `#N/A`, `#VALUE!`, or `#REF!`. Text that merely looks like an error
#' value is not recognized as an Excel error.
#'
#' @param file Path to the Excel file.
#' @param sheet Sheet name or sheet number.
#'
#' @return A data frame with one row per error cell and the columns
#'   `Cell_Address` and `Error_Value`.
#'
#' @examples
#' file <- system.file("extdata", "import_beispiel_excel_fehler.xlsx",
#'                     package = "prepexcelb4R")
#' check_excel_errors(file, "Tabelle1")
#' @export
check_excel_errors <- function(file, sheet) {
 if (!requireNamespace("tidyxl", quietly = TRUE)) {
   stop("Please install the package 'tidyxl' first.")
 }

 zellen <- tidyxl::xlsx_cells(file, sheet = sheet)

 # Only cells with a non-empty stored error value are reported.
 fehlerwerte <- as.character(zellen$error)
 treffer <- !is.na(fehlerwerte) & nzchar(trimws(fehlerwerte))

 ergebnis <- data.frame(
   Cell_Address = zellen$address[treffer],
   Error_Value = fehlerwerte[treffer],
  stringsAsFactors = FALSE
 )

  message("Excel error values found: ", nrow(ergebnis))

 ergebnis
}
