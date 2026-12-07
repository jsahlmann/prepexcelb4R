# Generate Excel spreadsheet from codebook for data entry with constraints.

One codebook row per field. Bounds are inclusive and use "low to high".
category uses integer codes; category_text preserves text, including
"01". id/text range is an optional character count (5 = exactly 5, 1 to
80 = interval). integer/decimal/date/datetime require bounds; decimal
bounds accept "." or "," as decimal separator. time defaults to a whole
day. Dates and datetimes are displayed in ISO format (YYYY-MM-DD).
required accepts TRUE/FALSE, yes/no or 1/0; blank or absent means
optional. key is one single or composite key. Each date_order pair is
(earlier, later). In Data, highlighted cells indicate a missing required
value, duplicate complete key, or reversed pair. An empty row is unused.
Fix flagged cells before export.

## Usage

``` r
make_entry_workbook(
  codebook,
  file,
  n_entries = 1000L,
  overwrite = FALSE,
  key = character(),
  date_order = list()
)
```

## Arguments

- codebook:

  Data frame with variable information and coding lists.

- file:

  Path and name of output file.

- n_entries:

  Number of expected entries (rows) for data entry.

- overwrite:

  Overwrite existing file.

- key:

  Set of variables which make a row unique.

- date_order:

  List of variable pairs (earlier, later) whose order is checked in the
  Data sheet.

## Value

Invisibly, the path of the created workbook.

## Examples

``` r
codebook <- data.frame(
  variablename = c("USUBJID", "SEX", "WEIGHT", "VISIT"),
  `cell type` = c("id", "category", "decimal", "date"),
  coding = c("", "1=male; 2=female", "", ""),
  range = c("5", "", "40 to 120", "2020-01-01 to 2030-12-31"),
  required = c(TRUE, TRUE, FALSE, TRUE),
  check.names = FALSE
)
out <- file.path(tempdir(), "entry_workbook.xlsx")
make_entry_workbook(codebook, out, n_entries = 100, key = "USUBJID")
unlink(out)
```
