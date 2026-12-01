# Einmalig installieren, falls noch nicht vorhanden:
# install.packages("openxlsx")

check_kommentare <- function(datei, sheet = 1) {
 if (!requireNamespace("openxlsx", quietly = TRUE)) {
  stop("Bitte installieren Sie zuerst das Paket 'openxlsx'.")
 }

 wb <- openxlsx::loadWorkbook(datei)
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

 kommentare <- wb$comments[[sheet_index]]

 if (is.null(kommentare) || length(kommentare) == 0)  {
  ergebnis <- data.frame(
   Zelladresse = character(),
   Kommentar = character()
  )
 } else {
  autoren <- vapply(
   kommentare,
   function(x) paste(as.character(x$author), collapse = ""),
   character(1)
  )

  texte <- vapply(
   kommentare,
   function(x) paste(as.character(x$comment), collapse = ""),
   character(1)
  )

  texte <- vapply(seq_along(texte), function(i) {
   prefix <- paste0(autoren[i], ":")
   sub(paste0("^", prefix, "\\s*"), "", texte[i])
  }, character(1))

  ergebnis <- data.frame(
   Zelladresse = vapply(
    kommentare,
    function(x) as.character(x$ref),
    character(1)
   ),
   Autor = autoren,
   Kommentar = texte,
   stringsAsFactors = FALSE
  ) }

 message("Kommentare im Sheet: ", nrow(ergebnis))

 ergebnis
}
