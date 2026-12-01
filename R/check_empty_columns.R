#' Find completely empty columns
#'
#' Lists the columns that are completely empty both in the variable
#' row and in the data area. The result contains the Excel column
#' number; if no column name is present, a substitute name such as
#' `Column_3` appears.
#'
#' The helper function `.read_check_area()` must be defined beforehand
#' in the same R session (source R/read_check_area.R).
#'
#' @param file Path to the Excel file.
#' @param sheet Sheet name or sheet number.
#' @param variable_row Excel row containing the column names.
#' @param data_start_row First data row.
#'
#' @return A data frame with one row per empty column and the columns
#'   `Column_Number` and `Variable`.
#'
#' @examples
#' \dontrun{
#' source("R/read_check_area.R")
#' check_empty_columns("files/import_beispiel_leerspalte.xlsx", "Tabelle1",
#'                     variable_row = 1)
#' }
#' @export
check_empty_columns <- function(
  file, sheet, variable_row, data_start_row = variable_row + 1
) {
 bereich <- .read_check_area(
  file, sheet, variable_row, data_start_row
 )

 kopf_idx <- which(
  bereich$zellen$row == variable_row &
   bereich$zellen$col %in% bereich$spalten &
   bereich$inhalt
 )

 variablen <- vapply(bereich$spalten, function(spalte) {
  idx <- kopf_idx[bereich$zellen$col[kopf_idx] == spalte]

  if (length(idx) == 0) {
    paste0("Column_", spalte)
  } else {
   as.character(bereich$zellen$content[idx[1]])
  }
 }, character(1))

 pruefende <- max(variable_row, bereich$datenende)

  # A column counts as non-empty if it has content in the variable
  # row or in the data area.
  spalten_mit_inhalt <- unique(
  bereich$zellen$col[
   bereich$zellen$row >= variable_row &
    bereich$zellen$row <= pruefende &
    bereich$zellen$col %in% bereich$spalten &
    bereich$inhalt
  ]
 )

 leere_spalten <- setdiff(bereich$spalten, spalten_mit_inhalt)
 positionen <- match(leere_spalten, bereich$spalten)

 ergebnis <- data.frame(
   Column_Number = leere_spalten,
  Variable = variablen[positionen],
  stringsAsFactors = FALSE
 )

  message("Completely empty columns in the data area: ", nrow(ergebnis))

 ergebnis
}
