# Shuffle an Excel sheet for anonymization

Reads one worksheet from an .xlsx workbook, shuffles the non-identifier
columns with \[shuffle_data()\], and writes an anonymized .xlsx workbook
containing only the selected sheet. The function prints a report with
the action taken for every column.

## Usage

``` r
shuffle_excel(
  file,
  sheet = 1,
  output = NULL,
  id = NULL,
  seed = NULL,
  max_categories = 10,
  free_text_min_length = 20,
  overwrite = FALSE
)
```

## Arguments

- file:

  Path to an .xlsx workbook.

- sheet:

  One worksheet name or one-based worksheet position.

- output:

  Path for the anonymized .xlsx workbook. If \`NULL\` (default), the
  file is written next to the input file with the suffix \`\_shuffled\`.

- id:

  Character vector with the names of the identifier columns that are
  kept unchanged. If \`NULL\` (default), columns that uniquely identify
  each row are detected with \[check_id_single()\] and kept unchanged;
  columns that look like free text are not treated as identifiers. Pass
  \`id\` explicitly if unique measurement columns should be shuffled.
  Use \`character(0)\` to shuffle all columns.

- seed:

  Optional seed for reproducible results.

- max_categories:

  Maximum number of distinct non-missing values for a text or factor
  column to be treated as categorical. Defaults to 10.

- free_text_min_length:

  Minimum length (number of characters) for the free-text heuristic.
  Defaults to 20.

- overwrite:

  Logical; if \`TRUE\`, replace an existing output file. Defaults to
  \`FALSE\`.

## Value

Invisibly, the path to the written workbook. The per-column actions are
printed to the console.

## Details

The output is a statistical anonymization, not a guarantee against
re-identification. Review the shuffled workbook before sharing it.

## Examples

``` r
data <- data.frame(
  Id = c("ID_001", "ID_002", "ID_003", "ID_004"),
  Group = c("A", "A", "B", "B"),
  Score = c(10, 20, 30, 40),
  Comment = c(
    "This is a long free text comment.",
    "Another long free text comment.",
    "A third long free text comment.",
    "A fourth long free text comment."
  ),
  stringsAsFactors = FALSE
)
input <- tempfile(fileext = ".xlsx")
output <- tempfile(fileext = ".xlsx")
openxlsx::write.xlsx(data, input, sheetName = "Data")
shuffle_excel(input, "Data", output, id = "Id", seed = 42)
#> Columns shuffled (categorical: 1, numeric: 1, date: 0); free text cleared: 1; ID kept: 1; unchanged: 0
#> Anonymized workbook written to: /tmp/Rtmpl7GEod/file1b645def4661.xlsx
#>  Variable     Class                  Action
#>        Id character               Kept (ID)
#>     Group character Resampled (categorical)
#>     Score   numeric     Resampled (numeric)
#>   Comment character     Cleared (free text)
```
