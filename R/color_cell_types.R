#' Color worksheet cells by their Excel data type
#'
#' The first occupied row is treated as the header. Formulas use the type
#' of their saved result, or a separate fill when there is no saved result.
#'
#' \tabular{ll}{
#'   \strong{Cell content} \tab \strong{Appearance} \cr
#'   Header \tab \if{html}{\out{<span style="background-color:#243B53;color:#FFFFFF;padding:0 0.4em;font-weight:bold;">Aa</span> }}Dark navy with bold white text \cr
#'   Text \tab \if{html}{\out{<span style="background-color:#FFE0A3;color:#17212B;padding:0 0.4em;">Aa</span> }}Pale amber \cr
#'   Number \tab \if{html}{\out{<span style="background-color:#ACDCF3;color:#17212B;padding:0 0.4em;">Aa</span> }}Light blue \cr
#'   Excel date or date-time \tab \if{html}{\out{<span style="background-color:#D8C6ED;color:#17212B;padding:0 0.4em;">Aa</span> }}Lavender \cr
#'   Logical (TRUE or FALSE) \tab \if{html}{\out{<span style="background-color:#A6DEC9;color:#17212B;padding:0 0.4em;">Aa</span> }}Mint \cr
#'   Excel error \tab \if{html}{\out{<span style="background-color:#F19C85;color:#17212B;padding:0 0.4em;">Aa</span> }}Coral \cr
#'   Formula without a saved result \tab \if{html}{\out{<span style="background-color:#D9DDE2;color:#17212B;padding:0 0.4em;">Aa</span> }}Light gray
#' }
#'
#'
#' @param file Path to an .xlsx workbook.
#' @param sheet One worksheet name or one-based worksheet position.
#' @return Invisibly, the absolute path of the new workbook. Repeated calls
#'   for the same file replace its _colored copy.
#' @examples
#' file <- system.file("extdata", "import_beispiel.xlsx",
#'                     package = "prepexcelb4R")
#' tmp <- file.path(tempdir(), "import_beispiel.xlsx")
#' file.copy(file, tmp)
#' color_cell_types(tmp, "Tabelle1")
#' @export
color_cell_types <- function(file, sheet = 1) {
  file <- normalizePath(file, winslash = "/", mustWork = TRUE)
  ext <- tools::file_ext(file)
  if (!tolower(ext) %in% c("xlsx")) {
    stop("Please supply an .xlsx workbook. .xlsm is not supported ",
         "because the colored copy would lose its macros.")
  }

  sheets <- tidyxl::xlsx_sheet_names(file)
  if (length(sheet) != 1L || is.na(sheet)) {
    stop("Supply one worksheet name or position.")
  }
  if (is.numeric(sheet)) {
    if (!is.finite(sheet) || sheet != trunc(sheet) ||
        sheet < 1 || sheet > length(sheets)) {
      stop("Worksheet position is outside the workbook or is not an integer.")
    }
    sheet <- sheets[[sheet]]
  }
  if (!is.character(sheet) || !sheet %in% sheets) {
    stop("Unknown worksheet. Available sheets: ", paste(sheets, collapse = ", "))
  }

  cells <- tidyxl::xlsx_cells(file, sheets = sheet)
  cells <- cells[!cells$is_blank | !is.na(cells$formula), ]
  wb <- openxlsx::loadWorkbook(file)

  if (nrow(cells) > 0L) {
    type <- as.character(cells$data_type)
    type[!is.na(cells$formula) & (is.na(type) | type == "blank")] <- "formula"
    type[cells$row == min(cells$row)] <- "header"

    fills <- c(header = "#243B53", character = "#FFE0A3", numeric = "#ACDCF3",
               date = "#D8C6ED", logical = "#A6DEC9", error = "#F19C85",
               formula = "#D9DDE2")

    for (kind in unique(type)) {
      rows <- which(type == kind)
      style <- openxlsx::createStyle(
        fgFill = fills[[kind]],
        fontColour = if (kind == "header") "#FFFFFF" else "#17212B",
        textDecoration = if (kind == "header") "bold" else NULL
      )
      openxlsx::addStyle(wb, sheet, style, rows = cells$row[rows],
                         cols = cells$col[rows], gridExpand = FALSE, stack = TRUE)
    }
  }

  output <- paste0(tools::file_path_sans_ext(file), "_colored.", ext)
  openxlsx::saveWorkbook(wb, output, overwrite = TRUE)
  invisible(output)
}
