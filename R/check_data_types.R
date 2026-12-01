# Install once if not already installed:
# install.packages("readxl")

#' Check data types per column
#'
#' Counts, per variable, the non-empty values of the detected types:
#' logical, numeric, date, text, and other. `Multiple_Types` is TRUE
#' if a column contains more than one type.
#'
#' @param file Path to the Excel file.
#' @param sheet Sheet name or sheet number.
#' @param variable_row Excel row containing the column names.
#' @param data_start_row First data row.
#'
#' @return A data frame with one row per variable and the columns
#'   `Variable`, `Count_Logical`, `Count_Numeric`, `Count_Date`,
#'   `Count_Text`, `Count_Other`, and `Multiple_Types`.
#'
#' @examples
#' file <- system.file("extdata", "import_beispiel_errors.xlsx",
#'                     package = "prepexcelb4R")
#' check_data_types(file, "Tabelle1", variable_row = 1, data_start_row = 2)
#' @export
check_data_types <- function(file, sheet, variable_row = 1,
                             data_start_row = 2) {
 if (!requireNamespace("readxl", quietly = TRUE)) {
   stop("Please install the package 'readxl' first.")
 }

 if (length(variable_row) != 1 ||
     is.na(variable_row) ||
     variable_row < 1 ||
     variable_row != as.integer(variable_row)) {
   stop("'variable_row' must be a positive integer.")
 }

 if (length(data_start_row) != 1 ||
     is.na(data_start_row) ||
     data_start_row < 1 ||
     data_start_row != as.integer(data_start_row)) {
   stop("'data_start_row' must be a positive integer.")
 }

 if (data_start_row <= variable_row) {
   stop("'data_start_row' must be after the variable row.")
 }

 # Read every column as a list so that each cell keeps its own type.
 daten <- readxl::read_excel(
  path = file,
  sheet = sheet,
  range = readxl::cell_limits(
   c(variable_row, 1),
   c(NA, NA)
  ),
  col_names = TRUE,
  col_types = "list",
  .name_repair = "minimal"
 )

 # In the imported table, the first data row corresponds to the
 # Excel row directly below the variable row.
 erste_datenzeile <- data_start_row - variable_row

 if (erste_datenzeile <= nrow(daten)) {
  daten <- daten[erste_datenzeile:nrow(daten), , drop = FALSE]
 } else {
  daten <- daten[0, , drop = FALSE]
 }

 typ_bestimmen <- function(x) {
  if (is.null(x) || length(x) == 0 || all(is.na(x))) {
   return(NA_character_)
  }

  if (inherits(x, "Date") || inherits(x, "POSIXt")) {
   return("Date")
  }
  if (is.logical(x)) {
   return("Logical")
  }
  if (is.numeric(x)) {
   return("Numeric")
  }
  if (is.character(x)) {
   return("Text")
  }

  "Other"
 }

  typnamen <- c("Logical", "Numeric", "Date", "Text", "Other")

 ergebnis <- lapply(seq_along(daten), function(i) {
  zellentypen <- vapply(
   daten[[i]],
   typ_bestimmen,
   character(1)
  )

  anzahl <- vapply(
   typnamen,
   function(typ) sum(zellentypen == typ, na.rm = TRUE),
   integer(1)
  )

  data.frame(
   Variable = names(daten)[i],
   as.list(stats::setNames(anzahl, paste0("Count_", typnamen))),
   Multiple_Types = sum(anzahl > 0) > 1,
   check.names = FALSE
  )
 })

 if (length(ergebnis) == 0) {
  return(data.frame(
   Variable = character(),
   Count_Logical = integer(),
   Count_Numeric = integer(),
   Count_Date = integer(),
   Count_Text = integer(),
   Count_Other = integer(),
   Multiple_Types = logical()
  ))
 }

 ergebnis <- do.call(rbind, ergebnis)
 rownames(ergebnis) <- NULL

  message(
   "Variables with more than one data type: ",
  sum(ergebnis$Multiple_Types)
 )

 ergebnis
}
