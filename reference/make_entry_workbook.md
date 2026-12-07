# Generate Excel spreadsheet from codebook for data entry with constraints.

One codebook row per field. Bounds are inclusive and use "low to high".
category uses integer codes; category_text preserves text, including
"01". id/text range is an optional character count (5 = exactly 5, 1 to
80 = interval). integer/decimal/date/datetime require bounds. time
defaults to a whole day. required accepts TRUE/FALSE, yes/no or 1/0;
blank or absent means optional. key is one single or composite key. Each
date_order pair is (earlier, later). In Data, highlighted cells indicate
a missing required value, duplicate complete key, or reversed pair. An
empty row is unused. Fix flagged cells before export.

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

  Order

## Value

File name
