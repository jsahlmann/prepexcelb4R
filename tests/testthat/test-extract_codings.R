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
})

test_that("extract_codings returns an empty data frame without codings", {
  file <- system.file("extdata", "import_beispiel.xlsx",
                      package = "prepexcelb4R")
  res <- extract_codings(file, "Tabelle1")

  expect_equal(nrow(res), 0)
  expect_named(res, c("Variable", "Code", "Label"))
})
