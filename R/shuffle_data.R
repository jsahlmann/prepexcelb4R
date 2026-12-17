#' Shuffle data for anonymization
#'
#' Replaces the values of non-identifier columns with random values
#' that preserve the column type and distribution. Identifier columns
#' are kept unchanged.
#'
#' The columns are classified by their R type:
#' \itemize{
#'   \item Logical and categorical columns (factors, or text columns
#'     with at most `max_categories` distinct non-missing values) are
#'     filled with random draws from the observed categories,
#'     proportional to their observed frequencies.
#'   \item Numeric columns are filled with random draws from the
#'     observed non-missing values.
#'   \item Date and date-time columns are filled with random draws from
#'     the observed non-missing dates.
#'   \item Free-text columns are cleared to `NA`. A text column is
#'     treated as free text when at least half of its non-missing
#'     values are longer than `free_text_min_length` characters and
#'     more than half of the non-missing values are distinct. Text
#'     columns that are neither free text by this heuristic nor
#'     limited categorical columns are also cleared.
#'   \item Other column types are left unchanged.
#' }
#'
#' Missing values keep their positions in all columns. Values are drawn
#' with replacement, so the empirical distribution is preserved.
#'
#' @param data Data frame to shuffle.
#' @param id Character vector with the names of the identifier columns
#'   that are kept unchanged. If `NULL` (default), columns that uniquely
#'   identify each row are detected with [check_id_single()] and kept
#'   unchanged; columns that look like free text are not treated as
#'   identifiers. Pass `id` explicitly if unique measurement columns
#'   should be shuffled. Use `character(0)` to shuffle all columns.
#' @param seed Optional seed for reproducible results.
#' @param max_categories Maximum number of distinct non-missing values
#'   for a text or factor column to be treated as categorical. Defaults
#'   to 10.
#' @param free_text_min_length Minimum length (number of characters) for
#'   the free-text heuristic. Defaults to 20.
#'
#' @return A data frame with the same columns, classes, and row count as
#'   `data`, but with shuffled values in the non-identifier columns. The
#'   attribute `shuffle_actions` contains a data frame with one row per
#'   column and the columns `Variable`, `Class`, and `Action`, describing
#'   whether the column was kept, resampled, cleared, or left unchanged.
#'
#' @examples
#' data <- data.frame(
#'   Id = c("ID_001", "ID_002", "ID_003", "ID_004"),
#'   Group = c("A", "A", "B", "B"),
#'   Score = c(10, 20, 30, 40),
#'   Date = as.Date(c("2024-01-01", "2024-01-02",
#'                    "2024-01-03", "2024-01-04")),
#'   Comment = c(
#'     "This is a long free text comment.",
#'     "Another long free text comment.",
#'     "A third long free text comment.",
#'     "A fourth long free text comment."
#'   ),
#'   stringsAsFactors = FALSE
#' )
#' shuffle_data(data, seed = 42)
#' @export
shuffle_data <- function(data, id = NULL, seed = NULL,
                         max_categories = 10,
                         free_text_min_length = 20) {
  if (!is.data.frame(data)) {
    stop("'data' must be a data frame.")
  }

  if (!is.null(seed)) {
    if (length(seed) != 1 || is.na(seed) || !is.numeric(seed)) {
      stop("'seed' must be a single number or NULL.")
    }
    set.seed(seed)
  }

  if (length(max_categories) != 1 ||
      is.na(max_categories) ||
      max_categories < 1 ||
      max_categories != as.integer(max_categories)) {
    stop("'max_categories' must be a positive integer.")
  }

  if (length(free_text_min_length) != 1 ||
      is.na(free_text_min_length) ||
      free_text_min_length < 0 ||
      free_text_min_length != as.integer(free_text_min_length)) {
    stop("'free_text_min_length' must be a non-negative integer.")
  }

  if (is.null(id)) {
    candidates <- suppressMessages(check_id_single(data)$Variable)
    id <- candidates[vapply(candidates, function(name) {
      .classify_shuffle_column(
        data[[name]],
        max_categories = max_categories,
        free_text_min_length = free_text_min_length
      ) != "free_text"
    }, logical(1))]
  } else {
    if (!is.character(id) || anyNA(id) || any(!nzchar(id))) {
      stop("'id' must be NULL or a character vector of column names.")
    }
    unknown <- setdiff(id, names(data))
    if (length(unknown) > 0) {
      stop(
        "Unknown ID columns: ",
        paste(unknown, collapse = ", ")
      )
    }
  }

  counts <- c(
    categorical = 0L,
    numeric = 0L,
    date = 0L,
    free_text = 0L,
    other = 0L
  )
  id_count <- 0L
  actions <- vector("list", length(data))

  for (i in seq_along(data)) {
    name <- names(data)[i]
    x <- data[[i]]
    column_class <- class(x)[1]

    if (name %in% id) {
      id_count <- id_count + 1L
      actions[[i]] <- data.frame(
        Variable = name,
        Class = column_class,
        Action = "Kept (ID)",
        stringsAsFactors = FALSE
      )
      next
    }

    type <- .classify_shuffle_column(
      x,
      max_categories = max_categories,
      free_text_min_length = free_text_min_length
    )

    if (type == "empty") {
      counts[["other"]] <- counts[["other"]] + 1L
      actions[[i]] <- data.frame(
        Variable = name,
        Class = column_class,
        Action = "Unchanged (empty)",
        stringsAsFactors = FALSE
      )
      next
    }

    if (type == "free_text") {
      data[[i]] <- .clear_column(x)
      counts[["free_text"]] <- counts[["free_text"]] + 1L
      actions[[i]] <- data.frame(
        Variable = name,
        Class = column_class,
        Action = "Cleared (free text)",
        stringsAsFactors = FALSE
      )
      next
    }

    if (type %in% c("categorical", "numeric", "date")) {
      data[[i]] <- .resample_column(x)
      counts[[type]] <- counts[[type]] + 1L
      actions[[i]] <- data.frame(
        Variable = name,
        Class = column_class,
        Action = paste0("Resampled (", type, ")"),
        stringsAsFactors = FALSE
      )
      next
    }

    warning(
      "Column '", name, "' has unsupported class '",
      paste(class(x), collapse = "/"),
      "' and was left unchanged.",
      call. = FALSE
    )
    counts[["other"]] <- counts[["other"]] + 1L
    actions[[i]] <- data.frame(
      Variable = name,
      Class = column_class,
      Action = "Unchanged (unsupported)",
      stringsAsFactors = FALSE
    )
  }

  if (length(actions) == 0) {
    actions <- data.frame(
      Variable = character(),
      Class = character(),
      Action = character(),
      stringsAsFactors = FALSE
    )
  } else {
    actions <- do.call(rbind, actions)
    rownames(actions) <- NULL
  }

  attr(data, "shuffle_actions") <- actions

  message(
    "Columns shuffled (categorical: ", counts[["categorical"]],
    ", numeric: ", counts[["numeric"]],
    ", date: ", counts[["date"]],
    "); free text cleared: ", counts[["free_text"]],
    "; ID kept: ", id_count,
    "; unchanged: ", counts[["other"]]
  )

  data
}

