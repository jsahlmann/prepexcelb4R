# Install once if not already installed:
# install.packages("tidyxl")

check_numbers_dates_as_text <- function(
  file, sheet, variable_row = 1, data_start_row = variable_row + 1
) {
 if (!requireNamespace("tidyxl", quietly = TRUE)) {
   stop("Please install the package 'tidyxl' first.")
 }

 if (length(variable_row) != 1 ||
     is.na(variable_row) ||
     variable_row < 1 ||
     variable_row != as.integer(variable_row)) {
   stop("'variable_row' must be a positive integer.")
 }

 if (length(data_start_row) != 1 ||
     is.na(data_start_row) ||
     data_start_row <= variable_row ||
     data_start_row != as.integer(data_start_row)) {
   stop("'data_start_row' must be an integer after the variable row.")
 }

 zellen <- tidyxl::xlsx_cells(file, sheet = sheet)

 if (nrow(zellen) == 0) {
  return(data.frame(
   Variable = character(),
   Anzahl_Zahlen_als_Text = integer(),
   Anzahl_Datumswerte_als_Text = integer(),
   Verdacht = logical(),
   Beispiele = character()
  ))
 }

  # Common spellings of date values, for example:
  # 31.12.2025, 31/12/2025, or 2025-12-31
 muster_datum <- paste0(
  "^(?:[0-9]{1,2}[./-][0-9]{1,2}[./-][0-9]{2,4}",
  "|[0-9]{4}-[0-9]{1,2}-[0-9]{1,2})$"
 )

  # Numbers with an optional sign and decimal or thousands separators
 muster_zahl <- paste0(
  "^[+-]?(?:[0-9]+|[0-9]{1,3}(?:[., ][0-9]{3})+)",
  "(?:[.,][0-9]+)?$"
 )

 max_spalte <- max(zellen$col, na.rm = TRUE)
 ergebnis <- vector("list", max_spalte)

  # Examine each column of the sheet separately.
  for (spalte in seq_len(max_spalte)) {
  kopfzeile <- which(
   zellen$col == spalte &
    zellen$row == variable_row
  )

  variable <- if (length(kopfzeile) > 0 &&
                  !is.na(zellen$character[kopfzeile[1]])) {
   as.character(zellen$character[kopfzeile[1]])
  } else {
   paste0("Spalte_", spalte)
  }

  daten_idx <- which(
   zellen$col == spalte &
    zellen$row >= data_start_row &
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
   "Columns with numbers or dates as text: ",
  sum(ergebnis$Verdacht)
 )

 ergebnis
}
