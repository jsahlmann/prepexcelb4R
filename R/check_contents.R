#' Display the contents of an Excel file
#'
#' Shows, for every sheet of the workbook, the number of used columns
#' and rows as well as the upper left and lower right used cells.
#' Values and formulas count as used, including formulas that display
#' an empty string.
#'
#' @param file Path to the Excel file.
#'
#' @return A data frame with one row per sheet and the columns
#'   `Sheet`, `Sheet_Number`, `Path`, `File_Name`, `Column_Count`,
#'   `Row_Count`, `Upper_Left`, and `Lower_Right`.
#'
#' @examples
#' file <- system.file("extdata", "import_beispiel.xlsx",
#'                     package = "prepexcelb4R")
#' check_contents(file)
#' @export
check_contents <- function(file) {
 file <- normalizePath(file, winslash = "/", mustWork = TRUE)
 sheets <- tidyxl::xlsx_sheet_names(file)
 cells <- tidyxl::xlsx_cells(file)

 # Count values and formulas, including formulas that display an empty string.
 used <- cells[!cells$is_blank | !is.na(cells$formula), ]

 result <- data.frame(
  Sheet = sheets,
  Sheet_Number = seq_along(sheets),
  Path = rep(dirname(file), length(sheets)),
  File_Name = rep(basename(file), length(sheets)),
  Column_Count = integer(length(sheets)),
  Row_Count = integer(length(sheets)),
  Upper_Left = rep(NA_character_, length(sheets)),
  Lower_Right = rep(NA_character_, length(sheets)),
  stringsAsFactors = FALSE
 )

 for (i in seq_along(sheets)) {
  x <- used[used$sheet == sheets[i], ]
  if (nrow(x) == 0L) next

  result[i, "Column_Count"] <- length(unique(x$col))
  result[i, "Row_Count"] <- length(unique(x$row))

  x <- x[order(x$row, x$col), ]
  result[i, "Upper_Left"] <- x$address[1L]
  result[i, "Lower_Right"] <- x$address[nrow(x)]
 }

 result
}
