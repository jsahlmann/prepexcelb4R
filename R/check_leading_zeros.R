# Install once if not already installed:
# install.packages("tidyxl")

#' Check leading zeros
#'
#' Distinguishes text values such as "00123" from numeric cells with a
#' number format such as 00000, which only displays leading zeros in
#' Excel. Leading zeros in identifiers can be important; review the
#' hits on their merits.
#'
#' @param file Path to the Excel file.
#' @param sheet Sheet name or sheet number.
#' @param variable_row Excel row containing the column names.
#' @param data_start_row First data row.
#'
#' @return A data frame with one row per column and the columns
#'   `Variable`, `Count_Text_Values_With_Leading_Zeros`,
#'   `Count_Numbers_With_Display_Zeros`, `Suspicion`, and `Examples`.
#'
#' @examples
#' file <- system.file("extdata", "import_beispiel_fuehrende_nullen.xlsx",
#'                     package = "prepexcelb4R")
#' check_leading_zeros(file, "Tabelle1", variable_row = 1)
#' @importFrom utils head
#' @export
check_leading_zeros <- function(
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
 formate <- tidyxl::xlsx_formats(file)

 # Blank cells without a formula carry no content; sheets in which
 # whole rows or columns are formatted can contain a very large
 # number of them.
 zellen <- zellen[!zellen$is_blank | !is.na(zellen$formula), ]

 if (nrow(zellen) == 0) {
  return(data.frame(
   Variable = character(),
   Count_Text_Values_With_Leading_Zeros = integer(),
   Count_Numbers_With_Display_Zeros = integer(),
   Suspicion = logical(),
   Examples = character()
  ))
 }

 # Read the number format code for a format id from the local
 # or the style formats.
 format_auslesen <- function(formatebene, id) {
  codes <- formatebene$numFmt

  if (is.null(codes) || length(id) != 1 || is.na(id)) {
   return(NA_character_)
  }

  index <- if (is.numeric(id)) {
   as.integer(id)
  } else {
   match(as.character(id), names(codes))
  }

  if (is.na(index) || index < 1 || index > length(codes)) {
   return(NA_character_)
  }

  as.character(codes[index])
 }

 zeigt_fuehrende_nullen <- function(code) {
  if (is.na(code) || !nzchar(code)) {
   return(FALSE)
  }

  # Only consider the first section of the format code.
  code <- strsplit(code, ";", fixed = TRUE)[[1]][1]

  # Remove color and condition specifications such as [Red].
  code <- gsub("\\[[^]]*\\]", "", code)

  # A format such as 00000 displays at least two digits with zero padding.
  grepl("^0{2,}", code)
 }

 max_spalte <- max(zellen$col, na.rm = TRUE)
 ergebnis <- vector("list", max_spalte)

 for (spalte in seq_len(max_spalte)) {
  kopfzeile <- which(
   zellen$col == spalte &
    zellen$row == variable_row
  )

  kopftext <- if (length(kopfzeile) > 0) {
   as.character(zellen$character[kopfzeile])
  } else {
   character()
  }

  kopftext <- kopftext[
   !is.na(kopftext) & nzchar(trimws(kopftext))
  ]

  variable <- if (length(kopftext) > 0) {
   trimws(kopftext[1])
  } else {
    paste0("Column_", spalte)
  }

  daten_idx <- which(
   zellen$col == spalte &
    zellen$row >= data_start_row
  )

  text_idx <- daten_idx[
   zellen$data_type[daten_idx] == "character" &
    !is.na(zellen$character[daten_idx]) &
    grepl("^0[0-9]+$", trimws(zellen$character[daten_idx]))
  ]

  numeric_idx <- daten_idx[
   zellen$data_type[daten_idx] == "numeric" &
    !is.na(zellen$numeric[daten_idx])
  ]

  numeric_format <- vapply(numeric_idx, function(i) {
   code <- format_auslesen(
    formate$local,
    zellen$local_format_id[i]
   )

   if (is.na(code) || !zeigt_fuehrende_nullen(code)) {
    code <- format_auslesen(
     formate$style,
     zellen$style_format[i]
    )
   }

   code
  }, character(1))

  format_idx <- numeric_idx[
   vapply(numeric_format, zeigt_fuehrende_nullen, logical(1))
  ]

  beispiel_idx <- head(c(text_idx, format_idx), 5)

  beispiele <- if (length(beispiel_idx) > 0) {
   beispiel_text <- vapply(beispiel_idx, function(i) {
    if (i %in% text_idx) {
     paste0(
      zellen$address[i], " = ",
      zellen$character[i], " (Text)"
     )
    } else {
     paste0(
      zellen$address[i], " = ",
      zellen$numeric[i], " (Format ",
      numeric_format[match(i, numeric_idx)], ")"
     )
    }
   }, character(1))

   paste(beispiel_text, collapse = "; ")
  } else {
   ""
  }

  ergebnis[[spalte]] <- data.frame(
   Variable = variable,
   Count_Text_Values_With_Leading_Zeros = length(text_idx),
   Count_Numbers_With_Display_Zeros = length(format_idx),
   Suspicion = length(text_idx) > 0 || length(format_idx) > 0,
   Examples = beispiele,
   stringsAsFactors = FALSE
  )
 }

 ergebnis <- do.call(rbind, ergebnis)
 rownames(ergebnis) <- NULL

  message(
   "Columns with leading zeros or corresponding number format: ",
  sum(ergebnis$Suspicion)
 )

 ergebnis
}
