test_that("check_missing_codes finds missing value codes", {
  file <- system.file("extdata", "missing_value_codes.xlsx",
                      package = "prepexcelb4R")
  res <- check_missing_codes(file, "Tabelle1")

  expect_equal(nrow(res), 2)
  expect_named(res, c("Variable", "Value", "Count", "Share", "Reason",
                      "Examples"))

  height <- res[res$Variable == "HEIGHT", ]
  expect_equal(height$Value, 999)
  expect_equal(height$Count, 4L)
  expect_equal(height$Share, 0.4)
  expect_equal(height$Reason, "Repeated digit; Extreme value")
  expect_equal(height$Examples, "B5; B6; B8; B10")

  weight <- res[res$Variable == "WEIGHT", ]
  expect_equal(weight$Value, -99)
  expect_equal(weight$Count, 3L)
  expect_equal(weight$Share, 0.3)
  expect_equal(weight$Reason, "Repeated digit")
  expect_equal(weight$Examples, "C4; C5; C10")
})

test_that("check_missing_codes reports nothing for clean data", {
  file <- system.file("extdata", "import_beispiel.xlsx",
                      package = "prepexcelb4R")
  res <- check_missing_codes(file, "Tabelle1")

  expect_equal(nrow(res), 0)
  expect_named(res, c("Variable", "Value", "Count", "Share", "Reason",
                      "Examples"))
})

test_that("check_missing_codes flags a single extreme value", {
  tmp <- file.path(tempdir(), "single_extreme.xlsx")
  on.exit(unlink(tmp), add = TRUE)

  df <- data.frame(A = c(160, 170, 165, 999, 175, 180, 168, 172))
  openxlsx::write.xlsx(df, tmp, sheetName = "Sheet1")

  res <- check_missing_codes(tmp, "Sheet1")
  expect_equal(nrow(res), 1)
  expect_equal(res$Value, 999)
  expect_equal(res$Reason, "Extreme value")
  expect_equal(res$Count, 1L)
})

test_that("check_missing_codes ignores legitimate count data", {
  tmp <- file.path(tempdir(), "count_data.xlsx")
  on.exit(unlink(tmp), add = TRUE)

  df <- data.frame(A = c(0, 1, 2, 3, 0, 2, 1, 2, 0, 2, 3, 1))
  openxlsx::write.xlsx(df, tmp, sheetName = "Sheet1")

  res <- check_missing_codes(tmp, "Sheet1")
  expect_equal(nrow(res), 0)
})

test_that("check_missing_codes flags a deviant value in a constant column", {
  tmp <- file.path(tempdir(), "constant_column.xlsx")
  on.exit(unlink(tmp), add = TRUE)

  df <- data.frame(A = c(5, 5, 5, 5, 5, 999))
  openxlsx::write.xlsx(df, tmp, sheetName = "Sheet1")

  res <- check_missing_codes(tmp, "Sheet1")
  expect_equal(nrow(res), 1)
  expect_equal(res$Value, 999)
  expect_equal(res$Reason, "Extreme value")
})

test_that("check_missing_codes validates the row arguments", {
  file <- system.file("extdata", "missing_value_codes.xlsx",
                      package = "prepexcelb4R")
  expect_error(check_missing_codes(file, "Tabelle1", variable_row = 0),
               "positive integer")
  expect_error(
    check_missing_codes(file, "Tabelle1", variable_row = 2,
                        data_start_row = 2),
    "after the variable row"
  )
})
