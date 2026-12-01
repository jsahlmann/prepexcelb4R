These checks help to detect structural and formatting problems in Excel files before importing them into R. The examples use a file with the sheet "Tabelle1" and variable names in row 1. Adjust the file path, sheet, and row numbers to match your file.

# Prerequisites

Depending on the check, the functions use the packages `readxl`, `openxlsx`, or `tidyxl`. Install the required packages once if needed:

```r
install.packages(c("readxl", "openxlsx", "tidyxl"))
```

For the examples, you can define the file path and sheet once:

```r
datei <- "C:/Daten/import_beispiel.xlsx"
sheet <- "Tabelle1"
```

For functions with `variablenzeile`, specify the Excel row containing the column names. `datenabzeile` refers to the first data row. Where no default value is given, the parameter is required in the function.

# Checks

## Checking variable names

`check_variable_names()` counts invalid R names and duplicate names. The output contains one row per Excel column as well as flags for invalid and duplicate names.

```r
check_variable_names(datei, sheet, variablenzeile = 1)
```

## Finding merged cells

`check_merged_cells()` lists the merged cell ranges in the sheet and marks whether a range touches the variable row. The check uses `openxlsx`.

```r
check_merged_cells(datei, sheet, variablenzeile = 1)
```

## Checking for different data types per variable

`check_data_types()` counts, per variable, the non-empty values of the detected types, such as text, numeric values, date values, and logical values. `Mehrere_Typen` is TRUE if a column contains more than one type.

```r
check_data_types(
  datei, sheet,
  variablenzeile = 1,
  datenabzeile = 2
)
```

## Reading comments

`check_comments()` lists the cell address, author, and comment text. The author is output separately from the comment text.

```r
check_comments(datei, sheet)
```

## Finding deviating cell fills

`check_background_colors()` finds cells with a direct fill and outputs the cell address, fill description, foreground color, and background color. With a solid fill, `fgColor` corresponds to the visible cell color. Conditional formatting is not detected.

```r
check_background_colors(datei, sheet)
```

## Finding font colors

`check_font_colors()` lists cells with an explicit font color. If you only want to see deviations from black, you can subsequently filter black entries out of the result.

```r
check_font_colors(datei, sheet)
```

## Finding Excel error values

`check_excel_errors()` shows cell addresses and stored Excel error values such as `#N/A`, `#VALUE!`, or `#REF!`. Text that merely looks like an error value is not recognized as an Excel error.

```r
check_excel_errors(datei, sheet)
```

## Checking numbers and dates stored as text

`check_numbers_dates_as_text()` searches column by column for text values that look like numbers or common date formats. The output contains the number of hits, a suspicion flag, and examples. These are hints for manual review; identifiers such as "00123" may be text intentionally.

```r
check_numbers_dates_as_text(
  datei, sheet,
  variablenzeile = 1,
  datenabzeile = 2
)
```

## Checking leading zeros

`check_leading_zeros()` distinguishes text values such as "00123" from numeric cells with a format such as `00000`, which only displays zeros in Excel. The output summarizes the hits per variable.

```r
check_leading_zeros(
  datei, sheet,
  variablenzeile = 1,
  datenabzeile = 2
)
```

## Finding empty rows

`check_empty_rows()` finds completely empty rows within the data area, limited to the columns between the first and last header. Empty trailing rows after the last content cannot be detected without knowing the end of the table.

```r
check_empty_rows(
  datei, sheet,
  variablenzeile = 1,
  datenabzeile = 2
)
```

## Finding completely empty columns

`check_empty_columns()` lists the columns that are completely empty both in the variable row and in the data area. The result contains the Excel column number; if no column name is present, a substitute name such as `Spalte_3` appears.

```r
check_empty_columns(
  datei, sheet,
  variablenzeile = 1,
  datenabzeile = 2
)
```

For both empty checks, the shared helper function `.read_check_area()` must be defined beforehand in the same R session.

## Finding conspicuous whitespace

`check_whitespace()` checks variable names and text values for leading or trailing spaces as well as non-breaking spaces. The result contains the cell address, variable, cell content, and the issue found.

```r
check_whitespace(
  datei, sheet,
  variablenzeile = 1,
  datenabzeile = 2
)
```

## Finding line breaks in cells

`check_line_breaks()` finds line breaks within variable names or text values. In the result, line breaks in the cell content are made visible as `<LF>` or `<CR>`.

```r
check_line_breaks(
  datei, sheet,
  variablenzeile = 1,
  datenabzeile = 2
)
```

# Notes on usage

The functions are checks, not automatic corrections. Review hits on their merits before making a change: for example, leading zeros in identifiers can be important, comments can contain explanatory information, and spaces in free text can be intentional.

A typical workflow is to first check structural issues such as variable names, merged cells, and empty rows or columns. Afterwards, data types, Excel error values, text numbers, leading zeros, and cell formatting and text characters can be reviewed.
