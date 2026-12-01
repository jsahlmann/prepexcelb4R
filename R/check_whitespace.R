# Einmalig installieren, falls noch nicht vorhanden:
# install.packages("tidyxl")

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
   (zellen$row == variable_row | zellen$row >= data_start_row) &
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
   zellen$row == variable_row &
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

  message("Cells with conspicuous whitespace: ", nrow(ergebnis))

 ergebnis
}
