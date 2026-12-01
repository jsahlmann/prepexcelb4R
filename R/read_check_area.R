# Install once if not already installed:
# install.packages("tidyxl")

.read_check_area <- function(file, sheet, variable_row, data_start_row) {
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
   stop("No cells were found in the specified sheet.")
 }

  # Values, errors, and formulas count as content.
 inhalt <- (!is.na(zellen$character) &
             nzchar(trimws(zellen$character))) |
  !is.na(zellen$error) |
  (!is.na(zellen$formula) & nzchar(zellen$formula))

 kopf_idx <- which(
  zellen$row == variable_row &
   inhalt
 )

 if (length(kopf_idx) == 0) {
   stop("No names were found in the specified variable row.")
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

  # Last row containing content in the data columns.
  datenende <- if (length(daten_idx) > 0) {
  max(zellen$row[daten_idx])
 } else {
  data_start_row - 1
 }

  # Return the cell table, the content flags, the header columns,
  # and the last data row.
  list(
  zellen = zellen,
  inhalt = inhalt,
  spalten = spalten,
  datenende = datenende
 )
}

