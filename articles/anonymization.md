# Worksheet: Anonymizing an Excel Table

## Introduction

This worksheet shows the anonymization workflow for an Excel table. It
assumes that the Excel file already passes all structural and formatting
checks described in the main worksheet. In particular, the first row
contains valid variable names, there are no merged cells or empty rows,
and each column has a consistent data type.

The workflow has three steps:

1.  Find the identifier columns that should be kept unchanged.
2.  Shuffle the remaining columns according to their data type.
3.  Write an anonymized copy of the Excel sheet.

The result is a statistical anonymization, not a guarantee against
re-identification. Review the shuffled workbook before sharing it.
Identifier columns are kept unchanged so that rows can still be linked;
remove them before sharing if they are not needed.

## Input data

The clean example workbook contains one table on the sheet `Tabelle1`.

``` r

data <- read_excel(
  data_file("import_beispiel.xlsx"),
  sheet = "Tabelle1"
)

data
```

    ## # A tibble: 10 × 7
    ##    USUBJID ICFDTC              ACTTRT      HEIGHT WEIGHT STDTC SCORE
    ##    <chr>   <dttm>              <chr>        <dbl>  <dbl> <chr> <dbl>
    ##  1 ID001   2022-03-01 00:00:00 Treatment A    170     65 01:00     1
    ##  2 ID002   2022-03-02 00:00:00 Treatment B    172     67 02:00     2
    ##  3 ID003   2022-03-03 00:00:00 Treatment A    174     69 03:00     2
    ##  4 ID004   2022-03-04 00:00:00 Treatment B    162     57 04:00     3
    ##  5 ID005   2022-03-05 00:00:00 Treatment A    169     64 05:00     0
    ##  6 ID006   2022-03-06 00:00:00 Treatment B    170     65 06:00     0
    ##  7 ID007   2022-03-07 00:00:00 Treatment A    172     67 07:00     1
    ##  8 ID008   2022-03-08 00:00:00 Treatment B    174     69 08:00     2
    ##  9 ID009   2022-03-09 00:00:00 Treatment A    162     57 09:00     3
    ## 10 ID010   2022-03-10 00:00:00 Treatment B    169     64 10:00     2

## Finding identifier columns

