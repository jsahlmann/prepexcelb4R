# Install once if not already installed:
# install.packages("tidyxl")

#' Check numbers and dates stored as text
#'
#' Searches column by column for text values that look like numbers or
#' common date formats. The results are hints for manual review;
#' identifiers such as "00123" may be text intentionally.
#'
#' @param file Path to the Excel file.
#' @param sheet Sheet name or sheet number.
#' @param variable_row Excel row containing the column names.
#' @param data_start_row First data row.
#'
#' @return A data frame with one row per column and the columns
#'   `Variable`, `Count_Numbers_As_Text`, `Count_Dates_As_Text`,
#'   `Suspicion`, and `Examples`.
#'
#' @examples
#' file <- system.file("extdata", "import_beispiel_zahlen_als_text.xlsx",
#'                     package = "prepexcelb4R")
#' check_numbers_dates_as_text(file, "Tabelle1", variable_row = 1,
#'                             data_start_row = 2)
#' @export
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

 # Blank cells without a formula carry no content; sheets in which
 # whole rows or columns are formatted can contain a very large
 # number of them.
 zellen <- zellen[!zellen$is_blank | !is.na(zellen$formula), ]

 if (nrow(zellen) == 0) {
  return(data.frame(
   Variable = character(),
   Count_Numbers_As_Text = integer(),
   Count_Dates_As_Text = integer(),
   Suspicion = logical(),
   Examples = character()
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
    paste0("Column_", spalte)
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
   Count_Numbers_As_Text = length(zahl_idx),
   Count_Dates_As_Text = length(datum_idx),
   Suspicion = length(treffer_idx) > 0,
   Examples = beispiele,
   stringsAsFactors = FALSE
  )
 }

 ergebnis <- do.call(rbind, ergebnis)
 rownames(ergebnis) <- NULL

  message(
   "Columns with numbers or dates as text: ",
  sum(ergebnis$Suspicion)
 )

 ergebnis
}
