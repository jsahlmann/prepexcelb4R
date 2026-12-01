check_leerzeilen <- function(
  datei, sheet, variablenzeile, datenabzeile = variablenzeile + 1
) {
 bereich <- lese_pruefbereich(
  datei, sheet, variablenzeile, datenabzeile
 )

 if (bereich$datenende < datenabzeile) {
  leere_zeilen <- integer()
 } else {
  alle_zeilen <- seq(datenabzeile, bereich$datenende)

  zeilen_mit_inhalt <- unique(
   bereich$zellen$row[
    bereich$zellen$col %in% bereich$spalten &
     bereich$inhalt &
     bereich$zellen$row >= datenabzeile &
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
