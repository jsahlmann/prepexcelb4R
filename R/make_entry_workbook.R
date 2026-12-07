#' Generate Excel spreadsheet from codebook for data entry with constraints.
#'
#' One codebook row per field. Bounds are inclusive and use "low to high".
#' category uses integer codes; category_text preserves text, including "01".
#' id/text range is an optional character count (5 = exactly 5, 1 to 80 = interval).
#' integer/decimal/date/datetime require bounds; decimal bounds accept "." or
#' "," as decimal separator. time defaults to a whole day. Dates and datetimes
#' are displayed in ISO format (YYYY-MM-DD).
#' required accepts TRUE/FALSE, yes/no or 1/0; blank or absent means optional.
#' key is one single or composite key. Each date_order pair is (earlier, later).
#' In Data, highlighted cells indicate a missing required value, duplicate complete
#' key, or reversed pair. An empty row is unused. Fix flagged cells before export.

#' @param codebook Data frame with variable information and coding lists.
#' @param file Path and name of output file.
#' @param n_entries Number of expected entries (rows) for data entry.
#' @param overwrite Overwrite existing file.
#' @param key Set of variables which make a row unique.
#' @param date_order List of variable pairs (earlier, later) whose order
#'   is checked in the Data sheet.
#'
#' @return Invisibly, the path of the created workbook.
#' @examples
#' codebook <- data.frame(
#'   variablename = c("USUBJID", "SEX", "WEIGHT", "VISIT"),
#'   `cell type` = c("id", "category", "decimal", "date"),
#'   coding = c("", "1=male; 2=female", "", ""),
#'   range = c("5", "", "40 to 120", "2020-01-01 to 2030-12-31"),
#'   required = c(TRUE, TRUE, FALSE, TRUE),
#'   check.names = FALSE
#' )
#' out <- file.path(tempdir(), "entry_workbook.xlsx")
#' make_entry_workbook(codebook, out, n_entries = 100, key = "USUBJID")
#' unlink(out)
#' @importFrom utils tail
#' @export
#'
make_entry_workbook <- function(codebook, file, n_entries = 1000L,
                                   overwrite = FALSE, key = character(),
                                   date_order = list()) {
  fields <- c("variablename", "cell type", "coding", "range")
  if (!is.data.frame(codebook) || !all(fields %in% names(codebook)) ||
      anyDuplicated(names(codebook))) {
    stop("Supply a data frame with distinct columns: ", paste(fields, collapse = ", "))
  }
  if (!is.numeric(n_entries) || length(n_entries) != 1L ||
      !is.finite(n_entries) || n_entries != floor(n_entries) ||
      n_entries < 1 || n_entries > 1048575) stop("Invalid number of entry rows.")
  clean <- function(x) {
    x <- trimws(as.character(x))
    x[is.na(x)] <- ""
    x
  }
  vars <- clean(codebook[["variablename"]])
  types <- tolower(clean(codebook[["cell type"]]))
  kinds <- c("id", "category", "category_text", "integer", "decimal",
             "text", "date", "time", "datetime")
  if (!length(vars) || length(vars) > 16384 || any(!nzchar(vars)) ||
      anyDuplicated(tolower(vars))) stop("Check the number and names of variables.")
  if (any(!types %in% kinds)) stop("Unknown cell type for ", vars[which(!types %in% kinds)[1]])
  coding <- clean(codebook[["coding"]])
  ranges <- clean(codebook[["range"]])
  categorical <- types %in% c("category", "category_text")
  if (any(!categorical & nzchar(coding)) || any(categorical & nzchar(ranges))) {
    stop("Use coding only for categories and range only for other types.")
  }
  req <- if ("required" %in% names(codebook)) tolower(clean(codebook$required)) else rep("", length(vars))
  if (any(!req %in% c("", "true", "false", "yes", "no", "1", "0"))) stop("Invalid required flag.")
  required <- req %in% c("true", "yes", "1")

  if (!is.character(key) || any(!key %in% vars) || anyDuplicated(key)) stop("Invalid key columns.")
  if (!is.list(date_order)) stop("Supply date_order as a list of variable pairs.")
  for (pair in date_order) {
    if (!is.character(pair) || length(pair) != 2 || any(!pair %in% vars) ||
        anyDuplicated(pair)) stop("Invalid date_order pair.")
    t <- types[match(pair, vars)]
    if (t[1] != t[2] || !t[1] %in% c("date", "datetime")) {
      stop("Each date_order pair needs two dates or two datetimes.")
    }
  }

  # Excel's standard 1900 calendar includes a fictitious leap day.
  date_number <- function(s) {
    d <- as.Date(s, format = "%Y-%m-%d")
    if (anyNA(d) || any(!grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}$", s)) ||
        any(format(d, "%Y-%m-%d") != s) || any(d < as.Date("1900-01-01"))) {
      stop("Invalid date; use YYYY-MM-DD from 1900 onwards.")
    }
    as.numeric(d - as.Date("1899-12-31")) + as.integer(d >= as.Date("1900-03-01"))
  }
  clock_number <- function(s) {
    if (any(!grepl("^([01][0-9]|2[0-3]):[0-5][0-9](:[0-5][0-9])?$", s))) {
      stop("Use HH:MM or HH:MM:SS on a 24-hour clock.")
    }
    vapply(strsplit(s, ":", fixed = TRUE), function(parts) {
      sum(as.numeric(parts) * c(3600, 60, 1)[seq_along(parts)]) / 86400
    }, numeric(1))
  }
  # Numbers accept "." or "," as decimal separator; thousands
  # separators are not supported.
  number_bounds <- function(s) {
    suppressWarnings(as.numeric(sub(",", ".", s)))
  }
  bounds_for <- function(kind, spec) {
    is_text <- kind %in% c("id", "text")
    if (is_text && spec == "") return(c(0, 32767))
    if (kind == "time" && spec == "") spec <- "00:00:00 to 23:59:59"
    parts <- strsplit(spec, "[[:space:]]+to[[:space:]]+")[[1]]
    if (is_text && length(parts) == 1) parts <- rep(parts, 2)
    if (length(parts) != 2 || any(!nzchar(parts))) stop("Expected an inclusive range.")
    bounds <- switch(kind,
      date = date_number(parts),
      time = clock_number(parts),
      datetime = {
        if (any(!grepl("^[^ ]+ [^ ]+$", parts))) stop("Use YYYY-MM-DD HH:MM[:SS].")
        date_number(sub(" .*", "", parts)) + clock_number(sub(".* ", "", parts))
      },
      number_bounds(parts)
    )
    if (any(!is.finite(bounds)) || bounds[1] > bounds[2]) {
      stop("Invalid or reversed bounds; use 'low to high', e.g. '0.5 to 1.5'.")
    }
    if ((is_text || kind == "integer") && any(bounds != trunc(bounds))) stop("Use integer bounds.")
    if (is_text && (bounds[1] < 0 || bounds[2] > 32767)) stop("Invalid character count.")
    bounds
  }
  codes_for <- function(spec, kind) {
    pairs <- trimws(strsplit(spec, ";", fixed = TRUE)[[1]])
    if (!length(pairs) || endsWith(spec, ";") || any(!grepl("^[^=]+=[[:space:]]*[^[:space:]]", pairs))) {
      stop("Use code=label pairs separated by semicolons.")
    }
    codes <- trimws(sub("=.*", "", pairs))
    if (any(!nzchar(codes)) || anyDuplicated(tolower(codes))) stop("Empty or duplicate code.")
    if (kind == "category") {
      if (any(!grepl("^(0|-?[1-9][0-9]*)$", codes))) stop("Use category_text for text or padded codes.")
      codes <- suppressWarnings(as.integer(codes))
      if (anyNA(codes)) stop("Integer category code out of range.")
    }
    codes
  }

  wb <- openxlsx::createWorkbook()
  openxlsx::addWorksheet(wb, "Data")
  openxlsx::addWorksheet(wb, "Codebook")
  if (any(categorical)) {
    openxlsx::addWorksheet(wb, "Lists", visible = FALSE)
  }
  header <- openxlsx::createStyle(textDecoration = "bold")
  openxlsx::writeData(wb, "Codebook", codebook, headerStyle = header)
  openxlsx::writeData(wb, "Data", matrix(vars, nrow = 1), colNames = FALSE)
  openxlsx::addStyle(wb, "Data", header, rows = 1, cols = seq_along(vars), gridExpand = TRUE)
  rows <- seq_len(n_entries) + 1L
  cols <- openxlsx::int2col(seq_along(vars))
  last <- tail(cols, 1)
  flag <- function(j, formula) {
    openxlsx::conditionalFormatting(wb, "Data", cols = j, rows = rows,
                                    type = "expression", rule = formula)
  }
  formats <- c(id = "@", text = "@", category_text = "@", date = 'yyyy"-"mm"-"dd',
               time = "hh:mm:ss", datetime = 'yyyy"-"mm"-"dd hh:mm:ss')
  excel_type <- c(integer = "whole", decimal = "decimal", id = "textLength",
                  text = "textLength", date = "whole", time = "decimal", datetime = "decimal")

  for (j in seq_along(vars)) {
    kind <- types[j]
    tryCatch({
      if (categorical[j]) {
        codes <- codes_for(coding[j], kind)
        if (length(codes) > 1048576) stop("Too many codes for an Excel list.")
        openxlsx::writeData(wb, "Lists", codes, startCol = j, colNames = FALSE)
        source <- sprintf("'Lists'!$%s$1:$%s$%d", cols[j], cols[j], length(codes))
        openxlsx::dataValidation(wb, "Data", cols = j, rows = rows, type = "list",
                                 value = source, allowBlank = !required[j], showErrorMsg = TRUE)
      } else {
        bounds <- bounds_for(kind, ranges[j])
        openxlsx::dataValidation(wb, "Data", cols = j, rows = rows, type = excel_type[[kind]],
                                 operator = "between", value = bounds,
                                 allowBlank = !required[j], showErrorMsg = TRUE)
      }
    }, error = function(e) stop(vars[j], ": ", conditionMessage(e), call. = FALSE))
    if (kind %in% names(formats)) {
      style <- openxlsx::createStyle(numFmt = formats[[kind]])
      openxlsx::addStyle(wb, "Data", style, rows = rows, cols = j)
    }
    if (required[j]) {
      flag(j, sprintf('AND(COUNTA($A2:$%s2)>0,LEN(TRIM(%s2&""))=0)', last, cols[j]))
    }
  }

  # EXACT compares literal identifiers (including leading zeros and wildcard characters).
  if (length(key)) {
    ix <- match(key, vars)
    cells <- paste0("$", cols[ix], "2")
    filled <- paste0("LEN(", cells, ")>0", collapse = ",")
    matches <- sprintf("--EXACT($%s$2:$%s$%d,%s)", cols[ix], cols[ix], n_entries + 1L, cells)
    duplicate <- sprintf("IF(AND(%s),SUMPRODUCT(%s)>1,FALSE)", filled, paste(matches, collapse = ","))
    for (j in ix) flag(j, duplicate)
  }
  for (pair in date_order) {
    ix <- match(pair, vars)
    cell <- paste0("$", cols[ix], "2")
    flag(ix[2], sprintf("AND(ISNUMBER(%s),ISNUMBER(%s),%s<%s)", cell[1], cell[2], cell[2], cell[1]))
  }
  openxlsx::freezePane(wb, "Data", firstActiveRow = 2)
  openxlsx::setColWidths(wb, "Data", seq_along(vars),
                         widths = pmax(nchar(vars) + 2, ifelse(types == "datetime", 23, 16)))
  openxlsx::setColWidths(wb, "Codebook", seq_along(codebook), widths = "auto")
  openxlsx::saveWorkbook(wb, file, overwrite = overwrite)
  invisible(file)
}
