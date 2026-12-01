# Einmalig installieren, falls noch nicht vorhanden:
# install.packages("tidyxl")

check_excel_fehler <- function(datei, sheet) {
 if (!requireNamespace("tidyxl", quietly = TRUE)) {
  stop("Bitte installieren Sie zuerst das Paket 'tidyxl'.")
 }

 zellen <- tidyxl::xlsx_cells(datei, sheet = sheet)

 fehlerwerte <- as.character(zellen$error)
 treffer <- !is.na(fehlerwerte) & nzchar(trimws(fehlerwerte))

 ergebnis <- data.frame(
  Zelladresse = zellen$address[treffer],
  Fehlerwert = fehlerwerte[treffer],
  stringsAsFactors = FALSE
 )

 message("Excel-Fehlerwerte gefunden: ", nrow(ergebnis))

 ergebnis
}
