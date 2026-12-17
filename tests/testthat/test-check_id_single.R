test_that("check_id_single finds columns with unique values", {
  data <- data.frame(
    Id = c("ID_001", "ID_002", "ID_003"),
    Group = c("A", "A", "B"),
    Score = c(1, 2, 2),
    With_NA = c("x", NA, "z"),
    stringsAsFactors = FALSE
  )
  res <- check_id_single(data)

  expect_equal(res$Variable, "Id")
  expect_equal(res$Class, "character")
  expect_equal(res$Unique_Values, 3L)
  expect_equal(res$Missing_Values, 0L)
})

test_that("check_id_single also finds unique numeric columns", {
  data <- data.frame(
    Id = c("ID_001", "ID_002", "ID_003"),
    Number = c(10, 20, 30),
    stringsAsFactors = FALSE
  )
  res <- check_id_single(data)

  expect_equal(res$Variable, c("Id", "Number"))
  expect_equal(res$Class, c("character", "numeric"))
})

test_that("check_id_single returns an empty data frame when none qualifies", {
  data <- data.frame(
    Group = c("A", "A", "B"),
    Score = c(1, 1, 2),
    stringsAsFactors = FALSE
  )
  res <- check_id_single(data)

  expect_equal(nrow(res), 0)
  expect_equal(
    names(res),
    c("Variable", "Class", "Unique_Values", "Missing_Values")
  )
})

test_that("check_id_single handles an empty data frame", {
  data <- data.frame(Id = character())
  res <- check_id_single(data)

  expect_equal(nrow(res), 0)
})
