# Einmalig installieren, falls noch nicht vorhanden:
# install.packages("tidyxl")

check_leerzeichen <- function(
  datei, sheet, variablenzeile, datenabzeile = variablenzeile + 1
) {
 if (!requireNamespace("tidyxl", quietly = TRUE)) {
  stop("Bitte installieren Sie zuerst das Paket 'tidyxl'.")
 }

 if (length(variablenzeile) != 1 ||
     is.na(variablenzeile) ||
     variablenzeile < 1 ||
     variablenzeile != as.integer(variablenzeile)) {
  stop("'variablenzeile' muss eine positive ganze Zahl sein.")
 }

 if (length(datenabzeile) != 1 ||
     is.na(datenabzeile) ||
     datenabzeile <= variablenzeile ||
     datenabzeile != as.integer(datenabzeile)) {
  stop("'datenabzeile' muss eine ganze Zahl nach der Variablenzeile sein.")
 }

 zellen <- tidyxl::xlsx_cells(datei, sheet = sheet)

 if (nrow(zellen) == 0) {
  return(data.frame(
   Zelladresse = character(),
   Variable = character(),
   Zellinhalt = character(),
   Sachverhalt = character()
  ))
 }

 # Leerzeichen, Tabulatoren und Zeilenumbrüche
 leerzeichen <- paste0(
  "[[:space:]",
  "\u00A0",  # geschütztes Leerzeichen
  "\u202F",  # schmales geschütztes Leerzeichen
  "\u2007",  # Ziffern-Leerzeichen
  "]"
 )

 geschuetzte_leerzeichen <- paste0(
  "[",
  "\u00A0",
  "\u202F",
  "\u2007",
  "]"
 )

 # Überschriften und Textwerte im Datenbereich untersuchen.
 pruef_idx <- which(
  zellen$data_type == "character" &
   (zellen$row == variablenzeile | zellen$row >= datenabzeile) &
   !is.na(zellen$character) &
   nzchar(zellen$character)
 )

 treffer <- lapply(pruef_idx, function(i) {
  inhalt <- zellen$character[i]
  sachverhalte <- character()

  if (grepl(paste0("^", leerzeichen), inhalt, perl = TRUE)) {
   sachverhalte <- c(sachverhalte, "führendes Leerzeichen")
  }

  if (grepl(paste0(leerzeichen, "$"), inhalt, perl = TRUE)) {
   sachverhalte <- c(sachverhalte, "nachgestelltes Leerzeichen")
  }

  if (grepl(geschuetzte_leerzeichen, inhalt, perl = TRUE)) {
   sachverhalte <- c(sachverhalte, "geschütztes Leerzeichen")
  }

  if (length(sachverhalte) == 0) {
   return(NULL)
  }

  spalte <- zellen$col[i]

  kopf_idx <- which(
   zellen$row == variablenzeile &
    zellen$col == spalte &
    !is.na(zellen$content) &
    nzchar(zellen$content)
  )

  variable <- if (length(kopf_idx) > 0) {
   as.character(zellen$content[kopf_idx[1]])
  } else {
   paste0("Spalte_", spalte)
  }

  data.frame(
   Zelladresse = zellen$address[i],
   Variable = variable,
   Zellinhalt = inhalt,
   Sachverhalt = paste(sachverhalte, collapse = "; "),
   stringsAsFactors = FALSE
  )
 })

 treffer <- Filter(Negate(is.null), treffer)

 if (length(treffer) == 0) {
  ergebnis <- data.frame(
   Zelladresse = character(),
   Variable = character(),
   Zellinhalt = character(),
   Sachverhalt = character()
  )
 } else {
  ergebnis <- do.call(rbind, treffer)
  rownames(ergebnis) <- NULL
 }

 message("Zellen mit auffälligen Leerzeichen: ", nrow(ergebnis))

 ergebnis
}