[`check_id_single()`](https://jsahlmann.github.io/prepexcelb4R/reference/check_id_single.md)
lists every column that has a unique value in each row and no missing
values.

``` r

check_id_single(data)
```

    ## Columns with a unique value in every row: 3

    ##   Variable     Class Unique_Values Missing_Values
    ## 1  USUBJID character            10              0
    ## 2   ICFDTC   POSIXct            10              0
    ## 3    STDTC character            10              0

The result contains `USUBJID`, but also `ICFDTC` and `STDTC`, because
those columns happen to be unique in this small example. The function
reports candidates; it does not know which column is the intended
identifier. For the anonymization below, `USUBJID` is chosen explicitly
as the identifier column.

[`check_id_multiple()`](https://jsahlmann.github.io/prepexcelb4R/reference/check_id_multiple.md)
checks whether a combination of variables is unique across all rows.
This is useful when no single column identifies a row.

``` r

check_id_multiple(data, c("USUBJID", "ACTTRT"))
```

    ## Selected variables uniquely identify each row: TRUE

    ##         Variables Row_Count Unique_Combinations Duplicated_Rows Missing_Rows Is_Unique
    ## 1 USUBJID, ACTTRT        10                  10               0            0      TRUE

A combination that contains duplicates is reported as not unique.

``` r

check_id_multiple(data, c("ACTTRT", "SCORE"))
```

    ## Selected variables uniquely identify each row: FALSE

    ##       Variables Row_Count Unique_Combinations Duplicated_Rows Missing_Rows Is_Unique
    ## 1 ACTTRT, SCORE        10                   7               3            0     FALSE

## Shuffling the data frame

[`shuffle_data()`](https://jsahlmann.github.io/prepexcelb4R/reference/shuffle_data.md)
keeps the identifier columns unchanged and fills every other column with
random values that preserve the column type and distribution:

- categorical and logical columns are resampled from the observed
  categories according to their frequencies;
- numeric and date columns are resampled from the observed values;
- free-text columns are cleared to `NA`;
- missing values keep their positions.

``` r

shuffled <- shuffle_data(data, id = "USUBJID", seed = 42)
```

    ## Columns shuffled (categorical: 2, numeric: 3, date: 1); free text cleared: 0; ID kept: 1; unchanged: 0

``` r

shuffled
```

    ## # A tibble: 10 × 7
    ##    USUBJID ICFDTC              ACTTRT      HEIGHT WEIGHT STDTC SCORE
    ##    <chr>   <dttm>              <chr>        <dbl>  <dbl> <chr> <dbl>
    ##  1 ID001   2022-03-01 00:00:00 Treatment A    162     69 02:00     0
    ##  2 ID002   2022-03-05 00:00:00 Treatment B    169     65 08:00     0
    ##  3 ID003   2022-03-01 00:00:00 Treatment A    169     64 02:00     2
    ##  4 ID004   2022-03-09 00:00:00 Treatment A    162     69 03:00     3
    ##  5 ID005   2022-03-10 00:00:00 Treatment B    172     57 08:00     2
    ##  6 ID006   2022-03-04 00:00:00 Treatment B    174     57 07:00     0
    ##  7 ID007   2022-03-02 00:00:00 Treatment B    174     65 01:00     0
    ##  8 ID008   2022-03-10 00:00:00 Treatment A    169     67 05:00     2
    ##  9 ID009   2022-03-01 00:00:00 Treatment A    170     64 10:00     1
    ## 10 ID010   2022-03-08 00:00:00 Treatment A    169     57 02:00     0

The attribute `shuffle_actions` records what happened to every column.

``` r

attr(shuffled, "shuffle_actions")
```

    ##   Variable     Class                  Action
    ## 1  USUBJID character               Kept (ID)
    ## 2   ICFDTC   POSIXct        Resampled (date)
    ## 3   ACTTRT character Resampled (categorical)
    ## 4   HEIGHT   numeric     Resampled (numeric)
    ## 5   WEIGHT   numeric     Resampled (numeric)
    ## 6    STDTC character Resampled (categorical)
    ## 7    SCORE   numeric     Resampled (numeric)

A text column is treated as free text when at least half of its
non-missing values are longer than `free_text_min_length` (default 20
characters) and more than half of the values are distinct. Text columns
with more than `max_categories` (default 10) distinct values that do not
look like free text are also cleared.

``` r

text_example <- data.frame(
  Id = c("ID_001", "ID_002", "ID_003"),
  Comment = c(
    "This is a long free text comment one.",
    "This is a long free text comment two.",
    "This is a long free text comment three."
  ),
  stringsAsFactors = FALSE
)

shuffle_data(text_example, id = "Id", seed = 42)
```

    ## Columns shuffled (categorical: 0, numeric: 0, date: 0); free text cleared: 1; ID kept: 1; unchanged: 0

    ##       Id Comment
    ## 1 ID_001    <NA>
    ## 2 ID_002    <NA>
    ## 3 ID_003    <NA>

## Writing an anonymized Excel sheet

[`shuffle_excel()`](https://jsahlmann.github.io/prepexcelb4R/reference/shuffle_excel.md)
performs the same steps directly on an `.xlsx` workbook. It reads one
sheet, shuffles the non-identifier columns, and writes a new workbook
containing only that sheet. The function prints a report with the action
taken for every column and returns the output path invisibly.

``` r

output <- tempfile(fileext = ".xlsx")

shuffle_excel(
  data_file("import_beispiel.xlsx"),
  sheet = "Tabelle1",
  output = output,
  id = "USUBJID",
  seed = 42
)
```

    ## Columns shuffled (categorical: 2, numeric: 3, date: 1); free text cleared: 0; ID kept: 1; unchanged: 0

    ## Anonymized workbook written to: /tmp/RtmpvtxXZi/file1d4c43762af5.xlsx

    ##  Variable     Class                  Action
    ##   USUBJID character               Kept (ID)
    ##    ICFDTC   POSIXct        Resampled (date)
    ##    ACTTRT character Resampled (categorical)
    ##    HEIGHT   numeric     Resampled (numeric)
    ##    WEIGHT   numeric     Resampled (numeric)
    ##     STDTC character Resampled (categorical)
    ##     SCORE   numeric     Resampled (numeric)

The written workbook can be read back for review.

``` r

read_excel(output, sheet = "Tabelle1")
```

    ## # A tibble: 10 × 7
    ##    USUBJID ICFDTC              ACTTRT      HEIGHT WEIGHT STDTC SCORE
    ##    <chr>   <dttm>              <chr>        <dbl>  <dbl> <chr> <dbl>
    ##  1 ID001   2022-03-01 00:00:00 Treatment A    162     69 02:00     0
    ##  2 ID002   2022-03-05 00:00:00 Treatment B    169     65 08:00     0
    ##  3 ID003   2022-03-01 00:00:00 Treatment A    169     64 02:00     2
    ##  4 ID004   2022-03-09 00:00:00 Treatment A    162     69 03:00     3
    ##  5 ID005   2022-03-10 00:00:00 Treatment B    172     57 08:00     2
    ##  6 ID006   2022-03-04 00:00:00 Treatment B    174     57 07:00     0
    ##  7 ID007   2022-03-02 00:00:00 Treatment B    174     65 01:00     0
    ##  8 ID008   2022-03-10 00:00:00 Treatment A    169     67 05:00     2
    ##  9 ID009   2022-03-01 00:00:00 Treatment A    170     64 10:00     1
    ## 10 ID010   2022-03-08 00:00:00 Treatment A    169     57 02:00     0

If `output` is omitted, the anonymized workbook is written next to the
input file with the suffix `_shuffled`. Existing output files are not
replaced unless `overwrite = TRUE`. Use the same `seed` to reproduce the
same shuffled values.

## Limitations

The shuffling preserves the empirical distribution of each column, but
it does not guarantee that a data set cannot be re-identified. In
particular, rare combinations of values, dates, or numeric measurements
can still be identifying. Review the result, remove identifier columns
if they are not needed, and consider additional measures for sensitive
data.
