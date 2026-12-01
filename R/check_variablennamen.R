check_variablennamen <- function(datei, sheet = 1, variablenzeile = 1) {
 if (!requireNamespace("readxl", quietly = TRUE)) {
  stop("Bitte installieren Sie zuerst das Paket 'readxl'.")
 }

 if (length(variablenzeile) != 1 ||
     is.na(variablenzeile) ||
     variablenzeile < 1 ||
     variablenzeile != as.integer(variablenzeile)) {
  stop("'variablenzeile' muss eine positive ganze Zahl sein.")
 }

 daten <- readxl::read_excel(
  path = datei,
  sheet = sheet,
  skip = variablenzeile - 1,
  .name_repair = "minimal"
 )

 namen <- names(daten)

 ungueltig <- is.na(namen) |
  namen != make.names(namen, unique = FALSE)

 eindeutige_namen <- unique(namen)
 vorkommen <- tabulate(match(namen, eindeutige_namen))
 anzahl_pro_name <- vorkommen[match(namen, eindeutige_namen)]
 doppelt <- anzahl_pro_name > 1

 ergebnis <- data.frame(
  Position = seq_along(namen),
  Name = namen,
  Ungueltig = ungueltig,
  Doppelt = doppelt,
  Vorkommen = anzahl_pro_name,
  check.names = FALSE
 )

 message("Ungültige Variablennamen: ", length(unique(namen[ungueltig])))
 message("Doppelte Variablennamen: ", length(unique(namen[doppelt])))

 ergebnis
}
