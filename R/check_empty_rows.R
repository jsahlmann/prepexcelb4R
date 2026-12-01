#' Find empty rows
#'
#' Finds completely empty rows within the data area, limited to the
#' columns between the first and the last header. Empty trailing rows
#' after the last content cannot be detected without knowing the end
#' of the table.
#'
#' The helper function `.read_check_area()` must be defined beforehand
#' in the same R session (source R/read_check_area.R).
#'
#' @param file Path to the Excel file.
#' @param sheet Sheet name or sheet number.
#' @param variable_row Excel row containing the column names.
#' @param data_start_row First data row.
#'
#' @return A data frame with one row per empty row and the column
#'   `Excel_Row`.
#'
#' @examples
#' \dontrun{
#' source("R/read_check_area.R")
#' check_empty_rows("files/import_beispiel_leerzeile.xlsx", "Tabelle1",
#'                  variable_row = 1)
#' }
#' @export
check_empty_rows <- function(
  file, sheet, variable_row, data_start_row = variable_row + 1
) {
 bereich <- .read_check_area(
  file, sheet, variable_row, data_start_row
 )

 if (bereich$datenende < data_start_row) {
  leere_zeilen <- integer()
  } else {
   # Check all rows from the first data row up to the last row
   # with content.
   alle_zeilen <- seq(data_start_row, bereich$datenende)

  zeilen_mit_inhalt <- unique(
   bereich$zellen$row[
    bereich$zellen$col %in% bereich$spalten &
     bereich$inhalt &
     bereich$zellen$row >= data_start_row &
     bereich$zellen$row <= bereich$datenende
   ]
  )

  leere_zeilen <- setdiff(alle_zeilen, zeilen_mit_inhalt)
 }

 ergebnis <- data.frame(
   Excel_Row = leere_zeilen
 )

  message("Empty rows in the data area: ", nrow(ergebnis))

 ergebnis
}
