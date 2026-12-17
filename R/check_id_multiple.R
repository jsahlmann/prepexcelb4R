#' Check whether a combination of variables uniquely identifies rows
#'
#' Checks whether the selected variables together form a unique key for
#' the rows of a data frame. A combination qualifies when no row
#' combination occurs more than once and no selected variable contains
#' a missing value in any row.
#'
#' @param data Data frame to inspect.
#' @param variables Character vector with the names of the variables
#'   that form the key.
#'
#' @return A data frame with one row and the columns `Variables`,
#'   `Row_Count`, `Unique_Combinations`, `Duplicated_Rows`,
#'   `Missing_Rows`, and `Is_Unique`. `Variables` contains the selected
#'   variable names separated by commas. `Duplicated_Rows` counts rows
#'   whose combination already occurred in an earlier row.
#'   `Missing_Rows` counts rows with a missing value in at least one
#'   selected variable. `Is_Unique` is TRUE when both counts are zero.
#'
#' @examples
#' data <- data.frame(
#'   Site = c("A", "A", "B", "B"),
#'   Visit = c(1, 2, 1, 1)
#' )
#' check_id_multiple(data, c("Site", "Visit"))
#' @export
check_id_multiple <- function(data, variables) {
  if (!is.data.frame(data)) {
    stop("'data' must be a data frame.")
  }

  if (!is.character(variables) ||
      length(variables) == 0 ||
      anyNA(variables) ||
      any(!nzchar(variables))) {
    stop("'variables' must be a non-empty character vector of column names.")
  }

  unknown <- setdiff(variables, names(data))
  if (length(unknown) > 0) {
    stop(
      "Unknown variables: ",
      paste(unknown, collapse = ", ")
    )
  }

  key <- data[variables]
  duplicated_rows <- sum(duplicated(key))
  missing_rows <- sum(!stats::complete.cases(key))
  unique_combinations <- nrow(unique(key))
  is_unique <- duplicated_rows == 0 && missing_rows == 0

  result <- data.frame(
    Variables = paste(variables, collapse = ", "),
    Row_Count = nrow(data),
    Unique_Combinations = unique_combinations,
    Duplicated_Rows = duplicated_rows,
    Missing_Rows = missing_rows,
    Is_Unique = is_unique,
    stringsAsFactors = FALSE
  )

  message(
    "Selected variables uniquely identify each row: ",
    is_unique
  )

  result
}