.classify_shuffle_column <- function(x, max_categories,
                                     free_text_min_length) {
  if (length(x) == 0 || all(is.na(x))) {
    return("empty")
  }

  if (inherits(x, "Date") || inherits(x, "POSIXt")) {
    return("date")
  }

  if (is.logical(x)) {
    return("categorical")
  }

  if (is.numeric(x)) {
    return("numeric")
  }

  if (is.factor(x)) {
    values <- as.character(x[!is.na(x)])
    if (.looks_like_free_text(values, free_text_min_length)) {
      return("free_text")
    }
    if (length(unique(values)) <= max_categories) {
      return("categorical")
    }
    return("free_text")
  }

  if (is.character(x)) {
    values <- x[!is.na(x)]
    if (.looks_like_free_text(values, free_text_min_length)) {
      return("free_text")
    }
    if (length(unique(values)) <= max_categories) {
      return("categorical")
    }
    return("free_text")
  }

  "other"
}

.looks_like_free_text <- function(values, min_length) {
  if (length(values) == 0) {
    return(FALSE)
  }

  long_share <- mean(nchar(values) > min_length)
  unique_share <- length(unique(values)) / length(values)

  long_share >= 0.5 && unique_share > 0.5
}

.resample_column <- function(x) {
  present <- !is.na(x)
  values <- x[present]
  if (length(values) == 0) {
    return(x)
  }

  out <- x
  out[present] <- values[sample.int(length(values), length(values),
                                    replace = TRUE)]
  out
}

.clear_column <- function(x) {
  x[] <- NA
  x
}
