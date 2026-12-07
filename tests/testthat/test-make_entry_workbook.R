test_that("make_entry_workbook creates a data entry workbook", {
  codebook <- data.frame(
    variablename = c("USUBJID", "SEX", "WEIGHT", "VISIT"),
    `cell type` = c("id", "category", "decimal", "date"),
    coding = c("", "1=male; 2=female", "", ""),
    range = c("5", "", "40 to 120", "2020-01-01 to 2030-12-31"),
    required = c(TRUE, TRUE, FALSE, TRUE),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
  out <- file.path(tempdir(), "entry_basic.xlsx")
  on.exit(unlink(out), add = TRUE)

  res <- make_entry_workbook(codebook, out, n_entries = 10, key = "USUBJID")
  expect_equal(res, out)
  expect_true(file.exists(out))

  headers <- readxl::read_excel(out, sheet = "Data", col_names = FALSE,
                                n_max = 1, .name_repair = "minimal")
  expect_equal(as.character(unlist(headers[1, ])),
               c("USUBJID", "SEX", "WEIGHT", "VISIT"))
})

test_that("make_entry_workbook keeps padded category_text codes", {
  codebook <- data.frame(
    variablename = "CODE",
    `cell type` = "category_text",
    coding = "01=alpha; 02=beta",
    range = "",
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
  out <- file.path(tempdir(), "entry_cattext.xlsx")
  on.exit(unlink(out), add = TRUE)

  make_entry_workbook(codebook, out, n_entries = 5)

  lists <- readxl::read_excel(out, sheet = "Lists", col_names = FALSE,
                              col_types = "text", .name_repair = "minimal")
  expect_true("01" %in% as.character(unlist(lists)))
  expect_true("02" %in% as.character(unlist(lists)))
})

test_that("make_entry_workbook displays dates in ISO format", {
  codebook <- data.frame(
    variablename = c("VISIT", "STAMP"),
    `cell type` = c("date", "datetime"),
    coding = c("", ""),
    range = c("2020-01-01 to 2030-12-31",
              "2020-01-01 00:00 to 2030-12-31 23:59"),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
  out <- file.path(tempdir(), "entry_iso.xlsx")
  on.exit(unlink(out), add = TRUE)

  make_entry_workbook(codebook, out, n_entries = 5)

  wb <- openxlsx::loadWorkbook(out)
  vals <- vapply(wb$styleObjects, function(s) {
    paste(s$style$numFmt, collapse = " ")
  }, character(1))
  expect_true(any(grepl("yyyy&quot;-&quot;mm&quot;-&quot;dd", vals,
                        fixed = TRUE)))
  expect_false(any(grepl("&quot;.&quot;", vals, fixed = TRUE)))
})

test_that("make_entry_workbook validates inputs", {
  base <- data.frame(
    variablename = "A",
    `cell type` = "integer",
    coding = "",
    range = "0 to 10",
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
  out <- file.path(tempdir(), "entry_invalid.xlsx")
  on.exit(unlink(out), add = TRUE)

  expect_error(make_entry_workbook(base[, -1], out), "distinct columns")
  expect_error(make_entry_workbook(base, out, n_entries = 0), "entry rows")

  bad_type <- base
  bad_type$`cell type` <- "float"
  expect_error(make_entry_workbook(bad_type, out), "Unknown cell type")

  coding_on_noncat <- base
  coding_on_noncat$coding <- "1=a"
  expect_error(make_entry_workbook(coding_on_noncat, out), "coding only")

  range_on_cat <- base
  range_on_cat$`cell type` <- "category"
  range_on_cat$coding <- "1=a; 2=b"
  range_on_cat$range <- "0 to 10"
  expect_error(make_entry_workbook(range_on_cat, out), "range only")

  reversed <- base
  reversed$range <- "10 to 0"
  expect_error(make_entry_workbook(reversed, out), "reversed bounds")

  comma <- base
  comma$`cell type` <- "decimal"
  comma$range <- "0,5 to 1,5"
  out_comma <- file.path(tempdir(), "entry_comma.xlsx")
  on.exit(unlink(out_comma), add = TRUE)
  expect_silent(make_entry_workbook(comma, out_comma))

  mixed <- base
  mixed$`cell type` <- "decimal"
  mixed$range <- "1,000.5 to 2"
  expect_error(make_entry_workbook(mixed, out), "Invalid or reversed bounds")

  expect_error(make_entry_workbook(base, out, key = "NOPE"), "key columns")

  dates <- data.frame(
    variablename = c("A", "B"),
    `cell type` = c("date", "date"),
    coding = c("", ""),
    range = c("2020-01-01 to 2030-12-31", "2020-01-01 to 2030-12-31"),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
  expect_error(
    make_entry_workbook(dates, out, date_order = list(c("A", "B", "C"))),
    "date_order pair"
  )
  expect_error(
    make_entry_workbook(dates, out, date_order = list(c("A", "NOPE"))),
    "date_order pair"
  )
  expect_silent(
    make_entry_workbook(dates, out, date_order = list(c("A", "B")))
  )
})
