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
