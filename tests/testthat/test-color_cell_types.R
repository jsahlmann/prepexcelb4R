test_that("color_cell_types writes a colored copy", {
  file <- system.file("extdata", "import_beispiel.xlsx",
                      package = "prepexcelb4R")
  tmp <- file.path(tempdir(), "colored_src.xlsx")
  on.exit(unlink(c(tmp, paste0(tools::file_path_sans_ext(tmp), "_colored.xlsx")),
                 force = TRUE), add = TRUE)
  file.copy(file, tmp)

  out <- color_cell_types(tmp, "Tabelle1")
  expect_true(file.exists(out))
  expect_match(out, "_colored\\.xlsx$")

  fills <- check_background_colors(out, "Tabelle1")
  expect_true(any(grepl("243B53", fills$Fill_Description)))
  expect_true(any(grepl("FFE0A3", fills$Fill_Description)))
  expect_true(any(grepl("ACDCF3", fills$Fill_Description)))
})

test_that("color_cell_types rejects unsupported files and unknown sheets", {
  file <- system.file("extdata", "import_beispiel.xlsx",
                      package = "prepexcelb4R")
  expect_error(color_cell_types(file, "Does_Not_Exist"), "Unknown worksheet")

  csv <- file.path(tempdir(), "not_a_workbook.csv")
  on.exit(unlink(csv), add = TRUE)
  writeLines("a,b", csv)
  expect_error(color_cell_types(csv), "xlsx")
})
