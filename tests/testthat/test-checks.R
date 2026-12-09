test_that("check_variable_names detects duplicate and invalid names", {
  file <- system.file("extdata", "import_beispiel_doppelte_spalte.xlsx",
                      package = "prepexcelb4R")
  res <- check_variable_names(file, "Tabelle1")
  expect_true(any(res$Duplicate))

  file <- system.file("extdata", "import_beispiel_header_ungueltig.xlsx",
                      package = "prepexcelb4R")
  res <- check_variable_names(file, "Tabelle1")
  expect_equal(sum(res$Invalid), 2)
})

test_that("check_merged_cells finds merged ranges", {
  file <- system.file("extdata", "import_beispiel_zellen_verbunden.xlsx",
                      package = "prepexcelb4R")
  res <- check_merged_cells(file, "Tabelle1")
  expect_equal(nrow(res), 1)

  file <- system.file("extdata",
                      "import_beispiel_zellen_verbunden_zeile_1.xlsx",
                      package = "prepexcelb4R")
  res <- check_merged_cells(file, "Tabelle1")
  expect_equal(nrow(res), 2)
  expect_equal(sum(res$Variable_Row_Affected), 1)
})

test_that("check_data_types finds columns with multiple types", {
  file <- system.file("extdata", "import_beispiel_errors.xlsx",
                      package = "prepexcelb4R")
  res <- check_data_types(file, "Tabelle1", variable_row = 1,
                          data_start_row = 2)
  expect_equal(sum(res$Multiple_Types), 2)
})

test_that("check_comments finds comments", {
  file <- system.file("extdata", "import_beispiel_kommentar.xlsx",
                      package = "prepexcelb4R")
  res <- check_comments(file, "Tabelle1")
  expect_equal(nrow(res), 1)
})

test_that("check_background_colors finds filled cells", {
  file <- system.file("extdata", "import_beispiel_farbig.xlsx",
                      package = "prepexcelb4R")
  res <- check_background_colors(file, "Tabelle1")
  expect_equal(nrow(res), 2)
})

test_that("check_font_colors finds colored cells", {
  file <- system.file("extdata", "import_beispiel_schriftfarbe.xlsx",
                      package = "prepexcelb4R")
  res <- check_font_colors(file, "Tabelle1")
  # 77 cells with content; one blank cell (H1) is invisible and does
  # not count.
  expect_equal(nrow(res), 77)
})

test_that("check_excel_errors finds error values", {
  file <- system.file("extdata", "import_beispiel_excel_fehler.xlsx",
                      package = "prepexcelb4R")
  res <- check_excel_errors(file, "Tabelle1")
  expect_equal(nrow(res), 1)
})

test_that("check_numbers_dates_as_text finds suspects", {
  file <- system.file("extdata", "import_beispiel_zahlen_als_text.xlsx",
                      package = "prepexcelb4R")
  res <- check_numbers_dates_as_text(file, "Tabelle1", variable_row = 1,
                                     data_start_row = 2)
  expect_equal(sum(res$Suspicion), 1)
})

test_that("check_leading_zeros finds suspects", {
  file <- system.file("extdata", "import_beispiel_fuehrende_nullen.xlsx",
                      package = "prepexcelb4R")
  res <- check_leading_zeros(file, "Tabelle1", variable_row = 1)
  expect_equal(sum(res$Suspicion), 1)
})

test_that("check_empty_rows finds empty rows", {
  file <- system.file("extdata", "import_beispiel_leerzeile.xlsx",
                      package = "prepexcelb4R")
  res <- check_empty_rows(file, "Tabelle1", variable_row = 1)
  expect_equal(nrow(res), 1)

  file <- system.file("extdata", "import_beispiel_leerzeilen.xlsx",
                      package = "prepexcelb4R")
  res <- check_empty_rows(file, "Tabelle1", variable_row = 1)
  expect_equal(nrow(res), 2)
})

test_that("check_empty_columns finds empty columns", {
  file <- system.file("extdata", "import_beispiel_leerspalte.xlsx",
                      package = "prepexcelb4R")
  res <- check_empty_columns(file, "Tabelle1", variable_row = 1)
  expect_equal(nrow(res), 1)

  file <- system.file("extdata", "import_beispiel_leerspalten.xlsx",
                      package = "prepexcelb4R")
  res <- check_empty_columns(file, "Tabelle1", variable_row = 1)
  expect_equal(nrow(res), 2)

  file <- system.file("extdata",
                      "import_beispiel_leerspalte_mit_ueberschrift.xlsx",
                      package = "prepexcelb4R")
  res <- check_empty_columns(file, "Tabelle1", variable_row = 1)
  expect_equal(nrow(res), 0)
})

test_that("check_whitespace finds whitespace issues", {
  file <- system.file("extdata", "import_beispiel_leerzeichen_2.xlsx",
                      package = "prepexcelb4R")
  res <- check_whitespace(file, "Tabelle1", variable_row = 1)
  expect_equal(nrow(res), 2)
})

test_that("check_line_breaks finds line breaks", {
  file <- system.file("extdata", "import_beispiel_leerzeichen_2.xlsx",
                      package = "prepexcelb4R")
  res <- check_line_breaks(file, "Tabelle1", variable_row = 1)
  expect_equal(nrow(res), 1)
})
