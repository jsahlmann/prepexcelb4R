# Find conspicuous whitespace

Checks variable names and text values for leading or trailing spaces as
well as protected spaces such as non-breaking spaces. Spaces in free
text can be intentional; review the hits on their merits.

## Usage

``` r
check_whitespace(file, sheet, variable_row, data_start_row = variable_row + 1)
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

A data frame with one row per conspicuous cell and the columns
\`Cell_Address\`, \`Variable\`, \`Cell_Content\`, and \`Issue\`.
\`Issue\` contains one or more of \`Leading space\`, \`Trailing space\`,
and \`Protected space\`.

## Examples

``` r
file <- system.file("extdata", "import_beispiel_leerzeichen_2.xlsx",
                    package = "prepexcelb4R")
check_whitespace(file, "Tabelle1", variable_row = 1)
#> Cells with conspicuous whitespace: 2
#>   Cell_Address Variable    Cell_Content                         Issue
#> 1           C2       19   Treatment A   Leading space; Trailing space
#> 2          A10       17         ID009                  Trailing space
```
