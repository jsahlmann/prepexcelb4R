# Einmalig installieren, falls noch nicht vorhanden:
# install.packages("tidyxl")

check_excel_errors <- function(file, sheet) {
 if (!requireNamespace("tidyxl", quietly = TRUE)) {
   stop("Please install the package 'tidyxl' first.")
 }

 zellen <- tidyxl::xlsx_cells(file, sheet = sheet)

 fehlerwerte <- as.character(zellen$error)
 treffer <- !is.na(fehlerwerte) & nzchar(trimws(fehlerwerte))

 ergebnis <- data.frame(
  Zelladresse = zellen$address[treffer],
  Fehlerwert = fehlerwerte[treffer],
  stringsAsFactors = FALSE
 )

  message("Excel error values found: ", nrow(ergebnis))

 ergebnis
}
