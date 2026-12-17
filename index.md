# Package **prepexcelb4R**

![Project logo for prepexcelb4R](reference/figures/logo.png)

**prepexcelb4R** is an R package with checks for structural and
formatting problems in Excel files before importing them into R. The
examples use a file with the sheet “Tabelle1” and variable names in
row 1. Adjust the file path, sheet, and row numbers to match your file.

# Prerequisites

The functions use the packages `readxl`, `openxlsx`, and `tidyxl`. These
are installed automatically together with the package.

Install the package from the source directory:

``` r

library(devtools)
install_github("jsahlmann/prepexcelb4R")
```

After
[`library(prepexcelb4R)`](https://jsahlmann.github.io/prepexcelb4R/) all
check functions are available.

The package comes with example files. For the examples, you can define
the file path and sheet once:

``` r

file <- system.file("extdata", "import_beispiel.xlsx", package = "prepexcelb4R")
sheet <- "Tabelle1"
```

You can also define the path to the Excel file with relative path
depending on your project structure.

For functions with `variable_row`, specify the Excel row containing the
column names. `data_start_row` refers to the first data row. Where no
default value is given, the parameter is required in the function.

# Quickstart

If you want to perform a quick check of your Excel spreadsheet, use the
function
[`check_all()`](https://jsahlmann.github.io/prepexcelb4R/reference/check_all.md).

``` r

check_all(
  file, 
  sheet,
  variable_row = 1,
  data_start_row = 2
)
```

You get an the result of some tests in tabular form which give you a
good overview whether there are any problems with the import.

For each of the tests which show a failed test result, you can use the
specific test for the detail as an iterative process during the editing
of the Excel spreadsheet.

If you are not sure which sheets contain data and how they can be
referenced, use the
[`check_contents()`](https://jsahlmann.github.io/prepexcelb4R/reference/check_contents.md)
function.

``` r

check_contents(
  file
)
```

This function returns a data frame with the sheet name, the sheet number
and the range which containts data.

# Checks

With the following functions you can check individual aspects of your
Excel spreadsheet.

## Checking variable names

[`check_variable_names()`](https://jsahlmann.github.io/prepexcelb4R/reference/check_variable_names.md)
counts invalid R names and duplicate names. The output contains one row
per Excel column as well as flags for invalid and duplicate names.

``` r

check_variable_names(file, sheet, variable_row = 1)
```

## Finding merged cells

[`check_merged_cells()`](https://jsahlmann.github.io/prepexcelb4R/reference/check_merged_cells.md)
lists the merged cell ranges in the sheet and marks whether a range
touches the variable row. The check uses `openxlsx`.

``` r

check_merged_cells(file, sheet, variable_row = 1)
```

## Checking for different data types per variable

[`check_data_types()`](https://jsahlmann.github.io/prepexcelb4R/reference/check_data_types.md)
counts, per variable, the non-empty values of the detected types, such
as text, numeric values, date values, and logical values.
`Multiple_Types` is TRUE if a column contains more than one type.

``` r

check_data_types(
  file, 
  sheet,
  variable_row = 1,
  data_start_row = 2
)
```

## Reading comments

[`check_comments()`](https://jsahlmann.github.io/prepexcelb4R/reference/check_comments.md)
lists the cell address, author, and comment text. The author is output
separately from the comment text.

``` r

check_comments(file, sheet)
```

## Finding deviating cell fills

[`check_background_colors()`](https://jsahlmann.github.io/prepexcelb4R/reference/check_background_colors.md)
finds cells with a direct fill and outputs the cell address, fill
description, foreground color, and background color. With a solid fill,
`fgColor` corresponds to the visible cell color. Conditional formatting
is not detected.

``` r

check_background_colors(file, sheet)
```

## Finding font colors

[`check_font_colors()`](https://jsahlmann.github.io/prepexcelb4R/reference/check_font_colors.md)
lists cells with an explicit font color. If you only want to see
deviations from black, you can subsequently filter black entries out of
the result.

``` r

check_font_colors(file, sheet)
```

## Finding Excel error values

[`check_excel_errors()`](https://jsahlmann.github.io/prepexcelb4R/reference/check_excel_errors.md)
shows cell addresses and stored Excel error values such as `#N/A`,
`#VALUE!`, or `#REF!`. Text that merely looks like an error value is not
recognized as an Excel error.

``` r

check_excel_errors(file, sheet)
```

## Checking numbers and dates stored as text

[`check_numbers_dates_as_text()`](https://jsahlmann.github.io/prepexcelb4R/reference/check_numbers_dates_as_text.md)
searches column by column for text values that look like numbers or
common date formats. The output contains the number of hits, a suspicion
flag, and examples. These are hints for manual review; identifiers such
as “00123” may be text intentionally.

``` r

check_numbers_dates_as_text(
  file, sheet,
  variable_row = 1,
  data_start_row = 2
)
```

## Checking leading zeros

[`check_leading_zeros()`](https://jsahlmann.github.io/prepexcelb4R/reference/check_leading_zeros.md)
distinguishes text values such as “00123” from numeric cells with a
format such as `00000`, which only displays zeros in Excel. The output
summarizes the hits per variable.

``` r

check_leading_zeros(
  file, sheet,
  variable_row = 1,
  data_start_row = 2
)
```

## Checking for missing value codes

[`check_missing_codes()`](https://jsahlmann.github.io/prepexcelb4R/reference/check_missing_codes.md)
searches the numeric columns for values that are used as codes for
missing values, such as 999 or -99. Such codes corrupt statistics when
the data are imported without correction. The check is a warning
heuristic; a flagged value can also be a real measurement and must be
reviewed.

A value is reported when at least one of the following applies: the
digits of the value (sign and decimal separator ignored) are all
identical — with at least three digits it must occur at least twice,
with two digits at least three times — or the value lies more than ten
times the range of the remaining values beyond their maximum or below
their minimum. The output contains one row per suspicious value with the
columns `Variable`, `Value`, `Count`, `Share`, `Reason`, and `Examples`.

``` r

check_missing_codes(
  file, sheet,
  variable_row = 1,
  data_start_row = 2
)
```

## Finding empty rows

[`check_empty_rows()`](https://jsahlmann.github.io/prepexcelb4R/reference/check_empty_rows.md)
finds completely empty rows within the data area, limited to the columns
between the first and last header. Empty trailing rows after the last
content cannot be detected without knowing the end of the table.

``` r

check_empty_rows(
  file, sheet,
  variable_row = 1,
  data_start_row = 2
)
```

## Finding completely empty columns

[`check_empty_columns()`](https://jsahlmann.github.io/prepexcelb4R/reference/check_empty_columns.md)
lists the columns that are completely empty both in the variable row and
in the data area. The result contains the Excel column number; if no
column name is present, a substitute name such as `Column_3` appears.

``` r

check_empty_columns(
  file, sheet,
  variable_row = 1,
  data_start_row = 2
)
```

For both empty checks, the shared helper function `.read_check_area()`
is called internally.

## Finding conspicuous whitespace

[`check_whitespace()`](https://jsahlmann.github.io/prepexcelb4R/reference/check_whitespace.md)
checks variable names and text values for leading or trailing spaces as
well as non-breaking spaces. The result contains the cell address,
variable, cell content, and the issue found.

``` r

check_whitespace(
  file, sheet,
  variable_row = 1,
  data_start_row = 2
)
```

## Finding line breaks in cells

[`check_line_breaks()`](https://jsahlmann.github.io/prepexcelb4R/reference/check_line_breaks.md)
finds line breaks within variable names or text values. In the result,
line breaks in the cell content are made visible as `<LF>` or `<CR>`.

``` r

check_line_breaks(
  file, sheet,
  variable_row = 1,
  data_start_row = 2
)
```

# Helper functions for codebooks

## Extracting variable codings

[`extract_codings()`](https://jsahlmann.github.io/prepexcelb4R/reference/extract_codings.md)
reads coding information from an Excel file in which the first row
contains the variable names and a later row contains the codings, for
example `1=female, 2=male, 3=diverse`. The result is a data frame in
long format with the columns `Variable`, `Code`, `Label`, and
`Duplicate`.

Codes must be numeric, and labels must not contain commas or semicolons.
Variables without a coding are not included in the result. Codes that
occur more than once for the same variable are flagged in `Duplicate`.

``` r

extract_codings(file, sheet, coding_row = 2)
```

## Extracting codings in long format

[`extract_codings_long()`](https://jsahlmann.github.io/prepexcelb4R/reference/extract_codings_long.md)
reads a codebook in long format from an Excel file: the first row
contains the variable names, the following rows contain the code and the
label separated by a separator (default `->`), for example
`1 -> female`. The number of rows can differ between variables.
Variables of a data frame with a coding are converted to factors; the
coded variables are moved to the front of the data frame, each followed
by its factor column with the suffix `_fct`.

Code and label are trimmed on both sides. Entries without the separator
are ignored. The separator is interpreted literally, not as a regular
expression. Codes that occur more than once for the same variable lead
to an error.

``` r

extract_codings_long(data, file, sheet, separator = "->")
```

# Anonymizing data

## Finding identifier columns

[`check_id_single()`](https://jsahlmann.github.io/prepexcelb4R/reference/check_id_single.md)
checks every column of a data frame for a unique value in each row. A
column qualifies when it has no missing values and no duplicated values.
The result lists the qualifying columns with their class, number of
unique values, and number of missing values.

``` r

check_id_single(data)
```

[`check_id_multiple()`](https://jsahlmann.github.io/prepexcelb4R/reference/check_id_multiple.md)
checks whether a selection of variables together form a unique key. The
result reports the number of rows, unique combinations, duplicated rows,
and rows with missing values, as well as the logical `Is_Unique`.

``` r

check_id_multiple(data, c("Site", "Visit"))
```

## Shuffling data

[`shuffle_data()`](https://jsahlmann.github.io/prepexcelb4R/reference/shuffle_data.md)
replaces the values of non-identifier columns with random values that
preserve the column type and distribution. Identifier columns are kept
unchanged. Logical and limited categorical columns are filled with
random draws from the observed categories proportional to their
frequencies; numeric and date columns are filled with random draws from
the observed non-missing values. Free-text columns are cleared to `NA`;
a column is treated as free text when at least half of its values are
longer than 20 characters and more than half are distinct. Missing
values keep their positions.

``` r

shuffle_data(data, id = "Id", seed = 42)
```

If `id` is `NULL`, columns that uniquely identify each row are detected
with
[`check_id_single()`](https://jsahlmann.github.io/prepexcelb4R/reference/check_id_single.md)
and kept unchanged; columns that look like free text are not treated as
identifiers. Pass `id` explicitly if unique measurement columns should
be shuffled. Use `id = character(0)` to shuffle all columns.

The returned data frame has an attribute `shuffle_actions` with one row
per column and the columns `Variable`, `Class`, and `Action`, describing
whether the column was kept, resampled, cleared, or left unchanged.

## Shuffling an Excel sheet

[`shuffle_excel()`](https://jsahlmann.github.io/prepexcelb4R/reference/shuffle_excel.md)
reads one worksheet from an `.xlsx` workbook, shuffles the
non-identifier columns with
[`shuffle_data()`](https://jsahlmann.github.io/prepexcelb4R/reference/shuffle_data.md),
and writes an anonymized `.xlsx` workbook containing only the selected
sheet. By default the output is written next to the input file with the
suffix `_shuffled`. The function prints a per-column report and returns
the output path invisibly. Existing output files are not replaced unless
`overwrite = TRUE`.

``` r

shuffle_excel(file, sheet = "Tabelle1", output = "anonymized.xlsx",
              id = "Id", seed = 42)
```

The result is a statistical anonymization, not a guarantee against
re-identification. Review the shuffled workbook before sharing it.

# Overview checks and further helpers

## Combined checklist

[`check_all()`](https://jsahlmann.github.io/prepexcelb4R/reference/check_all.md)
performs all 14 checks in one run. The result is a checklist with one
row per check and the columns `Ok`, `Not_Ok`, `Review`, `Check`, and
`Action`; exactly one status column is filled per row.

Checks whose findings break the import or corrupt the data are marked
`Not OK`: merged cells, invalid or duplicate variable names, empty rows,
empty columns, multiple data types per column, Excel error values, and
line breaks within cells.

Checks whose findings may be intentional are marked `Review`: numbers or
dates as text, leading zeros, missing value codes, whitespace, comments,
background colors, and font colors (black does not count). The checklist
gives a global signal per check without the details; run the individual
check functions to see the details.

``` r

check_all(file, sheet, variable_row = 1, data_start_row = 2)
```

## Contents of a workbook

[`check_contents()`](https://jsahlmann.github.io/prepexcelb4R/reference/check_contents.md)
shows, for every sheet of the workbook, the number of used columns and
rows as well as the upper left and lower right used cells. Values and
formulas count as used.

``` r

check_contents(file)
```

## Coloring cells by data type

[`color_cell_types()`](https://jsahlmann.github.io/prepexcelb4R/reference/color_cell_types.md)
writes a copy of the workbook named `<original>_colored.xlsx` in which
the cells are colored by their Excel data type: header (dark navy), text
(pale amber), number (light blue), date (lavender), logical (mint),
Excel error (coral), and formula without a saved result (light gray).
Only `.xlsx` workbooks are supported.

``` r

color_cell_types(file, sheet)
```

## Data entry workbook from a codebook

[`make_entry_workbook()`](https://jsahlmann.github.io/prepexcelb4R/reference/make_entry_workbook.md)
generates an Excel workbook for data entry with validation rules from a
codebook data frame: dropdown lists for categories, range checks for
numbers, dates, and times, required-value flags, duplicate-key flags,
and date-order checks. The workbook contains the sheets `Data`,
`Codebook`, and a hidden `Lists` sheet. Dates and datetimes are
displayed in ISO format (YYYY-MM-DD); decimal bounds accept `.` or `,`
as decimal separator.

``` r

make_entry_workbook(codebook, file, n_entries = 1000, overwrite = FALSE,
                    key = character(), date_order = list())
```

## Git history of consulting projects

[`get_git_commits()`](https://jsahlmann.github.io/prepexcelb4R/reference/get_git_commits.md)
is a helper for consulting cases: it searches a folder recursively for
git repositories and returns the commit history since a start date. It
is not an Excel check.

``` r

get_git_commits(start_path, start_date)
```

# Notes on usage

The functions are checks, not automatic corrections. Review hits on
their merits before making a change: for example, leading zeros in
identifiers can be important, comments can contain explanatory
information, and spaces in free text can be intentional.

A typical workflow is to first check structural issues such as variable
names, merged cells, and empty rows or columns. Afterwards, data types,
Excel error values, text numbers, leading zeros, and cell formatting and
text characters can be reviewed.

# Registred trademarks

Microsoft and Excel are registered trademarks of Microsoft Corporation.
