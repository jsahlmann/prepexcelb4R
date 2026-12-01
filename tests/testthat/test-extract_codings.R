test_that("extract_codings extracts codes and labels", {
  file <- system.file("extdata", "data_with_codes.xlsx",
                      package = "prepexcelb4R")
  res <- extract_codings(file, "Tabelle1")

  expect_equal(nrow(res), 7)
  expect_setequal(unique(res$Variable), c("Gender", "Side", "Surditas"))
  expect_equal(res$Code[res$Variable == "Gender"], c(1, 2, 3))
  expect_equal(res$Label[res$Variable == "Gender"],
               c("female", "male", "diverse"))
  expect_equal(res$Label[res$Variable == "Side"], c("l", "r"))
  expect_equal(res$Label[res$Variable == "Surditas"],
               c("one-sided", "two-sided"))
  expect_false(any(res$Duplicate))
})

test_that("extract_codings flags duplicate codes", {
  tmp <- file.path(tempdir(), "data_with_duplicate_codes.xlsx")
  on.exit(unlink(tmp), add = TRUE)

  df <- data.frame(
    Gender = c("1=female, 1=male", "1", "2"),
    Age = c(NA, 32, 45)
  )
  openxlsx::write.xlsx(df, tmp, sheetName = "Sheet1")

  res <- extract_codings(tmp, "Sheet1")
  expect_equal(nrow(res), 2)
  expect_true(all(res$Duplicate))
  expect_equal(res$Label, c("female", "male"))
})

test_that("extract_codings reads codings from a different row", {
  tmp <- file.path(tempdir(), "data_coding_row_3.xlsx")
  on.exit(unlink(tmp), add = TRUE)

  df <- data.frame(
    Gender = c(NA, "1=female, 2=male", "1", "2"),
    Age = c(NA, NA, 32, 45)
  )
  openxlsx::write.xlsx(df, tmp, sheetName = "Sheet1")

  res <- extract_codings(tmp, "Sheet1", coding_row = 3)
  expect_equal(nrow(res), 2)
  expect_equal(res$Code, c(1, 2))
})

test_that("extract_codings returns an empty data frame without codings", {
  file <- system.file("extdata", "data_without_codes.xlsx",
                      package = "prepexcelb4R")
  res <- extract_codings(file, "Tabelle1")

  expect_equal(nrow(res), 0)
  expect_named(res, c("Variable", "Code", "Label", "Duplicate"))
})
