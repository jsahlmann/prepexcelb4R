# Check for suspicious missing value codes in numeric columns

Searches the numeric columns of the data area for values that are used
as codes for missing values, such as 999 or -99. Such codes remain
unnoticed in Excel and corrupt statistics when the data are imported
without correction.

## Usage

``` r
check_missing_codes(
  file,
  sheet = 1,
  variable_row = 1,
  data_start_row = variable_row + 1
)
```

## Arguments

- file:

  Path to the Excel file.

- sheet:

  Sheet name or sheet number.

- variable_row:

  Excel row containing the column names.

- data_start_row:

  First data row.

## Value

A data frame with one row per suspicious value and the columns
\`Variable\`, \`Value\`, \`Count\`, \`Share\`, \`Reason\`, and
\`Examples\`. \`Share\` is the proportion of the column's numeric
values. \`Reason\` contains one or both of \`Repeated digit\` and
\`Extreme value\`, separated by semicolons. \`Examples\` contains up to
five cell addresses with the value. If no suspicious values are found,
an empty data frame with these columns is returned.

## Details

The check is a warning heuristic; a flagged value can also be a real
measurement and must be reviewed. A value is reported when at least one
of the following applies:

- **Repeated digit**: the digits of the value (sign and decimal
  separator ignored) are all identical. Values with at least three
  digits, such as 999, 9999, or -99.9, must occur at least twice; values
  with two digits, such as -99 or 88, must occur at least three times.
  Values with a single digit are never reported by this rule.

- **Extreme value**: the value lies more than ten times the range of the
  remaining values beyond their maximum or below their minimum, and the
  column contains at least four other values.

Only numeric cells are examined. Text columns are covered by
[`check_numbers_dates_as_text()`](https://jsahlmann.github.io/prepexcelb4R/reference/check_numbers_dates_as_text.md).

## Examples

``` r
file <- system.file("extdata", "missing_value_codes.xlsx",
                    package = "prepexcelb4R")
check_missing_codes(file, "Tabelle1")
#> Columns with suspicious missing value codes: 2
#>   Variable Value Count Share                        Reason        Examples
#> 1   HEIGHT   999     4   0.4 Repeated digit; Extreme value B5; B6; B8; B10
#> 2   WEIGHT   -99     3   0.3                Repeated digit     C4; C5; C10
```
