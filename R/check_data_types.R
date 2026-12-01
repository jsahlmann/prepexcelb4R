# Einmalig installieren, falls noch nicht vorhanden:
# install.packages("readxl")

check_data_types <- function(datei, sheet, variablenzeile = 1,
                             datenabzeile = 2) {
 if (!requireNamespace("readxl", quietly = TRUE)) {
  stop("Bitte installieren Sie zuerst das Paket 'readxl'.")
 }

 if (length(variablenzeile) != 1 ||
     is.na(variablenzeile) ||
     variablenzeile < 1 ||
     variablenzeile != as.integer(variablenzeile)) {
  stop("'variablenzeile' muss eine positive ganze Zahl sein.")
 }

 if (length(datenabzeile) != 1 ||
     is.na(datenabzeile) ||
     datenabzeile < 1 ||
     datenabzeile != as.integer(datenabzeile)) {
  stop("'datenabzeile' muss eine positive ganze Zahl sein.")
 }

 if (datenabzeile <= variablenzeile) {
  stop("'datenabzeile' muss nach der Variablenzeile liegen.")
 }

 daten <- readxl::read_excel(
  path = datei,
  sheet = sheet,
  range = readxl::cell_limits(
   c(variablenzeile, 1),
   c(NA, NA)
  ),
  col_names = TRUE,
  col_types = "list",
  .name_repair = "minimal"
 )

 # In der eingelesenen Tabelle entspricht die erste Datenzeile
 # der Excel-Zeile direkt unter der Variablenzeile.
 erste_datenzeile <- datenabzeile - variablenzeile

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
   return("Datum")
  }
  if (is.logical(x)) {
   return("Logisch")
  }
  if (is.numeric(x)) {
   return("Numerisch")
  }
  if (is.character(x)) {
   return("Text")
  }

  "Sonstig"
 }

 typnamen <- c("Logisch", "Numerisch", "Datum", "Text", "Sonstig")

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
   as.list(stats::setNames(anzahl, paste0("Anzahl_", typnamen))),
   Mehrere_Typen = sum(anzahl > 0) > 1,
   check.names = FALSE
  )
 })

 if (length(ergebnis) == 0) {
  return(data.frame(
   Variable = character(),
   Anzahl_Logisch = integer(),
   Anzahl_Numerisch = integer(),
   Anzahl_Datum = integer(),
   Anzahl_Text = integer(),
   Anzahl_Sonstig = integer(),
   Mehrere_Typen = logical()
  ))
 }

 ergebnis <- do.call(rbind, ergebnis)
 rownames(ergebnis) <- NULL

 message(
  "Variablen mit mehr als einem Datentyp: ",
  sum(ergebnis$Mehrere_Typen)
 )

 ergebnis
}
