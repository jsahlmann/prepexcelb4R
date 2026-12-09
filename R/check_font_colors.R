# Install once if not already installed:
# install.packages("tidyxl")

#' Find cells with explicit font color
#'
#' Lists the cells with an explicit font color. To see only deviations
#' from black, filter out entries whose `Font_Color` contains
#' `FF000000`.
#'
#' @param file Path to the Excel file.
#' @param sheet Sheet name or sheet number.
#'
#' @return A data frame with one row per cell with an explicit font
#'   color and the columns `Cell_Address` and `Font_Color`.
#'
#' @examples
#' file <- system.file("extdata", "import_beispiel_schriftfarbe.xlsx",
#'                     package = "prepexcelb4R")
#' check_font_colors(file, "Tabelle1")
#' @export
check_font_colors <- function(file, sheet) {
 if (!requireNamespace("tidyxl", quietly = TRUE)) {
   stop("Please install the package 'tidyxl' first.")
 }

 zellen <- tidyxl::xlsx_cells(file, sheet = sheet)
 formate <- tidyxl::xlsx_formats(file)

 # The font color of a blank cell without a formula is invisible and
 # carries no information; sheets in which whole rows or columns are
 # formatted can contain a very large number of such cells.
 zellen <- zellen[!zellen$is_blank | !is.na(zellen$formula), ]

 # Read the font color for a format id from the local or the
 # style formats.
 schriftfarbe_auslesen <- function(schrift, id) {
  farbe <- schrift$color

  if (is.null(farbe) || length(id) != 1 || is.na(id)) {
   return(NA_character_)
  }

  referenz <- farbe$rgb
  if (is.null(referenz)) referenz <- farbe$theme
  if (is.null(referenz)) referenz <- farbe$indexed

  if (is.null(referenz)) {
   return(NA_character_)
  }

  index <- if (is.numeric(id)) {
   as.integer(id)
  } else {
   match(as.character(id), names(referenz))
  }

  if (is.na(index) || index < 1 || index > length(referenz)) {
   return(NA_character_)
  }

  farbangaben <- character()

  for (art in c("rgb", "theme", "indexed")) {
   werte <- farbe[[art]]

   if (!is.null(werte) && index <= length(werte) &&
       !is.na(werte[index])) {
    farbangaben <- c(farbangaben, paste0(art, "=", werte[index]))
   }
  }

  if (length(farbangaben) == 0) {
   return(NA_character_)
  }

  paste(farbangaben, collapse = "; ")
 }

 schriftfarben <- vapply(seq_len(nrow(zellen)), function(i) {
  farbe <- schriftfarbe_auslesen(
   formate$local$font,
   zellen$local_format_id[i]
  )

  if (!is.na(farbe)) {
   return(farbe)
  }

  schriftfarbe_auslesen(
   formate$style$font,
   zellen$style_format[i]
  )
 }, character(1))

 treffer <- !is.na(schriftfarben)

 ergebnis <- data.frame(
   Cell_Address = zellen$address[treffer],
   Font_Color = schriftfarben[treffer],
  stringsAsFactors = FALSE
 )

  message("Cells with explicit font color: ", nrow(ergebnis))

 ergebnis
}
