# Install once if not already installed:
# install.packages("tidyxl")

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
