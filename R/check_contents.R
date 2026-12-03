#' Displays the contents of an Excel file
#'
#' @param file Path to the Excel file.
#'
#' @returns A data frame with one row per sheet and the columns
#'   `sheet`, `sheetnumber`,`path`, `filename`, `colnum`,
#'   `rownum`, `upperleft`, and `lowerright`.
#'
#' @examples
#'
#' @export
check_contents <- function(file) {
 file <- normalizePath(file, winslash = "/", mustWork = TRUE)
 sheets <- tidyxl::xlsx_sheet_names(file)
 cells <- tidyxl::xlsx_cells(file)

 # Count values and formulas, including formulas that display an empty string.
 used <- cells[!cells$is_blank | !is.na(cells$formula), ]

 result <- data.frame(
  sheet      = sheets,
  sheetnumber = seq_along(sheets),
  path       = rep(dirname(file), length(sheets)),
  filename   = rep(basename(file), length(sheets)),
  colnum     = integer(length(sheets)),
  rownum     = integer(length(sheets)),
  upperleft  = rep(NA_character_, length(sheets)),
  lowerright = rep(NA_character_, length(sheets)),
  row.names  = sheets,
  stringsAsFactors = FALSE
 )

 for (sheet in sheets) {
  x <- used[used$sheet == sheet, ]
  if (nrow(x) == 0L) next

  result[sheet, "colnum"] <- length(unique(x$col))
  result[sheet, "rownum"] <- length(unique(x$row))

  x <- x[order(x$row, x$col), ]
  result[sheet, "upperleft"]  <- x$address[1L]
  result[sheet, "lowerright"] <- x$address[nrow(x)]
 }

 result
}

file <- file.path("inst", "extdata", "import_beispiel.xlsx")

check_contents(file)
