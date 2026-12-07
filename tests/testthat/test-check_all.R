test_that("check_all returns a checklist", {
  file <- system.file("extdata", "import_beispiel_doppelte_spalte.xlsx",
                      package = "prepexcelb4R")
  res <- check_all(file, "Tabelle1")

  expect_equal(nrow(res), 3)
  expect_named(res, c("Ok", "Not_Ok", "Check", "Action"))
  expect_equal(res$Check,
               c("Merged cells", "Variable names", "Multiple types"))
  expect_equal(res$Not_Ok[res$Check == "Variable names"], "Not OK")
  expect_equal(res$Ok[res$Check == "Merged cells"], "OK")
})

test_that("check_all works with exactly one merged range", {
  file <- system.file("extdata", "import_beispiel_zellen_verbunden.xlsx",
                      package = "prepexcelb4R")
  res <- check_all(file, "Tabelle1")

  expect_equal(nrow(res), 3)
  expect_equal(res$Not_Ok[res$Check == "Merged cells"], "Not OK")
})
