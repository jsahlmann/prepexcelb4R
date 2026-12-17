test_that("shuffle_data keeps ID columns and shuffles by type", {
  data <- data.frame(
    Id = paste0("ID_", 1:6),
    Group = c("A", "A", "B", "B", "C", "C"),
    Score = c(1, 2, 3, 4, 5, NA),
    Date = as.Date("2024-01-01") + 0:5,
    Comment = c(
      "This is a long free text comment one.",
      "This is a long free text comment two.",
      "This is a long free text comment three.",
      "This is a long free text comment four.",
      "This is a long free text comment five.",
      "This is a long free text comment six."
    ),
    Flag = c(TRUE, FALSE, TRUE, FALSE, TRUE, FALSE),
    stringsAsFactors = FALSE
  )
  res <- shuffle_data(data, id = "Id", seed = 42)

  expect_equal(names(res), names(data))
  expect_equal(nrow(res), nrow(data))
  expect_equal(res$Id, data$Id)

  expect_true(all(res$Group %in% c("A", "B", "C")))
  expect_equal(sum(is.na(res$Group)), 0)

  expect_equal(is.na(res$Score), is.na(data$Score))
  expect_true(all(res$Score[!is.na(res$Score)] %in%
                    data$Score[!is.na(data$Score)]))

  expect_s3_class(res$Date, "Date")
  expect_true(all(res$Date %in% data$Date))

  expect_true(all(is.na(res$Comment)))

  expect_type(res$Flag, "logical")
  expect_true(all(res$Flag %in% c(TRUE, FALSE)))
})

test_that("shuffle_data is reproducible with a seed", {
  data <- data.frame(
    Id = paste0("ID_", 1:5),
    Group = c("A", "B", "A", "B", "A"),
    Score = c(1, 2, 3, 4, 5),
    stringsAsFactors = FALSE
  )
  res1 <- shuffle_data(data, id = "Id", seed = 7)
  res2 <- shuffle_data(data, id = "Id", seed = 7)

  expect_equal(res1, res2)
})

test_that("shuffle_data preserves factor classes and levels", {
  data <- data.frame(
    Id = 1:4,
    Group = factor(c("a", "a", "b", "b"), levels = c("a", "b", "c"))
  )
  res <- shuffle_data(data, id = "Id", seed = 1)

  expect_s3_class(res$Group, "factor")
  expect_equal(levels(res$Group), c("a", "b", "c"))
  expect_true(all(as.character(res$Group) %in% c("a", "b")))
})

test_that("shuffle_data detects IDs but does not treat free text as ID", {
  data <- data.frame(
    Id = c("ID_001", "ID_002", "ID_003"),
    Group = c("A", "A", "B"),
    Comment = c(
      "This is a long unique comment one.",
      "This is a long unique comment two.",
      "This is a long unique comment three."
    ),
    stringsAsFactors = FALSE
  )
  res <- shuffle_data(data, seed = 1)

  expect_equal(res$Id, data$Id)
  expect_true(all(is.na(res$Comment)))
})

test_that("shuffle_data shuffles all columns with id = character(0)", {
  data <- data.frame(
    Id = c("ID_001", "ID_002", "ID_003"),
    Group = c("A", "B", "A"),
    stringsAsFactors = FALSE
  )
  res <- shuffle_data(data, id = character(0), seed = 1)

  expect_true(all(res$Id %in% data$Id))
  expect_true(all(res$Group %in% data$Group))
})

test_that("shuffle_data clears high-cardinality short text", {
  data <- data.frame(
    Id = 1:4,
    Code = c("alpha", "beta", "gamma", "delta"),
    stringsAsFactors = FALSE
  )
  res <- shuffle_data(data, id = "Id", seed = 1, max_categories = 2)

  expect_true(all(is.na(res$Code)))
})

test_that("shuffle_data leaves all-NA columns unchanged", {
  data <- data.frame(
    Id = 1:3,
    Empty = c(NA_character_, NA_character_, NA_character_),
    stringsAsFactors = FALSE
  )
  res <- shuffle_data(data, id = "Id", seed = 1)

  expect_true(all(is.na(res$Empty)))
})

test_that("shuffle_data reports per-column actions", {
  data <- data.frame(
    Id = paste0("ID_", 1:4),
    Group = c("A", "A", "B", "B"),
    Score = c(1, 2, 3, 4),
    Date = as.Date("2024-01-01") + 0:3,
    Comment = c(
      "This is a long free text comment one.",
      "This is a long free text comment two.",
      "This is a long free text comment three.",
      "This is a long free text comment four."
    ),
    stringsAsFactors = FALSE
  )
  res <- shuffle_data(data, id = "Id", seed = 1)
  actions <- attr(res, "shuffle_actions")

  expect_equal(actions$Variable, names(data))
  expect_equal(
    actions$Action,
    c(
      "Kept (ID)",
      "Resampled (categorical)",
      "Resampled (numeric)",
      "Resampled (date)",
      "Cleared (free text)"
    )
  )
})

test_that("shuffle_data validates its arguments", {
  data <- data.frame(Id = 1:3)

  expect_error(shuffle_data(as.matrix(data)), "data frame")
  expect_error(shuffle_data(data, id = "Unknown"), "Unknown ID")
  expect_error(shuffle_data(data, max_categories = 0), "positive integer")
  expect_error(shuffle_data(data, free_text_min_length = -1),
               "non-negative integer")
})
