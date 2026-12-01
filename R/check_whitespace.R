# Install once if not already installed:
# install.packages("tidyxl")

#' Find conspicuous whitespace
#'
#' Checks variable names and text values for leading or trailing
#' spaces as well as protected spaces such as non-breaking spaces.
#' Spaces in free text can be intentional; review the hits on their
#' merits.
#'
#' @param file Path to the Excel file.
#' @param sheet Sheet name or sheet number.
#' @param variable_row Excel row containing the column names.
#' @param data_start_row First data row.
#'
#' @return A data frame with one row per conspicuous cell and the
#'   columns `Cell_Address`, `Variable`, `Cell_Content`, and `Issue`.
#'   `Issue` contains one or more of `Leading space`, `Trailing
#'   space`, and `Protected space`.
#'
#' @examples
#' file <- system.file("extdata", "import_beispiel_leerzeichen_2.xlsx",
#'                     package = "prepexcelb4R")
#' check_whitespace(file, "Tabelle1", variable_row = 1)
#' @export
check_whitespace <- function(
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
   Issue = character()
  ))
 }

  # Spaces, tabs, and line breaks
  leerzeichen <- paste0(
   "[[:space:]",
   "\u00A0",  # non-breaking space
   "\u202F",  # narrow non-breaking space
   "\u2007",  # figure space
   "]"
  )

 geschuetzte_leerzeichen <- paste0(
  "[",
  "\u00A0",
  "\u202F",
  "\u2007",
  "]"
 )

  # Examine headers and text values in the data area.
 pruef_idx <- which(
  zellen$data_type == "character" &
   (zellen$row == variable_row | zellen$row >= data_start_row) &
   !is.na(zellen$character) &
   nzchar(zellen$character)
 )

 treffer <- lapply(pruef_idx, function(i) {
  inhalt <- zellen$character[i]
  sachverhalte <- character()

  if (grepl(paste0("^", leerzeichen), inhalt, perl = TRUE)) {
    sachverhalte <- c(sachverhalte, "Leading space")
  }

  if (grepl(paste0(leerzeichen, "$"), inhalt, perl = TRUE)) {
    sachverhalte <- c(sachverhalte, "Trailing space")
  }

  if (grepl(geschuetzte_leerzeichen, inhalt, perl = TRUE)) {
    sachverhalte <- c(sachverhalte, "Protected space")
  }

  if (length(sachverhalte) == 0) {
   return(NULL)
  }

  spalte <- zellen$col[i]

  kopf_idx <- which(
   zellen$row == variable_row &
    zellen$col == spalte &
    !is.na(zellen$content) &
    nzchar(zellen$content)
  )

  variable <- if (length(kopf_idx) > 0) {
   as.character(zellen$content[kopf_idx[1]])
  } else {
    paste0("Column_", spalte)
  }

  data.frame(
   Cell_Address = zellen$address[i],
   Variable = variable,
   Cell_Content = inhalt,
   Issue = paste(sachverhalte, collapse = "; "),
   stringsAsFactors = FALSE
  )
 })

 treffer <- Filter(Negate(is.null), treffer)

 if (length(treffer) == 0) {
  ergebnis <- data.frame(
   Cell_Address = character(),
   Variable = character(),
   Cell_Content = character(),
   Issue = character()
  )
 } else {
  ergebnis <- do.call(rbind, treffer)
  rownames(ergebnis) <- NULL
 }

  message("Cells with conspicuous whitespace: ", nrow(ergebnis))

 ergebnis
}
