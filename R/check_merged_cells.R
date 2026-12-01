# Einmalig installieren, falls noch nicht vorhanden:
# install.packages("openxlsx")

check_merged_cells <- function(file, sheet = 1, variable_row = 1) {
 if (!requireNamespace("openxlsx", quietly = TRUE)) {
  stop("Bitte installieren Sie zuerst das Paket 'openxlsx'.")
 }

 if (length(variable_row) != 1 ||
     is.na(variable_row) ||
     variable_row < 1 ||
     variable_row != as.integer(variable_row)) {
  stop("'variable_row' muss eine positive ganze Zahl sein.")
 }

 wb <- openxlsx::loadWorkbook(file)
 sheet_namen <- names(wb)

 if (is.numeric(sheet)) {
  if (length(sheet) != 1 || is.na(sheet) ||
      sheet < 1 || sheet > length(sheet_namen) ||
      sheet != as.integer(sheet)) {
   stop("'sheet' muss ein gültiger Sheet-Name oder eine gültige Sheet-Nummer sein.")
  }
  sheet_index <- as.integer(sheet)
 } else {
  sheet_index <- match(sheet, sheet_namen)
  if (is.na(sheet_index)) {
   stop("Das angegebene Sheet wurde in der Exceldatei nicht gefunden.")
  }
 }

 bereiche <- wb$worksheets[[sheet_index]]$mergeCells

 if (is.null(bereiche) || length(bereiche) == 0) {
  ergebnis <- data.frame(
   Zellbereich = character(),
   Zeile_von = integer(),
   Zeile_bis = integer(),
   Variablenzeile_betroffen = logical()
  )
 } else {
  bereiche <- as.character(unlist(bereiche, use.names = FALSE))

  zeilen <- lapply(bereiche, function(bereich) {
   zelladressen <- regmatches(
    toupper(bereich),
    gregexpr("[A-Z]+[0-9]+", toupper(bereich))
   )[[1]]

   if (length(zelladressen) == 0) {
    stop(
     "Der verbundene Zellbereich konnte nicht gelesen werden: ",
     bereich
    )
   }

   as.integer(sub("^[A-Z]+", "", zelladressen))
  })

  ergebnis <- data.frame(
   Zellbereich = bereiche,
   Zeile_von = vapply(zeilen, min, integer(1)),
   Zeile_bis = vapply(zeilen, max, integer(1)),
   Variablenzeile_betroffen = vapply(
    zeilen,
    function(z) {
     variable_row >= min(z) && variable_row <= max(z)
    },
    logical(1)
   )
  )
 }
 message("Verbundene Zellbereiche: ", nrow(ergebnis))
 message(
  "Verbindungen in der Variablenzeile: ",
  sum(ergebnis$Variablenzeile_betroffen)
 )

 ergebnis
}
