# Install once if not already installed:
# install.packages("openxlsx")

check_comments <- function(file, sheet = 1) {
 if (!requireNamespace("openxlsx", quietly = TRUE)) {
   stop("Please install the package 'openxlsx' first.")
 }

 wb <- openxlsx::loadWorkbook(file)
 sheet_namen <- names(wb)

 if (is.numeric(sheet)) {
  if (length(sheet) != 1 || is.na(sheet) ||
      sheet < 1 || sheet > length(sheet_namen) ||
      sheet != as.integer(sheet)) {
    stop("'sheet' must be a valid sheet name or a valid sheet number.")
  }
  sheet_index <- as.integer(sheet)
 } else {
  sheet_index <- match(sheet, sheet_namen)
  if (is.na(sheet_index)) {
    stop("The specified sheet was not found in the Excel file.")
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

  # openxlsx prepends the author to the comment text; remove this prefix.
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

  message("Comments in the sheet: ", nrow(ergebnis))

 ergebnis
}
