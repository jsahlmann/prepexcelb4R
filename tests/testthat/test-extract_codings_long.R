test_that("extract_codings_long converts coded variables to factors", {
  codebook <- system.file("extdata", "codes_without_data_long.xlsx",
                          package = "prepexcelb4R")
  data <- data.frame(
    Id = c("ID_001", "ID_002"),
    Gender = c("1", "2"),
    Age = c(32, 23),
    Side = c("1", "2"),
    Surditas = c("1", "2"),
    stringsAsFactors = FALSE
  )
  res <- extract_codings_long(data, codebook, "Tabelle1")

  expect_equal(names(res), c("Gender", "Gender_fct", "Side", "Side_fct",
                             "Surditas", "Surditas_fct", "Id", "Age"))
  expect_s3_class(res$Gender_fct, "factor")
  expect_equal(levels(res$Gender_fct), c("female", "male", "diverse"))
  expect_equal(as.character(res$Gender_fct), c("female", "male"))
  expect_equal(as.character(res$Side_fct), c("left", "right"))
  expect_equal(as.character(res$Surditas_fct), c("one-sided", "two-sided"))
})

test_that("extract_codings_long leaves variables without coding unchanged", {
  codebook <- system.file("extdata", "codes_without_data_long.xlsx",
                          package = "prepexcelb4R")
  data <- data.frame(Id = c("ID_001", "ID_002"))
  res <- extract_codings_long(data, codebook, "Tabelle1")

  expect_equal(names(res), "Id")
  expect_equal(res$Id, c("ID_001", "ID_002"))
})

test_that("extract_codings_long supports a custom separator", {
  tmp <- file.path(tempdir(), "codebook_colon.xlsx")
  on.exit(unlink(tmp), add = TRUE)

  df <- data.frame(
    Gender = c("1 : female", "2:male", NA),
    Age = c(NA, NA, NA)
  )
  openxlsx::write.xlsx(df, tmp, sheetName = "Sheet1")

  data <- data.frame(Gender = c("1", "2"))
  res <- extract_codings_long(data, tmp, "Sheet1", separator = ":")

  expect_equal(as.character(res$Gender_fct), c("female", "male"))
  expect_equal(levels(res$Gender_fct), c("female", "male"))
})

test_that("extract_codings_long stops on duplicated codes", {
  tmp <- file.path(tempdir(), "codebook_dup.xlsx")
  on.exit(unlink(tmp), add = TRUE)

  df <- data.frame(
    Gender = c("1 -> female", "1 -> male", NA),
    Age = c(NA, NA, NA)
  )
  openxlsx::write.xlsx(df, tmp, sheetName = "Sheet1")

  data <- data.frame(Gender = c("1", "2"))
  expect_error(
    extract_codings_long(data, tmp, "Sheet1"),
    "Duplicated codes"
  )
})
