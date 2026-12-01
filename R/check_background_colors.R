# Install once if not already installed:
# install.packages("tidyxl")

#' Find cells with deviating background fill
#'
#' Finds cells with a direct fill and outputs the cell address, the
#' fill description, and the foreground and background colors. With a
#' solid fill, `Foreground_Color` corresponds to the visible cell
#' color. Conditional formatting is not detected.
#'
#' @param file Path to the Excel file.
#' @param sheet Sheet name or sheet number.
#'
#' @return A data frame with one row per filled cell and the columns
#'   `Cell_Address`, `Fill_Description`, `Foreground_Color`, and
#'   `Background_Color`.
#'
#' @examples
#' file <- system.file("extdata", "import_beispiel_farbig.xlsx",
#'                     package = "prepexcelb4R")
#' check_background_colors(file, "Tabelle1")
#' @export
check_background_colors <- function(file, sheet) {
 if (!requireNamespace("tidyxl", quietly = TRUE)) {
   stop("Please install the package 'tidyxl' first.")
 }

 zellen <- tidyxl::xlsx_cells(file, sheet = sheet)
 formate <- tidyxl::xlsx_formats(file)

 # Read the fill pattern and the foreground/background colors
 # for a format id.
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
   Fill_Description = beschreibung,
   Foreground_Color = vordergrund,
   Background_Color = hintergrund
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
    Cell_Address = character(),
    Fill_Description = character(),
    Foreground_Color = character(),
    Background_Color = character()
   )
  } else {
   details_treffer <- do.call(rbind, details[treffer])

   ergebnis <- data.frame(
    Cell_Address = zellen$address[treffer],
   details_treffer,
   row.names = NULL,
   check.names = FALSE
  )
 }

  message("Cells with deviating background fill: ", nrow(ergebnis))

 ergebnis
}
