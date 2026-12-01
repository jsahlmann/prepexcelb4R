check_zellumbrueche <- function(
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
   Umbruch = character()
  ))
 }

 pruef_idx <- which(
  zellen$data_type == "character" &
   (zellen$row == variablenzeile | zellen$row >= datenabzeile) &
   !is.na(zellen$character) &
   grepl("[\r\n]", zellen$character)
 )

 if (length(pruef_idx) == 0) {
  ergebnis <- data.frame(
   Zelladresse = character(),
   Variable = character(),
   Zellinhalt = character(),
   Umbruch = character()
  )
 } else {
  ergebnis <- do.call(rbind, lapply(pruef_idx, function(i) {
   inhalt <- zellen$character[i]

   umbruch <- if (grepl("\r\n", inhalt, fixed = TRUE)) {
    "CRLF"
   } else if (grepl("\n", inhalt, fixed = TRUE)) {
    "LF"
   } else {
    "CR"
   }

   kopf_idx <- which(
    zellen$row == variablenzeile &
     zellen$col == zellen$col[i] &
     !is.na(zellen$content) &
     nzchar(zellen$content)
   )

   variable <- if (length(kopf_idx) > 0) {
    as.character(zellen$content[kopf_idx[1]])
   } else {
    paste0("Spalte_", zellen$col[i])
   }

   # Umbrüche markieren, damit sie im Ergebnis sichtbar sind.
   inhalt_anzeige <- gsub("\r", "<CR>", inhalt, fixed = TRUE)
   inhalt_anzeige <- gsub("\n", "<LF>", inhalt_anzeige, fixed = TRUE)

   data.frame(
    Zelladresse = zellen$address[i],
    Variable = variable,
    Zellinhalt = inhalt_anzeige,
    Umbruch = umbruch,
    stringsAsFactors = FALSE
   )
  }))

  rownames(ergebnis) <- NULL
 }

 message("Zellen mit Umbrüchen: ", nrow(ergebnis))

 ergebnis
}
