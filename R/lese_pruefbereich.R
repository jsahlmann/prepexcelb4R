# Einmalig installieren, falls noch nicht vorhanden:
# install.packages("tidyxl")

lese_pruefbereich <- function(datei, sheet, variablenzeile, datenabzeile) {
 if (!requireNamespace("tidyxl", quietly = TRUE)) {
  stop("Bitte installieren Sie zuerst das Paket 'tidyxl'.")
 }

 if (length(variablenzeile) != 1 ||
     is.na(variablenzeile) ||
     variablenzeile < 1 ||
     variablenzeile != as.integer(variablenzeile)) {
  stop("'variablenzeile' muss eine positive ganze Zahl sein.")
 }

 if (length(datenabzeile) != 1 ||
     is.na(datenabzeile) ||
     datenabzeile <= variablenzeile ||
     datenabzeile != as.integer(datenabzeile)) {
  stop("'datenabzeile' muss eine ganze Zahl nach der Variablenzeile sein.")
 }

 zellen <- tidyxl::xlsx_cells(datei, sheet = sheet)

 if (nrow(zellen) == 0) {
  stop("Im angegebenen Sheet wurden keine Zellen gefunden.")
 }

 # Werte, Fehler und Formeln zählen als Inhalt.
 inhalt <- (!is.na(zellen$character) &
             nzchar(trimws(zellen$character))) |
  !is.na(zellen$error) |
  (!is.na(zellen$formula) & nzchar(zellen$formula))

 kopf_idx <- which(
  zellen$row == variablenzeile &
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
  zellen$row >= datenabzeile &
   zellen$col %in% spalten &
   inhalt
 )

 datenende <- if (length(daten_idx) > 0) {
  max(zellen$row[daten_idx])
 } else {
  datenabzeile - 1
 }

 list(
  zellen = zellen,
  inhalt = inhalt,
  spalten = spalten,
  datenende = datenende
 )
}

