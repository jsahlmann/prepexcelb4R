# Einmalig installieren, falls noch nicht vorhanden:
# install.packages("tidyxl")

check_zahlen_daten_als_text <- function(
  datei, sheet, variablenzeile = 1, datenabzeile = variablenzeile + 1
) {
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
  return(data.frame(
   Variable = character(),
   Anzahl_Zahlen_als_Text = integer(),
   Anzahl_Datumswerte_als_Text = integer(),
   Verdacht = logical(),
   Beispiele = character()
  ))
 }

 # Häufige Schreibweisen von Datumswerten, zum Beispiel:
 # 31.12.2025, 31/12/2025 oder 2025-12-31
 muster_datum <- paste0(
  "^(?:[0-9]{1,2}[./-][0-9]{1,2}[./-][0-9]{2,4}",
  "|[0-9]{4}-[0-9]{1,2}-[0-9]{1,2})$"
 )

 # Zahlen mit optionalem Vorzeichen und Dezimal- oder Tausendertrennzeichen
 muster_zahl <- paste0(
  "^[+-]?(?:[0-9]+|[0-9]{1,3}(?:[., ][0-9]{3})+)",
  "(?:[.,][0-9]+)?$"
 )

 max_spalte <- max(zellen$col, na.rm = TRUE)
 ergebnis <- vector("list", max_spalte)

 for (spalte in seq_len(max_spalte)) {
  kopfzeile <- which(
   zellen$col == spalte &
    zellen$row == variablenzeile
  )

  print(zellen$character[kopfzeile[1]])

  variable <- if (length(kopfzeile) > 0 &&
                  !is.na(zellen$character[kopfzeile[1]])) {
   as.character(zellen$character[kopfzeile[1]])
  } else {
   paste0("Spalte_", spalte)
  }

  daten_idx <- which(
   zellen$col == spalte &
    zellen$row >= datenabzeile &
    zellen$data_type == "character" &
    !is.na(zellen$character) &
    nzchar(trimws(zellen$character))
  )

  texte <- trimws(zellen$character[daten_idx])

  ist_datum <- grepl(muster_datum, texte, perl = TRUE)
  ist_zahl <- !ist_datum &
   grepl(muster_zahl, texte, perl = TRUE)

  datum_idx <- daten_idx[ist_datum]
  zahl_idx <- daten_idx[ist_zahl]
  treffer_idx <- c(zahl_idx, datum_idx)

  beispiele <- if (length(treffer_idx) > 0) {
   paste(
    paste0(
     zellen$address[head(treffer_idx, 5)],
     " = ",
     zellen$character[head(treffer_idx, 5)]
    ),
    collapse = "; "
   )
  } else {
   ""
  }

  ergebnis[[spalte]] <- data.frame(
   Variable = variable,
   Anzahl_Zahlen_als_Text = length(zahl_idx),
   Anzahl_Datumswerte_als_Text = length(datum_idx),
   Verdacht = length(treffer_idx) > 0,
   Beispiele = beispiele,
   stringsAsFactors = FALSE
  )
 }

 ergebnis <- do.call(rbind, ergebnis)
 rownames(ergebnis) <- NULL

 message(
  "Spalten mit Zahlen- oder Datumswerten als Text: ",
  sum(ergebnis$Verdacht)
 )

 ergebnis
}
