test_that("check_contents describes sheets", {
  file <- system.file("extdata", "import_beispiel.xlsx",
                      package = "prepexcelb4R")
  res <- check_contents(file)

  expect_named(res, c("Sheet", "Sheet_Number", "Path", "File_Name",
                      "Column_Count", "Row_Count", "Upper_Left",
                      "Lower_Right"))
  expect_true("Tabelle1" %in% res$Sheet)
  expect_equal(res$Sheet_Number, seq_len(nrow(res)))

  row <- res[res$Sheet == "Tabelle1", ]
  expect_equal(row$Upper_Left, "A1")
  expect_gt(row$Column_Count, 0)
  expect_gt(row$Row_Count, 0)
})

test_that("check_contents handles empty sheets", {
  tmp <- file.path(tempdir(), "empty_sheet.xlsx")
  on.exit(unlink(tmp), add = TRUE)

  wb <- openxlsx::createWorkbook()
  openxlsx::addWorksheet(wb, "Empty")
  openxlsx::saveWorkbook(wb, tmp)

  res <- check_contents(tmp)
  expect_equal(nrow(res), 1)
  expect_equal(res$Column_Count, 0L)
  expect_equal(res$Row_Count, 0L)
  expect_true(is.na(res$Upper_Left))
})
