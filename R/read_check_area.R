# Einmalig installieren, falls noch nicht vorhanden:
# install.packages("tidyxl")

.read_check_area <- function(file, sheet, variable_row, data_start_row) {
 if (!requireNamespace("tidyxl", quietly = TRUE)) {
  stop("Bitte installieren Sie zuerst das Paket 'tidyxl'.")
 }

 if (length(variable_row) != 1 ||
     is.na(variable_row) ||
     variable_row < 1 ||
     variable_row != as.integer(variable_row)) {
  stop("'variable_row' muss eine positive ganze Zahl sein.")
 }

 if (length(data_start_row) != 1 ||
     is.na(data_start_row) ||
     data_start_row <= variable_row ||
     data_start_row != as.integer(data_start_row)) {
  stop("'data_start_row' muss eine ganze Zahl nach der Variablenzeile sein.")
 }

 zellen <- tidyxl::xlsx_cells(file, sheet = sheet)

 if (nrow(zellen) == 0) {
  stop("Im angegebenen Sheet wurden keine Zellen gefunden.")
 }

 # Werte, Fehler und Formeln zählen als Inhalt.
 inhalt <- (!is.na(zellen$character) &
             nzchar(trimws(zellen$character))) |
  !is.na(zellen$error) |
  (!is.na(zellen$formula) & nzchar(zellen$formula))

 kopf_idx <- which(
  zellen$row == variable_row &
   inhalt
 )

 if (length(kopf_idx) == 0) {
  stop("In der angegebenen Variablenzeile wurden keine Namen gefunden.")
 }

 spalten <- seq(
  min(zellen$col[kopf_idx]),
  max(zellen$col[kopf_idx])
 )

 daten_idx <- which(
  zellen$row >= data_start_row &
   zellen$col %in% spalten &
   inhalt
 )

 datenende <- if (length(daten_idx) > 0) {
  max(zellen$row[daten_idx])
 } else {
  data_start_row - 1
 }

 list(
  zellen = zellen,
  inhalt = inhalt,
  spalten = spalten,
  datenende = datenende
 )
}

