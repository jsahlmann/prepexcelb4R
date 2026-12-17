test_that("check_id_multiple detects duplicated combinations", {
  data <- data.frame(
    Site = c("A", "A", "B", "B"),
    Visit = c(1, 2, 1, 1),
    stringsAsFactors = FALSE
  )
  res <- check_id_multiple(data, c("Site", "Visit"))

  expect_equal(res$Variables, "Site, Visit")
  expect_equal(res$Row_Count, 4L)
  expect_equal(res$Unique_Combinations, 3L)
  expect_equal(res$Duplicated_Rows, 1L)
  expect_equal(res$Missing_Rows, 0L)
  expect_false(res$Is_Unique)
})

test_that("check_id_multiple confirms unique combinations", {
  data <- data.frame(
    Site = c("A", "A", "B", "B"),
    Visit = c(1, 2, 1, 2),
    stringsAsFactors = FALSE
  )
  res <- check_id_multiple(data, c("Site", "Visit"))

  expect_equal(res$Unique_Combinations, 4L)
  expect_equal(res$Duplicated_Rows, 0L)
  expect_equal(res$Missing_Rows, 0L)
  expect_true(res$Is_Unique)
})

test_that("check_id_multiple flags missing values", {
  data <- data.frame(
    Site = c("A", NA),
    Visit = c(1, 2),
    stringsAsFactors = FALSE
  )
  res <- check_id_multiple(data, c("Site", "Visit"))

  expect_equal(res$Missing_Rows, 1L)
  expect_false(res$Is_Unique)
})

test_that("check_id_multiple validates variables", {
  data <- data.frame(Site = c("A", "B"))

  expect_error(check_id_multiple(data, character()), "non-empty")
  expect_error(check_id_multiple(data, "Unknown"), "Unknown variables")
})
