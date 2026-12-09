test_that("check_all returns a checklist with all checks", {
  file <- system.file("extdata", "import_beispiel_doppelte_spalte.xlsx",
                      package = "prepexcelb4R")
  res <- check_all(file, "Tabelle1")

  expect_equal(nrow(res), 14)
  expect_named(res, c("Ok", "Not_Ok", "Review", "Check", "Action"))
  expect_setequal(res$Check, c(
    "Merged cells", "Variable names", "Empty rows", "Empty columns",
    "Multiple types", "Excel error values", "Numbers or dates as text",
    "Leading zeros", "Missing value codes", "Whitespace", "Line breaks",
    "Comments", "Background colors", "Font colors"
  ))

  # Exactly one status is filled per row.
  filled <- rowSums(res[, c("Ok", "Not_Ok", "Review")] != "")
  expect_true(all(filled == 1))

  expect_equal(res$Not_Ok[res$Check == "Variable names"], "Not OK")
  expect_equal(res$Ok[res$Check == "Merged cells"], "OK")
})

test_that("check_all marks merged cells as Not OK", {
  file <- system.file("extdata", "import_beispiel_zellen_verbunden.xlsx",
                      package = "prepexcelb4R")
  res <- check_all(file, "Tabelle1")
  expect_equal(res$Not_Ok[res$Check == "Merged cells"], "Not OK")
})

test_that("check_all marks Excel error values as Not OK", {
  file <- system.file("extdata", "import_beispiel_excel_fehler.xlsx",
                      package = "prepexcelb4R")
  res <- check_all(file, "Tabelle1")
  expect_equal(res$Not_Ok[res$Check == "Excel error values"], "Not OK")
})

test_that("check_all marks empty rows and columns as Not OK", {
  file <- system.file("extdata", "import_beispiel_leerzeile.xlsx",
                      package = "prepexcelb4R")
  res <- check_all(file, "Tabelle1")
  expect_equal(res$Not_Ok[res$Check == "Empty rows"], "Not OK")

  file <- system.file("extdata", "import_beispiel_leerspalte.xlsx",
                      package = "prepexcelb4R")
  res <- check_all(file, "Tabelle1")
  expect_equal(res$Not_Ok[res$Check == "Empty columns"], "Not OK")
})

test_that("check_all marks line breaks as Not OK and whitespace as Review", {
  file <- system.file("extdata", "import_beispiel_leerzeichen_2.xlsx",
                      package = "prepexcelb4R")
  res <- check_all(file, "Tabelle1")
  expect_equal(res$Not_Ok[res$Check == "Line breaks"], "Not OK")
  expect_equal(res$Review[res$Check == "Whitespace"], "Review")
})

test_that("check_all marks suspicion checks as Review", {
  expectations <- list(
    c("import_beispiel_fuehrende_nullen.xlsx", "Leading zeros"),
    c("import_beispiel_zahlen_als_text.xlsx", "Numbers or dates as text"),
    c("missing_value_codes.xlsx", "Missing value codes"),
    c("import_beispiel_kommentar.xlsx", "Comments"),
    c("import_beispiel_farbig.xlsx", "Background colors"),
    c("import_beispiel_schriftfarbe.xlsx", "Font colors")
  )
  for (e in expectations) {
    file <- system.file("extdata", e[[1]], package = "prepexcelb4R")
    res <- check_all(file, "Tabelle1")
    expect_equal(res$Review[res$Check == e[[2]]], "Review",
                 info = paste("file:", e[[1]]))
  }
})

test_that("check_all reports all OK for the clean example file", {
  file <- system.file("extdata", "import_beispiel.xlsx",
                      package = "prepexcelb4R")
  res <- check_all(file, "Tabelle1")
  expect_true(all(res$Ok == "OK"))
})
