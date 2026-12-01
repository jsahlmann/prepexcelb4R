#' Check variable names
#'
#' Counts invalid R names and duplicate names in the header row of an
#' Excel sheet. A name is invalid if it differs from its make.names
#' version, for example because it contains spaces or special
#' characters.
#'
#' @param file Path to the Excel file.
#' @param sheet Sheet name or sheet number.
#' @param variable_row Excel row containing the column names.
#'
#' @return A data frame with one row per Excel column and the columns
#'   `Position`, `Name`, `Invalid`, `Duplicate`, and `Occurrences`.
#'   `Invalid` marks names that are not valid R names, `Duplicate`
#'   marks names that occur more than once.
#'
#' @examples
#' file <- system.file("extdata", "import_beispiel_doppelte_spalte.xlsx",
#'                     package = "prepexcelb4R")
#' check_variable_names(file, "Tabelle1")
#' @export
check_variable_names <- function(file, sheet = 1, variable_row = 1) {
 if (!requireNamespace("readxl", quietly = TRUE)) {
   stop("Please install the package 'readxl' first.")
 }

 if (length(variable_row) != 1 ||
     is.na(variable_row) ||
     variable_row < 1 ||
     variable_row != as.integer(variable_row)) {
   stop("'variable_row' must be a positive integer.")
 }

 daten <- readxl::read_excel(
  path = file,
  sheet = sheet,
  skip = variable_row - 1,
  .name_repair = "minimal"
 )

 namen <- names(daten)

 # A name is invalid if it differs from its make.names version.
 ungueltig <- is.na(namen) |
  namen != make.names(namen, unique = FALSE)

 eindeutige_namen <- unique(namen)
 vorkommen <- tabulate(match(namen, eindeutige_namen))
 anzahl_pro_name <- vorkommen[match(namen, eindeutige_namen)]
 doppelt <- anzahl_pro_name > 1

 ergebnis <- data.frame(
  Position = seq_along(namen),
  Name = namen,
   Invalid = ungueltig,
   Duplicate = doppelt,
   Occurrences = anzahl_pro_name,
  check.names = FALSE
 )

  message("Invalid variable names: ", length(unique(namen[ungueltig])))
  message("Duplicate variable names: ", length(unique(namen[doppelt])))

 ergebnis
}
