#' Extract variable codings from an Excel file
#'
#' Extracts coding information from an Excel file in which the first
#' row contains the variable names and the second row contains the
#' codings. A coding is a string such as "1=female, 2=male, 3=diverse".
#' The result is a data frame in long format with one row per code and
#' the respective label.
#'
#' Codes must be numeric. Labels must not contain commas or semicolons,
#' because these characters separate the code-label pairs. Variables
#' without a coding in the second row are not included in the result.
#'
#' @param file Path to the Excel file.
#' @param sheet Sheet name or sheet number.
#'
#' @return A data frame in long format with the columns `Variable`,
#'   `Code`, and `Label`. If the file contains no codings, an empty
#'   data frame with these columns is returned.
#'
#' @examples
#' file <- system.file("extdata", "data_with_codes.xlsx",
#'                     package = "prepexcelb4R")
#' extract_codings(file, "Tabelle1")
#' @export
extract_codings <- function(file, sheet = 1) {
 rows <- readxl::read_excel(
  file,
  sheet = sheet,
  range = readxl::cell_rows(1:2),
  col_names = FALSE,
  col_types = "text",
  .name_repair = "minimal"
 )

 empty <- data.frame(
  Variable = character(),
  Code = numeric(),
  Label = character(),
  stringsAsFactors = FALSE
 )

 if (nrow(rows) < 2L) return(empty)

 pattern <- "^\\s*([+-]?[0-9]+(?:\\.[0-9]+)?)\\s*=\\s*(.+?)\\s*$"

 results <- lapply(seq_along(rows), function(j) {
  variable <- rows[[j]][1]
  coding <- rows[[j]][2]

  # Substitute name for variables without a header entry.
  if (is.na(variable) || !nzchar(trimws(variable))) {
   variable <- paste0("Column_", j)
  }

  if (is.na(coding) || !grepl("=", coding, fixed = TRUE)) {
   return(NULL)
  }

  parts <- strsplit(coding, "[,;]")[[1]]
  matches <- regmatches(
   parts,
   regexec(pattern, parts, perl = TRUE)
  )
  matches <- Filter(function(x) length(x) == 3L, matches)

  if (!length(matches)) return(NULL)

  data.frame(
   Variable = variable,
   Code = vapply(matches, function(x) as.numeric(x[2]), numeric(1)),
   Label = vapply(matches, function(x) trimws(x[3]), character(1)),
   stringsAsFactors = FALSE
  )
 })

 result <- do.call(rbind, results)
 if (is.null(result)) return(empty)

 rownames(result) <- NULL
 result
}
