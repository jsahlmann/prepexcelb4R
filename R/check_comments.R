# Install once if not already installed:
# install.packages("openxlsx")

#' Read cell comments
#'
#' Lists the comments of a sheet with cell address, author, and
#' comment text. The author is output separately from the comment
#' text.
#'
#' @param file Path to the Excel file.
#' @param sheet Sheet name or sheet number.
#'
#' @return A data frame with one row per comment and the columns
#'   `Cell_Address`, `Author`, and `Comment`.
#'
#' @examples
#' file <- system.file("extdata", "import_beispiel_kommentar.xlsx",
#'                     package = "prepexcelb4R")
#' check_comments(file, "Tabelle1")
#' @export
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
   Cell_Address = character(),
   Comment = character()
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
   Cell_Address = vapply(
    kommentare,
    function(x) as.character(x$ref),
    character(1)
   ),
   Author = autoren,
   Comment = texte,
   stringsAsFactors = FALSE
  ) }

  message("Comments in the sheet: ", nrow(ergebnis))

 ergebnis
}
