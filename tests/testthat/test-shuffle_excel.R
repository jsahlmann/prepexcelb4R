test_that("shuffle_excel writes an anonymized workbook", {
  data <- data.frame(
    Id = paste0("ID_", 1:6),
    Group = c("A", "A", "B", "B", "C", "C"),
    Score = c(1, 2, 3, 4, 5, NA),
    Date = as.Date("2024-01-01") + 0:5,
    Comment = c(
      "This is a long free text comment one.",
      "This is a long free text comment two.",
      "This is a long free text comment three.",
      "This is a long free text comment four.",
      "This is a long free text comment five.",
      "This is a long free text comment six."
    ),
    Flag = c(TRUE, FALSE, TRUE, FALSE, TRUE, FALSE),
    stringsAsFactors = FALSE
  )
  input <- file.path(tempdir(), "shuffle_input.xlsx")
  output <- file.path(tempdir(), "shuffle_output.xlsx")
  on.exit(unlink(c(input, output), force = TRUE), add = TRUE)
  openxlsx::write.xlsx(data, input, sheetName = "Data")

  printed <- capture.output(
    res <- shuffle_excel(input, "Data", output, id = "Id", seed = 42)
  )

  expect_true(file.exists(res))
  expect_equal(normalizePath(output, winslash = "/"), res)
  expect_true(any(grepl("Kept \\(ID\\)", printed)))
  expect_true(any(grepl("Cleared \\(free text\\)", printed)))

  back <- readxl::read_excel(output, sheet = "Data")
  expect_equal(back$Id, data$Id)
  expect_true(all(back$Group %in% c("A", "B", "C")))
  expect_equal(is.na(back$Score), is.na(data$Score))
  expect_true(all(back$Score[!is.na(back$Score)] %in%
                    data$Score[!is.na(data$Score)]))
  expect_s3_class(back$Date, "POSIXt")
  expect_true(all(as.Date(back$Date) %in% data$Date))
  expect_true(all(is.na(back$Comment)))
  expect_type(back$Flag, "logical")
})

test_that("shuffle_excel uses the default output name and checks overwrite", {
  data <- data.frame(
    Id = c("ID_001", "ID_002", "ID_003"),
    Group = c("A", "A", "B"),
    stringsAsFactors = FALSE
  )
  input <- file.path(tempdir(), "shuffle_default.xlsx")
  default_out <- paste0(tools::file_path_sans_ext(input), "_shuffled.xlsx")
  on.exit(unlink(c(input, default_out), force = TRUE), add = TRUE)
  openxlsx::write.xlsx(data, input, sheetName = "Data")

  capture.output(res <- shuffle_excel(input, 1, id = "Id", seed = 1))
  expect_equal(res, normalizePath(default_out, winslash = "/"))
  expect_true(file.exists(default_out))

  expect_error(
    shuffle_excel(input, 1, id = "Id", seed = 1),
    "already exists"
  )
  capture.output(
    shuffle_excel(input, 1, id = "Id", seed = 1, overwrite = TRUE)
  )
})

test_that("shuffle_excel validates files, sheets, and output paths", {
  data <- data.frame(Id = 1:3, Group = c("A", "B", "A"))
  input <- file.path(tempdir(), "shuffle_validate.xlsx")
  on.exit(unlink(input), add = TRUE)
  openxlsx::write.xlsx(data, input, sheetName = "Data")

  expect_error(shuffle_excel(input, "Does_Not_Exist"), "Unknown worksheet")
  expect_error(shuffle_excel(input, 1, output = "out.csv"), "xlsx")

  csv <- file.path(tempdir(), "not_a_workbook.csv")
  on.exit(unlink(csv), add = TRUE)
  writeLines("a,b", csv)
  expect_error(shuffle_excel(csv), "xlsx")
})
