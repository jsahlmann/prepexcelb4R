# Einmalig installieren, falls noch nicht vorhanden:
# install.packages("tidyxl")

check_hintergrundfarben <- function(datei, sheet) {
 if (!requireNamespace("tidyxl", quietly = TRUE)) {
  stop("Bitte installieren Sie zuerst das Paket 'tidyxl'.")
 }

 zellen <- tidyxl::xlsx_cells(datei, sheet = sheet)
 formate <- tidyxl::xlsx_formats(datei)

 fuellung_auslesen <- function(fuellungen, id) {
  muster <- fuellungen$patternFill$patternType

  if (is.null(muster) || length(id) != 1 || is.na(id)) {
   return(NULL)
  }

  index <- if (is.numeric(id)) {
   as.integer(id)
  } else {
   match(as.character(id), names(muster))
  }

  if (is.na(index) || index < 1 || index > length(muster)) {
   return(NULL)
  }

  muster_typ <- muster[index]

  if (is.na(muster_typ) || muster_typ == "none") {
   return(NULL)
  }

  farbe_auslesen <- function(seite) {
   farben <- character()

   for (art in c("rgb", "theme", "indexed")) {
    werte <- fuellungen$patternFill[[seite]][[art]]

    if (!is.null(werte) && index <= length(werte) &&
        !is.na(werte[index])) {
     farben <- c(farben, paste0(art, "=", werte[index]))
    }
   }

   paste(farben, collapse = "; ")
  }

  vordergrund <- farbe_auslesen("fgColor")
  hintergrund <- farbe_auslesen("bgColor")

  beschreibung <- paste(
   c(
    muster_typ,
    if (nzchar(vordergrund)) paste0("fgColor ", vordergrund),
    if (nzchar(hintergrund)) paste0("bgColor ", hintergrund)
   ),
   collapse = "; "
  )

  c(
   Fuellungsbeschreibung = beschreibung,
   Vordergrundfarbe = vordergrund,
   Hintergrundfarbe = hintergrund
  )
 }

 details <- lapply(seq_len(nrow(zellen)), function(i) {
  fuellung <- fuellung_auslesen(
   formate$local$fill,
   zellen$local_format_id[i]
  )

  if (is.null(fuellung)) {
   fuellung <- fuellung_auslesen(
    formate$style$fill,
    zellen$style_format[i]
   )
  }

  fuellung
 })

 treffer <- !vapply(details, is.null, logical(1))

 if (!any(treffer)) {
  ergebnis <- data.frame(
   Zelladresse = character(),
   Fuellungsbeschreibung = character(),
   Vordergrundfarbe = character(),
   Hintergrundfarbe = character()
  )
 } else {
  details_treffer <- do.call(rbind, details[treffer])

  ergebnis <- data.frame(
   Zelladresse = zellen$address[treffer],
   details_treffer,
   row.names = NULL,
   check.names = FALSE
  )
 }

 message("Zellen mit abweichender Hintergrundfüllung: ", nrow(ergebnis))

 ergebnis
}
