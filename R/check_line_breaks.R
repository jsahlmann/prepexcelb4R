#' Find line breaks in cells
#'
#' Finds line breaks within variable names or text values. In the
#' result, line breaks in the cell content are made visible as `<LF>`
#' or `<CR>`.
#'
#' @param file Path to the Excel file.
#' @param sheet Sheet name or sheet number.
#' @param variable_row Excel row containing the column names.
#' @param data_start_row First data row.
#'
#' @return A data frame with one row per cell with a line break and
#'   the columns `Cell_Address`, `Variable`, `Cell_Content`, and
#'   `Line_Break`.
#'
#' @examples
#' file <- system.file("extdata", "import_beispiel_leerzeichen_2.xlsx",
#'                     package = "prepexcelb4R")
#' check_line_breaks(file, "Tabelle1", variable_row = 1)
#' @export
check_line_breaks <- function(
  file, sheet, variable_row, data_start_row = variable_row + 1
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
   Cell_Address = character(),
   Variable = character(),
   Cell_Content = character(),
   Line_Break = character()
  ))
 }

 pruef_idx <- which(
  zellen$data_type == "character" &
   (zellen$row == variable_row | zellen$row >= data_start_row) &
   !is.na(zellen$character) &
   grepl("[\r\n]", zellen$character)
 )

 if (length(pruef_idx) == 0) {
  ergebnis <- data.frame(
   Cell_Address = character(),
   Variable = character(),
   Cell_Content = character(),
   Line_Break = character()
  )
 } else {
  ergebnis <- do.call(rbind, lapply(pruef_idx, function(i) {
   inhalt <- zellen$character[i]

   umbruch <- if (grepl("\r\n", inhalt, fixed = TRUE)) {
    "CRLF"
   } else if (grepl("\n", inhalt, fixed = TRUE)) {
    "LF"
   } else {
    "CR"
   }

   kopf_idx <- which(
    zellen$row == variable_row &
     zellen$col == zellen$col[i] &
     !is.na(zellen$content) &
     nzchar(zellen$content)
   )

   variable <- if (length(kopf_idx) > 0) {
    as.character(zellen$content[kopf_idx[1]])
   } else {
    paste0("Column_", zellen$col[i])
   }

   # Mark the line breaks so that they are visible in the result.
   inhalt_anzeige <- gsub("\r", "<CR>", inhalt, fixed = TRUE)
   inhalt_anzeige <- gsub("\n", "<LF>", inhalt_anzeige, fixed = TRUE)

   data.frame(
    Cell_Address = zellen$address[i],
    Variable = variable,
    Cell_Content = inhalt_anzeige,
    Line_Break = umbruch,
    stringsAsFactors = FALSE
   )
  }))

  rownames(ergebnis) <- NULL
 }

  message("Cells with line breaks: ", nrow(ergebnis))

 ergebnis
}
