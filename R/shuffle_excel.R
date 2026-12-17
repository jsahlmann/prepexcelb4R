#' Shuffle an Excel sheet for anonymization
#'
#' Reads one worksheet from an .xlsx workbook, shuffles the
#' non-identifier columns with [shuffle_data()], and writes an
#' anonymized .xlsx workbook containing only the selected sheet. The
#' function prints a report with the action taken for every column.
#'
#' The output is a statistical anonymization, not a guarantee against
#' re-identification. Review the shuffled workbook before sharing it.
#'
#' @param file Path to an .xlsx workbook.
#' @param sheet One worksheet name or one-based worksheet position.
#' @param output Path for the anonymized .xlsx workbook. If `NULL`
#'   (default), the file is written next to the input file with the
#'   suffix `_shuffled`.
#' @param overwrite Logical; if `TRUE`, replace an existing output file.
#'   Defaults to `FALSE`.
#' @inheritParams shuffle_data
#'
#' @return Invisibly, the path to the written workbook. The per-column
#'   actions are printed to the console.
#'
#' @examples
#' data <- data.frame(
#'   Id = c("ID_001", "ID_002", "ID_003", "ID_004"),
#'   Group = c("A", "A", "B", "B"),
#'   Score = c(10, 20, 30, 40),
#'   Comment = c(
#'     "This is a long free text comment.",
#'     "Another long free text comment.",
#'     "A third long free text comment.",
#'     "A fourth long free text comment."
#'   ),
#'   stringsAsFactors = FALSE
#' )
#' input <- tempfile(fileext = ".xlsx")
#' output <- tempfile(fileext = ".xlsx")
#' openxlsx::write.xlsx(data, input, sheetName = "Data")
#' shuffle_excel(input, "Data", output, id = "Id", seed = 42)
#' @export
shuffle_excel <- function(file, sheet = 1, output = NULL, id = NULL,
                          seed = NULL, max_categories = 10,
                          free_text_min_length = 20,
                          overwrite = FALSE) {
  file <- normalizePath(file, winslash = "/", mustWork = TRUE)
  ext <- tools::file_ext(file)
  if (!tolower(ext) %in% c("xlsx")) {
    stop("Please supply an .xlsx workbook. .xlsm is not supported ",
         "because the anonymized copy would lose its macros.")
  }

  sheets <- readxl::excel_sheets(file)
  if (length(sheet) != 1L || is.na(sheet)) {
    stop("Supply one worksheet name or position.")
  }
  if (is.numeric(sheet)) {
    if (!is.finite(sheet) || sheet != trunc(sheet) ||
        sheet < 1 || sheet > length(sheets)) {
      stop("Worksheet position is outside the workbook or is not an integer.")
    }
    sheet_name <- sheets[[sheet]]
  } else if (is.character(sheet) && sheet %in% sheets) {
    sheet_name <- sheet
  } else {
    stop("Unknown worksheet. Available sheets: ", paste(sheets, collapse = ", "))
  }

  if (is.null(output)) {
    output <- paste0(tools::file_path_sans_ext(file), "_shuffled.xlsx")
  } else {
    if (!is.character(output) || length(output) != 1L ||
        is.na(output) || !nzchar(output)) {
      stop("'output' must be NULL or a single file path.")
    }
    if (tolower(tools::file_ext(output)) != "xlsx") {
      stop("'output' must be an .xlsx file.")
    }
  }

  if (length(overwrite) != 1L || is.na(overwrite) ||
      !is.logical(overwrite)) {
    stop("'overwrite' must be TRUE or FALSE.")
  }
  if (file.exists(output) && !overwrite) {
    stop("Output file already exists: ", output,
         ". Use 'overwrite = TRUE' to replace it.")
  }

  data <- readxl::read_excel(
    file,
    sheet = sheet_name,
    .name_repair = "minimal"
  )

  shuffled <- shuffle_data(
    data,
    id = id,
    seed = seed,
    max_categories = max_categories,
    free_text_min_length = free_text_min_length
  )

  actions <- attr(shuffled, "shuffle_actions")
  attr(shuffled, "shuffle_actions") <- NULL

  wb <- openxlsx::createWorkbook()
  openxlsx::addWorksheet(wb, sheet_name)
  if (ncol(shuffled) > 0) {
    openxlsx::writeData(wb, sheet_name, shuffled)
  }
  openxlsx::saveWorkbook(wb, output, overwrite = overwrite)

  message("Anonymized workbook written to: ", output)
  print(actions, row.names = FALSE)

  invisible(normalizePath(output, winslash = "/", mustWork = FALSE))
}
