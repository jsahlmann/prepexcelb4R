check_empty_columns <- function(
  datei, sheet, variablenzeile, datenabzeile = variablenzeile + 1
) {
 bereich <- .read_check_area(
  datei, sheet, variablenzeile, datenabzeile
 )

 kopf_idx <- which(
  bereich$zellen$row == variablenzeile &
   bereich$zellen$col %in% bereich$spalten &
   bereich$inhalt
 )

 variablen <- vapply(bereich$spalten, function(spalte) {
  idx <- kopf_idx[bereich$zellen$col[kopf_idx] == spalte]

  if (length(idx) == 0) {
   paste0("Spalte_", spalte)
  } else {
   as.character(bereich$zellen$content[idx[1]])
  }
 }, character(1))

 pruefende <- max(variablenzeile, bereich$datenende)

 spalten_mit_inhalt <- unique(
  bereich$zellen$col[
   bereich$zellen$row >= variablenzeile &
    bereich$zellen$row <= pruefende &
    bereich$zellen$col %in% bereich$spalten &
    bereich$inhalt
  ]
 )

 leere_spalten <- setdiff(bereich$spalten, spalten_mit_inhalt)
 positionen <- match(leere_spalten, bereich$spalten)

 ergebnis <- data.frame(
  Spaltennummer = leere_spalten,
  Variable = variablen[positionen],
  stringsAsFactors = FALSE
 )

 message("Vollständig leere Spalten im Datenbereich: ", nrow(ergebnis))

 ergebnis
}
