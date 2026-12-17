#' Find a single column that uniquely identifies each row
#'
#' Checks every column of a data frame for a unique value in each row.
#' A column qualifies when it contains no missing values and no value
#' occurs more than once. Such a column can serve as an identifier and
#' is kept unchanged by [shuffle_data()].
#'
#' @param data Data frame to inspect.
#'
#' @return A data frame with one row per qualifying column and the
#'   columns `Variable`, `Class`, `Unique_Values`, and
#'   `Missing_Values`. If no column qualifies, an empty data frame with
#'   these columns is returned.
#'
#' @examples
#' data <- data.frame(
#'   Id = c("ID_001", "ID_002", "ID_003"),
#'   Group = c("A", "A", "B"),
#'   Value = c(1.5, 2.5, 3.5)
#' )
#' check_id_single(data)
#' @export
check_id_single <- function(data) {
  if (!is.data.frame(data)) {
    stop("'data' must be a data frame.")
  }

  empty <- data.frame(
    Variable = character(),
    Class = character(),
    Unique_Values = integer(),
    Missing_Values = integer(),
    stringsAsFactors = FALSE
  )

  if (nrow(data) == 0) {
    message("Columns with a unique value in every row: 0")
    return(empty)
  }

  results <- lapply(seq_along(data), function(i) {
    x <- data[[i]]
    missing <- sum(is.na(x))
    unique_values <- length(unique(x[!is.na(x)]))

    if (missing == 0 && unique_values == nrow(data)) {
      data.frame(
        Variable = names(data)[i],
        Class = class(x)[1],
        Unique_Values = unique_values,
        Missing_Values = missing,
        stringsAsFactors = FALSE
      )
    } else {
      NULL
    }
  })

  results <- Filter(Negate(is.null), results)

  if (length(results) == 0) {
    message("Columns with a unique value in every row: 0")
    return(empty)
  }

  result <- do.call(rbind, results)
  rownames(result) <- NULL

  message("Columns with a unique value in every row: ", nrow(result))

  result
}
