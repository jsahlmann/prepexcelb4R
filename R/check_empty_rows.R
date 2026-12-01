check_empty_rows <- function(
  file, sheet, variable_row, data_start_row = variable_row + 1
) {
 bereich <- .read_check_area(
  file, sheet, variable_row, data_start_row
 )

 if (bereich$datenende < data_start_row) {
  leere_zeilen <- integer()
 } else {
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
  Excelzeile = leere_zeilen
 )

 message("Leere Zeilen im Datenbereich: ", nrow(ergebnis))

 ergebnis
}
