#' Check for suspicious missing value codes in numeric columns
#'
#' Searches the numeric columns of the data area for values that are
#' used as codes for missing values, such as 999 or -99. Such codes
#' remain unnoticed in Excel and corrupt statistics when the data are
#' imported without correction.
#'
#' The check is a warning heuristic; a flagged value can also be a
#' real measurement and must be reviewed. A value is reported when at
#' least one of the following applies:
#'
#' \itemize{
#'   \item \strong{Repeated digit}: the digits of the value (sign and
#'     decimal separator ignored) are all identical. Values with at
#'     least three digits, such as 999, 9999, or -99.9, must occur at
#'     least twice; values with two digits, such as -99 or 88, must
#'     occur at least three times. Values with a single digit are
#'     never reported by this rule.
#'   \item \strong{Extreme value}: the value lies more than ten times
#'     the range of the remaining values beyond their maximum or below
#'     their minimum, and the column contains at least four other
#'     values.
#' }
#'
#' Only numeric cells are examined. Text columns are covered by
#' \code{\link[=check_numbers_dates_as_text]{check_numbers_dates_as_text()}}.
#'
#' @param file Path to the Excel file.
#' @param sheet Sheet name or sheet number.
#' @param variable_row Excel row containing the column names.
#' @param data_start_row First data row.
#'
#' @return A data frame with one row per suspicious value and the
#'   columns `Variable`, `Value`, `Count`, `Share`, `Reason`, and
#'   `Examples`. `Share` is the proportion of the column's numeric
#'   values. `Reason` contains one or both of `Repeated digit` and
#'   `Extreme value`, separated by semicolons. `Examples` contains up
#'   to five cell addresses with the value. If no suspicious values
#'   are found, an empty data frame with these columns is returned.
#'
#' @examples
#' file <- system.file("extdata", "missing_value_codes.xlsx",
#'                     package = "prepexcelb4R")
#' check_missing_codes(file, "Tabelle1")
#' @export
check_missing_codes <- function(file, sheet = 1, variable_row = 1,
                                data_start_row = variable_row + 1) {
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

 empty <- data.frame(
  Variable = character(),
  Value = numeric(),
  Count = integer(),
  Share = numeric(),
  Reason = character(),
  Examples = character(),
  stringsAsFactors = FALSE
 )

 cells <- tidyxl::xlsx_cells(file, sheet = sheet)

 # Blank cells without a formula carry no content; sheets in which
 # whole rows or columns are formatted can contain a very large
 # number of them.
 cells <- cells[!cells$is_blank | !is.na(cells$formula), ]

 if (nrow(cells) == 0) {
  return(empty)
 }

 # Digits of a value without sign and decimal separator.
 digits_of <- function(v) {
  gsub("[^0-9]", "", format(v, scientific = FALSE, trim = TRUE))
 }

 max_col <- max(cells$col, na.rm = TRUE)
 results <- vector("list", max_col)

 for (col in seq_len(max_col)) {
  header_idx <- which(cells$col == col & cells$row == variable_row)

  header <- if (length(header_idx) > 0 &&
                !is.na(cells$character[header_idx[1]])) {
   trimws(as.character(cells$character[header_idx[1]]))
  } else {
   ""
  }

  variable <- if (nzchar(header)) header else paste0("Column_", col)

  data_idx <- which(
   cells$col == col &
    cells$row >= data_start_row &
    cells$data_type == "numeric" &
    !is.na(cells$numeric)
  )

  if (length(data_idx) == 0) {
   next
  }

  values <- cells$numeric[data_idx]
  addresses <- cells$address[data_idx]
  n <- length(values)

  uniq <- unique(values)
  counts <- vapply(uniq, function(v) sum(values == v), integer(1))

  # Report the most frequent values first.
  order_idx <- order(-counts, uniq)
  uniq <- uniq[order_idx]
  counts <- counts[order_idx]

  for (i in seq_along(uniq)) {
   value <- uniq[i]
   count <- counts[[i]]
   reasons <- character()

   # Rule 1: Repeated digit.
   digits <- digits_of(value)
   if (grepl("^(.)\\1+$", digits, perl = TRUE) &&
       ((nchar(digits) >= 3 && count >= 2) ||
        (nchar(digits) == 2 && count >= 3))) {
    reasons <- c(reasons, "Repeated digit")
   }

   # Rule 2: Extreme value.
   rest <- values[values != value]
   if (length(rest) >= 4) {
    range_rest <- max(rest) - min(rest)
    if (value > max(rest) + 10 * range_rest ||
        value < min(rest) - 10 * range_rest) {
     reasons <- c(reasons, "Extreme value")
    }
   }

   if (length(reasons) == 0) {
    next
   }

   value_idx <- which(values == value)
   examples <- paste(head(addresses[value_idx], 5), collapse = "; ")

   results[[col]] <- rbind(
    results[[col]],
    data.frame(
     Variable = variable,
     Value = value,
     Count = count,
     Share = round(count / n, 3),
     Reason = paste(reasons, collapse = "; "),
     Examples = examples,
     stringsAsFactors = FALSE
    )
   )
  }
 }

 results <- Filter(Negate(is.null), results)

 if (length(results) == 0) {
  message("Columns with suspicious missing value codes: 0")
  return(empty)
 }

 result <- do.call(rbind, results)
 rownames(result) <- NULL

 message(
  "Columns with suspicious missing value codes: ",
  length(unique(result$Variable))
 )

 result
}
